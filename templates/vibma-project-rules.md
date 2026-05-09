# Vibma 使用约定（项目级）

当用户请求"从 Figma 下载图片 / 导出 Figma 资源 / 用 Vibma 导图"时，遵守以下规则：

## 首选工具

- 优先使用 **Vibma MCP** 的 `frames.export`（本机插件管道，不限流，支持私有文件）
- 只有用户明确要求走 REST API 时，才用 `Figma_Reader` / `Figma_Cached` / `figma_mcp`

## 强制参数：outputDir

调用 `Vibma.frames(method:"export", ...)` 时**必须**带上 `outputDir`
参数，值为**本项目根目录下的 `figma-assets/` 子目录**（绝对路径）。
例如：

```
Vibma.frames(
  method: "export",
  id: "2:30",
  format: "PNG",
  scale: 2,
  outputDir: "<ABSOLUTE_PATH_OF_CURRENT_PROJECT_ROOT>/figma-assets"
)
```

不要把图导到 Vibma 仓库的默认目录。如果不传 `outputDir`，图会落到
Vibma MCP 子进程的 cwd（在 VS Code 里通常是 VS Code 的安装目录，
**不是**你当前的项目根），几乎肯定不是你想要的。

## 标准流程

1. `Vibma.connection(method:"create", channel:"vibma")` 加入 channel
2. `Vibma.connection(method:"get")` 验证 Figma 插件已 Connect，回显 documentName
3. `Vibma.document(method:"get")` 或 `Vibma.frames(method:"list", ...)` 枚举节点
4. 对要导的每个节点调用 `Vibma.frames(method:"export", _outputDir: ..., format:"PNG", scale:2)`
5. 全部成功后，给用户列出导出的文件清单（含文件名、大小）

## 前置检查

如果 `connection.get` 报 timeout，提示用户：
- 是否 Figma 桌面版已打开目标文件
- Vibma 插件是否已 Run + Connected
- `npm run socket` 是否在 `d:\lyxVibmaTest\Vibma` 里跑着

## 常见问题

- **图不完整 / 只有顶部一条 / 下方全黑**：几乎必然是响应被 MCP 客户端截断。
  检查是不是有人 set 了 `VIBMA_EXPORT_INLINE=1`，如果是就取消设置；
  否则确认 Vibma 是本地 fork（d:\lyxVibmaTest\Vibma）而非最新 upstream。
- **跨文件粘贴丢失 imageHash 的节点**：Vibma 的 exportAsync 走渲染管道，
  图像数据本身必须在文件里；纯引用占位节点导出结果为空。
