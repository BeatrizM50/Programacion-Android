/// <reference path="../pb_data/types.d.ts" />
// Esquema de AgroAcopio (sin autenticación de usuarios, según la prueba final).
// Reglas de API:
//   "" (cadena vacía) = acceso público; null = solo superusuario (bloqueado para clientes).
// Las reglas de negocio se refuerzan en pb_hooks/ (peticiones) y en la migración
// 1795900003 (triggers SQLite como red de seguridad atómica).
migrate((app) => {
  const autodates = [
    { type: "autodate", name: "created", onCreate: true, onUpdate: false },
    { type: "autodate", name: "updated", onCreate: true, onUpdate: true },
  ]
  const id = (nombre) => app.findCollectionByNameOrId(nombre).id

  // ---------- productores ----------
  app.save(new Collection({
    type: "base",
    name: "productores",
    listRule: "", viewRule: "", createRule: "", updateRule: "", deleteRule: "",
    fields: [
      { type: "text", name: "codigo", required: true, max: 20 },            // generado por el servidor (PRO-0001)
      { type: "text", name: "nombre", required: true, min: 2, max: 120 },
      { type: "text", name: "telefono", required: true, pattern: "^[0-9]{8}$" }, // único, 8 dígitos
      { type: "text", name: "ubicacion", max: 200 },
      ...autodates,
    ],
    indexes: [
      "CREATE UNIQUE INDEX `idx_productores_codigo` ON `productores` (`codigo`)",
      "CREATE UNIQUE INDEX `idx_productores_telefono` ON `productores` (`telefono`)",
    ],
  }))

  // ---------- productos ----------
  app.save(new Collection({
    type: "base",
    name: "productos",
    listRule: "", viewRule: "", createRule: "", updateRule: "", deleteRule: "",
    fields: [
      { type: "text", name: "nombre", required: true, min: 2, max: 80 },
      { type: "number", name: "precio_kg", required: true, min: 0 },          // precio vigente por kilo (>0 en hook)
      { type: "number", name: "vida_util_dias", required: true, min: 1, onlyInt: true },
      ...autodates,
    ],
    indexes: [
      "CREATE UNIQUE INDEX `idx_productos_nombre` ON `productos` (`nombre`)",
    ],
  }))

  // ---------- puntos_venta ----------
  app.save(new Collection({
    type: "base",
    name: "puntos_venta",
    listRule: "", viewRule: "", createRule: "", updateRule: "", deleteRule: "",
    fields: [
      { type: "text", name: "nombre", required: true, min: 2, max: 120 },
      { type: "text", name: "ubicacion", max: 200 },
      ...autodates,
    ],
    indexes: [
      "CREATE UNIQUE INDEX `idx_puntos_venta_nombre` ON `puntos_venta` (`nombre`)",
    ],
  }))

  // ---------- lotes ----------
  // Los lotes nunca se borran (deleteRule null + hook + trigger).
  app.save(new Collection({
    type: "base",
    name: "lotes",
    listRule: "", viewRule: "", createRule: "", updateRule: "", deleteRule: null,
    fields: [
      { type: "text", name: "codigo", required: true, max: 20 },             // generado por el servidor (LOT-0001)
      { type: "relation", name: "productor", required: true, maxSelect: 1, collectionId: id("productores"), cascadeDelete: false },
      { type: "relation", name: "producto", required: true, maxSelect: 1, collectionId: id("productos"), cascadeDelete: false },
      { type: "select", name: "estado", required: true, maxSelect: 1,
        values: ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"] },
      { type: "number", name: "cantidad_estimada", required: true, min: 0 },
      { type: "date", name: "fecha_prevista", required: true },
      { type: "file", name: "fotos", maxSelect: 3, maxSize: 5242880,
        mimeTypes: ["image/jpeg", "image/png", "image/webp"], thumbs: ["200x200", "600x600"] },
      { type: "date", name: "fecha_recepcion" },                              // la fija el servidor al pasar a recibido
      { type: "number", name: "peso_bruto", min: 0 },
      { type: "number", name: "peso_recipiente", min: 0 },
      { type: "select", name: "calidad", maxSelect: 1, values: ["A", "B", "C"] },
      { type: "number", name: "precio_kg", min: 0 },                          // se copia del producto al aceptar
      { type: "text", name: "motivo_rechazo", max: 500 },
      ...autodates,
    ],
    indexes: [
      "CREATE UNIQUE INDEX `idx_lotes_codigo` ON `lotes` (`codigo`)",
      "CREATE INDEX `idx_lotes_productor` ON `lotes` (`productor`)",
      "CREATE INDEX `idx_lotes_producto_estado` ON `lotes` (`producto`, `estado`)",
    ],
  }))

  // ---------- eventos (historial; solo los escribe el servidor) ----------
  app.save(new Collection({
    type: "base",
    name: "eventos",
    listRule: "", viewRule: "", createRule: null, updateRule: null, deleteRule: null,
    fields: [
      { type: "relation", name: "lote", required: true, maxSelect: 1, collectionId: id("lotes"), cascadeDelete: false },
      { type: "relation", name: "productor", required: true, maxSelect: 1, collectionId: id("productores"), cascadeDelete: false },
      { type: "text", name: "estado_anterior", max: 20 },
      { type: "text", name: "estado_nuevo", required: true, max: 20 },
      { type: "date", name: "fecha", required: true },
      { type: "text", name: "detalle", max: 500 },
      ...autodates,
    ],
    indexes: [
      "CREATE INDEX `idx_eventos_lote` ON `eventos` (`lote`)",
      "CREATE INDEX `idx_eventos_productor` ON `eventos` (`productor`)",
    ],
  }))

  // ---------- despachos (no se editan ni se borran) ----------
  app.save(new Collection({
    type: "base",
    name: "despachos",
    listRule: "", viewRule: "", createRule: "", updateRule: null, deleteRule: null,
    fields: [
      { type: "relation", name: "lote", required: true, maxSelect: 1, collectionId: id("lotes"), cascadeDelete: false },
      { type: "relation", name: "punto_venta", required: true, maxSelect: 1, collectionId: id("puntos_venta"), cascadeDelete: false },
      { type: "number", name: "cantidad", required: true, min: 0 },          // kg (>0 en hook)
      { type: "date", name: "fecha", required: true },                         // la fija el servidor
      ...autodates,
    ],
    indexes: [
      "CREATE INDEX `idx_despachos_lote` ON `despachos` (`lote`)",
      "CREATE INDEX `idx_despachos_punto_venta` ON `despachos` (`punto_venta`)",
    ],
  }))

  // ---------- pagos (no se editan ni se borran) ----------
  app.save(new Collection({
    type: "base",
    name: "pagos",
    listRule: "", viewRule: "", createRule: "", updateRule: null, deleteRule: null,
    fields: [
      { type: "relation", name: "productor", required: true, maxSelect: 1, collectionId: id("productores"), cascadeDelete: false },
      { type: "number", name: "importe", required: true, min: 0 },
      { type: "date", name: "fecha", required: true },                         // la fija el servidor
      { type: "text", name: "concepto", max: 200 },
      { type: "text", name: "referencia", max: 100 },
      ...autodates,
    ],
    indexes: [
      "CREATE INDEX `idx_pagos_productor` ON `pagos` (`productor`)",
    ],
  }))
}, (app) => {
  for (const nombre of ["pagos", "despachos", "eventos", "lotes", "puntos_venta", "productos", "productores"]) {
    try { app.delete(app.findCollectionByNameOrId(nombre)) } catch (_) {}
  }
})
