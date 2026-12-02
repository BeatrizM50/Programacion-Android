/// <reference path="../pb_data/types.d.ts" />
// Garantía 2: nadie crea, edita ni borra eventos a través de la API (ni siquiera un
// superusuario). Solo los escribe el propio servidor (utils.registrarEvento).
// Nota: cada callback corre aislado, por eso el mensaje se escribe dentro de cada uno.

onRecordCreateRequest((e) => {
  throw new ForbiddenError("El historial lo escribe únicamente el servidor: los eventos no se pueden crear por la API.")
}, "eventos")

onRecordUpdateRequest((e) => {
  throw new ForbiddenError("El historial es inmutable: los eventos no se pueden editar.")
}, "eventos")

onRecordDeleteRequest((e) => {
  throw new ForbiddenError("El historial es inmutable: los eventos no se pueden borrar.")
}, "eventos")
