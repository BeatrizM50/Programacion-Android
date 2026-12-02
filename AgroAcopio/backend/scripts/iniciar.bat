@echo off
rem Arranca PocketBase accesible desde la red local (necesario para el emulador/telefono Android).
cd /d "%~dp0.."
pocketbase.exe serve --http=0.0.0.0:8090
