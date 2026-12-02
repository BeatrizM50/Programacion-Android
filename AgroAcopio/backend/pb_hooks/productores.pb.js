/// <reference path="../pb_data/types.d.ts" />
// Productores: el código (PRO-0001) lo genera el servidor; teléfono único de 8 dígitos;
// no se puede borrar un productor con lotes o pagos asociados.

onRecordCreateRequest((e) => {
  const u = require(`${__hooks}/lib/utils.js`)
  if (e.record.getString("codigo")) {
    throw new BadRequestError("El código de productor lo genera el servidor y no puede fijarse.")
  }
  u.validarProductor(e.record)
  e.record.set("codigo", u.proximoCodigo(e.app, "productores", "PRO"))
  e.next()
}, "productores")

onRecordUpdateRequest((e) => {
  const u = require(`${__hooks}/lib/utils.js`)
  if (e.record.getString("codigo") !== e.record.original().getString("codigo")) {
    throw new BadRequestError("El código de productor no se puede cambiar.")
  }
  u.validarProductor(e.record)
  e.next()
}, "productores")

onRecordDeleteRequest((e) => {
  const u = require(`${__hooks}/lib/utils.js`)
  if (u.contar(e.app, "lotes", "productor", e.record.id) > 0 || u.contar(e.app, "pagos", "productor", e.record.id) > 0) {
    throw new BadRequestError("No se puede borrar un productor que tiene lotes o pagos asociados.")
  }
  e.next()
}, "productores")
