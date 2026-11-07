# El Pistón

Aplicación móvil offline para la gestión de un taller automotriz: clientes, vehículos, órdenes de servicio, inventario de repuestos, mecánicos, pagos parciales y reportes. Desarrollada con **Flutter** y almacenamiento local en **SQLite** mediante **Drift**.

> Proyecto académico — *Programación para Dispositivos Móviles*. La app funciona 100 % sin conexión: todos los datos viven en el dispositivo.

---

## Pantallas

Las capturas de todas las pantallas están en la carpeta [`capturas/`](capturas/) y se regeneran automáticamente al ejecutar los tests (ver [Tests](#tests)).

| # | Pantalla | Descripción |
|---|----------|-------------|
| 01 | Panel | Resumen del taller: órdenes por estado, facturación del mes, alertas de inventario y clientes con saldo |
| 02 | Órdenes | Lista filtrable de órdenes con fecha relativa y etiqueta de atraso |
| 03 | Detalle de orden | Ciclo de vida completo: diagnóstico, trabajos, repuestos, pagos parciales y entrega |
| 04 | Clientes | Lista y búsqueda de clientes con saldo pendiente |
| 05 | Detalle de cliente | Datos de contacto, vehículos e historial de órdenes |
| 06 | Vehículos | Lista de vehículos por cliente con kilometraje |
| 07 | Detalle de vehículo | Datos del vehículo e historial de servicios |
| 08 | Inventario | Repuestos, existencias, alertas de reposición y agotados |
| 09 | Mecánicos | Equipo del taller: especialidades, carga de trabajo y órdenes asignadas |
| 10 | Reportes | Facturación por período, por semana, por mecánico y por método de pago; órdenes por estado; repuestos más usados; cuentas por cobrar |
| 11 | Menú lateral | Navegación general con accesos directos y estado del taller |

Diálogos principales: nueva orden, nuevo cliente, nuevo vehículo, nuevo mecánico, nuevo repuesto, registro de pago, agregar trabajo (mano de obra), agregar repuesto a una orden y recibo imprimible.

---

## Flujo de trabajo de la app

1. **Registrar cliente** (Menú → Clientes → *+ Nuevo cliente*) con nombre y teléfono.
2. **Registrar su vehículo** (Menú → Vehículos → *+ Nuevo vehículo*) con placa, marca, modelo, año y kilometraje.
3. **Crear orden de servicio** (*+ Nueva orden* en cualquier pantalla): se selecciona cliente, vehículo y mecánico; se define prioridad, fechas, kilometraje de entrada y el problema reportado. El folio se genera automáticamente (editable).
4. **Diagnosticar y ejecutar el trabajo**: dentro de la orden se agrega el diagnóstico, trabajos de mano de obra y repuestos del inventario (cada repuesto **descuenta existencias** automáticamente).
5. **Registrar pagos parciales**: una orden puede recibir varios abonos (efectivo, tarjeta o transferencia) hasta completar su saldo.
6. **Entregar la orden**: al marcar como *Entregada* queda cerrada y su facturación entra en los reportes.
7. **Consultar reportes**: facturación del período, rendimiento por mecánico, métodos de pago, repuestos más usados, cuentas por cobrar y alertas de inventario.

### Estados de una orden

`Recibida → En diagnóstico → En reparación → Lista para entregar → Entregada` (más `Cancelada`). Las órdenes atrasadas (fecha estimada vencida sin entregar) se marcan en rojo en la lista.

### Reglas de negocio

- No se puede eliminar un **cliente** con vehículos u órdenes registrados.
- No se puede eliminar un **vehículo** con órdenes registradas.
- No se puede agregar a una orden más repuestos de los que hay en stock.
- No se puede registrar un pago mayor al saldo pendiente de la orden.
- El folio de la orden es único.
- Los repuestos con stock en o bajo el mínimo generan alertas de reposición; los de stock 0 aparecen como *Agotados*.

---

## Tecnologías

| Capa | Tecnología |
|------|------------|
| Framework | Flutter (Material 3) |
| Lenguaje | Dart ^3.13 |
| Base de datos | SQLite con [Drift](https://drift.simonbinder.eu/) 2.35 + `drift_flutter` |
| Estado | `ChangeNotifier` + `InheritedNotifier` (`AppScope`), sin paquetes externos |
| Fuentes | Inter (texto) y Barlow Condensed (títulos) |

---

## Estructura del proyecto

```
lib/
├── main.dart                  # Punto de entrada: abre la BD y arranca la app
├── models.dart                # Clases de fila (drift) + extensiones de negocio
├── theme.dart                 # Tema, colores y estilos tipográficos
├── db/
│   ├── database.dart          # AppDatabase (conexión, migraciones, seed)
│   ├── database.g.dart        # Generado por build_runner (no editar)
│   ├── tables.dart            # Definición de las 7 tablas
│   └── seed.dart              # Datos de demostración (solo primera ejecución)
├── state/
│   └── app_state.dart         # AppState: estado en memoria + persistencia
├── screens/                   # Una pantalla por módulo
│   ├── home_shell.dart        # Menú lateral y navegación
│   ├── panel_screen.dart      # Dashboard
│   ├── orders_screen.dart     # Órdenes
│   ├── order_detail_screen.dart
│   ├── clients_screen.dart    # Clientes
│   ├── client_detail_screen.dart
│   ├── vehicles_screen.dart   # Vehículos
│   ├── vehicle_detail_screen.dart
│   ├── inventory_screen.dart  # Inventario
│   ├── mechanics_screen.dart  # Mecánicos
│   └── reports_screen.dart    # Reportes
├── widgets/
│   ├── ui.dart                # Componentes compartidos (cards, tablas, badges…)
│   ├── dialog_base.dart       # Base de diálogos
│   ├── form_dialogs.dart      # Cliente, vehículo, mecánico, repuesto
│   └── order_dialogs.dart     # Orden, pago, trabajo, repuesto en orden, recibo
└── utils/
    └── format.dart            # Formato de fechas, dinero y kilometraje
```

```
test/
├── data_test.dart             # 12 pruebas de lógica y persistencia
└── screenshots_test.dart      # 11 pruebas que generan capturas/01–11.png
```

---

## Modelo de datos

| Tabla | Columnas principales |
|-------|----------------------|
| `clients` | nombre, telefono, email, direccion, nota, creadoEn |
| `vehicles` | placa (única), marca, modelo, anio, km, clienteId → clients |
| `mechanics` | nombre, especialidad, telefono, color, nota |
| `parts` | nombre, codigo (único), categoria, ubicacion, stock, stockMinimo, precio |
| `orders` | folio (único), clienteId, vehiculoId, mecanicoId (nullable), estado, prioridad, problema, diagnostico, nota, fechaIngreso, fechaEstimada, fechaEntrega, kmEntrada |
| `order_items` | ordenId → orders (cascade), tipo (`mano_obra`, `repuesto`, `diagnostico`), descripcion, cantidad, precioUnitario, repuestoId → parts |
| `payments` | ordenId → orders (cascade), monto, metodo, fecha, nota |

Los montos se guardan en **enteros** (unidad monetaria) para evitar errores de punto flotante.

---

## Decisiones de diseño

- **Persistencia con Drift sobre SQLite**: la base se llama `el_piston` y vive en el almacenamiento privado de la app. Al iniciar, `AppState.load()` lee todo a memoria para una UI inmediata; **cada creación, edición o borrado escribe primero en la base** y luego refresca la memoria, así que nada se pierde al cerrar la app. Los datos de demostración se insertan **solo la primera vez** (en `onCreate`, cuando el archivo de la base no existe).
- **Integridad referencial**: claves foráneas activadas con `PRAGMA foreign_keys = ON`; al borrar una orden se eliminan en cascada sus items y pagos.
- **Fechas como TEXT ISO-8601** (`store_date_time_values_as_text`) y **enums como texto** (`textEnum`), legibles en la base y estables entre versiones.
- **Estado central simple**: un único `ChangeNotifier` (`AppState`) expuesto con `AppScope.of(context)`; los widgets escuchan y se repintan solos ante cualquier cambio. Sin state-management externo: menos dependencias y código más predecible para un proyecto académico.
- **Lógica de negocio en el dominio**: `models.dart` agrega extensiones sobre las filas generadas (`totalOf`, `paidOf`, `balanceOf`, `descripcion` del vehículo, etc.), manteniendo las pantallas declarativas.
- **Sistema de diseño propio**: tema rojo sobre fondo crema, tarjetas con sombra suave, tipografía Inter + Barlow Condensed y componentes reutilizables (`AppCard`, `GhostButton`, `KpiCard`, tablas con columnas fijas, badges de estado) para consistencia entre pantallas.
- **Tests que generan las capturas**: las pruebas de pantalla renderizan cada módulo con una fecha fija y guardan el PNG en `capturas/`, lo que garantiza que las capturas del README siempre correspondan al código actual.

---

## Ejecutar el proyecto

Requisitos: Flutter 3.47 o superior (canal estable), Android SDK (para el APK).

```bash
# 1. Dependencias
flutter pub get

# 2. Generar el código de Drift (solo si cambias lib/db/tables.dart)
dart run build_runner build

# 3. Ejecutar (emulador o dispositivo conectado)
flutter run

# 4. Análisis estático
flutter analyze

# 5. Tests
flutter test
```

---

## Tests

```bash
# Lógica de negocio y persistencia (12 pruebas, BD en memoria)
flutter test test/data_test.dart

# Capturas de pantalla (11 pruebas, regenera capturas/*.png)
flutter test test/screenshots_test.dart
```

`data_test.dart` abre la base en memoria (`NativeDatabase.memory()`) con una fecha fija, por lo que las pruebas son deterministas y no tocan datos reales. `screenshots_test.dart` renderiza cada pantalla en un lienzo de 780 px de ancho y guarda el resultado en `capturas/`.

---

## Generar el APK

```bash
flutter build apk --release
```

El instalable queda en:

```
build/app/outputs/flutter-apk/app-release.apk
```

Para instalarlo en el teléfono: copia el archivo al dispositivo (cable USB, Drive, correo…) y ábrelo. Android pedirá **permitir instalaciones de fuentes desconocidas** para la app usada (Archivos/Drive). El paquete es `com.elpiston.el_piston`.

> Nota: el build release usa la firma de debug de Flutter (configuración por defecto). Es suficiente para probar en un teléfono propio; para publicar en Play Store se requiere una firma de release propia.

---

## Persistencia y datos

- La base de datos se crea en el almacenamiento privado de la app en el teléfono: los datos **sobreviven cerrar y reabrir la app**, e incluso reiniciar el dispositivo.
- Si se **desinstala** la app o se borran sus datos desde los ajustes de Android, la base se elimina junto con todo lo registrado.
- Para restablecer la app a su estado inicial de demostración: borra los datos de la app en Ajustes → Aplicaciones → El Pistón → Almacenamiento → Borrar datos.
