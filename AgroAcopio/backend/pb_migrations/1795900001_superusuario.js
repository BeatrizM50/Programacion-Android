/// <reference path="../pb_data/types.d.ts" />
// Crea (o actualiza) el superusuario del panel de PocketBase (/_/).
// Las credenciales pueden cambiarse con las variables de entorno
// AGRO_ADMIN_EMAIL y AGRO_ADMIN_PASSWORD antes del primer arranque.
migrate((app) => {
  const email = $os.getenv("AGRO_ADMIN_EMAIL") || "admin@agroacopio.com"
  const password = $os.getenv("AGRO_ADMIN_PASSWORD") || "AgroAcopio2026!"

  const superusers = app.findCollectionByNameOrId("_superusers")
  let record
  try {
    record = app.findAuthRecordByEmail("_superusers", email)
  } catch (_) {
    record = new Record(superusers)
  }
  record.set("email", email)
  record.set("password", password)
  app.save(record)
}, (app) => {
  const email = $os.getenv("AGRO_ADMIN_EMAIL") || "admin@agroacopio.com"
  try {
    const record = app.findAuthRecordByEmail("_superusers", email)
    app.delete(record)
  } catch (_) {}
})
