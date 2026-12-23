@echo off
setlocal

set "NGINX_HOME=%LOCALAPPDATA%\Programs\nginx\nginx-1.30.9"
set "NGINX_EXE=%NGINX_HOME%\nginx.exe"
set "CONFIG=%~dp0nginx.conf"

if not exist "%NGINX_EXE%" (
    echo Nginx was not found at "%NGINX_EXE%".
    echo Install it using the instructions in API-GATEWAY-GUIDE.md.
    exit /b 1
)

if /I "%~1"=="start" goto start
if /I "%~1"=="stop" goto stop
if /I "%~1"=="test" goto test

echo Usage: %~nx0 start^|stop^|test
exit /b 2

:test
"%NGINX_EXE%" -t -p "%NGINX_HOME%" -c "%CONFIG%"
exit /b %errorlevel%

:start
"%NGINX_EXE%" -t -p "%NGINX_HOME%" -c "%CONFIG%"
if errorlevel 1 exit /b 1
start "" /D "%NGINX_HOME%" "%NGINX_EXE%" -p "%NGINX_HOME%" -c "%CONFIG%"
exit /b 0

:stop
"%NGINX_EXE%" -s quit -p "%NGINX_HOME%" -c "%CONFIG%"
exit /b %errorlevel%
