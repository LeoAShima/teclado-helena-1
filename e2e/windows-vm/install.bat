@echo off
set OUT=\\host.lan\Data
set SHOT=powershell -ExecutionPolicy Bypass -File C:\OEM\screenshot.ps1
echo started > %OUT%\stage.txt
powershell -Command "Set-WinUserLanguageList -Force pt-BR; Set-WinDefaultInputMethodOverride '0416:00010416'"
netsh advfirewall firewall add rule name=helena dir=in action=allow protocol=TCP localport=8080
start "" /D C:\OEM C:\OEM\dynamic.exe
timeout /t 8 /nobreak
curl -s -m 5 -o nul -w "dynamic: %%{http_code}" http://127.0.0.1:8080/ > %OUT%\dynamic.txt
%SHOT% %OUT%\dynamic.png
taskkill /f /im dynamic.exe
start "" /D C:\OEM C:\OEM\teclado-helena.exe
timeout /t 5 /nobreak
tasklist /fi "imagename eq teclado-helena.exe" > %OUT%\tasks.txt
if exist C:\Windows\System32\vcruntime140.dll (echo vcruntime present >> %OUT%\tasks.txt) else (echo vcruntime missing >> %OUT%\tasks.txt)
ipconfig > %OUT%\diag.txt
netstat -ano | findstr 8080 >> %OUT%\diag.txt
curl -s -m 5 -o nul -w "local=%%{http_code}" http://127.0.0.1:8080/ >> %OUT%\diag.txt
netsh advfirewall firewall show rule name=all dir=in | findstr /i "helena" >> %OUT%\diag.txt
start "" powershell -ExecutionPolicy Bypass -File C:\OEM\sink.ps1 C:\OEM\typed.txt
:loop
copy /y C:\OEM\typed.txt* %OUT%\ >nul 2>&1
if exist %OUT%\finished if not exist %OUT%\final.png %SHOT% %OUT%\final.png
timeout /t 1 /nobreak >nul
goto loop
