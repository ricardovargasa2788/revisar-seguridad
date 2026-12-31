@echo off
title Revisar seguridad
net session >nul 2>&1
if errorlevel 1 (
  echo Responda SI en la ventana que aparece.
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Revisar-Seguridad.ps1" -Aplicar
