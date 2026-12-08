@echo off
:: Build dist\MoonDownloader.exe (one file, no console window).
:: Needs Python 3.10+ on PATH. Run from the repo folder: build_exe.bat
setlocal
cd /d "%~dp0"

set "PY=py"
py --version >nul 2>&1 || set "PY=python"
%PY% --version || (echo [ERROR] Python 3.10+ not found & pause & exit /b 1)

if not exist .venv-build (%PY% -m venv .venv-build || goto :err)
call .venv-build\Scripts\activate.bat
python -m pip install -q --upgrade pip
python -m pip install -q -r requirements.txt -c constraints.txt pyinstaller pillow || goto :err

:: tkinter is imported from a source string (native dialogs), so PyInstaller can't see it.
pyinstaller --noconfirm --clean --onefile --windowed --name MoonDownloader ^
  --icon web\assets\mark.png ^
  --add-data "web;web" ^
  --hidden-import tkinter --hidden-import tkinter.filedialog ^
  --collect-all curl_cffi ^
  moon_bridge.py || goto :err

echo.
echo Done: %cd%\dist\MoonDownloader.exe
pause
exit /b 0

:err
echo [ERROR] Build failed.
pause
exit /b 1
