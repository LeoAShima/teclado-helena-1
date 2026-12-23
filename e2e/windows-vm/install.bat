@echo off
set OUT=\\host.lan\Data
echo started > %OUT%\stage.txt
powershell -Command "Set-WinUserLanguageList -Force pt-BR; Set-WinDefaultInputMethodOverride '0416:00010416'"
netsh advfirewall firewall add rule name=helena dir=in action=allow protocol=TCP localport=8080
start "" /D C:\OEM C:\OEM\teclado-helena.exe
timeout /t 5 /nobreak
tasklist /fi "imagename eq teclado-helena.exe" > %OUT%\tasks.txt
if exist C:\Windows\System32\vcruntime140.dll (echo vcruntime present >> %OUT%\tasks.txt) else (echo vcruntime missing >> %OUT%\tasks.txt)
start "" powershell -ExecutionPolicy Bypass -File C:\OEM\sink.ps1 C:\OEM\typed.txt
:loop
copy /y C:\OEM\typed.txt* %OUT%\ >nul 2>&1
timeout /t 1 /nobreak >nul
goto loop
