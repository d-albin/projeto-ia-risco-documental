@echo off
REM run_publish.bat - helper to run the PowerShell publish script
REM Usage: double-click this file or run from CMD in the project folder.

set script=publish_to_github.ps1

if exist "%script%" (
    powershell -ExecutionPolicy Bypass -File "%script%"
) else (
    echo Arquivo %script% nao encontrado. Coloque este .bat na mesma pasta do projeto.
)
pause
