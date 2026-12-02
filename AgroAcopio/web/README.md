# web/ — Panel del centro de acopio

Panel de administración en **React** para el personal del centro. Consume la API
de PocketBase con el SDK oficial y se mantiene al día mediante *realtime*.

No tiene inicio de sesión: el alcance de la prueba no incluye autenticación. La
web y la app Android **no se comunican entre sí**; ambas leen y escriben en
PocketBase, que es la única fuente de verdad.

---

## Índice

1. [Qué incluye](#1-qué-incluye)
2. [Requisitos](#2-requisitos)
3. [Configurar y ejecutar](#3-configurar-y-ejecutar)
4. [Scripts](#4-scripts)
5. [Pantallas y rutas](#5-pantallas-y-rutas)
6. [Acceso a datos](#6-acceso-a-datos)
7. [Actualización en vivo](#7-actualización-en-vivo)
8. [Validaciones y reglas](#8-validaciones-y-reglas)
9. [Estructura del proyecto](#9-estructura-del-proyecto)
10. [Estilos y diseño](#10-estilos-y-diseño)
11. [Build y despliegue](#11-build-y-despliegue)
12. [Solución de problemas](#12-solución-de-problemas)
13. [Limitaciones](#13-limitaciones)

---

## 1. Qué incluye

- Panel principal con resumen del centro.
- Gestión de productores, productos y puntos de venta.
- Registro, recepción, control de calidad y cancelación de lotes.
- Inventario por producto y lote, ordenado por vencimiento.
- Despachos con validación FEFO y de existencias.
- Cuentas por productor y registro de pagos.
- Historial de eventos, despachos y pagos.
- Actualización automática cuando cambia algo en PocketBase.
- Diseño responsive (barra lateral fija en escritorio y menú deslizante en móvil).

---

## 2. Requisitos

- **Node.js 20 o superior** (probado con Node 22.20.0 y npm 10.9.3).
- **Backend PocketBase encendido** en `http://127.0.0.1:8090` (o la URL que
  configures).
- Un navegador moderno.

Versiones principales:

| Paquete | Versión |
|---|---|
| React / React DOM | 19.3 |
| Vite | 8.4 |
| TypeScript | 7.0 |
| Tailwind CSS | 3.4 |
| react-router-dom | 7.18 |
| pocketbase (SDK JS) | 0.29 |
| lucide-react | 1.84 |

---

## 3. Configurar y ejecutar

```bash
cd web
npm install
copy .env.example .env      # Windows; en Linux/macOS: cp .env.example .env
npm run dev                 # http://localhost:5173
```

`web/.env.example` contiene:

```env
# URL del servidor PocketBase (sin barra final)
VITE_POCKETBASE_URL=http://127.0.0.1:8090
```

- La URL se **normaliza sin barra final** en `src/services/pocketbase.ts`.
- Si no existe `.env`, se usa `http://127.0.0.1:8090`.
- El servidor de desarrollo escucha en todas las interfaces (`host: true`), así
  que puedes abrir el panel desde otro equipo de la red con
  `http://<IP-del-PC>:5173`.
- Para que otro equipo cargue el panel, su navegador también debe poder alcanzar
  la URL de PocketBase configurada.

---

## 4. Scripts

| Comando | Qué hace |
|---|---|
| `npm run dev` | Servidor de desarrollo Vite en el puerto 5173. |
| `npm run build` | `tsc -b && vite build`; genera `dist/`. |
| `npm run preview` | Sirve `dist/` para comprobarlo localmente. |
| `npm run lint` | `tsc -b --noEmit`; comprueba TypeScript sin emitir archivos. |

---

## 5. Pantallas y rutas

| Ruta | Pantalla | Funcionalidad |
|---|---|---|
| `/` | Panel principal | Lotes por etapa, kilos disponibles, lotes por vencer, deuda total y últimos eventos. |
| `/productores` | Productores | Listado, búsqueda y acceso a la ficha. |
| `/productores/nuevo` | Registrar productor | Nombre, teléfono (8 dígitos), ubicación. |
| `/productores/:id` | Ficha del productor | Datos, edición, lotes y pagos. |
| `/productos` | Productos | Catálogo, precio por kg, vida útil y factores de calidad. |
| `/puntos-venta` | Puntos de venta | Alta y edición de destinos de despacho. |
| `/lotes` | Lotes | Listado con filtros por estado, producto y productor. |
| `/lotes/nuevo` | Registrar lote | Alta manual de una entrega (productor, producto, cantidad, fecha). |
| `/lotes/:id` | Detalle del lote | Datos completos, pesaje, calidad, valor, vencimiento, fotos y línea de tiempo. |
| `/recepcion` | Recepción y control | Tarjetas por etapa para recibir, iniciar control, aceptar o rechazar. |
| `/inventario` | Inventario | Existencias por producto y lote, ordenadas por vencimiento. |
| `/despachos` | Despachos | Salida de existencias con validación de lote, cantidad y FEFO. |
| `/cuentas` | Cuentas y pagos | Saldo por productor y registro de pagos. |
| `/cuentas/:id` | Cuenta del productor | Acreditado, pagado, saldo, lotes e historial de pagos. |
| `/historial` | Historial | Eventos del servidor, despachos y pagos. |
| `*` | — | Redirige a `/`. |

### Flujo de un lote desde el panel

```text
Anunciar / registrar ──► Recibir (peso bruto + recipiente)
        │                        │
        │                        ▼
        │                  Iniciar control
        │                        │
        │              ┌─────────┴─────────┐
        │              ▼                   ▼
        │           Aceptar             Rechazar
        │        (calidad A/B/C)      (motivo obligatorio)
        │              │
        └──► Cancelar  ▼
             (solo si    Inventario ──► Despacho ──► Pago
              está
              anunciado)
```

---

## 6. Acceso a datos

### `src/services/pocketbase.ts`

- Crea la instancia única `pb` con `VITE_POCKETBASE_URL`.
- Desactiva la cancelación automática (`pb.autoCancellation(false)`).
- Exporta `POCKETBASE_URL` para mostrarla en la interfaz.
- `mensajeError(error)` traduce errores del SDK y de red a mensajes legibles:
  - `status === 0` o `Failed to fetch` → «No se puede conectar con el servidor…».
  - Errores de validación → une los mensajes de los campos.
  - Otros → mensaje del servidor.

### `src/services/api.ts`

Centraliza todas las operaciones:

- **Configuración y agregados:** `getConfiguracion`, `getResumen`, `getInventario`.
- **Productores:** listar, obtener, buscar por código/teléfono, crear y editar.
- **Productos:** listar, crear y editar.
- **Puntos de venta:** listar, crear y editar.
- **Lotes:** listar con filtros, obtener, crear, recibir, iniciar control,
  aceptar, rechazar, cancelar y listar por productor.
- **Eventos:** listar todos o por lote/productor.
- **Despachos:** listar, listar por punto de venta y crear.
- **Pagos:** listar y crear.

Las fechas de formulario se convierten con `aFechaPocketBase` (mediodía UTC) para
conservar el día elegido.

### `src/utils/useApi.ts`

Hook que:

1. Ejecuta la función de carga.
2. Guarda `data`, `loading` y `error`.
3. Evita condiciones de carrera con un contador de secuencia.
4. Agrupa recargas con un retardo de 300 ms.
5. Se suscribe a las colecciones indicadas mediante `useRealtime`.
6. Expone `reload()` para reintentar manualmente.

Ejemplo de uso:

```ts
const { data, loading, error, reload } = useApi(
  () => listarLotes({ estado: 'aceptado' }),
  [],
  ['lotes', 'despachos'],
)
```

---

## 7. Actualización en vivo

`src/utils/useRealtime.ts`:

- Se suscribe a una o varias colecciones de PocketBase.
- Cada evento dispara la recarga con un **debounce de 250 ms** para agrupar
  ráfagas.
- Si una suscripción falla, escribe un aviso en la consola y continúa con las
  demás.
- Al desmontar el componente, cancela las suscripciones y el temporizador.

El panel principal escucha `lotes`, `eventos`, `productores`, `despachos`,
`pagos`, `productos` y `puntos_venta`. Otras pantallas escuchan solo lo que
necesitan.

La cabecera muestra la etiqueta **«Actualización en vivo»** y la barra lateral la
URL del servidor.

---

## 8. Validaciones y reglas

El panel valida en el navegador para dar mensajes rápidos, pero **el servidor es
la autoridad final**. Si una regla se salta desde la interfaz, PocketBase la
rechaza con un mensaje que el panel muestra en un *toast* o en un cuadro de error.

Validaciones del panel:

- Nombre de productor con al menos 2 caracteres.
- Teléfono de exactamente 8 dígitos y único (se comprueba antes de guardar).
- Producto con nombre, precio por kg > 0 y vida útil ≥ 1 día.
- Lote con productor, producto, cantidad > 0 y fecha prevista ≥ hoy.
- Recepción con peso bruto > 0, recipiente ≥ 0, recipiente ≤ bruto y peso neto > 0.
- Aceptación con calidad A, B o C.
- Rechazo con motivo obligatorio.
- Cancelación solo para lotes `anunciado`, con confirmación.
- Despacho con producto, lote, punto de venta y cantidad > 0; bloquea lote
  vencido, cantidad mayor que la existencia y saltarse el orden FEFO.
- Pago con importe > 0 y fecha no futura; el servidor además exige que no supere
  el saldo.

Reglas que aplica el backend y el panel solo refleja:

- Códigos `PRO-0001` / `LOT-0001` generados por el servidor.
- Transiciones de estado permitidas.
- Historial inmutable y escrito solo por el servidor.
- Precio congelado al aceptar.
- Existencia y saldo calculados.
- No se borran lotes, despachos, pagos ni eventos.

Consulta el [README raíz](../README.md#8-reglas-de-negocio-y-garantías) para el
detalle completo.

---

## 9. Estructura del proyecto

```text
web/
├── public/
├── src/
│   ├── app/
│   │   ├── App.tsx             Rutas de react-router-dom.
│   │   └── Layout.tsx          Barra lateral, cabecera y menú móvil.
│   ├── components/
│   │   ├── EstadoBadge.tsx     Chip de estado del lote.
│   │   ├── Logo.tsx
│   │   ├── Modal.tsx           Modal y diálogo de confirmación.
│   │   ├── PageHeader.tsx
│   │   ├── StatCard.tsx
│   │   ├── States.tsx          Cargando, error y estado vacío.
│   │   └── Toast.tsx           Avisos de éxito/error.
│   ├── models/
│   │   └── types.ts            Tipos de PocketBase y de las rutas agregadas.
│   ├── modules/
│   │   ├── dashboard/          Panel principal.
│   │   ├── productores/        Listado, alta y ficha.
│   │   ├── productos/          Catálogo.
│   │   ├── puntos_venta/       Destinos.
│   │   ├── lotes/              Listado, alta, detalle y acciones.
│   │   ├── recepcion/          Recepción y control de calidad.
│   │   ├── inventario/         Existencias.
│   │   ├── despachos/          Salidas.
│   │   ├── pagos/              Cuentas y pagos.
│   │   └── eventos/            Historial y línea de tiempo.
│   ├── services/
│   │   ├── api.ts              Operaciones contra PocketBase.
│   │   └── pocketbase.ts       Instancia del SDK y mensajes de error.
│   ├── utils/
│   │   ├── estados.ts          Etiquetas, colores y descripciones.
│   │   ├── formato.ts          Fechas, dinero, kilos y porcentajes.
│   │   ├── useApi.ts           Carga + recarga + realtime.
│   │   ├── useRealtime.ts      Suscripciones a PocketBase.
│   │   └── validacion.ts       Validaciones de formularios.
│   ├── index.css               Tailwind y clases base.
│   └── main.tsx                Punto de entrada.
├── .env.example
├── index.html
├── package.json
├── postcss.config.js
├── tailwind.config.js
├── tsconfig.json
└── vite.config.ts
```

---

## 10. Estilos y diseño

- **Tailwind CSS 3** con una paleta `brand` verde y clases utilitarias propias
  (`card`, `card-header`, `btn-primary`, `btn-secondary`, `btn-sm`, `input`,
  `section-title`).
- **lucide-react** para iconografía.
- **Responsive:** barra lateral fija a partir de `lg`; en pantallas menores se
  abre como panel deslizante.
- **Accesibilidad básica:** botones con `aria-label` en acciones de lote y
  campos de formulario con etiquetas.
- Formato local `es-CU` para dinero, kilos y fechas.

---

## 11. Build y despliegue

```bash
npm run build
```

Genera `dist/` con HTML, CSS y JS estáticos.

- `VITE_POCKETBASE_URL` se **incrusta en tiempo de build**. Si cambias de servidor,
  vuelve a compilar con el valor correcto.
- Para probar el build:

  ```bash
  npm run preview
  ```

- Para desplegar, sirve `dist/` con cualquier servidor estático (IIS, Nginx,
  Apache, `python -m http.server`, etc.).
- La aplicación usa `BrowserRouter`. Configura el servidor para que las rutas
  desconocidas devuelvan `index.html`; si no, al recargar en `/lotes` verás un
  404.
- El navegador del usuario debe poder alcanzar la URL de PocketBase. Si el panel
  se publica en otro equipo, usa la IP o el dominio del servidor y abre el puerto
  8090 en el firewall.

---

## 12. Solución de problemas

| Síntoma | Causa probable | Solución |
|---|---|---|
| «No se puede conectar con el servidor» | PocketBase apagado o URL incorrecta | Arranca `backend/scripts/iniciar.bat` y revisa `VITE_POCKETBASE_URL`. |
| La página carga pero las listas fallan | El navegador no alcanza la URL de PocketBase | Comprueba `http://<IP>:8090/api/health` en el mismo navegador. |
| `npm run dev` no abre desde otro equipo | Firewall de Windows | Abre el puerto 5173 o usa el mismo PC. |
| Los cambios no aparecen solos | WebSocket/realtime bloqueado o suscripción fallida | Revisa la consola; recarga con el botón de la pantalla. |
| Al recargar una ruta aparece 404 | El servidor estático no reescribe a `index.html` | Configura la reescritura SPA. |
| Error de validación al guardar | Regla del backend | Lee el mensaje: el servidor explica el campo o la regla incumplida. |
| `npm run build` falla por TypeScript | Error de tipos en el código | Ejecuta `npm run lint` para ver el detalle. |

---

## 13. Limitaciones

- **Sin autenticación:** cualquiera con acceso a la URL puede usar el panel. Es
  parte del alcance de la prueba, no un descuido.
- **Sin pruebas automatizadas:** la verificación es `npm run lint`,
  `npm run build` y prueba manual.
- **Sin modo sin conexión:** el panel necesita el backend para cargar datos. La
  app móvil sí tiene caché local.
- **Dependencia de la API:** toda la lógica de negocio está en PocketBase; el
  panel no calcula saldos, existencias ni vencimientos por su cuenta.
