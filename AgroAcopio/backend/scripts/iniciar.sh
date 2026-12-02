#!/usr/bin/env bash
# Arranca PocketBase accesible desde la red local (necesario para el emulador/teléfono Android).
cd "$(dirname "$0")/.."
./pocketbase serve --http=0.0.0.0:8090
