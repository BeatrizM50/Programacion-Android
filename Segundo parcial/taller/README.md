# Taller — Gestión de reparaciones

Aplicación Flutter para Android que informatiza el trabajo diario de **Taller**, un negocio de
reparación de celulares, tablets y laptops: recepción de equipos, órdenes de reparación, asignación de
técnicos, trabajos de mano de obra, consumo de repuestos, control de existencias e historial por
equipo y por cliente.

La app funciona **100 % sin conexión**, guarda todo en **SQLite mediante Drift** y mantiene la
información aunque se cierre la aplicación. El estado se gestiona con **Riverpod** y el código sigue
una arquitectura **MVVM**.

| | |
|---|---|
| **Asignatura** | Programación para Dispositivos Móviles |
| **Evaluación** | Segundo Examen Parcial — Ingeniería Informática (3er año) |
| **Tecnologías obligatorias** | Flutter · Drift (SQLite) · Riverpod |
| **Plataforma objetivo** | Android |

---

## Capturas de pantalla

Capturas tomadas de la aplicación en ejecución (ventana de 412 × 880 px, la misma interfaz que se ve
en un teléfono Android).

| Órdenes (tema oscuro) | Órdenes (tema claro) | Nueva orden |
|---|---|---|
| <img src="capturas/01_ordenes_oscuro.jpg" width="260" alt="Listado de órdenes con filtros por estado en tema oscuro" /> | <img src="capturas/02_ordenes_claro.jpg" width="260" alt="Listado de órdenes en tema claro" /> | <img src="capturas/03_nueva_orden.jpg" width="260" alt="Formulario para registrar una nueva orden" /> |

| Validación de nueva orden | Detalle de equipo | Historial del cliente |
|---|---|---|
| <img src="capturas/04_nueva_orden_validacion.jpg" width="260" alt="Formulario de nueva orden con mensajes de validación" /> | <img src="capturas/05_equipo_detalle.jpg" width="260" alt="Ficha del equipo con dueño e historial de reparaciones" /> | <img src="capturas/06_historial_cliente.jpg" width="260" alt="Historial del cliente con sus equipos y órdenes" /> |

| Equipos | Inventario | Nuevo repuesto |
|---|---|---|
| <img src="capturas/07_equipos.jpg" width="260" alt="Listado de equipos con búsqueda y cantidad de visitas" /> | <img src="capturas/08_inventario.jpg" width="260" alt="Inventario con existencias y ajuste rápido" /> | <img src="capturas/09_nuevo_repuesto.jpg" width="260" alt="Diálogo para agregar un repuesto" /> |

| Validación de repuesto | Reportes | Técnicos |
|---|---|---|
| <img src="capturas/10_repuesto_validacion.jpg" width="260" alt="Diálogo de repuesto con errores de validación" /> | <img src="capturas/11_reportes.jpg" width="260" alt="Reportes de carga por técnico y repuestos por agotarse" /> | <img src="capturas/12_tecnicos.jpg" width="260" alt="Administración de técnicos activos" /> |

---

## Funcionalidades

### Órdenes de reparación

- Registro de una visita con **equipo nuevo** (tipo, marca, modelo, número de serie, dueño y
  teléfono) o con un **equipo existente** que vuelve al taller.
- Búsqueda del dueño por nombre o teléfono: si ya existe se reutiliza el cliente, si no se crea.
- Flujo de estados **recibida → en reparación → lista → entregada**, más **cancelada**.
- Filtro por estado con contadores en vivo y contador de órdenes abiertas.
- **Un solo responsable por orden**: mientras nadie la tome cualquier técnico puede hacerlo; al
  tomarla queda registrada y el resto de los técnicos ya no puede asignársela.
- Diagnóstico editable por el técnico responsable.
- Registro de **trabajos de mano de obra** (descripción y costo) y de **repuestos usados** (cantidad).
- Total de la orden = mano de obra + repuestos, visible en el detalle y en el listado.

### Equipos y clientes

- Listado y búsqueda de equipos por marca, modelo, número de serie o dueño.
- Ficha del equipo con dueño, teléfono, cantidad de visitas y total facturado.
- **Historial de reparaciones del equipo** y **historial del cliente** con todos sus equipos y
  órdenes.

### Inventario de repuestos

- Catálogo con nombre, código, precio, existencias y stock mínimo.
- Alta y edición de repuestos y ajuste rápido de existencias.
- Al usar un repuesto en una orden las existencias **bajan automáticamente** dentro de la misma
  transacción; no se permite usar más de lo disponible.
- **Alerta de repuestos por agotarse** cuando las existencias llegan al mínimo, tanto en el
  inventario como en reportes.

### Reportes

- Órdenes abiertas, en reparación, listas para entregar y sin técnico asignado.
- **Carga de trabajo por técnico**: órdenes abiertas y dinero pendiente.
- Repuestos que requieren reposición.
- Administración de técnicos (alta y activación/desactivación).

### Apariencia

- **Modo claro y modo oscuro**: la app sigue el tema configurado en el sistema y el botón de la
  luna/sol en la pantalla de órdenes permite alternarlo manualmente en el momento.

---

## Arquitectura

El proyecto sigue **MVVM** con una separación estricta de responsabilidades. Las vistas nunca hablan
con Drift: siempre pasan por un ViewModel y este por el repositorio.

```
Vista (Widget)  ──lee/escribe──▶  ViewModel (Riverpod)  ──▶  TallerRepositorio  ──▶  Drift / SQLite
```

```
lib/
├── main.dart                  Punto de entrada (ProviderScope)
├── app.dart                   MaterialApp y tema
├── core/
│   ├── formato.dart           Moneda, fechas y fechas relativas
│   └── combinar_streams.dart  Combinación de consultas reactivas
├── domain/
│   ├── estado_orden.dart      Estados, transiciones y etiquetas
│   └── tipo_equipo.dart       Tipos de equipo
├── data/
│   ├── database/
│   │   ├── app_database.dart      Tablas Drift, migraciones y datos de ejemplo
│   │   └── app_database.g.dart    Código generado por build_runner
│   ├── modelos/consultas.dart     Modelos de lectura (orden, equipo, historial, reportes)
│   ├── repositorios/taller_repositorio.dart   Reglas de negocio y consultas
│   └── providers.dart             Base de datos y repositorio como providers
├── viewmodels/                Estado de cada pantalla y acciones
├── views/                     Pantallas y widgets reutilizables
└── theme/app_theme.dart       Tema Material 3
```

- **Drift** define el esquema, ejecuta migraciones, siembra datos de ejemplo y expone consultas
  reactivas (`watch…`) que alimentan la UI en tiempo real.
- **Riverpod** expone esas consultas como `StreamProvider`/`FutureProvider`, el filtro de órdenes como
  `Notifier` y las acciones de escritura como `AsyncNotifier`, de modo que cualquier cambio se refleja
  de inmediato en todas las pantallas.
- **El repositorio** concentra las reglas del negocio (transiciones válidas, asignación de técnico,
  descuento de stock, recálculo de totales) y las ejecuta en transacciones.

### Modelo de datos

| Tabla | Contenido |
|---|---|
| `tecnicos` | Nombre y si está activo |
| `clientes` | Nombre y teléfono del dueño |
| `equipos` | Tipo, marca, modelo, número de serie único y dueño |
| `ordenes` | Equipo, técnico responsable, falla, diagnóstico, estado, fechas y costos |
| `trabajos` | Mano de obra de una orden (descripción y costo) |
| `repuestos` | Catálogo con precio, existencias y stock mínimo |
| `repuestos_usados` | Repuestos consumidos por orden, con cantidad y precio aplicado |

Relaciones: un cliente tiene varios equipos; un equipo tiene muchas órdenes; una orden tiene muchos
trabajos y muchos repuestos usados. Las órdenes guardan `costoManoObra` y `costoRepuestos`
denormalizados, que se actualizan en la misma transacción que las altas/bajas de sus líneas para
poder listar y sumar sin recalcular.

### Reglas de negocio principales

1. Solo se permiten transiciones válidas entre estados; una orden entregada, cancelada o lista no
   admite nuevos trabajos ni repuestos.
2. Una orden solo puede ser tomada por un técnico si todavía no tiene responsable; la verificación y
   la asignación ocurren dentro de una transacción.
3. Al agregar un repuesto se verifica el stock, se descuenta de inmediato y se guarda el precio del
   momento; al quitarlo, el stock se repone.
4. El total de la orden es siempre mano de obra + repuestos y se mantiene consistente al agregar o
   eliminar líneas.
5. El número de serie del equipo es único y el cliente se reutiliza por nombre + teléfono.
6. Un repuesto está "por agotarse" cuando `existencias <= stockMinimo`.

---

## Cómo ejecutar la aplicación

### Requisitos

- Flutter 3.35 o superior (probado con Flutter 3.47.2 / Dart 3.13.2).
- Android SDK con un emulador o un teléfono Android con depuración USB.
- JDK 17 o superior (lo incluye Android Studio).

### Paso a paso

```bash
# 1. Clonar el repositorio
git clone <URL-del-repositorio>
cd "Segundo parcial/taller"

# 2. Instalar dependencias
flutter pub get

# 3. (Opcional) Regenerar el código de Drift.
#    El archivo lib/data/database/app_database.g.dart ya está incluido,
#    así que este paso solo es necesario si se modifican las tablas.
dart run build_runner build

# 4. Verificar que hay un dispositivo o emulador disponible
flutter devices

# 5. Ejecutar la aplicación
flutter run
```

Para generar el APK de entrega:

```bash
flutter build apk --release
# Resultado: build/app/outputs/flutter-apk/app-release.apk
```

Comprobaciones usadas durante el desarrollo:

```bash
flutter analyze   # sin observaciones
flutter test      # 8 pruebas de reglas de negocio y formatos
```

> Si el equipo no tiene acceso a pub.dev, `flutter pub get` puede ejecutarse con `--offline` siempre
> que las dependencias ya estén en la caché de Pub.

### Datos de ejemplo

La primera vez que se abre la app se crean datos de demostración para poder probar todos los
flujos: 3 técnicos, 10 repuestos, 4 clientes con sus equipos y 5 órdenes (una en cada estado y un
equipo con dos visitas para ver el historial). Para volver a empezar desde cero, basta con borrar los
datos de la aplicación desde los ajustes de Android o desinstalarla.

---

## Decisiones de diseño

- **Costos denormalizados en la orden** para que los listados y reportes no tengan que recorrer todas
  las líneas; se mantienen consistentes dentro de transacciones.
- **Consultas reactivas de Drift** como única fuente de verdad, en lugar de mantener listas en
  memoria: cualquier cambio se propaga solo a todas las pantallas.
- **El repositorio valida todo** (estados, stock, responsable) para que las reglas no dependan de la
  pantalla que las invoca.
- **Sin autenticación y sin notificaciones al cliente**, tal como pide el contexto del examen.
- **Interfaz en español** y formato de moneda/fecha local.
- La aplicación no realiza peticiones de red: todo el trabajo ocurre en el dispositivo.

### Soporte web (solo para desarrollo)

Aunque el objetivo es Android, el proyecto incluye los archivos `web/sqlite3.wasm` y
`web/drift_worker.js` para poder abrir Drift en el navegador. Con eso es posible ejecutar
`flutter run -d chrome` y revisar la interfaz rápidamente; en Android se usa SQLite nativo y esos
archivos no intervienen.
