@echo off
rem Build DeskDorm.exe with the .NET Framework 4 compiler that ships with Windows (nothing to install).
cd /d "%~dp0"
"%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /platform:x64 /optimize+ /codepage:65001 /win32icon:hub.ico /out:DeskDorm.exe /r:System.Windows.Forms.dll /r:System.Drawing.dll DeskDorm.cs
