/// <reference path="../pb_data/types.d.ts" />
// Rutas de lectura agregadas (se consumen con el SDK: pb.send("/api/agroacopio/...")).

// Configuración pública que necesitan las apps (factor de cada calidad, umbral "por vencer").
routerAdd("GET", "/api/agroacopio/configuracion", (e) => {
  const u = require(`${__hooks}/lib/utils.js`)
  return e.json(200, { factores_calidad: u.FACTOR_CALIDAD, dias_por_vencer: u.DIAS_POR_VENCER, hoy: u.hoy() })
})

// Inventario: kilos por producto, de qué lotes, con vencimiento, ordenado por el que vence primero.
routerAdd("GET", "/api/agroacopio/inventario", (e) => {
  const u = require(`${__hooks}/lib/utils.js`)
  const productos = e.app.findRecordsByFilter("productos", "id != ''", "nombre", 0, 0)
  const salida = []
  for (const p of productos) {
    const lotes = e.app.findRecordsByFilter(
      "lotes", "producto = {:p} && estado = 'aceptado'", "", 0, 0, { p: p.id })
    const items = []
    for (const l of lotes) {
      const existencia = u.existenciaLote(e.app, l)
      if (existencia <= 0) continue
      const venc = u.vencimiento(l, p)
      const dias = u.diasEntre(u.hoy(), venc)
      items.push({
        lote_id: l.id,
        codigo: l.getString("codigo"),
        productor: l.getString("productor"),
        calidad: l.getString("calidad"),
        existencia,
        vencimiento: venc,
        dias_para_vencer: dias,
        vencido: dias < 0,
        por_vencer: dias >= 0 && dias <= u.DIAS_POR_VENCER,
      })
    }
    items.sort((a, b) => (a.vencimiento < b.vencimiento ? -1 : a.vencimiento > b.vencimiento ? 1 : 0))
    salida.push({
      producto_id: p.id,
      producto: p.getString("nombre"),
      kilos: u.r3(items.reduce((s, i) => s + i.existencia, 0)),
      lotes: items,
    })
  }
  return e.json(200, { items: salida })
})

// Visión de conjunto: lotes por etapa, kilos por producto, lotes por vencer y deuda total.
routerAdd("GET", "/api/agroacopio/resumen", (e) => {
  const u = require(`${__hooks}/lib/utils.js`)

  const filas = arrayOf(new DynamicModel({ estado: "", total: 0 }))
  e.app.db().newQuery("SELECT estado, COUNT(*) AS total FROM lotes GROUP BY estado").all(filas)
  const lotesPorEtapa = {}
  for (const est of u.ESTADOS) lotesPorEtapa[est] = 0
  for (const f of filas) lotesPorEtapa[f.estado] = f.total

  const productos = e.app.findRecordsByFilter("productos", "id != ''", "nombre", 0, 0)
  const kilosPorProducto = []
  const porVencer = []
  for (const p of productos) {
    const lotes = e.app.findRecordsByFilter(
      "lotes", "producto = {:p} && estado = 'aceptado'", "", 0, 0, { p: p.id })
    let kilos = 0
    for (const l of lotes) {
      const ex = u.existenciaLote(e.app, l)
      if (ex <= 0) continue
      const venc = u.vencimiento(l, p)
      const dias = u.diasEntre(u.hoy(), venc)
      if (dias >= 0) kilos += ex              // los kilos vencidos no cuentan como disponibles
      if (dias >= 0 && dias <= u.DIAS_POR_VENCER) {
        porVencer.push({ codigo: l.getString("codigo"), producto: p.getString("nombre"), existencia: ex, vencimiento: venc, dias_para_vencer: dias })
      }
    }
    kilosPorProducto.push({ producto_id: p.id, producto: p.getString("nombre"), kilos: u.r3(kilos) })
  }

  const productores = e.app.findRecordsByFilter("productores", "id != ''", "", 0, 0)
  let deuda = 0
  for (const pr of productores) deuda += u.cuentaProductor(e.app, pr.id).saldo

  return e.json(200, {
    lotes_por_etapa: lotesPorEtapa,
    kilos_por_producto: kilosPorProducto,
    lotes_por_vencer: porVencer.sort((a, b) => a.dias_para_vencer - b.dias_para_vencer),
    deuda_total: u.r2(deuda),
  })
})
