@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
cd /d "%~dp0"

set PORT=8777
if not "%~1"=="" set PORT=%~1

echo ============================================
echo   手势圣诞树 - 本地启动
echo   摄像头只能在 http://localhost 下工作
echo ============================================
echo.

rem ---- 1) 优先用 Python ----
where python >nul 2>nul
if not errorlevel 1 (
  echo [1/2] 用 Python 起服务： http://127.0.0.1:%PORT%/
  start "" "http://127.0.0.1:%PORT%/index.html"
  timeout /t 1 >nul
  python -m http.server %PORT% --bind 127.0.0.1
  goto :end
)

rem ---- 2) 其次用 Node ----
where node >nul 2>nul
if not errorlevel 1 (
  echo [1/2] 用 Node 起服务： http://127.0.0.1:%PORT%/
  start "" "http://127.0.0.1:%PORT%/index.html"
  timeout /t 1 >nul
  node server.js %PORT%
  goto :end
)

echo 没找到 python 或 node。
echo 办法一：装一个 Python（https://www.python.org/downloads/）再双击本文件
echo 办法二：把 index.html 上传到 Vercel / GitHub Pages，用 https 地址打开
echo.
pause

:end
echo.
echo 服务已停止。
pause
