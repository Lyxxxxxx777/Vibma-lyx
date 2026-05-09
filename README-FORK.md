# Vibma-lyx (Personal Fork)

> Forked from [ufira-ai/Vibma](https://github.com/ufira-ai/Vibma) under the MIT License.
> All original copyrights preserved in `LICENSE`.

This is a personal fork of [Vibma](https://github.com/ufira-ai/Vibma), a Figma MCP server, with custom modifications adapted to my own H5 design restoration workflow (e.g. Figma → Vue 3 H5 page 1:1 visual recreation).

---

## What's different from upstream

| File | Change |
|---|---|
| `AGENTS.md` | Customized agent guideline notes |
| `packages/core/src/tools/types.ts` | Adjusted type definitions |
| `packages/core/src/tools/registry.ts` | Tweaked tool registration |
| `packages/core/src/tools/mcp-registry.ts` | Tweaked MCP registration |
| `packages/core/src/tools/generated/defs.ts` | Regenerated tool definitions |
| `packages/adapter-figma/tsup.config.ts` | Adjusted bundle config |
| `templates/vibma-project-rules.md` | **New** — personal project rules template |
| `vibma-up.bat` | **New** — one-click Windows launcher (env check + relay startup) |

---

## Quick Start (for collaborators)

### 1. Clone & install

```bash
git clone https://github.com/Lyxxxxxx777/Vibma-lyx.git
cd Vibma-lyx
npm install
npm run build
```

### 2. Configure your MCP client

Edit your `codemaker_mcp_settings.json` (or equivalent):

```jsonc
{
  "mcpServers": {
    "Vibma": {
      "type": "stdio",
      "command": "node",
      "args": [
        "<absolute path to your clone>/dist/mcp.js",
        "--edit"
      ],
      "timeout": 60,
      "disabled": false,
      "autoApprove": true
    }
  }
}
```

> Replace `<absolute path to your clone>` with your local path, e.g. `D:\\code\\Vibma-lyx\\dist\\mcp.js` on Windows.

### 3. Install the Figma plugin

1. Open Figma desktop app
2. `Plugins → Development → Import plugin from manifest`
3. Select `<repo>/plugin/manifest.json`
4. In the Figma file, run the Vibma plugin and click **Connect**

### 4. (Windows only) One-click launcher

```bash
vibma-up.bat
```

This script:
- Checks Node installation
- Builds `dist/mcp.js` if missing
- Starts the relay server in background
- Prints current channel status

---

## Syncing upstream changes

To pull the latest changes from `ufira-ai/Vibma`:

```bash
# Add upstream remote (only need to do this once)
git remote add upstream https://github.com/ufira-ai/Vibma.git

# Fetch and merge
git fetch upstream
git merge upstream/main

# Resolve conflicts if any, then push to your fork
git push origin main
```

---

## License

MIT — see [LICENSE](LICENSE). Original copyright by `sonnylazuardi` (2025) and `ufira.ai` (2026), preserved per MIT terms.
