# Turco · App de gestión de turnos

Aplicación Flutter para la gestión de turnos de una peluquería mixta. El personal
del salón registra clientes, programa turnos con un estilista y lleva el control de
la agenda diaria.

Todos los datos se mantienen **en memoria** mientras la app está en ejecución: no
hay servidor, base de datos, almacenamiento local ni autenticación. El catálogo de
servicios, los estilistas, los clientes y los turnos se cargan desde los datos de
prueba del propio proyecto.

---

## Requisitos

| Herramienta | Versión |
|---|---|
| Flutter | 3.47.2 (stable) |
| Dart | 3.13.2 |
| Android SDK | API 34+ (compileSdk por defecto de Flutter 3.47) |
| JDK | 17 |

---

## Cómo inicializar y ejecutar

```bash
# 1. Obtener las dependencias
flutter pub get

# 2. Conectar un dispositivo Android (emulador o teléfono con depuración USB)
flutter devices

# 3. Ejecutar en modo depuración
flutter run

# 4. Ejecutar los tests
flutter test
```

Para cambiar de tema desde la app: botón de la esquina superior derecha de la
Agenda → *Sistema / Claro / Oscuro*.

---

## Application id

```
com.beatrizmachin.turco
```

Definido en `android/app/build.gradle.kts` (`namespace` y `applicationId`). El
nombre visible de la aplicación es **Turco** (`android/app/src/main/AndroidManifest.xml`).

---

## Cómo generar el APK release

```bash
# APK release (arm64 + armv7 + x86_64)
flutter build apk --release

# El artefacto queda en:
# build/app/outputs/flutter-apk/app-release.apk

# Bundle de aplicación para Play (opcional)
flutter build appbundle --release
```

Instalación directa en un dispositivo:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

---

## Estructura de carpetas

```
turnos/
├── android/                    # Proyecto Android (applicationId, MainActivity)
│   └── app/src/main/kotlin/com/beatrizmachin/turco/
├── assets/
│   ├── fonts/Poppins/          # Tipografía Poppins (Regular, Medium, SemiBold, Bold)
│   └── iconos/                 # Iconos de los botones de tema
├── lib/
│   ├── main.dart               # Punto de entrada
│   ├── app.dart                # App, tema y router
│   ├── data/
│   │   ├── app_store.dart      # Estado global en memoria + reglas de negocio
│   │   ├── datos_prueba.dart   # Catálogo, clientes y turnos iniciales
│   │   └── turco_scope.dart    # InheritedNotifier que expone el AppStore
│   ├── models/                 # Servicio, Estilista, Cliente, Turno, enums
│   ├── navigation/
│   │   ├── app_router.dart     # GoRouter + StatefulShellRoute.indexedStack
│   │   └── home_shell.dart     # Barra de navegación inferior
│   ├── theme/app_theme.dart    # Tema global claro/oscuro (color, tipografía, radios)
│   ├── utils/formato.dart      # Formato de fechas, horas, dinero y duraciones
│   ├── viewmodels/             # ViewModels con ChangeNotifier (MVVM)
│   ├── views/                  # Pantallas: agenda, detalle, formulario, clientes,
│   │                           # servicios y estilistas
│   └── widgets/                # Widgets reutilizables (tarjetas, diálogos, campos)
├── test/                       # Tests de widgets y de tema
├── pubspec.yaml
└── README.md
```

### Arquitectura

MVVM con `ChangeNotifier`:

- **Modelo / datos** (`data/`, `models/`): entidades y reglas de negocio (solapes,
  horarios libres, duración y precio). Ninguna regla vive en un widget.
- **ViewModel** (`viewmodels/`): estado de cada pantalla, validaciones de formulario
  y acciones. Notifican con `notifyListeners`.
- **Vista** (`views/`, `widgets/`): solo pinta, usando `ListenableBuilder` para
  reaccionar a los ViewModels.

La navegación se hace **únicamente con `go_router`** (`StatefulShellRoute.indexedStack`),
con parámetros de ruta (`/turno/:id`), parámetros de consulta (`/agenda?estilista=…`),
`extra` para los datos iniciales y retorno de valor con `context.pop(valor)`.

---

## Capturas

En `capturas/` están las capturas reales de la aplicación en funcionamiento.
