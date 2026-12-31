@echo off
powershell -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0Stop-Lab.ps1"
pause