@echo off
cd /d "%~dp0"
call flutter pub get
if errorlevel 1 goto failed
call flutter build web --no-web-resources-cdn --dart-define=API_URL=http://127.0.0.1:8787/api/
if errorlevel 1 goto failed
call dart tool/server.dart build/web --open
:failed
pause
