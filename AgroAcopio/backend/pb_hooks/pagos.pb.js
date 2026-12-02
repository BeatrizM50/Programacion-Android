/// <reference path="../pb_data/types.d.ts" />
// Pagos: nunca superan el saldo pendiente del productor (garantía 5); no se editan ni se borran.

onRecordCreateRequest((e) => {
  const u = require(`${__hooks}/lib/utils.js`)
  const r = e.record

  const productor = u.buscar(e.app, "productores", r.getString("productor"), "El productor indicado no existe.")
  const importe = u.r2(r.getFloat("importe"))
  if (!(importe > 0)) throw new BadRequestError("El importe del pago debe ser mayor que cero.")

  const cuenta = u.cuentaProductor(e.app, productor.id)
  if (importe > cuenta.saldo) {
    throw new BadRequestError(`El pago (${importe}) supera el saldo pendiente del productor (${cuenta.saldo}).`)
  }

  // La fecha la indica el personal en el panel web (el PDF la pide en el formulario).
  // Se conserva el día elegido, sin permitir fechas futuras. Si no llega, se usa ahora.
  let fecha = u.ahora()
  const fechaIndicada = u.dia(r.getString("fecha"))
  if (fechaIndicada) {
    if (fechaIndicada > u.hoy()) throw new BadRequestError("La fecha del pago no puede ser futura.")
    fecha = `${fechaIndicada} 12:00:00.000Z`
  }

  r.set("importe", importe)
  r.set("fecha", fecha)
  try {
    e.next()
  } catch (err) {
    // Red de seguridad atómica: dos pagos simultáneos que juntos superarían el saldo.
    if (String(err).includes("SALDO_INSUFICIENTE")) {
      throw new BadRequestError("El pago supera el saldo pendiente: otro pago simultáneo ya lo redujo.")
    }
    throw err
  }
}, "pagos")

onRecordUpdateRequest((e) => {
  throw new ForbiddenError("Los pagos no se pueden editar.")
}, "pagos")

onRecordDeleteRequest((e) => {
  throw new ForbiddenError("Los pagos no se pueden borrar.")
}, "pagos")
