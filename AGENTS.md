# Vibma — Figma 图片下载快速指南（本地私货版）

> 这份文档适用于本机 `d:\lyxVibmaTest\Vibma` 的**本地 fork**，核心改动在
> `packages/core/src/tools/mcp-registry.ts` + `packages/core/src/tools/generated/defs.ts`，让 `frames.export` 在 MCP 服务端
> **直接落盘**，彻底绕开 CodeMaker 等 MCP 客户端 ~120 KB 的响应截断问题。

## 何时用 Vibma 而不是 REST API

用 **Vibma/插件管道** 的场景（相对 `Figma_Reader` / `figma_mcp` 这类 REST API MCP）：

- ✅ 要导很多张图，担心 Figma REST API 限流（`/v1/images` 是 high-tier）
- ✅ 文件是**私有 / 草稿 / 别人分享给你账号但没给 PAT 权限的**
- ✅ 需要导 REST API 不擅长的格式，比如纯 SVG 字符串、带特定 `exportSettings` 的 PDF
- ✅ 不想维护 PAT

用 **REST API MCP** 的场景：

- ✅ 轻量（< 100 张）、小打小闹
- ✅ 无人值守 / CI（插件管道依赖本机 Figma 桌面常驻）
- ✅ 同时并行处理多个 Figma 文件

---

## 日常使用前置条件（一次性搞好）

1. **Figma 桌面版已登录**你要操作的账号
2. **Vibma 插件已 import**：Figma → Plugins → Development → Import plugin from manifest → 选 `d:\lyxVibmaTest\Vibma\plugin\manifest.json`
3. **CodeMaker MCP 设置里有 Vibma 条目**（已在 `codemaker_mcp_settings.json` 里配好，无 `VIBMA_EXPORT_DIR` 环境变量，跟随项目）
4. **WebSocket relay 正在跑**：
   ```bash
   cd d:\lyxVibmaTest\Vibma
   npm run socket
   ```
   看到 `Vibma tunnel running on http://127.0.0.1:3055` 就是好了。这个进程常驻一个就够，所有项目共享。

## 每次要下图时的操作（2 步）

### 第 1 步：准备 Figma 侧

1. 在 Figma 桌面版里**打开目标文件**、选好要操作的 Page
2. 运行 Vibma 插件（Plugins → Development → Vibma）
3. 插件面板显示 **Connected** → **Waiting for MCP connection...**

### 第 2 步：告诉 AI Agent

在 CodeMaker 里对 AI 说：

> 请用 Vibma 把当前 Figma 文档里所有 Frame 作为 PNG @2x 导出到当前项目的 figma-assets/ 目录。

AI 会做这几件事：

```
1. Vibma.connection(method:"create", channel:"vibma")
2. Vibma.connection(method:"get")  # 验证文档名/当前 page
3. Vibma.document(method:"get")    # 列顶层
4. Vibma.frames(method:"list", parentId:"...", types:["RECTANGLE","FRAME"])
5. for each node:
     Vibma.frames(method:"export", id, format:"PNG", scale:2,
                  outputDir: "<project-root>/figma-assets")
```

`outputDir` 是这个 fork 新增的正式参数。`outputPath` 也是一样——
可以直接传 Figma schema 允许的字段，不需要下划线前缀。
优先级高于环境变量，也高于默认的 cwd/figma-assets。

## 落盘路径决议规则

优先级从高到低：

| 来源 | 用例 |
|---|---|
| `frames.export` 调用时传 `outputPath` | 需要一张图落到特定具体文件 |
| `frames.export` 调用时传 `outputDir` | **推荐**。Agent 按项目根算一次，每张图自动命名 |
| 环境变量 `VIBMA_EXPORT_DIR` | 如果你想钉死一个全局收纳目录，在 MCP 配置里加 `env` 即可 |
| 默认：`process.cwd()/figma-assets/` | 什么都不配时的兜底。Stdio MCP 的 cwd 通常是项目根 |

强制关闭落盘、回到 upstream 原版的 base64 返回行为：设环境变量
`VIBMA_EXPORT_INLINE=1`（一般不需要）。

## 自动文件命名

默认命名：`<nodeId>@<scale>x.<ext>`，例如 `2_30@2x.png`。
- 冒号 `:` 会被替换为下划线 `_`（Windows 文件名非法字符）
- SVG / PDF 不带 scale 后缀

如需按 Figma 节点名（中文可读）命名，让 Agent 在循环里显式传
`outputPath: "<dir>/<clean-name>.png"` 即可。

## 在新项目里怎么最快用起来

在你任一项目根目录下，对 AI 说：

```
我要用 Vibma 从 Figma 文件 <url> 下载 <哪些 frame> 到本项目的 figma-assets 目录。
先帮我确认 Vibma 插件已 Connected。
```

AI 会走上面那套流程，结果会落到 `<当前项目>/figma-assets/` 下。

---

## 核心源码改动回顾（本地 fork vs upstream）

| 文件 | 改动 | 目的 |
|---|---|---|
| `packages/core/src/tools/mcp-registry.ts` | 为 `frames.export` 增加 **默认落盘分支**，解析 `outputPath` / `outputDir` / `VIBMA_EXPORT_DIR` / `cwd/figma-assets` 四级优先 | 绕开 MCP 客户端 ~120KB 截断 |
| `packages/core/src/tools/generated/defs.ts` | 把 `outputDir` / `outputPath` 加入 frames 工具 Zod schema | 让参数能通过 MCP SDK 的 schema 校验 |
| `packages/core/src/tools/registry.ts` | formatter 调用处多传一个 `params` | 上面那段能读到调用参数 |
| `packages/core/src/tools/types.ts` | `methodFormatters` 类型签名加 `params?: any` | 类型同步 |
| `packages/adapter-figma/tsup.config.ts` | 注释掉 `manifest._buildTime = Date.now()` 注入 | 新版 Figma 客户端严格校验 manifest，拒绝未知字段 |
| `plugin/manifest.json` | 手工删除 `_buildTime` 字段 | 让插件能被 Figma import |

所有改动都向后兼容：`VIBMA_EXPORT_INLINE=1` 就恢复 upstream 原版行为。
