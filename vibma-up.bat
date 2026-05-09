@echo off
rem ──────────────────────────────────────────────────────────────────
rem  Vibma 一键检查 / 启动环境
rem  - 检查 Node 是否就位
rem  - 检查 dist/mcp.js 是否存在 (如不存在则 build)
rem  - 检查 relay (3055) 是否在跑; 如果没跑, 后台启动它
rem  - 打印当前 channel 状态
rem ──────────────────────────────────────────────────────────────────

setlocal
cd /d "%~dp0"

echo [Vibma] Node version:
node -v || (
  echo [Vibma] ERROR: Node 未安装或不在 PATH 中
  exit /b 1
)

if not exist "dist\mcp.js" (
  echo [Vibma] dist/mcp.js 不存在, 正在 build...
  call npm install
  call npm run build
)

rem 检查 3055 端口是否被占用 (意味着 relay 在跑)
netstat -ano | findstr ":3055 " | findstr "LISTENING" >nul
if %errorlevel%==0 (
  echo [Vibma] Relay 已在 127.0.0.1:3055 运行
) else (
  echo [Vibma] 启动 Relay 到后台...
  start "Vibma Relay" /min cmd /c "npm run socket"
  timeout /t 3 /nobreak >nul
)

echo.
echo [Vibma] 当前 channels:
curl.exe -s http://127.0.0.1:3055/channels
echo.
echo.
echo [Vibma] 提示:
echo   - 确保 Figma 桌面版已打开目标文件
echo   - 运行 Vibma 插件 ^(Plugins ^> Development ^> Vibma^) 并点 Connect
echo   - 然后在 CodeMaker 里对 AI 说 "用 Vibma 导出 XX 到当前项目的 figma-assets"
echo.
endlocal
