/// <reference path="../pb_data/types.d.ts" />
// Lotes: ciclo de vida anunciado -> recibido -> en_control -> aceptado | rechazado, y
// anunciado -> cancelado. Garantías 1, 2, 6 y 7 de la prueba final.

// ---------- Crear: un lote siempre nace "anunciado" ----------
onRecordCreateRequest((e) => {
  const u = require(`${__hooks}/lib/utils.js`)
  const r = e.record

  if (r.getString("codigo")) throw new BadRequestError("El código del lote lo genera el servidor y no puede fijarse.")
  const estado = r.getString("estado")
  if (estado && estado !== "anunciado") throw new BadRequestError("Un lote siempre nace en estado 'anunciado'.")
  if (r.getFloat("peso_bruto") !== 0 || r.getFloat("peso_recipiente") !== 0) {
    throw new BadRequestError("El peso se registra al recibir el lote, no al anunciarlo.")
  }
  if (r.getString("calidad") || r.getFloat("precio_kg") !== 0 || r.getString("motivo_rechazo") || r.getString("fecha_recepcion")) {
    throw new BadRequestError("Calidad, precio, motivo y fecha de recepción los fija el servidor en cada etapa.")
  }
  if (!(r.getFloat("cantidad_estimada") > 0)) throw new BadRequestError("La cantidad estimada debe ser mayor que cero.")

  const prevista = u.dia(r.getString("fecha_prevista"))
  if (!prevista) throw new BadRequestError("La fecha prevista de llegada es obligatoria.")
  if (prevista < u.hoy()) throw new BadRequestError("La fecha prevista no puede ser anterior a hoy.")

  u.buscar(e.app, "productores", r.getString("productor"), "El productor indicado no existe.")
  u.buscar(e.app, "productos", r.getString("producto"), "El producto indicado no existe.")

  r.set("estado", "anunciado")
  r.set("codigo", u.proximoCodigo(e.app, "lotes", "LOT"))
  e.next()
  u.registrarEvento(e.app, r, "", "anunciado", "Lote anunciado")
}, "lotes")

// ---------- Actualizar: solo cambios de etapa permitidos ----------
onRecordUpdateRequest((e) => {
  const u = require(`${__hooks}/lib/utils.js`)
  const r = e.record
  const orig = r.original()
  const de = orig.getString("estado")
  const a = r.getString("estado")

  // Campos que nunca cambian después de crear el lote.
  for (const c of ["codigo", "productor", "producto", "fecha_prevista"]) {
    if (r.getString(c) !== orig.getString(c)) throw new BadRequestError(`El campo '${c}' del lote no se puede modificar.`)
  }
  if (r.getFloat("cantidad_estimada") !== orig.getFloat("cantidad_estimada")) {
    throw new BadRequestError("El campo 'cantidad_estimada' del lote no se puede modificar.")
  }
  if (r.getUnsavedFiles("fotos").length > 0 ||
      JSON.stringify(r.getStringSlice("fotos")) !== JSON.stringify(orig.getStringSlice("fotos"))) {
    throw new BadRequestError("Las fotos del lote no se pueden modificar después de anunciarlo.")
  }

  // Campos que solo cambian junto con una transición.
  const NUM = ["peso_bruto", "peso_recipiente", "precio_kg"]
  const TXT = ["calidad", "motivo_rechazo", "fecha_recepcion"]
  const cambio = (c) => NUM.includes(c)
    ? r.getFloat(c) !== orig.getFloat(c)
    : r.getString(c) !== orig.getString(c)
  const mutables = NUM.concat(TXT)

  if (de === a) {
    const cambiados = mutables.filter(cambio)
    if (cambiados.length) {
      throw new BadRequestError(`Los datos del lote solo cambian al avanzar de etapa (campos: ${cambiados.join(", ")}).`)
    }
    return e.next()
  }

  // Orden del proceso: ninguna transición fuera de la tabla.
  if (!(u.TRANSICIONES[de] || []).includes(a)) {
    throw new BadRequestError(`Transición no permitida: ${de} → ${a}.`)
  }

  // Cada transición solo puede tocar sus propios campos.
  const permitidos = {
    recibido: ["peso_bruto", "peso_recipiente", "fecha_recepcion"],
    aceptado: ["calidad", "precio_kg"],
    rechazado: ["motivo_rechazo"],
  }
  const libres = permitidos[a] || []
  const indebidos = mutables.filter((c) => !libres.includes(c) && cambio(c))
  if (indebidos.length) {
    throw new BadRequestError(`En la transición ${de} → ${a} no se pueden modificar: ${indebidos.join(", ")}.`)
  }

  let detalle = ""
  if (a === "recibido") {
    const bruto = r.getFloat("peso_bruto")
    const recipiente = r.getFloat("peso_recipiente")
    if (!(bruto > 0)) throw new BadRequestError("El peso bruto debe ser mayor que cero.")
    if (recipiente < 0) throw new BadRequestError("El peso del recipiente no puede ser negativo.")
    if (recipiente > bruto) throw new BadRequestError("El peso del recipiente no puede ser mayor que el peso bruto.")
    if (!(u.r3(bruto - recipiente) > 0)) throw new BadRequestError("El peso neto debe ser mayor que cero.")
    r.set("fecha_recepcion", u.ahora())          // vencimiento = recepción + vida útil
    detalle = `Pesaje: bruto ${bruto} kg, recipiente ${recipiente} kg, neto ${u.r3(bruto - recipiente)} kg`
  } else if (a === "en_control") {
    detalle = "Inicia la revisión de calidad"
  } else if (a === "aceptado") {
    const calidad = r.getString("calidad")
    if (!u.FACTOR_CALIDAD[calidad]) throw new BadRequestError("Para aceptar el lote hay que asignar la calidad (A, B o C).")
    const producto = e.app.findRecordById("productos", r.getString("producto"))
    const precio = producto.getFloat("precio_kg")
    if (!(precio > 0)) throw new BadRequestError("El producto no tiene un precio vigente válido.")
    r.set("precio_kg", precio)                    // se congela el precio vigente en este momento
    detalle = `Calidad ${calidad}, precio ${precio} por kilo`
  } else if (a === "rechazado") {
    const motivo = r.getString("motivo_rechazo").trim()
    if (!motivo) throw new BadRequestError("Un lote rechazado necesita un motivo.")
    r.set("motivo_rechazo", motivo)
    detalle = motivo
  } else if (a === "cancelado") {
    detalle = "Cancelado por el productor antes de llegar al centro"
  }

  try {
    e.next()
  } catch (err) {
    const m = String(err)
    if (m.includes("TRANSICION_NO_PERMITIDA") || m.includes("VALORES_CONGELADOS")) {
      throw new BadRequestError("El lote fue modificado por otra petición; recarga e inténtalo de nuevo.")
    }
    throw err
  }
  // El historial lo escribe el servidor al validar el cambio.
  u.registrarEvento(e.app, r, de, a, detalle)
}, "lotes")

// ---------- Los lotes no se borran ----------
onRecordDeleteRequest((e) => {
  throw new ForbiddenError("Los lotes no se pueden borrar: el historial se conserva siempre.")
}, "lotes")
