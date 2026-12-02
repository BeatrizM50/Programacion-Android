# AgroAcopio

Plataforma de gestión de un centro de acopio agropecuario. Está formada por tres
piezas que comparten un único servidor:

- **Backend PocketBase:** esquema, reglas de negocio, datos de prueba y rutas
  agregadas. Es la única fuente de verdad.
- **Panel web (React):** lo usa el personal del centro para recepcionar lotes,
  controlar calidad, despachar inventario y pagar a los productores.
- **App Android (Flutter):** la usan los productores para anunciar entregas,
  consultar el estado de sus lotes, su cuenta y los precios.

> La web y la app **no se comunican entre sí**: ambas hablan con PocketBase
> (SDK oficial JS / Dart). Todos los cálculos y validaciones viven en el servidor.

**Estado:** backend, panel web y app Android implementados.

- `web/`: `npm run lint` y `npm run build` pasan.
- `mobile/`: `flutter analyze` y `flutter test` pasan (24 pruebas).
- En este entorno no se generó el APK (ver [Limitaciones](#14-limitaciones-y-seguridad)).

---

## Índice

1. [Arquitectura general](#1-arquitectura-general)
2. [Estructura del repositorio](#2-estructura-del-repositorio)
3. [Requisitos y versiones](#3-requisitos-y-versiones)
4. [Puesta en marcha](#4-puesta-en-marcha)
5. [Datos de prueba](#5-datos-de-prueba)
6. [Recorrido de demostración](#6-recorrido-de-demostración)
7. [Modelo de datos](#7-modelo-de-datos)
8. [Reglas de negocio y garantías](#8-reglas-de-negocio-y-garantías)
9. [Backend en detalle](#9-backend-en-detalle)
10. [Panel web](#10-panel-web)
11. [App Android](#11-app-android)
12. [Conectar la app desde otro PC](#12-conectar-la-app-desde-otro-pc)
13. [Pruebas y verificación](#13-pruebas-y-verificación)
14. [Limitaciones y seguridad](#14-limitaciones-y-seguridad)
15. [Entrega](#15-entrega)
16. [Documentación](#16-documentación)

---

## 1. Arquitectura general

```text
┌──────────────────────────┐          ┌───────────────────────────┐
│  Panel web (React)       │          │  App Android (Flutter)    │
│  personal del centro     │          │  productores              │
│  http://localhost:5173   │          │  emulador / teléfono      │
└────────────┬─────────────┘          └─────────────┬─────────────┘
             │ SDK JS: REST + realtime              │ SDK Dart: REST + realtime
             └──────────────────┬───────────────────┘
                                ▼
                 ┌─────────────────────────────────┐
                 │  PocketBase 0.40.6              │
                 │  API REST + reglas + hooks      │
                 │  SQLite en backend/pb_data/     │
                 │  http://localhost:8090          │
                 └─────────────────────────────────┘
```

Puntos clave:

- El **servidor** genera los códigos (`PRO-0001`, `LOT-0001`), calcula peso neto,
  valor, vencimiento, existencias y saldos, y escribe el historial.
- La **web** y la **app** solo leen esos campos calculados y envían acciones
  (crear lote, recibir, aceptar, despachar, pagar).
- PocketBase notifica los cambios por **realtime** a ambos clientes.
- No hay autenticación: es una decisión de alcance de la prueba (ver
  [Limitaciones](#14-limitaciones-y-seguridad)).

---

## 2. Estructura del repositorio

```text
AgroAcopio/
├── backend/
│   ├── pb_migrations/      Migraciones versionadas: superusuario, colecciones,
│   │                       triggers y datos de prueba.
│   ├── pb_hooks/           Reglas del centro (*.pb.js) y utilidades (lib/utils.js).
│   ├── pb_data/            Base SQLite local. Se versiona con los datos cargados.
│   ├── scripts/            iniciar.bat, iniciar.sh y abrir_firewall.bat.
│   ├── pocketbase.exe      Binario local de PocketBase (v0.40.6, no versionado).
│   └── README.md
├── web/                    Panel React + Vite + TypeScript + Tailwind.
│   ├── src/
│   │   ├── app/            Rutas y layout.
│   │   ├── components/     Componentes reutilizables.
│   │   ├── models/         Tipos TypeScript.
│   │   ├── modules/        Pantallas por área.
│   │   ├── services/       Cliente PocketBase y acceso a la API.
│   │   └── utils/          Formatos, validación, useApi y useRealtime.
│   ├── .env.example
│   └── README.md
├── mobile/                 App Flutter para Android.
│   ├── lib/
│   │   ├── core/           Configuración, estados, formato y errores.
│   │   ├── data/           API, caché SQLite, modelos y repositorio.
│   │   ├── state/          Providers, SessionState y SessionController.
│   │   ├── features/       auth, shell, lotes, cuenta y precios.
│   │   └── shared/         Tema y widgets comunes.
│   ├── test/               24 pruebas unitarias.
│   ├── capturas/           Capturas de pantalla de la app (1.jpg … 10.jpg).
│   └── README.md
├── docs/                   PDFs del enunciado, arquitectura y reglas de negocio.
└── README.md               Este documento.
```

---

## 3. Requisitos y versiones

| Pieza | Versión probada | Notas |
|---|---|---|
| PocketBase | **0.40.6** | Versión probada. El binario local es `backend/pocketbase.exe` (Windows x64) y **no se versiona**; si falta, descárgalo. En Linux/macOS guárdalo como `backend/pocketbase`. |
| Node.js | **22.20.0** | Se recomienda Node 20 o superior. |
| npm | **10.9.3** | Incluido con Node. |
| React | 19.3 | `react` + `react-dom`. |
| Vite | 8.4 | Servidor de desarrollo y build. |
| TypeScript | 7.0 | Comprobación estricta con `tsc -b`. |
| Tailwind CSS | 3.4 | Estilos del panel. |
| react-router-dom | 7.18 | Rutas del panel. |
| PocketBase JS SDK | 0.29 | Cliente del panel web. |
| Flutter | **3.47.2** | Canal stable. |
| Dart | **3.13.2** | Incluido con Flutter. |
| JDK | 17 | Configurado en `android/app/build.gradle.kts`. |
| Android SDK | El que use Flutter | Emulador o teléfono físico. |

Dependencias principales de la app: `flutter_riverpod` 3.5, `pocketbase` 0.26,
`sqflite` 2.4, `path` 1.9, `intl` 0.20, `image_picker` 1.2 y `http` 1.6.

---

## 4. Puesta en marcha

### 4.1. Backend (obligatorio)

1. Comprueba que existe `backend/pocketbase.exe` (Windows) o `backend/pocketbase`
   (Linux/macOS). Si no está, descarga PocketBase desde <https://pocketbase.io/>
   y colócalo en `backend/`.
2. Arranca el servidor:

   ```bat
   cd backend
   scripts\iniciar.bat
   ```

   En Linux/macOS:

   ```bash
   cd backend
   ./scripts/iniciar.sh
   ```

   Ambos scripts equivalen a:

   ```bash
   pocketbase serve --http=0.0.0.0:8090
   ```

3. En el primer arranque PocketBase aplica automáticamente las migraciones de
   `pb_migrations/`:

   | Migración | Qué hace |
   |---|---|
   | `1795900001_superusuario.js` | Crea el superusuario del panel de PocketBase. |
   | `1795900002_colecciones.js` | Crea las colecciones y sus reglas de API. |
   | `1795900003_triggers_integridad.js` | Triggers SQLite como red de seguridad atómica. |
   | `1795900004_datos_prueba.js` | 4 productos, 6 productores, 3 puntos de venta, 12 lotes, eventos, despachos y pagos. |

4. Direcciones:

   - API: `http://localhost:8090/api/`
   - Salud: `http://localhost:8090/api/health`
   - Panel de administración de PocketBase: `http://localhost:8090/_/`

5. **Superusuario por defecto:**

   ```text
   admin@agroacopio.com
   AgroAcopio2026!
   ```

   Cámbialos **antes del primer arranque** con las variables de entorno
   `AGRO_ADMIN_EMAIL` y `AGRO_ADMIN_PASSWORD`, o desde el panel después.

6. Si `backend/pb_data/` ya contiene la base de datos, PocketBase la reutiliza y
   no vuelve a aplicar las migraciones. Para empezar de cero: detén el servidor,
   haz una copia de seguridad de `pb_data/`, bórralo y vuelve a arrancar. Las
   migraciones se aplicarán otra vez.

#### Variables de entorno

| Variable | Por defecto | Uso |
|---|---|---|
| `AGRO_ADMIN_EMAIL` | `admin@agroacopio.com` | Correo del superusuario (solo en el primer arranque). |
| `AGRO_ADMIN_PASSWORD` | `AgroAcopio2026!` | Contraseña del superusuario (solo en el primer arranque). |
| `AGRO_TZ_OFFSET_MIN` | `-300` | Desfase horario en minutos para decidir qué es "hoy" (UTC-5 por defecto). |
| `AGRO_DIAS_POR_VENCER` | `2` | Un lote está "por vencer" si le quedan estos días o menos. |

Ejemplo en Windows:

```bat
set AGRO_ADMIN_EMAIL=mi-correo@ejemplo.com
set AGRO_ADMIN_PASSWORD=UnaClaveSegura2026!
set AGRO_TZ_OFFSET_MIN=-300
set AGRO_DIAS_POR_VENCER=2
scripts\iniciar.bat
```

> Las fechas de los datos de prueba se calculan desde el día del primer arranque,
> así que no nacen vencidas con el paso del tiempo.

### 4.2. Panel web

Requisitos: Node.js 20 o superior y el backend encendido.

```bash
cd web
npm install
copy .env.example .env      # Windows; en Linux/macOS: cp .env.example .env
npm run dev                 # http://localhost:5173
```

- `VITE_POCKETBASE_URL` define la URL de PocketBase. Por defecto
  `http://127.0.0.1:8090`, **sin barra final**.
- El servidor de desarrollo escucha en todas las interfaces (`host: true`), útil
  para abrir el panel desde otro equipo de la red. En ese caso, configura
  `VITE_POCKETBASE_URL` con la IP del PC del servidor, no con `127.0.0.1`.
- `npm run build` genera el sitio de producción en `web/dist/`.
- `npm run preview` sirve `web/dist/` para comprobarlo localmente.
- `npm run lint` comprueba TypeScript sin generar salida.

### 4.3. App Android

Requisitos: Flutter 3.47.2 (o compatible), Android SDK y el backend encendido.

```bash
cd mobile
flutter pub get
flutter run
```

- La app **busca el servidor automáticamente** en la red local y guarda la última
  dirección que funcionó.
- Si no lo encuentra, en la pantalla de identificación toca **«Configurar
  servidor»** y escribe la dirección del PC (o usa **«Buscar en la red»**).
- No hace falta recompilar el APK para cambiar de PC.
- `AGRO_API_URL` sigue disponible para fijar la URL al compilar:

  ```bash
  flutter run --dart-define=AGRO_API_URL=http://192.168.1.10:8090
  ```

  Si no se indica, la app usa `http://10.0.2.2:8090` (emulador) y luego prueba
  `127.0.0.1:8090` y la red local.
- La app permite HTTP sin TLS (`usesCleartextTraffic="true"`) para funcionar en la
  red local de la prueba.

Para generar los APK:

```bash
# Depuración (sirve en emulador y en cualquier teléfono: la IP se configura en la app)
flutter build apk --debug

# Release (firmado con la clave de depuración)
flutter build apk --release
```

Salida:

- `mobile/build/app/outputs/flutter-apk/app-debug.apk`
- `mobile/build/app/outputs/flutter-apk/app-release.apk`

`applicationId = cu.agroacopio.app`.

---

## 5. Datos de prueba

La migración `1795900004_datos_prueba.js` carga un escenario completo y coherente.

### 5.1. Productos

| Producto | Precio por kg | Vida útil |
|---|---:|---:|
| Mango | 60.00 | 3 días |
| Tomate | 45.00 | 5 días |
| Plátano | 30.00 | 10 días |
| Calabaza | 20.00 | 30 días |

Factores de calidad: **A = 100 %**, **B = 70 %**, **C = 40 %**.

### 5.2. Productores

| Código | Nombre | Teléfono | Ubicación |
|---|---|---|---|
| PRO-0001 | Juan Carlos Pérez | 52000001 | Finca La Esperanza |
| PRO-0002 | María Elena Rodríguez | 52000002 | Finca El Mamey |
| PRO-0003 | Pedro Luis Gómez | 52000003 | Finca Los Pinos |
| PRO-0004 | Ana Beatriz Hernández | 52000004 | Finca San José |
| PRO-0005 | Roberto Díaz Castillo | 52000005 | Finca La Yagruma |
| PRO-0006 | Lucía Fernández Soto | 52000006 | Finca Las Palmas |

El productor **PRO-0006** no tiene lotes: sirve para probar una cuenta vacía.

### 5.3. Lotes, despachos y pagos

- **12 lotes** repartidos en todas las etapas: 2 anunciados, 1 recibido,
  1 en control, 6 aceptados, 1 rechazado y 1 cancelado.
- **1 lote vencido** (LOT-0008) para probar que no se puede despachar.
- **3 despachos** que respetan existencias y FEFO.
- **4 pagos** que no superan el saldo.

Saldos esperados al arrancar:

| Productor | Saldo pendiente |
|---|---:|
| PRO-0001 | 0.00 |
| PRO-0002 | 2 725.00 |
| PRO-0003 | 960.00 |
| PRO-0004 | 4 200.00 |
| PRO-0005 | 8 000.00 |
| PRO-0006 | 0.00 |

> Los importes son `peso neto × precio por kilo × factor de calidad` de los lotes
> aceptados, menos los pagos registrados.

### 5.4. Puntos de venta

- Mercado Agropecuario Central (Centro de la ciudad)
- Placita Municipal (Reparto Sur)
- Mercado Norte (Zona Norte)

---

## 6. Recorrido de demostración

Una forma rápida de comprobar que todo funciona:

1. **Enciende el backend** con `backend/scripts/iniciar.bat`.
2. **Abre el panel web** (`cd web && npm run dev`) y entra en
   <http://localhost:5173>. El panel principal debe mostrar lotes por etapa,
   kilos disponibles, alertas de vencimiento y deuda total.
3. **Abre la app** (`cd mobile && flutter run`) y identifícate con `PRO-0001`.
   Debe cargar sus lotes, su cuenta y los precios.
4. **Procesa un lote desde la web:** en *Recepción y control*, recibe un lote
   anunciado con peso bruto y recipiente, inicia el control y acéptalo con
   calidad A, B o C. La app del productor debe actualizarse sola por *realtime*.
5. **Prueba el FEFO:** en *Despachos*, elige Tomate. El primer lote disponible
   debe ser el que vence antes (LOT-0006); el panel bloquea saltarse ese orden.
6. **Prueba los pagos:** en *Cuentas y pagos*, registra un pago para PRO-0003.
   No debe permitir superar su saldo (960.00).
7. **Prueba el modo sin conexión:** activa el modo avión en el teléfono y abre la
   app. Debe mostrar la última copia guardada, con aviso y fecha de
   sincronización; anunciar y cancelar quedan deshabilitados.
8. **Prueba los rechazos:** intenta despachar el lote vencido, pagar de más,
   editar un evento o borrar un lote. El servidor debe rechazarlo con un mensaje
   claro.

---

## 7. Modelo de datos

### 7.1. Colecciones

| Colección | Campos principales | Borrado |
|---|---|---|
| `productores` | `codigo` (único, generado), `nombre`, `telefono` (único, 8 dígitos), `ubicacion` | Permitido solo sin lotes ni pagos. |
| `productos` | `nombre` (único), `precio_kg`, `vida_util_dias` | Permitido solo sin lotes. |
| `puntos_venta` | `nombre` (único), `ubicacion` | Permitido solo sin despachos. |
| `lotes` | `codigo` (único, generado), `productor`, `producto`, `estado`, `cantidad_estimada`, `fecha_prevista`, `fotos`, `fecha_recepcion`, `peso_bruto`, `peso_recipiente`, `calidad`, `precio_kg`, `motivo_rechazo` | **Nunca** (historial). |
| `eventos` | `lote`, `productor`, `estado_anterior`, `estado_nuevo`, `fecha`, `detalle` | **Nunca**; solo los escribe el servidor. |
| `despachos` | `lote`, `punto_venta`, `cantidad`, `fecha` | **Nunca**; no se editan. |
| `pagos` | `productor`, `importe`, `fecha`, `concepto`, `referencia` | **Nunca**; no se editan. |

### 7.2. Estados de un lote

```text
anunciado ──► recibido ──► en_control ──► aceptado
    │                                       
    └────────► cancelado        en_control ──► rechazado
```

| Estado | Significado |
|---|---|
| `anunciado` | El productor avisó que llevará el producto. |
| `recibido` | El centro recibió y pesó el lote. |
| `en_control` | Se está revisando la calidad. |
| `aceptado` | El producto pasó el control; ya tiene precio y existencia. |
| `rechazado` | No pasó el control; exige motivo. |
| `cancelado` | El productor canceló el anuncio antes de llegar. |

### 7.3. Campos calculados (solo lectura)

No se guardan en la base de datos. El servidor los añade a las respuestas de la
API y a los eventos *realtime*:

| Colección | Campos |
|---|---|
| `lotes` | `peso_neto`, `factor_calidad`, `valor`, `vencimiento`, `existencia`, `dias_para_vencer`, `vencido`, `por_vencer` |
| `productores` | `total_acreditado`, `total_pagado`, `saldo` |
| `productos` | `existencia` |

Fórmulas:

- **Peso neto** = `peso_bruto − peso_recipiente` (redondeo a 3 decimales).
- **Valor** = `peso_neto × precio_kg × factor_calidad` (solo si el lote está
  aceptado; redondeo a 2 decimales al mostrarlo).
- **Vencimiento** = `fecha_recepcion + vida_util_dias` del producto.
- **Existencia de lote** = `peso_neto − kilos despachados`.
- **Saldo del productor** = `total_acreditado − total_pagado`.

### 7.4. Rutas agregadas

Se consumen con `pb.send(...)`:

| Ruta | Devuelve |
|---|---|
| `GET /api/agroacopio/configuracion` | Factores de calidad, umbral de "por vencer" y fecha de hoy del servidor. |
| `GET /api/agroacopio/inventario` | Kilos por producto y lote, con vencimiento, ordenados por el que vence primero. |
| `GET /api/agroacopio/resumen` | Lotes por etapa, kilos por producto, lotes por vencer y deuda total. |
| `GET /api/health` | Estado del servidor (usado por la app para probar conexión). |

---

## 8. Reglas de negocio y garantías

### 8.1. Garantías de la prueba

| # | Garantía | Cómo se cumple |
|---|---|---|
| 1 | Orden del proceso | Hook `lotes.pb.js` (tabla de transiciones) + trigger `trg_lotes_transicion`. |
| 2 | Historial escrito solo por el servidor | Reglas de API `null` + `eventos.pb.js` bloquea crear/editar/borrar + triggers. El servidor crea el evento en cada cambio de etapa. |
| 3 | Existencias y concurrencia | Hook `despachos.pb.js` (mensaje claro) + trigger `trg_despachos_existencia` (atómico). |
| 4 | Primero vence, primero sale (FEFO) | Hook `despachos.pb.js`: rechaza lote vencido o si otro lote vigente del mismo producto con existencias vence antes. |
| 5 | Pagos ≤ saldo; sin editar/borrar | Hook `pagos.pb.js` + trigger `trg_pagos_saldo` + reglas `null`. |
| 6 | Valores congelados | Hook (campos por transición) + trigger `trg_lotes_congelados`; el precio se copia del producto al aceptar. |
| 7 | Códigos del servidor | `PRO-0001` / `LOT-0001` generados en hooks; inmutables (hook + trigger). |
| 8 | Coherencia | Todo se lee del servidor; los cálculos viven solo en el backend. |

### 8.2. Reglas del centro

- Un lote nace siempre en `anunciado`.
- La cantidad estimada debe ser mayor que cero y la fecha prevista no puede ser
  anterior a hoy.
- El peso se registra al recibir: bruto > 0, recipiente ≥ 0 y recipiente ≤ bruto;
  el peso neto debe ser > 0.
- La calidad se asigna al aceptar: **A = 100 %**, **B = 70 %**, **C = 40 %**.
- Un rechazo exige motivo.
- Solo se puede cancelar un lote en estado `anunciado`.
- El teléfono del productor debe tener exactamente 8 dígitos y ser único.
- Lotes, despachos, pagos y eventos no se borran; despachos, pagos y eventos
  tampoco se editan.
- No se borra un productor con lotes o pagos, un producto con lotes ni un punto
  de venta con despachos.
- Solo se despachan lotes aceptados, no vencidos y con existencia suficiente.
- Un pago no puede superar el saldo pendiente ni tener fecha futura.
- El precio de un lote aceptado queda congelado aunque cambie el catálogo.

### 8.3. Decisiones de interpretación

- Un lote **vencido con existencias no bloquea** el FEFO del resto: no se puede
  despachar, así que bloquearía el producto para siempre. El vencimiento se
  cuenta por día: un lote vence al final del día `recepción + vida útil`.
- Cada despacho es de **un solo lote** (así lo pide el enunciado: "de qué lote
  sale cada cantidad").

---

## 9. Backend en detalle

### 9.1. Hooks

| Archivo | Responsabilidad |
|---|---|
| `lotes.pb.js` | Ciclo de vida, transiciones permitidas, campos inmutables, validaciones de pesaje/calidad y registro de eventos. |
| `despachos.pb.js` | Solo lotes aceptados y vigentes, existencia suficiente, FEFO, sin edición ni borrado. |
| `pagos.pb.js` | Importe > 0, no supera el saldo, sin fechas futuras, sin edición ni borrado. |
| `productores.pb.js` | Genera el código, valida nombre/teléfono y protege el borrado. |
| `catalogos.pb.js` | Valida precio y vida útil de productos; protege el borrado de productos y puntos de venta. |
| `eventos.pb.js` | Bloquea cualquier escritura directa a `eventos` por la API. |
| `calculos.pb.js` | Añade los campos calculados a lotes, productores y productos. |
| `rutas.pb.js` | Rutas agregadas `/api/agroacopio/*`. |
| `lib/utils.js` | Utilidades compartidas: fechas, redondeos, cálculos, códigos, eventos y validaciones. |

### 9.2. Triggers SQLite

Los triggers son la red de seguridad atómica: aunque dos peticiones lleguen a la
vez o alguien se salte la API, SQLite serializa las escrituras y el trigger lee
dentro de la misma sentencia.

| Trigger | Protege |
|---|---|
| `trg_despachos_existencia` | No despachar más de la existencia del lote. |
| `trg_pagos_saldo` | No pagar más que el saldo pendiente. |
| `trg_lotes_transicion` | Solo transiciones permitidas. |
| `trg_lotes_congelados` | Pesos, calidad, precio, motivo y fecha de recepción inmutables según la etapa. |
| `trg_lotes_codigo` / `trg_productores_codigo` | Códigos inmutables. |
| `trg_*_no_borrar` | Lotes, eventos, despachos y pagos no se borran. |
| `trg_*_no_editar` | Eventos, despachos y pagos no se editan. |

### 9.3. Reglas de API

- La mayoría de colecciones son públicas (regla `""`) porque la prueba no incluye
  autenticación.
- `lotes.deleteRule`, `eventos.createRule/updateRule/deleteRule`,
  `despachos.updateRule/deleteRule` y `pagos.updateRule/deleteRule` son `null`:
  solo el superusuario (o los hooks del servidor) puede escribir ahí.
- `eventos` se escribe únicamente desde los hooks al validar un cambio de etapa.

### 9.4. Reiniciar los datos

Para volver al escenario inicial:

1. Detén el servidor.
2. Copia `backend/pb_data/` si quieres conservarlo.
3. Bórralo (o renómbralo).
4. Arranca de nuevo con `scripts/iniciar.bat`.

Las migraciones se aplican de nuevo y los datos de prueba se recalculan con las
fechas del día de arranque.

---

## 10. Panel web

### 10.1. Pantallas y rutas

| Ruta | Pantalla | Qué hace |
|---|---|---|
| `/` | Panel principal | Resumen de lotes por etapa, kilos, deuda y alertas de vencimiento. |
| `/productores` | Productores | Listado, búsqueda y acceso a ficha. |
| `/productores/nuevo` | Registrar productor | Alta con teléfono de 8 dígitos. |
| `/productores/:id` | Ficha del productor | Datos, lotes, pagos y edición. |
| `/productos` | Productos | Catálogo, precios, vida útil y factores de calidad. |
| `/puntos-venta` | Puntos de venta | Alta y edición de destinos. |
| `/lotes` | Lotes | Listado con filtros por estado, producto y productor. |
| `/lotes/nuevo` | Registrar lote | Alta manual de una entrega. |
| `/lotes/:id` | Detalle del lote | Datos, pesaje, calidad, valor, vencimiento y línea de tiempo. |
| `/recepcion` | Recepción y control | Recibir, iniciar control, aceptar o rechazar. |
| `/inventario` | Inventario | Existencias por producto y lote, ordenadas por vencimiento. |
| `/despachos` | Despachos | Salida de existencias con validación FEFO. |
| `/cuentas` | Cuentas y pagos | Saldo por productor y registro de pagos. |
| `/cuentas/:id` | Cuenta del productor | Detalle de acreditado, pagado, saldo e historial. |
| `/historial` | Historial | Eventos, despachos y pagos generados por el servidor. |
| `*` | — | Redirige a `/`. |

### 10.2. Actualización en vivo

- `useApi(cargarFn, deps, colecciones)` carga los datos y se suscribe a los
  cambios de las colecciones indicadas.
- `useRealtime` agrupa ráfagas de eventos con un retardo de 250 ms.
- `useApi` recarga con un retardo de 300 ms para no saturar la API.
- El SDK tiene `autoCancellation(false)` para evitar cancelaciones inesperadas.
- El panel muestra la URL de PocketBase en la barra lateral.

### 10.3. Build y despliegue

```bash
cd web
npm install
npm run build       # tsc -b && vite build → dist/
npm run preview     # sirve dist/ para comprobarlo
```

- `VITE_POCKETBASE_URL` se **incrusta en tiempo de build**: si cambias la URL del
  servidor, vuelve a compilar.
- `dist/` es un sitio estático. Puedes servirlo con cualquier servidor web
  (IIS, Nginx, `python -m http.server`, etc.).
- Como usa rutas del navegador (`BrowserRouter`), el servidor debe redirigir las
  rutas desconocidas a `index.html`.
- El navegador debe poder alcanzar la URL de PocketBase configurada. Si el panel
  se abre desde otro equipo, usa la IP del PC del servidor y abre el puerto 8090
  en el firewall.

---

## 11. App Android

### 11.1. Pantallas

| Pantalla | Contenido |
|---|---|
| Identificación | Código del productor (`PRO-0001`, …) y botón «Configurar servidor». |
| Lotes | Listado con filtros por etapa, conteos y tarjetas con estado, producto, peso y valor. |
| Detalle del lote | Peso bruto, recipiente, neto, calidad, factor, precio, valor, vencimiento, motivo de rechazo y línea de tiempo. |
| Anunciar | Producto, cantidad estimada, fecha prevista y hasta 3 fotos (cámara o galería). |
| Cuenta | Total acreditado, total pagado, saldo e historial de pagos. |
| Precios | Precios por kilo, factores de calidad y explicación del cálculo. |

La barra inferior tiene cuatro pestañas: **Lotes**, **Anunciar**, **Cuenta** y
**Precios**. El menú superior permite actualizar y cambiar de productor.

### 11.2. Arquitectura

- **Estado:** Riverpod. `SessionController` es un `Notifier<SessionState>` que
  concentra identificación, sincronización, tiempo real y acciones de escritura.
  Las pantallas observan `sessionProvider` y llaman a sus métodos.
- **Datos:** `ApiService` usa el SDK oficial de PocketBase; `LocalCache` guarda
  en SQLite una copia completa; `AgroRepository` decide entre servidor y caché.
- **Modelos:** `Productor`, `Producto`, `Configuracion`, `Lote`, `Evento` y
  `Pago`. Los campos calculados por el backend se leen tal cual llegan.
- **Organización:** `lib/core` (configuración, estados, formato, errores),
  `lib/data` (API, caché, modelos, repositorio), `lib/state` (providers, estado y
  controlador Riverpod), `lib/features` (auth, shell, lotes, cuenta, precios) y
  `lib/shared` (tema y widgets).

### 11.3. Modo sin conexión

- Al abrir la app se carga primero la copia local; después se intenta sincronizar
  en segundo plano.
- La copia se guarda en `agroacopio.db` (SQLite): productor, lotes, eventos,
  pagos, productos, configuración y última sincronización.
- Sin red se muestra un aviso con la fecha de la última sincronización y los
  datos guardados.
- **Anunciar** y **cancelar** requieren conexión: sus botones se deshabilitan y
  se explica el motivo.
- La primera identificación de un productor también requiere conexión, porque
  necesita descargar sus datos.
- Cerrar sesión borra los datos locales del teléfono, pero **conserva la
  dirección del servidor** para la próxima vez.

### 11.4. Actualización automática

- Suscripciones *realtime* de PocketBase a `lotes` y `pagos`, filtradas por el
  productor.
- Revisión periódica de conexión cada **25 segundos**.
- Sincronización al volver a la app (`AppLifecycleState.resumed`).
- Botón de actualización manual y gesto de "tirar para refrescar" en las listas.
- Las ráfagas de eventos realtime se agrupan con un retardo de 700 ms.

### 11.5. Búsqueda del servidor

La app intenta, en este orden:

1. La dirección guardada en el teléfono.
2. `AGRO_API_URL` (si se compiló con ella).
3. `http://10.0.2.2:8090` (emulador de Android).
4. `http://127.0.0.1:8090`.
5. Búsqueda automática en las redes `/24` de cada interfaz IPv4 del teléfono,
   probando `/api/health` en bloques de 32 equipos en paralelo.

El diálogo **«Configurar servidor»** permite escribir una URL, normalizarla
(añade `http://` y el puerto 8090 si faltan) y probarla antes de guardarla.
También ofrece **«Buscar en la red»**.

### 11.6. Compilar y firmar

```bash
cd mobile
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release
```

- La variante `release` usa la clave de depuración
  (`signingConfig = signingConfigs.getByName("debug")` en
  `android/app/build.gradle.kts`) para poder instalar el APK sin crear ni
  custodiar un keystore.
- **No sirve para publicar en Google Play**: antes de distribuir la app hay que
  generar un keystore propio y sustituir esa configuración.
- `applicationId = cu.agroacopio.app`, `namespace = cu.agroacopio.app`.
- La app declara `INTERNET` y `usesCleartextTraffic="true"` para HTTP en la red
  local.

---

## 12. Conectar la app desde otro PC

El error **«Sin conexión con el servidor»** casi siempre significa que el teléfono
está apuntando a una dirección que no existe o que Windows bloquea la conexión.
Sigue estos pasos en orden.

### Paso 1 — Enciende el servidor escuchando en toda la red

```bat
cd backend
scripts\iniciar.bat
```

Debe verse `http://0.0.0.0:8090`. Si arrancaste `pocketbase serve` sin `--http`,
solo escucha en `127.0.0.1` y el teléfono nunca podrá entrar.

### Paso 2 — Abre el puerto en el firewall de Windows

Solo la primera vez en cada PC. Ejecuta **como administrador**:

```bat
backend\scripts\abrir_firewall.bat
```

Equivale a permitir el puerto TCP 8090 entrante en todos los perfiles. Si Windows
muestra el aviso «Permitir que PocketBase se comunique en estas redes», marca
**Redes privadas** y acepta.

### Paso 3 — Averigua la IP del PC correcta

```bat
ipconfig
```

Busca la sección de la **misma red en la que está el teléfono** (normalmente
«Adaptador de LAN inalámbrica Wi-Fi») y anota su **Dirección IPv4**, por ejemplo
`192.168.1.10` o `10.2.145.26`.

> El PC puede tener varias IP (Ethernet, Wi-Fi, adaptadores virtuales de WSL,
> VirtualBox, etc.). No sirve cualquier IP: debe ser la de la red a la que está
> conectado el teléfono. Si el PC está por cable y el teléfono por Wi-Fi, ambos
> deben estar en la misma red; si no lo están, conecta el teléfono al mismo
> router (o usa la alternativa por USB).

Comprueba desde el navegador del teléfono:

```text
http://<IP-del-PC>:8090/api/health
```

Debe responder `{"message":"API is healthy.","code":200,...}`. Si el navegador
del teléfono no abre esa dirección, el problema es de red/firewall, no de la app.

### Paso 4 — Indica la dirección en la app

1. Abre AgroAcopio y toca **«Configurar servidor»** (debajo del formulario).
2. Escribe `http://<IP-del-PC>:8090`, por ejemplo `http://192.168.1.10:8090`.
3. Toca **«Probar y guardar»**. También puedes tocar **«Buscar en la red»** para
   que la app lo encuentre sola.
4. Cuando diga que la conexión fue correcta, identifícate con tu código
   (`PRO-0001`, …).

La dirección queda guardada en el teléfono. Al cambiar de PC o de red, repite
solo el paso 4 con la IP nueva; no hace falta reinstalar el APK.

### Alternativa por USB (sin depender del Wi-Fi)

Con el teléfono conectado por USB y la depuración USB activada:

```bash
adb reverse tcp:8090 tcp:8090
```

Luego configura en la app `http://127.0.0.1:8090`. Esta redirección se pierde al
desconectar el cable o reiniciar el teléfono.

### Errores frecuentes

| Síntoma | Causa | Solución |
|---|---|---|
| «Sin conexión» en un teléfono físico con la configuración por defecto | `10.0.2.2` solo funciona en el emulador | Configura la IP real del PC (paso 4). |
| El navegador del teléfono no abre `/api/health` | Firewall de Windows o redes distintas | Ejecuta `abrir_firewall.bat` y usa la IP de la misma red. |
| Funcionaba y dejó de funcionar al cambiar de red | El router asignó otra IP al PC | Averigua la IP nueva (`ipconfig`) y actualízala en la app. |
| Funciona en el emulador pero no en el teléfono | El servidor escucha solo en `127.0.0.1` | Inicia con `scripts\iniciar.bat` (`0.0.0.0:8090`). |
| La app dice «No se encontró el servidor» al buscar | Teléfono en datos móviles o en otra Wi-Fi | Conecta ambos al mismo router y vuelve a buscar. |
| El teléfono tiene «Wi-Fi sin Internet» | Algunos Android cambian a datos móviles | Desactiva los datos móviles mientras usas la app. |

**Cambiar de PC:** en el PC nuevo repite los pasos 1 y 2, averigua su IP (paso 3)
y en la app usa «Configurar servidor» con la dirección nueva (paso 4). Los datos
locales del teléfono se conservan; al identificarte se sincronizan con el
servidor nuevo. Para empezar de cero, cierra sesión dentro de la app.

---

## 13. Pruebas y verificación

### 13.1. Backend

```bash
# Con el servidor encendido:
curl http://localhost:8090/api/health
```

Debe devolver `{"message":"API is healthy.","code":200,...}`. También puedes abrir
`http://localhost:8090/_/` y comprobar las colecciones y los datos de prueba.

### 13.2. Panel web

```bash
cd web
npm run lint     # TypeScript sin emitir archivos
npm run build    # compilación de producción
```

Ambos comandos deben terminar sin errores.

### 13.3. App Android

```bash
cd mobile
flutter analyze
flutter test
```

Las **24 pruebas** cubren:

- Formatos de fecha/dinero, `fechaISO`, `aFechaPocketBase`, factores y números.
- Lectura de modelos (`Productor`, `Producto`, `Configuracion`, `Lote`, `Evento`,
  `Pago`) y campos calculados por el backend.
- Cálculos derivados y estado de sesión (`SessionState`, `copyWith`, ordenación
  de lotes y eventos).

### 13.4. Lo que no se ejecutó en este entorno

- Pruebas end-to-end en emulador o teléfono físico.
- Generación del APK (ver [Limitaciones](#14-limitaciones-y-seguridad)).

---

## 14. Limitaciones y seguridad

- **Sin autenticación.** El sistema no tiene usuarios, contraseñas ni roles (así
  lo define el enunciado). El servidor no puede distinguir si una petición viene
  del panel o de la app. Quien conozca la dirección del servidor y el código de
  otro productor puede ver sus datos, y una petición hecha a mano puede avanzar
  un lote como si fuera el personal. El código de productor es una comodidad y
  una barrera mínima, **no una medida de seguridad fuerte**.
  Para cerrar la brecha haría falta autenticación (colecciones *auth* de
  PocketBase para personal y productores), roles y reglas de acceso por
  colección/registro (por ejemplo, que un productor solo lea sus lotes y pagos),
  y proteger el panel web (login o red privada/VPN).
- **Firma de release:** `mobile/android/app/build.gradle.kts` firma la variante
  `release` con la clave de depuración. Antes de distribuir la app hay que crear
  un keystore propio.
- **APK no generado en este entorno:** `flutter build apk` falla en la fase de
  Gradle (caché incremental de Kotlin y resolución de plugins del entorno). El
  análisis estático y las pruebas de `mobile/` sí pasan; falta compilar en una
  máquina con Android SDK/Gradle configurados y acceso normal a Maven/Google.
- **Pruebas end-to-end:** no se ejecutaron en un emulador o teléfono físico dentro
  de este entorno.
- **El panel web no tiene pruebas automatizadas.** Su verificación es
  `npm run lint` + `npm run build` + prueba manual.
- **Zona horaria:** el servidor decide "hoy" con `AGRO_TZ_OFFSET_MIN` (UTC-5 por
  defecto). Si despliegas el centro en otra zona, ajusta esa variable.

---

## 15. Entrega

Checklist recomendado:

- [ ] `backend/pb_data/` versionado después del primer arranque, con los datos de
      prueba cargados (la prueba lo pide así).
- [ ] No versionar `node_modules/`, `web/dist/`, `mobile/build/`,
      `mobile/.dart_tool/` ni logs (los `.gitignore` ya lo cubren).
- [ ] Superusuario cambiado o documentado.
- [ ] `web/` compila (`npm run build`).
- [ ] `mobile/` pasa `flutter analyze` y `flutter test`.
- [ ] APK generado en una máquina con acceso a Maven/Google.
- [ ] `docs/` y `mobile/capturas/` incluidos.
- [ ] Leer las [Limitaciones](#14-limitaciones-y-seguridad) antes de presentar.

---

## 16. Documentación

En `docs/`:

- `Prueba_Final_1ra_Convocatoria.pdf` — enunciado de la prueba.
- `Arquitectura_AgroAcopio.pdf` — arquitectura del sistema.
- `Reglas_Negocio_y_Alcance_Plataformas_AgroAcopio.pdf` — reglas y alcance.

En `mobile/capturas/` hay diez capturas de la app (`1.jpg` … `10.jpg`).
