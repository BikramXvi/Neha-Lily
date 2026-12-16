@echo off
rem Double-click to install everything and run the love-words-flower.
rem From a terminal you can pass a project:  run.bat rose   (see RUNBOOK.md)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run.ps1" %*
if errorlevel 1 pause
