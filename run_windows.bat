@echo off
setlocal
cd /d "%~dp0"

if exist "%~dp0..\.venv\Scripts\python.exe" (
  set "PYTHON=%~dp0..\.venv\Scripts\python.exe"
) else if exist "%~dp0.venv\Scripts\python.exe" (
  set "PYTHON=%~dp0.venv\Scripts\python.exe"
) else (
  set "PYTHON=python"
)

echo [1/2] Installing project requirements...
"%PYTHON%" -m pip install -r requirements.txt
if errorlevel 1 goto error

echo [2/2] Starting Krikbuzz Live...
"%PYTHON%" -m uvicorn app.main:app --host 127.0.0.1 --port 8000
if errorlevel 1 goto error
goto end

:error
echo.
echo Krikbuzz could not start. Read the error shown above.
pause
:end
endlocal
