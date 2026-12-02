/// <reference path="../pb_data/types.d.ts" />
// Productos (precio vigente por kilo y vida útil) y puntos de venta.
// No se puede borrar un producto con lotes ni un punto de venta con despachos.

onRecordCreateRequest((e) => {
  require(`${__hooks}/lib/utils.js`).validarProducto(e.record)
  e.next()
}, "productos")

// Cambiar el precio del producto NO altera los lotes ya aceptados (el precio se copia al aceptar).
onRecordUpdateRequest((e) => {
  require(`${__hooks}/lib/utils.js`).validarProducto(e.record)
  e.next()
}, "productos")

onRecordDeleteRequest((e) => {
  const u = require(`${__hooks}/lib/utils.js`)
  if (u.contar(e.app, "lotes", "producto", e.record.id) > 0) {
    throw new BadRequestError("No se puede borrar un producto que tiene lotes asociados.")
  }
  e.next()
}, "productos")

onRecordDeleteRequest((e) => {
  const u = require(`${__hooks}/lib/utils.js`)
  if (u.contar(e.app, "despachos", "punto_venta", e.record.id) > 0) {
    throw new BadRequestError("No se puede borrar un punto de venta que tiene despachos asociados.")
  }
  e.next()
}, "puntos_venta")
