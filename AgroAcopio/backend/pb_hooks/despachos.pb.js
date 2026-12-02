/// <reference path="../pb_data/types.d.ts" />
// Despachos: de un lote nunca se despacha más de lo que tiene (garantía 3) y primero
// sale lo que vence primero, FEFO (garantía 4). No se editan ni se borran.

onRecordCreateRequest((e) => {
  const u = require(`${__hooks}/lib/utils.js`)
  const r = e.record

  const lote = u.buscar(e.app, "lotes", r.getString("lote"), "El lote indicado no existe.")
  u.buscar(e.app, "puntos_venta", r.getString("punto_venta"), "El punto de venta indicado no existe.")

  const cantidad = u.r3(r.getFloat("cantidad"))
  if (!(cantidad > 0)) throw new BadRequestError("La cantidad a despachar debe ser mayor que cero.")
  if (lote.getString("estado") !== "aceptado") {
    throw new BadRequestError(`Solo se pueden despachar lotes aceptados (el lote ${lote.getString("codigo")} está '${lote.getString("estado")}').`)
  }

  const producto = e.app.findRecordById("productos", lote.getString("producto"))
  const venc = u.vencimiento(lote, producto)
  if (u.estaVencido(lote, producto)) {
    throw new BadRequestError(`El lote ${lote.getString("codigo")} está vencido (venció el ${venc}) y no puede despacharse.`)
  }

  const existencia = u.existenciaLote(e.app, lote)
  if (cantidad > existencia) {
    throw new BadRequestError(`Existencia insuficiente: el lote ${lote.getString("codigo")} solo tiene ${existencia} kg y se piden ${cantidad} kg.`)
  }

  // FEFO: no puede haber otro lote aceptado, vigente y con existencias que venza antes.
  const otros = e.app.findRecordsByFilter(
    "lotes", "producto = {:p} && estado = 'aceptado' && id != {:id}", "", 0, 0,
    { p: producto.id, id: lote.id })
  for (const o of otros) {
    const v = u.vencimiento(o, producto)
    if (!v || v >= venc) continue
    if (u.estaVencido(o, producto)) continue      // un lote vencido no se puede despachar: no bloquea
    if (u.existenciaLote(e.app, o) > 0) {
      throw new BadRequestError(`FEFO: primero debe despacharse el lote ${o.getString("codigo")}, que vence antes (${v}).`)
    }
  }

  r.set("cantidad", cantidad)
  r.set("fecha", u.ahora())
  try {
    e.next()
  } catch (err) {
    // Red de seguridad atómica: dos despachos simultáneos que juntos excedan la existencia.
    if (String(err).includes("EXISTENCIA_INSUFICIENTE")) {
      throw new BadRequestError("Existencia insuficiente: otro despacho simultáneo ya consumió parte del lote.")
    }
    throw err
  }
}, "despachos")

onRecordUpdateRequest((e) => {
  throw new ForbiddenError("Los despachos no se pueden editar.")
}, "despachos")

onRecordDeleteRequest((e) => {
  throw new ForbiddenError("Los despachos no se pueden borrar.")
}, "despachos")
