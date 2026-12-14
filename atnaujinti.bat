@echo off
chcp 65001 >nul
cd /d C:\
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0atnaujinti.ps1"
