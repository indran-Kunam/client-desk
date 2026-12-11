@echo off
rem Creates Desktop and Start menu shortcuts for Client Desk.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-Shortcuts.ps1"
