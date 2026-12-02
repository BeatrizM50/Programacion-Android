/// <reference path="../pb_data/types.d.ts" />
// Cálculos oficiales (RG-07): peso neto, valor, vencimiento, existencias y saldos NO se
// guardan; se calculan aquí y se añaden como campos de solo lectura a las respuestas de
// la API (y a los eventos realtime). Web y móvil solo muestran lo que dice el servidor.

onRecordEnrich((e) => {
  try {
    const u = require(`${__hooks}/lib/utils.js`)
    const r = e.record
    r.withCustomData(true)

    const estado = r.getString("estado")
    const recibido = ["recibido", "en_control", "aceptado", "rechazado"].includes(estado)
    const producto = e.app.findRecordById("productos", r.getString("producto"))

    r.set("peso_neto", recibido ? u.pesoNeto(r) : null)
    r.set("factor_calidad", estado === "aceptado" ? u.factor(r.getString("calidad")) : null)
    r.set("valor", estado === "aceptado" ? u.r2(u.valorLote(r)) : null)

    const venc = u.vencimiento(r, producto)
    r.set("vencimiento", venc || null)
    r.set("existencia", estado === "aceptado" ? u.existenciaLote(e.app, r) : null)
    if (estado === "aceptado" && venc) {
      const dias = u.diasEntre(u.hoy(), venc)
      r.set("dias_para_vencer", dias)
      r.set("vencido", dias < 0)
      r.set("por_vencer", dias >= 0 && dias <= u.DIAS_POR_VENCER)
    } else {
      r.set("dias_para_vencer", null)
      r.set("vencido", false)
      r.set("por_vencer", false)
    }
  } catch (err) {
    console.log("enrich lotes:", String(err))
  }
  e.next()
}, "lotes")

onRecordEnrich((e) => {
  try {
    const u = require(`${__hooks}/lib/utils.js`)
    e.record.withCustomData(true)
    const c = u.cuentaProductor(e.app, e.record.id)
    e.record.set("total_acreditado", c.acreditado)
    e.record.set("total_pagado", c.pagado)
    e.record.set("saldo", c.saldo)
  } catch (err) {
    console.log("enrich productores:", String(err))
  }
  e.next()
}, "productores")

onRecordEnrich((e) => {
  try {
    const u = require(`${__hooks}/lib/utils.js`)
    e.record.withCustomData(true)
    const lotes = e.app.findRecordsByFilter(
      "lotes", "producto = {:p} && estado = 'aceptado'", "", 0, 0, { p: e.record.id })
    let total = 0
    for (const l of lotes) total += u.existenciaLote(e.app, l)
    e.record.set("existencia", u.r3(total))
  } catch (err) {
    console.log("enrich productos:", String(err))
  }
  e.next()
}, "productos")
