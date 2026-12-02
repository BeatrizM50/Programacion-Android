# mobile/ — App Android de productores

App **Flutter** para que un productor del centro de acopio consulte sus entregas,
su cuenta y los precios. Toda la lógica de negocio y los cálculos viven en
PocketBase; la app solo muestra lo que devuelve el servidor y envía acciones
concretas (anunciar y cancelar).

La app y el panel web **no se comunican entre sí**: ambas usan PocketBase como
única fuente de verdad.

---

## Índice

1. [Qué incluye](#1-qué-incluye)
2. [Requisitos](#2-requisitos)
3. [Ejecutar](#3-ejecutar)
4. [Configurar el servidor](#4-configurar-el-servidor)
5. [Pantallas](#5-pantallas)
6. [Arquitectura](#6-arquitectura)
7. [Modo sin conexión](#7-modo-sin-conexión)
8. [Actualización en tiempo real](#8-actualización-en-tiempo-real)
9. [Reglas y validaciones](#9-reglas-y-validaciones)
10. [Compilar el APK](#10-compilar-el-apk)
11. [Configuración Android](#11-configuración-android)
12. [Pruebas](#12-pruebas)
13. [Solución de problemas](#13-solución-de-problemas)
14. [Limitaciones](#14-limitaciones)
15. [Capturas](#15-capturas)

---

## 1. Qué incluye

- Identificación por código de productor (`PRO-0001`, `PRO-0002`, …).
- Listado de lotes con filtros por etapa y detalle completo.
- Anuncio de entrega con producto, cantidad, fecha y hasta 3 fotos.
- Cancelación de anuncios (solo en estado `anunciado`, con confirmación).
- Cuenta con total acreditado, total pagado, saldo e historial de pagos.
- Precios por kilo y factores de calidad publicados por el servidor.
- Caché local SQLite para abrir la app sin conexión.
- Actualización automática por *realtime*, revisión periódica y refresco manual.
- Búsqueda automática del servidor en la red local y cambio de dirección sin
  recompilar.

---

## 2. Requisitos

- **Flutter 3.47.2** o compatible (Dart 3.13.2).
- **Android SDK** con un emulador o un teléfono físico.
- **JDK 17** (lo usa la configuración de Gradle).
- **Backend PocketBase encendido** (`backend/scripts/iniciar.bat` o
  `iniciar.sh`).

Dependencias principales:

| Paquete | Versión | Uso |
|---|---|---|
| `flutter_riverpod` | 3.5 | Estado y providers. |
| `pocketbase` | 0.26 | SDK oficial de PocketBase. |
| `sqflite` | 2.4 | Caché local SQLite. |
| `path` | 1.9 | Rutas de la base local. |
| `intl` | 0.20 | Formatos de fecha, dinero y números. |
| `image_picker` | 1.2 | Cámara y galería para las fotos del anuncio. |
| `http` | 1.6 | Comprobación de `/api/health` y subida de fotos. |

---

## 3. Ejecutar

```bash
cd mobile
flutter pub get
flutter run
```

Con una URL fija al compilar:

```bash
flutter run --dart-define=AGRO_API_URL=http://192.168.1.10:8090
```

- `AGRO_API_URL` es la URL de PocketBase. Por defecto es
  `http://10.0.2.2:8090`, que en el emulador apunta a la máquina anfitriona.
- En un teléfono físico usa la IP de tu PC:
  `--dart-define=AGRO_API_URL=http://192.168.1.10:8090`.
- Si no se indica, la app prueba `10.0.2.2:8090`, `127.0.0.1:8090` y luego busca
  en la red local.
- La app permite tráfico HTTP sin TLS (`usesCleartextTraffic="true"`) porque la
  prueba se ejecuta en una red local.

---

## 4. Configurar el servidor

La app busca el servidor en este orden:

1. La dirección guardada en el teléfono (la última que funcionó).
2. `AGRO_API_URL`, si se compiló con ella.
3. `http://10.0.2.2:8090` (emulador de Android).
4. `http://127.0.0.1:8090`.
5. Búsqueda automática en las redes `/24` de cada interfaz IPv4 del teléfono,
   probando `GET /api/health` en bloques de 32 equipos en paralelo, con 350 ms de
   espera por equipo.

Si no encuentra nada, la pantalla de identificación muestra **«Configurar
servidor»**:

- Escribe la dirección, por ejemplo `http://192.168.1.10:8090`.
- La app normaliza la URL: añade `http://` si falta y el puerto 8090 si no se
  indica.
- **«Probar y guardar»** comprueba `/api/health` antes de aceptarla.
- **«Buscar en la red»** lanza el descubrimiento automático.

La dirección se guarda en SQLite y se conserva aunque cierres sesión. Al cambiar
de PC o de red solo hay que actualizarla; no hace falta reinstalar el APK.

> La guía completa de firewall, IP y errores frecuentes está en el
> [README raíz](../README.md#12-conectar-la-app-desde-otro-pc).

### Alternativa por USB

Con el teléfono conectado por USB y la depuración USB activada:

```bash
adb reverse tcp:8090 tcp:8090
```

Después configura en la app `http://127.0.0.1:8090`. La redirección se pierde al
desconectar el cable o reiniciar el teléfono.

---

## 5. Pantallas

### Identificación

- Campo para el código del productor (`PRO-0001`, …).
- Validación de campo vacío y mensajes claros si el código no existe o no hay
  conexión.
- Botón **«Configurar servidor»**.
- La primera identificación requiere conexión porque descarga los datos del
  productor.

### Lotes

- Saludo con el nombre del productor y resumen de lotes en proceso/aceptados.
- Filtros por etapa con conteos: todos, anunciado, recibido, en control,
  aceptado, rechazado y cancelado.
- Tarjetas con código, producto, estado, cantidad, peso neto, valor y
  vencimiento.
- Gesto de "tirar para refrescar".
- Actualización manual desde la barra superior.

### Detalle del lote

- Código, estado, producto y fechas.
- Peso bruto, recipiente y neto.
- Calidad, factor, precio por kilo y valor.
- Vencimiento, días para vencer y aviso de vencido/por vencer.
- Motivo de rechazo, si aplica.
- Fotos del anuncio.
- Línea de tiempo de eventos generada por el servidor.
- Botón para cancelar si el lote está `anunciado` (con confirmación).

### Anunciar entrega

- Producto (desde el catálogo del servidor).
- Cantidad estimada > 0.
- Fecha prevista (hoy o posterior).
- Hasta **3 fotos** desde cámara o galería, con calidad 80 % y ancho máximo
  1600 px.
- Al guardar muestra el código asignado (`LOT-0001`, …).
- Requiere conexión.

### Cuenta

- Saldo pendiente destacado.
- Total acreditado y total pagado.
- Historial de pagos con fecha, importe, concepto y referencia.
- Gesto de "tirar para refrescar".

### Precios

- Factores de calidad (A = 100 %, B = 70 %, C = 40 %).
- Explicación: `peso neto × precio por kilo × factor`.
- Precio por kilo y vida útil de cada producto.
- Aviso de que el precio de un lote aceptado no cambia aunque se actualice el
  catálogo.
- Fecha de la última sincronización.

### Shell principal

- Barra inferior con cuatro pestañas: **Lotes**, **Anunciar**, **Cuenta** y
  **Precios**.
- Menú superior con **Actualizar ahora** y **Cambiar productor**.
- Aviso persistente cuando no hay conexión, con la fecha de la última
  sincronización.
- Aviso emergente cuando un lote cambia de etapa por *realtime*.

---

## 6. Arquitectura

```text
lib/
├── core/
│   ├── config.dart            URL, puerto, máximo de fotos, intervalos.
│   ├── errors.dart            AppException y traducción de errores de red.
│   ├── estados.dart           Etapas del lote y etiquetas.
│   └── formato.dart           Fechas, dinero, kilos y factores.
├── data/
│   ├── api_service.dart       SDK de PocketBase: consultas y escrituras.
│   ├── agro_repository.dart   Decide entre servidor y caché.
│   ├── descubridor_servidor.dart  Búsqueda en la red local.
│   ├── local_cache.dart       SQLite: snapshot y ajustes.
│   ├── models.dart            Productor, Producto, Configuracion, Lote,
│   │                          Evento y Pago.
│   └── snapshot.dart          Conjunto completo de datos del productor.
├── state/
│   ├── providers.dart         Instancias de API, repositorio y controlador.
│   ├── session_state.dart     Estado inmutable de la sesión.
│   └── session_controller.dart  Identificación, sincronización, realtime y
│                                acciones de escritura.
├── features/
│   ├── auth/                  Identificación y diálogo de servidor.
│   ├── shell/                 Barra inferior y menú.
│   ├── lotes/                 Lista, detalle y anuncio.
│   ├── cuenta/                Saldo e historial de pagos.
│   └── precios/               Catálogo y factores.
├── shared/
│   ├── theme/tema.dart        Tema Material 3.
│   └── widgets/comunes.dart   Aviso offline, estados vacíos, tarjetas.
├── app.dart                   MaterialApp y decisión de pantalla inicial.
└── main.dart                  ProviderScope e inicialización de fechas.
```

### Flujo de estado

```text
main.dart
  └── ProviderScope
        └── AgroAcopioApp
              └── SessionController.iniciar()
                    ├── LocalCache.iniciarCache()
                    ├── leer servidor guardado
                    ├── leer snapshot local
                    └── sincronizar() en segundo plano

SessionController
  ├── identificar(codigo) ──► ApiService.buscarProductorPorCodigo
  ├── sincronizar() ────────► AgroRepository.descargar + guardarCache
  ├── anunciar(...) ────────► ApiService.crearLote
  ├── cancelar(lote) ───────► ApiService.cancelarLote
  ├── refrescarEventos(id) ─► ApiService.eventosDeLote
  └── cerrarSesion() ───────► limpiar caché (conserva el servidor)
```

- **Riverpod:** `sessionProvider` es un `NotifierProvider<SessionController,
  SessionState>`. Las pantallas observan el estado y llaman a métodos del
  controlador.
- **Repositorio:** si hay conexión descarga del servidor y guarda la copia; si no,
  devuelve la copia local.
- **Modelos:** tolerantes a campos vacíos o ausentes; los cálculos del backend se
  leen tal cual (`peso_neto`, `valor`, `vencimiento`, `existencia`, `saldo`, …).

---

## 7. Modo sin conexión

La base local `agroacopio.db` guarda:

| Tabla | Contenido |
|---|---|
| `ajustes` | Sesión (código del productor), servidor, última sincronización y configuración. |
| `productores` | Productor identificado. |
| `lotes` | Lotes del productor. |
| `eventos` | Eventos de cada lote. |
| `pagos` | Pagos del productor. |
| `productos` | Catálogo completo. |

Comportamiento:

- Al abrir la app se carga primero la copia local; después se intenta sincronizar
  en segundo plano.
- Si no hay red, se muestra un aviso con la fecha de la última sincronización y
  los datos guardados.
- **Anunciar** y **cancelar** requieren conexión: sus botones se deshabilitan y
  se explica el motivo.
- La primera identificación de un productor también requiere conexión.
- Cerrar sesión borra los datos del productor y del catálogo, pero **conserva la
  dirección del servidor**.
- La caché no sustituye al servidor: es solo una copia de lectura para consultar.

---

## 8. Actualización en tiempo real

- Suscripciones *realtime* de PocketBase a `lotes` y `pagos`, filtradas por el
  productor identificado.
- Las ráfagas de eventos se agrupan con un retardo de **700 ms** antes de
  sincronizar.
- Revisión periódica de conexión cada **25 segundos**.
- Sincronización al volver a la app (`AppLifecycleState.resumed`).
- Botón de actualización manual en la barra superior y en el detalle del lote.
- Gesto de "tirar para refrescar" en Lotes, Cuenta, Precios y Detalle.
- Si el WebSocket falla, la app reintenta suscribirse en la siguiente revisión.

---

## 9. Reglas y validaciones

La app valida lo mínimo para dar mensajes rápidos; **el servidor es la autoridad
final** y sus errores se muestran al usuario.

Validaciones en la app:

- Código de productor no vacío; se convierte a mayúsculas.
- Cantidad del anuncio > 0.
- Fecha prevista ≥ hoy.
- Máximo 3 fotos.
- Solo se ofrece cancelar lotes en estado `anunciado`.
- Las acciones de escritura comprueban la conexión antes de enviar.

Reglas que aplica el servidor y la app solo muestra:

- Códigos generados (`PRO-0001`, `LOT-0001`).
- Transiciones de estado permitidas.
- Peso neto, valor, vencimiento, existencia y saldo calculados.
- Historial inmutable.
- Precio congelado al aceptar.
- Pagos que no superan el saldo.
- Despachos con FEFO y existencia suficiente.

Consulta el [README raíz](../README.md#8-reglas-de-negocio-y-garantías) para el
detalle completo.

---

## 10. Compilar el APK

```bash
cd mobile

# Depuración
flutter build apk --debug

# Release (firmado con la clave de depuración)
flutter build apk --release
```

También puedes fijar la URL al compilar:

```bash
flutter build apk --release --dart-define=AGRO_API_URL=http://192.168.1.10:8090
```

Salida:

- `build/app/outputs/flutter-apk/app-debug.apk`
- `build/app/outputs/flutter-apk/app-release.apk`

`applicationId = cu.agroacopio.app`.

### Firma del release

La variante `release` está configurada en `android/app/build.gradle.kts` para usar
la clave de depuración (`signingConfig = signingConfigs.getByName("debug")`). Así
se puede instalar y probar el APK sin crear ni custodiar un keystore.

**No es una firma válida para publicar en Google Play.** Antes de distribuir la
app hay que generar un keystore propio y sustituir esa configuración.

---

## 11. Configuración Android

- `namespace` y `applicationId`: `cu.agroacopio.app`.
- `minSdk`, `targetSdk` y `compileSdk`: los que define Flutter.
- Java/Kotlin 17.
- `AndroidManifest.xml` declara:
  - `android.permission.INTERNET`.
  - `android:usesCleartextTraffic="true"` para HTTP en la red local.
  - `android:label="AgroAcopio"`.
- La app no pide permisos de cámara/almacenamiento de forma explícita: usa el
  selector del sistema de `image_picker`, que no los necesita en versiones
  modernas de Android.
- `main.dart` inicializa `initializeDateFormatting('es')` y envuelve la app en
  `ProviderScope`.
- `app.dart` fija el locale `es`, Material 3 y decide entre identificación o
  shell según la sesión.

---

## 12. Pruebas

```bash
flutter analyze
flutter test
```

Las **24 pruebas** están en `test/`:

| Archivo | Qué cubre |
|---|---|
| `formato_test.dart` | Fechas UTC/locales, `fechaCorta`, `fechaISO`, `aFechaPocketBase`, porcentajes, dinero, kilos y valores vacíos. |
| `models_test.dart` | Lectura de `Productor`, `Producto`, `Configuracion`, `Lote`, `Evento` y `Pago`; campos calculados; URL de fotos; factores por defecto. |
| `session_state_test.dart` | Totales, autenticación, búsqueda de lotes, ordenación de lotes/eventos y `copyWith`. |

`flutter analyze` debe terminar sin advertencias.

---

## 13. Solución de problemas

| Síntoma | Causa probable | Solución |
|---|---|---|
| «Sin conexión con el servidor» en un teléfono físico | La app usa `10.0.2.2`, que solo funciona en el emulador | Configura la IP real del PC en «Configurar servidor». |
| No encuentra el servidor al buscar | Teléfono en otra red o con datos móviles | Conecta PC y teléfono al mismo router; desactiva datos móviles. |
| El navegador del teléfono no abre `/api/health` | Firewall de Windows | Ejecuta `backend/scripts/abrir_firewall.bat` como administrador. |
| El servidor solo responde en el PC | Se arrancó sin `--http=0.0.0.0:8090` | Usa `scripts/iniciar.bat`. |
| Funcionaba y dejó de funcionar al cambiar de red | El router asignó otra IP al PC | Averigua la IP con `ipconfig` y actualízala en la app. |
| La app abre sin datos | Primera identificación sin conexión o caché vacía | Conéctate e identifícate al menos una vez. |
| Los cambios de la web no aparecen | Realtime bloqueado o sin conexión | Toca «Actualizar ahora» o "tirar para refrescar". |
| «No se pudo abrir la cámara o la galería» | Permiso del sistema o selector no disponible | Revisa los permisos de la app en Android. |
| El APK no compila | Fallo de Gradle, caché incremental o resolución de plugins | Ejecuta `flutter clean`, borra la caché de Gradle del proyecto y compila en una máquina con Android SDK/Gradle configurados. |

La guía completa de red, firewall y USB está en el
[README raíz](../README.md#12-conectar-la-app-desde-otro-pc).

---

## 14. Limitaciones

- **Sin autenticación:** el código de productor identifica, pero no protege. Cualquiera
  que conozca un código puede ver esos datos. Es parte del alcance de la prueba.
- **Sin edición offline:** anunciar y cancelar requieren conexión; la caché es
  solo de lectura.
- **Firma de release con clave de depuración:** no apta para Google Play.
- **APK no generado en este entorno:** `flutter build apk` falla en la fase de
  Gradle (caché incremental de Kotlin y resolución de plugins del entorno).
  `flutter analyze` y `flutter test` sí pasan.
- **Sin pruebas end-to-end** en emulador o teléfono físico dentro de este entorno.
- **Dependencia del servidor:** los cálculos y las reglas no se duplican en la
  app; si el backend cambia, la app muestra lo que reciba.
- **Búsqueda en red limitada a `/24`:** si la red usa una máscara distinta o el
  teléfono está en otra subred, hay que escribir la dirección a mano.

---

## 15. Capturas

En `capturas/` hay diez capturas de la app (`1.jpg` … `10.jpg`) que muestran la
identificación, el listado y detalle de lotes, el anuncio de entrega, la cuenta y
los precios. Se pueden usar como evidencia visual en la entrega.
