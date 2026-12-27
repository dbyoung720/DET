@echo off
powershell -NoProfile -ExecutionPolicy Bypass -Command "Add-Type -Name Console -Namespace Win32 -MemberDefinition '[DllImport(\"kernel32.dll\")] public static extern IntPtr GetConsoleWindow(); [DllImport(\"user32.dll\")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);'; [Win32.Console]::ShowWindow([Win32.Console]::GetConsoleWindow(), 3)" >nul 2>nul
color A

call "E:\RS132\bin\rsvars.bat"
msbuild "%~dp0det.dproj" /t:Build /p:Config=Debug   /p:Platform=Win32
msbuild "%~dp0det.dproj" /t:Build /p:Config=Release /p:Platform=Win32
msbuild "%~dp0det.dproj" /t:Build /p:Config=Debug   /p:Platform=Win64
msbuild "%~dp0det.dproj" /t:Build /p:Config=Release /p:Platform=Win64
