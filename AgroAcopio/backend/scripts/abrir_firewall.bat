@echo off
REM Permite que el telefono (en la misma red) llegue al PocketBase del PC.
REM Windows pide permisos de administrador: acepta la ventana que aparece.

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

netsh advfirewall firewall delete rule name="AgroAcopio PocketBase 8090" >nul 2>&1
netsh advfirewall firewall add rule name="AgroAcopio PocketBase 8090" dir=in action=allow protocol=TCP localport=8090 profile=any >nul

if %errorlevel% equ 0 (
    echo.
    echo Listo: el puerto 8090 quedo abierto para la red local.
    echo Si el telefono sigue sin conectar, revisa que este en la misma Wi-Fi que el PC.
) else (
    echo.
    echo No se pudo crear la regla. Abre este archivo con clic derecho ^> Ejecutar como administrador.
)

echo.
pause
