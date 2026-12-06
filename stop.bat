@echo off
chcp 65001 >nul
echo 正在关闭 8777 端口上的本地服务...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8777" ^| findstr LISTENING') do (
  echo   kill PID %%a
  taskkill /f /pid %%a >nul 2>nul
)
echo 完成。页面还开着也不影响，只是刷新会变成"打不开"。
pause
