@echo off
rem Opens Client Desk in its own Microsoft Edge app window.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$u=([Uri](Join-Path '%~dp0' 'app\index.html')).AbsoluteUri; Start-Process msedge -ArgumentList ('--app=' + $u)"
