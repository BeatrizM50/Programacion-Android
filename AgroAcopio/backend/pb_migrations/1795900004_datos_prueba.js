/// <reference path="../pb_data/types.d.ts" />
// Datos de prueba. Todas las fechas se calculan a partir de la fecha de ARRANQUE (primer
// arranque que aplica esta migración), para que no queden vencidas con el paso de los días.
// Los datos respetan las reglas del centro (FEFO, existencias, saldos, historial coherente).
migrate((app) => {
  const TZ = parseInt($os.getenv("AGRO_TZ_OFFSET_MIN") || "-300", 10)
  const hoy = new Date(Date.now() + TZ * 60000).toISOString().slice(0, 10)
  // n días respecto a hoy -> "YYYY-MM-DD HH:mm:ss.000Z"
  const f = (n, hora) => {
    const d = new Date(hoy + "T00:00:00Z")
    d.setUTCDate(d.getUTCDate() + n)
    return d.toISOString().slice(0, 10) + " " + (hora || "00:00:00") + ".000Z"
  }
  const crear = (coleccion, datos) => {
    const r = new Record(app.findCollectionByNameOrId(coleccion))
    for (const k in datos) r.set(k, datos[k])
    app.save(r)
    return r
  }

  // ---------- 4 productos con vidas útiles distintas (3, 5, 10 y 30 días) ----------
  const P = {
    mango:    crear("productos", { nombre: "Mango",    precio_kg: 60, vida_util_dias: 3 }),
    tomate:   crear("productos", { nombre: "Tomate",   precio_kg: 45, vida_util_dias: 5 }),
    platano:  crear("productos", { nombre: "Plátano",  precio_kg: 30, vida_util_dias: 10 }),
    calabaza: crear("productos", { nombre: "Calabaza", precio_kg: 20, vida_util_dias: 30 }),
  }

  // ---------- 6 productores (el 6 no tiene lotes) ----------
  const nombres = [
    ["Juan Carlos Pérez", "52000001", "Finca La Esperanza"],
    ["María Elena Rodríguez", "52000002", "Finca El Mamey"],
    ["Pedro Luis Gómez", "52000003", "Finca Los Pinos"],
    ["Ana Beatriz Hernández", "52000004", "Finca San José"],
    ["Roberto Díaz Castillo", "52000005", "Finca La Yagruma"],
    ["Lucía Fernández Soto", "52000006", "Finca Las Palmas"],
  ]
  const PR = nombres.map((n, i) => crear("productores", {
    codigo: "PRO-" + String(i + 1).padStart(4, "0"), nombre: n[0], telefono: n[1], ubicacion: n[2],
  }))

  // ---------- 3 puntos de venta ----------
  const PV = [
    crear("puntos_venta", { nombre: "Mercado Agropecuario Central", ubicacion: "Centro de la ciudad" }),
    crear("puntos_venta", { nombre: "Placita Municipal", ubicacion: "Reparto Sur" }),
    crear("puntos_venta", { nombre: "Mercado Norte", ubicacion: "Zona Norte" }),
  ]

  // ---------- 12 lotes: 6 etapas y 3 calidades ----------
  // anuncio/recep = días respecto a hoy del anuncio y de la recepción
  const L = [
    { c: 1,  pr: 0, pd: "tomate",   est: "anunciado",  cant: 200, anuncio: -1, prev: 2 },
    { c: 2,  pr: 1, pd: "platano",  est: "anunciado",  cant: 350, anuncio: 0,  prev: 1 },
    { c: 3,  pr: 2, pd: "mango",    est: "recibido",   cant: 100, anuncio: -1, recep: 0,  bruto: 120, rec: 12 },
    { c: 4,  pr: 3, pd: "calabaza", est: "en_control", cant: 280, anuncio: -2, recep: -1, bruto: 300, rec: 30 },
    { c: 5,  pr: 0, pd: "tomate",   est: "aceptado",   cant: 200, anuncio: -2, recep: -1, bruto: 220, rec: 20, cal: "A" },
    { c: 6,  pr: 1, pd: "tomate",   est: "aceptado",   cant: 150, anuncio: -4, recep: -3, bruto: 160, rec: 10, cal: "B" },
    { c: 7,  pr: 2, pd: "platano",  est: "aceptado",   cant: 90,  anuncio: -3, recep: -2, bruto: 90,  rec: 10, cal: "C" },
    { c: 8,  pr: 3, pd: "mango",    est: "aceptado",   cant: 50,  anuncio: -7, recep: -6, bruto: 55,  rec: 5,  cal: "A" }, // ya vencido
    { c: 9,  pr: 4, pd: "calabaza", est: "aceptado",   cant: 400, anuncio: -5, recep: -4, bruto: 420, rec: 20, cal: "A" },
    { c: 10, pr: 4, pd: "tomate",   est: "rechazado",  cant: 130, anuncio: -3, recep: -2, bruto: 140, rec: 10,
      motivo: "Producto con daños por golpes y podredumbre" },
    { c: 11, pr: 1, pd: "mango",    est: "cancelado",  cant: 80,  anuncio: -3, prev: 2 },
    { c: 12, pr: 3, pd: "platano",  est: "aceptado",   cant: 200, anuncio: -2, recep: -1, bruto: 210, rec: 10, cal: "B" },
  ]
  const FACTOR = { A: 1, B: 0.7, C: 0.4 }
  const lotes = {}
  const camino = {
    anunciado: ["anunciado"],
    recibido: ["anunciado", "recibido"],
    en_control: ["anunciado", "recibido", "en_control"],
    aceptado: ["anunciado", "recibido", "en_control", "aceptado"],
    rechazado: ["anunciado", "recibido", "en_control", "rechazado"],
    cancelado: ["anunciado", "cancelado"],
  }

  for (const d of L) {
    const recibido = d.recep !== undefined
    const producto = P[d.pd]
    const aceptado = d.est === "aceptado"
    const lote = crear("lotes", {
      codigo: "LOT-" + String(d.c).padStart(4, "0"),
      productor: PR[d.pr].id,
      producto: producto.id,
      estado: d.est,
      cantidad_estimada: d.cant,
      fecha_prevista: f(recibido ? d.recep : d.prev),
      fecha_recepcion: recibido ? f(d.recep, "08:00:00") : "",
      peso_bruto: recibido ? d.bruto : 0,
      peso_recipiente: recibido ? d.rec : 0,
      calidad: aceptado ? d.cal : "",
      precio_kg: aceptado ? producto.getFloat("precio_kg") : 0,
      motivo_rechazo: d.motivo || "",
    })
    lotes[d.c] = lote

    // Eventos coherentes con la etapa actual del lote
    let anterior = ""
    for (const etapa of camino[d.est]) {
      let fecha, detalle = ""
      if (etapa === "anunciado") { fecha = f(d.anuncio, "15:00:00"); detalle = "Lote anunciado" }
      else if (etapa === "recibido") { fecha = f(d.recep, "08:00:00"); detalle = `Pesaje: bruto ${d.bruto} kg, recipiente ${d.rec} kg` }
      else if (etapa === "en_control") { fecha = f(d.recep, "09:30:00"); detalle = "Inicia la revisión de calidad" }
      else if (etapa === "aceptado") { fecha = f(d.recep, "11:00:00"); detalle = `Calidad ${d.cal}, precio ${producto.getFloat("precio_kg")} por kilo` }
      else if (etapa === "rechazado") { fecha = f(d.recep, "11:00:00"); detalle = d.motivo }
      else { fecha = f(d.anuncio + 1, "10:00:00"); detalle = "Cancelado por el productor antes de llegar" }
      crear("eventos", {
        lote: lote.id, productor: PR[d.pr].id,
        estado_anterior: anterior, estado_nuevo: etapa, fecha, detalle,
      })
      anterior = etapa
    }
  }

  // ---------- Despachos (respetan existencias y FEFO) ----------
  // Tomate: LOT-0006 vence antes que LOT-0005 -> los despachos van contra LOT-0006 (parcial).
  // Plátano: LOT-0007 vence antes que LOT-0012. Calabaza: solo LOT-0009. Mango: LOT-0008 está vencido.
  const despachos = [
    [6, 0, 60, -2], [6, 1, 40, -1],   // LOT-0006: 100 de 150 kg (parcial), a 2 puntos
    [7, 1, 30, -1],                   // LOT-0007: 30 de 80 kg
    [9, 2, 150, -3],                  // LOT-0009: 150 de 400 kg
  ]
  for (const [c, pv, cantidad, dias] of despachos) {
    crear("despachos", { lote: lotes[c].id, punto_venta: PV[pv].id, cantidad, fecha: f(dias, "14:00:00") })
  }

  // ---------- Pagos ----------
  // Saldos esperados: PRO-0001 = 0 | PRO-0002 = 2725 | PRO-0003 = 960 | PRO-0004 = 4200 | PRO-0005 = 8000 | PRO-0006 = 0 (sin lotes)
  const pagos = [
    [0, 5000, -1, "Pago parcial LOT-0005", "REC-0001"],
    [0, 4000, 0,  "Liquidación LOT-0005",  "REC-0002"],
    [1, 2000, 0,  "Pago parcial LOT-0006", "REC-0003"],
    [3, 3000, 0,  "Pago LOT-0008",         "REC-0004"],
  ]
  for (const [pr, importe, dias, concepto, referencia] of pagos) {
    crear("pagos", { productor: PR[pr].id, importe, fecha: f(dias, "16:00:00"), concepto, referencia })
  }
}, (app) => {
  // Los datos de prueba no se revierten: el historial es inmutable (triggers).
})
