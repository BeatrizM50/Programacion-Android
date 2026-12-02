/// <reference path="../pb_data/types.d.ts" />
// Red de seguridad a nivel de base de datos (SQLite). Los hooks de pb_hooks dan mensajes
// claros; estos triggers garantizan atomicidad aunque dos peticiones lleguen a la vez
// o alguien se salte la API: SQLite serializa las escrituras y el trigger lee dentro
// de la misma sentencia de escritura.
migrate((app) => {
  const ejecutar = (sql) => app.db().newQuery(sql).execute()

  // --- Garantía 3: existencias (nunca despachar más de lo que tiene el lote) ---
  ejecutar(`
    CREATE TRIGGER trg_despachos_existencia BEFORE INSERT ON despachos
    BEGIN
      SELECT RAISE(ABORT, 'CANTIDAD_INVALIDA') WHERE NEW.cantidad <= 0;
      SELECT RAISE(ABORT, 'EXISTENCIA_INSUFICIENTE')
      WHERE ROUND(NEW.cantidad, 3) > ROUND(
        COALESCE((SELECT l.peso_bruto - l.peso_recipiente FROM lotes l
                  WHERE l.id = NEW.lote AND l.estado = 'aceptado'), 0)
        - COALESCE((SELECT SUM(d.cantidad) FROM despachos d WHERE d.lote = NEW.lote), 0), 3);
    END`)

  // --- Garantía 5: pagos (nunca superar el saldo pendiente del productor) ---
  ejecutar(`
    CREATE TRIGGER trg_pagos_saldo BEFORE INSERT ON pagos
    BEGIN
      SELECT RAISE(ABORT, 'IMPORTE_INVALIDO') WHERE NEW.importe <= 0;
      SELECT RAISE(ABORT, 'SALDO_INSUFICIENTE')
      WHERE ROUND(NEW.importe, 2) > ROUND(
        ROUND(COALESCE((SELECT SUM((l.peso_bruto - l.peso_recipiente) * l.precio_kg *
                CASE l.calidad WHEN 'A' THEN 1.0 WHEN 'B' THEN 0.7 WHEN 'C' THEN 0.4 ELSE 0 END)
              FROM lotes l WHERE l.productor = NEW.productor AND l.estado = 'aceptado'), 0), 2)
        - ROUND(COALESCE((SELECT SUM(p.importe) FROM pagos p WHERE p.productor = NEW.productor), 0), 2), 2);
    END`)

  // --- Garantía 1: orden del proceso (transiciones permitidas, y ninguna más) ---
  ejecutar(`
    CREATE TRIGGER trg_lotes_transicion BEFORE UPDATE ON lotes
    WHEN OLD.estado <> NEW.estado
    BEGIN
      SELECT RAISE(ABORT, 'TRANSICION_NO_PERMITIDA')
      WHERE NOT (
        (OLD.estado = 'anunciado'  AND NEW.estado IN ('recibido', 'cancelado')) OR
        (OLD.estado = 'recibido'   AND NEW.estado = 'en_control') OR
        (OLD.estado = 'en_control' AND NEW.estado IN ('aceptado', 'rechazado'))
      );
    END`)

  // --- Garantía 6: valores congelados ---
  ejecutar(`
    CREATE TRIGGER trg_lotes_congelados BEFORE UPDATE ON lotes
    BEGIN
      SELECT RAISE(ABORT, 'VALORES_CONGELADOS')
      WHERE OLD.estado <> 'anunciado'
        AND (OLD.peso_bruto <> NEW.peso_bruto OR OLD.peso_recipiente <> NEW.peso_recipiente);
      SELECT RAISE(ABORT, 'VALORES_CONGELADOS')
      WHERE OLD.estado IN ('aceptado', 'rechazado', 'cancelado')
        AND (OLD.calidad <> NEW.calidad OR OLD.precio_kg <> NEW.precio_kg
             OR OLD.motivo_rechazo <> NEW.motivo_rechazo OR OLD.fecha_recepcion <> NEW.fecha_recepcion);
    END`)

  // --- Garantía 7: códigos inmutables ---
  ejecutar(`
    CREATE TRIGGER trg_lotes_codigo BEFORE UPDATE ON lotes
    WHEN OLD.codigo <> NEW.codigo
    BEGIN SELECT RAISE(ABORT, 'CODIGO_INMUTABLE'); END`)
  ejecutar(`
    CREATE TRIGGER trg_productores_codigo BEFORE UPDATE ON productores
    WHEN OLD.codigo <> NEW.codigo
    BEGIN SELECT RAISE(ABORT, 'CODIGO_INMUTABLE'); END`)

  // --- Garantías 2 y 5 / regla "no se borran": historial inmutable ---
  for (const tabla of ["eventos", "despachos", "pagos", "lotes"]) {
    ejecutar(`CREATE TRIGGER trg_${tabla}_no_borrar BEFORE DELETE ON ${tabla}
              BEGIN SELECT RAISE(ABORT, 'HISTORIAL_INMUTABLE'); END`)
  }
  for (const tabla of ["eventos", "despachos", "pagos"]) {
    ejecutar(`CREATE TRIGGER trg_${tabla}_no_editar BEFORE UPDATE ON ${tabla}
              BEGIN SELECT RAISE(ABORT, 'HISTORIAL_INMUTABLE'); END`)
  }
}, (app) => {
  const triggers = [
    "trg_despachos_existencia", "trg_pagos_saldo", "trg_lotes_transicion", "trg_lotes_congelados",
    "trg_lotes_codigo", "trg_productores_codigo",
    "trg_eventos_no_borrar", "trg_despachos_no_borrar", "trg_pagos_no_borrar", "trg_lotes_no_borrar",
    "trg_eventos_no_editar", "trg_despachos_no_editar", "trg_pagos_no_editar",
  ]
  for (const t of triggers) app.db().newQuery(`DROP TRIGGER IF EXISTS ${t}`).execute()
})
