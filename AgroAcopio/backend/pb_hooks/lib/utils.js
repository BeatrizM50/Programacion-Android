// Utilidades compartidas por los hooks. Cada callback de PocketBase corre en su propio
// contexto JS, así que se importan con: require(`${__hooks}/lib/utils.js`)

const FACTOR_CALIDAD = { A: 1.0, B: 0.7, C: 0.4 }
const ESTADOS = ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"]
const TRANSICIONES = {
  anunciado: ["recibido", "cancelado"],
  recibido: ["en_control"],
  en_control: ["aceptado", "rechazado"],
  aceptado: [],
  rechazado: [],
  cancelado: [],
}
// Desfase horario (minutos) usado para decidir qué es "hoy". Por defecto UTC-5 (Cuba).
const TZ_OFFSET_MIN = parseInt($os.getenv("AGRO_TZ_OFFSET_MIN") || "-300", 10)
// Un lote está "por vencer" si vence en este número de días o menos.
const DIAS_POR_VENCER = parseInt($os.getenv("AGRO_DIAS_POR_VENCER") || "2", 10)

// ---------- fechas ----------
function hoy() {
  return new Date(Date.now() + TZ_OFFSET_MIN * 60000).toISOString().slice(0, 10)
}
function ahora() {
  return new Date().toISOString().replace("T", " ")
}
function dia(fecha) {
  return String(fecha || "").slice(0, 10)
}
function sumarDias(diaStr, n) {
  const d = new Date(diaStr + "T00:00:00Z")
  d.setUTCDate(d.getUTCDate() + n)
  return d.toISOString().slice(0, 10)
}
function diasEntre(desde, hasta) {
  return Math.round((Date.parse(hasta + "T00:00:00Z") - Date.parse(desde + "T00:00:00Z")) / 86400000)
}

// ---------- números ----------
function r2(x) { return Math.round((x + Number.EPSILON) * 100) / 100 }
function r3(x) { return Math.round((x + Number.EPSILON) * 1000) / 1000 }

// ---------- cálculos oficiales (nunca se guardan) ----------
function pesoNeto(lote) {
  return r3(lote.getFloat("peso_bruto") - lote.getFloat("peso_recipiente"))
}
function factor(calidad) {
  return FACTOR_CALIDAD[calidad] || 0
}
// Valor sin redondear (el redondeo se aplica al sumar saldos/mostrar).
function valorLote(lote) {
  if (lote.getString("estado") !== "aceptado") return 0
  return pesoNeto(lote) * lote.getFloat("precio_kg") * factor(lote.getString("calidad"))
}
function vencimiento(lote, producto) {
  const rec = dia(lote.getString("fecha_recepcion"))
  if (!rec) return ""
  return sumarDias(rec, producto.getInt("vida_util_dias"))
}
function estaVencido(lote, producto) {
  const v = vencimiento(lote, producto)
  return !!v && hoy() > v
}
function despachadoLote(app, loteId) {
  const t = new DynamicModel({ total: 0 })
  app.db()
    .newQuery("SELECT COALESCE(SUM(cantidad), 0) AS total FROM despachos WHERE lote = {:id}")
    .bind({ id: loteId })
    .one(t)
  return t.total
}
function existenciaLote(app, lote) {
  if (lote.getString("estado") !== "aceptado") return 0
  return r3(pesoNeto(lote) - despachadoLote(app, lote.id))
}
function pagadoProductor(app, productorId) {
  const t = new DynamicModel({ total: 0 })
  app.db()
    .newQuery("SELECT COALESCE(SUM(importe), 0) AS total FROM pagos WHERE productor = {:id}")
    .bind({ id: productorId })
    .one(t)
  return t.total
}
function acreditadoProductor(app, productorId) {
  const lotes = app.findRecordsByFilter(
    "lotes", "productor = {:p} && estado = 'aceptado'", "", 0, 0, { p: productorId })
  let total = 0
  for (const l of lotes) total += valorLote(l)
  return total
}
function cuentaProductor(app, productorId) {
  const acreditado = r2(acreditadoProductor(app, productorId))
  const pagado = r2(pagadoProductor(app, productorId))
  return { acreditado, pagado, saldo: r2(acreditado - pagado) }
}

// ---------- códigos generados por el servidor ----------
function proximoCodigo(app, coleccion, prefijo) {
  const t = new DynamicModel({ maximo: 0 })
  app.db()
    .newQuery(`SELECT COALESCE(MAX(CAST(SUBSTR(codigo, ${prefijo.length + 2}) AS INTEGER)), 0) AS maximo FROM ${coleccion}`)
    .one(t)
  return `${prefijo}-${String(t.maximo + 1).padStart(4, "0")}`
}

// ---------- historial ----------
function registrarEvento(app, lote, anterior, nuevo, detalle) {
  const ev = new Record(app.findCollectionByNameOrId("eventos"))
  ev.set("lote", lote.id)
  ev.set("productor", lote.getString("productor"))
  ev.set("estado_anterior", anterior)
  ev.set("estado_nuevo", nuevo)
  ev.set("fecha", ahora())
  ev.set("detalle", detalle || "")
  app.save(ev)
}

// ---------- validaciones ----------
function buscar(app, coleccion, id, mensaje) {
  try {
    return app.findRecordById(coleccion, id)
  } catch (_) {
    throw new BadRequestError(mensaje)
  }
}
function validarProductor(r) {
  if (r.getString("nombre").trim().length < 2) throw new BadRequestError("El nombre del productor es obligatorio.")
  if (!/^[0-9]{8}$/.test(r.getString("telefono"))) throw new BadRequestError("El teléfono debe tener exactamente 8 dígitos.")
}
function validarProducto(r) {
  if (!(r.getFloat("precio_kg") > 0)) throw new BadRequestError("El precio por kilo debe ser mayor que cero.")
  if (!(r.getInt("vida_util_dias") >= 1)) throw new BadRequestError("La vida útil debe ser de al menos 1 día.")
}
function contar(app, coleccion, campo, id) {
  return app.countRecords(coleccion, $dbx.hashExp({ [campo]: id }))
}

module.exports = {
  FACTOR_CALIDAD, ESTADOS, TRANSICIONES, DIAS_POR_VENCER,
  hoy, ahora, dia, sumarDias, diasEntre, r2, r3,
  pesoNeto, factor, valorLote, vencimiento, estaVencido,
  despachadoLote, existenciaLote, pagadoProductor, acreditadoProductor, cuentaProductor,
  proximoCodigo, registrarEvento, buscar, validarProductor, validarProducto, contar,
}
