@echo off
echo Installing Android Emulator Hypervisor Driver...
echo.

cd %LOCALAPPDATA%\Android\Sdk\extras\google\Android_Emulator_Hypervisor_Driver

echo Installing driver...
silent_install.bat

echo.
echo Done! You can close this window.
pause
