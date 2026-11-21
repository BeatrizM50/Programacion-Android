import 'package:drift/drift.dart';

import '../../core/combinar_streams.dart';
import '../../domain/estado_orden.dart';
import '../../domain/tipo_equipo.dart';
import '../database/app_database.dart';
import '../modelos/consultas.dart';

/// Errores de negocio que la interfaz muestra al técnico tal cual.
sealed class ErrorTaller implements Exception {
  const ErrorTaller(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

class ReglaTallerException extends ErrorTaller {
  const ReglaTallerException(super.mensaje);
}

class StockInsuficienteException extends ErrorTaller {
  const StockInsuficienteException(super.mensaje);
}

/// Capa de acceso a datos + reglas del taller.
///
/// Las pantallas nunca hablan con Drift directamente: pasan por los ViewModels
/// y estos por este repositorio.
class TallerRepositorio {
  TallerRepositorio(this._db);

  final AppDatabase _db;

  static const List<String> _estadosAbiertos = [
    'recibida',
    'enReparacion',
    'lista',
  ];

  // ---------------------------------------------------------------------------
  // Consultas reactivas
  // ---------------------------------------------------------------------------

  Stream<List<OrdenResumen>> watchOrdenes({
    EstadoOrden? estado,
    int? equipoId,
    int? clienteId,
  }) {
    final consulta = _consultaOrdenes();
    if (estado != null) {
      consulta.where(_db.ordenes.estado.equals(estado.name));
    }
    if (equipoId != null) {
      consulta.where(_db.ordenes.equipoId.equals(equipoId));
    }
    if (clienteId != null) {
      consulta.where(_db.equipos.clienteId.equals(clienteId));
    }
    consulta.orderBy([OrderingTerm.desc(_db.ordenes.fechaRecepcion)]);

    return consulta.watch().map(
      (filas) => filas.map(_resumenDeFila).toList(growable: false),
    );
  }

  Stream<OrdenResumen?> watchOrden(int ordenId) {
    final consulta = _consultaOrdenes()
      ..where(_db.ordenes.id.equals(ordenId));
    return consulta.watchSingleOrNull().map(
      (fila) => fila == null ? null : _resumenDeFila(fila),
    );
  }

  Stream<List<Trabajo>> watchTrabajos(int ordenId) {
    final consulta = _db.select(_db.trabajos)
      ..where((trabajo) => trabajo.ordenId.equals(ordenId))
      ..orderBy([(trabajo) => OrderingTerm.asc(trabajo.fecha)]);
    return consulta.watch();
  }

  Stream<List<RepuestoUsadoDetalle>> watchRepuestosDeOrden(int ordenId) {
    final consulta = _db.select(_db.repuestosUsados).join([
      innerJoin(
        _db.repuestos,
        _db.repuestos.id.equalsExp(_db.repuestosUsados.repuestoId),
      ),
    ])..where(_db.repuestosUsados.ordenId.equals(ordenId));

    return consulta.watch().map(
      (filas) => filas
          .map(
            (fila) => RepuestoUsadoDetalle(
              uso: fila.readTable(_db.repuestosUsados),
              repuesto: fila.readTable(_db.repuestos),
            ),
          )
          .toList(growable: false),
    );
  }

  Stream<DetalleOrden?> watchDetalleOrden(int ordenId) {
    return combinar3(
      watchOrden(ordenId),
      watchTrabajos(ordenId),
      watchRepuestosDeOrden(ordenId),
      (resumen, trabajos, repuestos) {
        if (resumen == null) return null;
        return DetalleOrden(
          resumen: resumen,
          trabajos: trabajos,
          repuestos: repuestos,
        );
      },
    );
  }

  Stream<List<EquipoConCliente>> watchEquipos({String busqueda = ''}) {
    final conteo = _db.ordenes.id.count();
    final consulta = _db.select(_db.equipos).join([
      innerJoin(_db.clientes, _db.clientes.id.equalsExp(_db.equipos.clienteId)),
      leftOuterJoin(
        _db.ordenes,
        _db.ordenes.equipoId.equalsExp(_db.equipos.id),
      ),
    ])..addColumns([conteo]);

    consulta.groupBy([_db.equipos.id]);

    final texto = busqueda.trim();
    if (texto.isNotEmpty) {
      final patron = '%$texto%';
      consulta.where(
        _db.equipos.marca.like(patron) |
            _db.equipos.modelo.like(patron) |
            _db.equipos.numeroSerie.like(patron) |
            _db.clientes.nombre.like(patron) |
            _db.clientes.telefono.like(patron),
      );
    }

    consulta.orderBy([
      OrderingTerm.asc(_db.equipos.marca),
      OrderingTerm.asc(_db.equipos.modelo),
    ]);

    return consulta.watch().map(
      (filas) => filas
          .map(
            (fila) => EquipoConCliente(
              equipo: fila.readTable(_db.equipos),
              cliente: fila.readTable(_db.clientes),
              cantidadOrdenes: fila.read(conteo) ?? 0,
            ),
          )
          .toList(growable: false),
    );
  }

  Stream<EquipoDetalle?> watchEquipo(int equipoId) {
    final equipo = (_db.select(_db.equipos).join([
      innerJoin(_db.clientes, _db.clientes.id.equalsExp(_db.equipos.clienteId)),
    ])..where(_db.equipos.id.equals(equipoId))).watchSingleOrNull().map(
      (fila) => fila == null
          ? null
          : (
              equipo: fila.readTable(_db.equipos),
              cliente: fila.readTable(_db.clientes),
            ),
    );

    return combinar2(equipo, watchOrdenes(equipoId: equipoId), (datos, ordenes) {
      if (datos == null) return null;
      return EquipoDetalle(
        equipo: datos.equipo,
        cliente: datos.cliente,
        ordenes: ordenes,
      );
    });
  }

  Stream<HistorialCliente?> watchHistorialCliente(int clienteId) {
    final cliente = (_db.select(_db.clientes)
          ..where((c) => c.id.equals(clienteId)))
        .watchSingleOrNull();
    final equipos =
        (_db.select(_db.equipos)
              ..where((e) => e.clienteId.equals(clienteId))
              ..orderBy([(e) => OrderingTerm.asc(e.marca)]))
            .watch();
    final ordenes = watchOrdenes(clienteId: clienteId);

    return combinar3(cliente, equipos, ordenes, (cliente, equipos, ordenes) {
      if (cliente == null) return null;
      return HistorialCliente(
        cliente: cliente,
        equipos: equipos,
        ordenes: ordenes,
      );
    });
  }

  Stream<List<Repuesto>> watchRepuestos() {
    final consulta = _db.select(_db.repuestos)
      ..orderBy([(repuesto) => OrderingTerm.asc(repuesto.nombre)]);
    return consulta.watch();
  }

  Stream<List<Repuesto>> watchRepuestosPorAgotarse() {
    final consulta = _db.select(_db.repuestos)
      ..where(
        (repuesto) =>
            repuesto.existencias.isSmallerOrEqual(repuesto.stockMinimo),
      )
      ..orderBy([(repuesto) => OrderingTerm.asc(repuesto.existencias)]);
    return consulta.watch();
  }

  Stream<List<Tecnico>> watchTecnicos({bool soloActivos = false}) {
    final consulta = _db.select(_db.tecnicos);
    if (soloActivos) {
      consulta.where((tecnico) => tecnico.activo.equals(true));
    }
    consulta.orderBy([(tecnico) => OrderingTerm.asc(tecnico.nombre)]);
    return consulta.watch();
  }

  Stream<ResumenReportes> watchResumenReportes() {
    return combinar4(
      _watchConteosPorEstado(),
      _watchCargaTecnicos(),
      watchRepuestosPorAgotarse(),
      watchRepuestos(),
      (conteos, carga, porAgotarse, repuestos) => ResumenReportes(
        ordenesPorEstado: conteos,
        cargaPorTecnico: carga.tecnicos,
        ordenesSinAsignar: carga.sinAsignar,
        repuestosPorAgotarse: porAgotarse,
        valorInventario: repuestos.fold(
          0,
          (total, repuesto) =>
              total + repuesto.existencias * repuesto.precio,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Órdenes
  // ---------------------------------------------------------------------------

  /// Registra una visita nueva creando (o reutilizando) el cliente y el equipo.
  Future<int> registrarOrdenNueva({
    required String nombreCliente,
    required String telefono,
    required TipoEquipo tipo,
    required String marca,
    required String modelo,
    required String numeroSerie,
    required String fallaReportada,
  }) {
    return _db.transaction(() async {
      final serie = numeroSerie.trim();
      final equipoExistente =
          await (_db.select(_db.equipos)
                ..where((equipo) => equipo.numeroSerie.equals(serie)))
              .getSingleOrNull();
      if (equipoExistente != null) {
        throw ReglaTallerException(
          'Ya existe un equipo con el número de serie "$serie". '
          'Registra la visita sobre el equipo existente.',
        );
      }

      final clienteId = await _buscarOCrearCliente(
        nombreCliente,
        telefono,
      );

      final equipoId = await _db
          .into(_db.equipos)
          .insert(
            EquiposCompanion.insert(
              tipo: Value(tipo.name),
              marca: marca.trim(),
              modelo: modelo.trim(),
              numeroSerie: serie,
              clienteId: clienteId,
            ),
          );

      return _db
          .into(_db.ordenes)
          .insert(
            OrdenesCompanion.insert(
              equipoId: equipoId,
              fallaReportada: fallaReportada.trim(),
            ),
          );
    });
  }

  /// Registra una nueva visita para un equipo que ya existe en el taller.
  Future<int> registrarOrdenEquipoExistente({
    required int equipoId,
    required String fallaReportada,
  }) async {
    final equipo = await (_db.select(_db.equipos)
          ..where((equipo) => equipo.id.equals(equipoId)))
        .getSingleOrNull();
    if (equipo == null) {
      throw const ReglaTallerException('El equipo seleccionado no existe.');
    }

    return _db
        .into(_db.ordenes)
        .insert(
          OrdenesCompanion.insert(
            equipoId: equipoId,
            fallaReportada: fallaReportada.trim(),
          ),
        );
  }

  /// El técnico toma la orden: queda como responsable y pasa a "En reparación".
  Future<void> tomarOrden({
    required int ordenId,
    required int tecnicoId,
  }) {
    return _db.transaction(() async {
      final orden = await _obtenerOrden(ordenId);
      final estado = EstadoOrden.desdeNombre(orden.estado);

      if (estado != EstadoOrden.recibida) {
        throw ReglaTallerException(
          'Solo se pueden tomar órdenes recibidas. Esta orden está '
          '"${estado.etiqueta}".',
        );
      }
      if (orden.tecnicoId != null) {
        final nombre = await _nombreTecnico(orden.tecnicoId!);
        throw ReglaTallerException('La orden ya está tomada por $nombre.');
      }

      await _actualizarOrden(
        ordenId,
        OrdenesCompanion(
          tecnicoId: Value(tecnicoId),
          estado: Value(EstadoOrden.enReparacion.name),
        ),
      );
    });
  }

  Future<void> cambiarEstado({
    required int ordenId,
    required EstadoOrden nuevoEstado,
  }) {
    return _db.transaction(() async {
      final orden = await _obtenerOrden(ordenId);
      final actual = EstadoOrden.desdeNombre(orden.estado);

      if (nuevoEstado == EstadoOrden.enReparacion &&
          actual == EstadoOrden.recibida) {
        throw const ReglaTallerException(
          'Usa "Tomar orden" para iniciar la reparación y asignar un técnico.',
        );
      }
      if (!actual.transicionesPermitidas.contains(nuevoEstado)) {
        throw ReglaTallerException(
          'No se puede pasar de "${actual.etiqueta}" a '
          '"${nuevoEstado.etiqueta}".',
        );
      }
      if (nuevoEstado == EstadoOrden.entregada && orden.tecnicoId == null) {
        throw const ReglaTallerException(
          'La orden necesita un técnico responsable antes de entregarse.',
        );
      }

      await _actualizarOrden(
        ordenId,
        OrdenesCompanion(
          estado: Value(nuevoEstado.name),
          fechaEntrega: Value(
            nuevoEstado == EstadoOrden.entregada ? DateTime.now() : null,
          ),
        ),
      );
    });
  }

  Future<void> actualizarDiagnostico({
    required int ordenId,
    required String diagnostico,
  }) async {
    await _obtenerOrden(ordenId);
    await _actualizarOrden(
      ordenId,
      OrdenesCompanion(diagnostico: Value(diagnostico.trim())),
    );
  }

  // ---------------------------------------------------------------------------
  // Trabajos (mano de obra)
  // ---------------------------------------------------------------------------

  Future<void> agregarTrabajo({
    required int ordenId,
    required String descripcion,
    required double costoManoObra,
  }) {
    return _db.transaction(() async {
      final orden = await _obtenerOrden(ordenId);
      _validarOrdenEditable(orden);

      final texto = descripcion.trim();
      if (texto.isEmpty) {
        throw const ReglaTallerException('Describe el trabajo realizado.');
      }
      if (costoManoObra < 0) {
        throw const ReglaTallerException('El costo no puede ser negativo.');
      }

      await _db
          .into(_db.trabajos)
          .insert(
            TrabajosCompanion.insert(
              ordenId: ordenId,
              descripcion: texto,
              costoManoObra: costoManoObra,
            ),
          );

      await _actualizarOrden(
        ordenId,
        OrdenesCompanion(
          costoManoObra: Value(orden.costoManoObra + costoManoObra),
        ),
      );
    });
  }

  Future<void> eliminarTrabajo(int trabajoId) {
    return _db.transaction(() async {
      final trabajo = await (_db.select(_db.trabajos)
            ..where((trabajo) => trabajo.id.equals(trabajoId)))
          .getSingleOrNull();
      if (trabajo == null) {
        throw const ReglaTallerException('El trabajo ya no existe.');
      }

      final orden = await _obtenerOrden(trabajo.ordenId);
      _validarOrdenEditable(orden);

      await (_db.delete(_db.trabajos)
            ..where((trabajo) => trabajo.id.equals(trabajoId)))
          .go();
      await _actualizarOrden(
        orden.id,
        OrdenesCompanion(
          costoManoObra: Value(
            (orden.costoManoObra - trabajo.costoManoObra).clamp(0, double.infinity),
          ),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Repuestos de una orden e inventario
  // ---------------------------------------------------------------------------

  /// Descuenta existencias y registra el repuesto usado en la orden.
  Future<void> agregarRepuesto({
    required int ordenId,
    required int repuestoId,
    required int cantidad,
  }) {
    return _db.transaction(() async {
      final orden = await _obtenerOrden(ordenId);
      _validarOrdenEditable(orden);

      if (cantidad <= 0) {
        throw const ReglaTallerException(
          'La cantidad debe ser mayor que cero.',
        );
      }

      final repuesto = await (_db.select(_db.repuestos)
            ..where((repuesto) => repuesto.id.equals(repuestoId)))
          .getSingleOrNull();
      if (repuesto == null) {
        throw const ReglaTallerException('El repuesto no existe.');
      }
      if (repuesto.existencias < cantidad) {
        throw StockInsuficienteException(
          'Solo quedan ${repuesto.existencias} unidades de '
          '"${repuesto.nombre}".',
        );
      }

      await (_db.update(_db.repuestos)
            ..where((repuesto) => repuesto.id.equals(repuestoId)))
          .write(
            RepuestosCompanion(
              existencias: Value(repuesto.existencias - cantidad),
            ),
          );

      await _db
          .into(_db.repuestosUsados)
          .insert(
            RepuestosUsadosCompanion.insert(
              ordenId: ordenId,
              repuestoId: repuestoId,
              cantidad: cantidad,
              precioUnitario: repuesto.precio,
            ),
          );

      await _actualizarOrden(
        ordenId,
        OrdenesCompanion(
          costoRepuestos: Value(
            orden.costoRepuestos + cantidad * repuesto.precio,
          ),
        ),
      );
    });
  }

  /// Quita un repuesto de la orden y devuelve las unidades al almacén.
  Future<void> eliminarRepuestoUsado(int repuestoUsadoId) {
    return _db.transaction(() async {
      final uso = await (_db.select(_db.repuestosUsados)
            ..where((uso) => uso.id.equals(repuestoUsadoId)))
          .getSingleOrNull();
      if (uso == null) {
        throw const ReglaTallerException(
          'El repuesto ya no está asociado a la orden.',
        );
      }

      final orden = await _obtenerOrden(uso.ordenId);
      _validarOrdenEditable(orden);

      final repuesto = await (_db.select(_db.repuestos)
            ..where((repuesto) => repuesto.id.equals(uso.repuestoId)))
          .getSingleOrNull();
      if (repuesto != null) {
        await (_db.update(_db.repuestos)
              ..where((repuesto) => repuesto.id.equals(uso.repuestoId)))
            .write(
              RepuestosCompanion(
                existencias: Value(repuesto.existencias + uso.cantidad),
              ),
            );
      }

      await (_db.delete(_db.repuestosUsados)
            ..where((registro) => registro.id.equals(repuestoUsadoId)))
          .go();

      await _actualizarOrden(
        orden.id,
        OrdenesCompanion(
          costoRepuestos: Value(
            (orden.costoRepuestos - uso.cantidad * uso.precioUnitario).clamp(
              0,
              double.infinity,
            ),
          ),
        ),
      );
    });
  }

  Future<int> guardarRepuesto({
    int? id,
    required String nombre,
    required String codigo,
    required double precio,
    required int existencias,
    required int stockMinimo,
  }) {
    return _db.transaction(() async {
      final textoNombre = nombre.trim();
      final textoCodigo = codigo.trim().toUpperCase();

      if (textoNombre.isEmpty || textoCodigo.isEmpty) {
        throw const ReglaTallerException(
          'El nombre y el código del repuesto son obligatorios.',
        );
      }
      if (precio < 0) {
        throw const ReglaTallerException('El precio no puede ser negativo.');
      }
      if (existencias < 0) {
        throw const ReglaTallerException(
          'Las existencias no pueden ser negativas.',
        );
      }
      if (stockMinimo < 0) {
        throw const ReglaTallerException(
          'El stock mínimo no puede ser negativo.',
        );
      }

      final mismoCodigo =
          await (_db.select(_db.repuestos)
                ..where((repuesto) => repuesto.codigo.equals(textoCodigo)))
              .getSingleOrNull();
      if (mismoCodigo != null && mismoCodigo.id != id) {
        throw ReglaTallerException(
          'Ya existe un repuesto con el código "$textoCodigo".',
        );
      }

      if (id == null) {
        return _db
            .into(_db.repuestos)
            .insert(
              RepuestosCompanion.insert(
                nombre: textoNombre,
                codigo: textoCodigo,
                precio: precio,
                existencias: existencias,
                stockMinimo: Value(stockMinimo),
              ),
            );
      }

      await (_db.update(_db.repuestos)..where((repuesto) => repuesto.id.equals(id)))
          .write(
            RepuestosCompanion(
              nombre: Value(textoNombre),
              codigo: Value(textoCodigo),
              precio: Value(precio),
              existencias: Value(existencias),
              stockMinimo: Value(stockMinimo),
            ),
          );
      return id;
    });
  }

  /// Suma (o resta) unidades al stock, por ejemplo al recibir una compra.
  Future<void> ajustarExistencias({
    required int repuestoId,
    required int delta,
  }) async {
    await _db.transaction(() async {
      final repuesto = await (_db.select(_db.repuestos)
            ..where((repuesto) => repuesto.id.equals(repuestoId)))
          .getSingleOrNull();
      if (repuesto == null) {
        throw const ReglaTallerException('El repuesto no existe.');
      }
      final nuevas = (repuesto.existencias + delta).clamp(0, 1 << 30);
      await (_db.update(_db.repuestos)
            ..where((repuesto) => repuesto.id.equals(repuestoId)))
          .write(RepuestosCompanion(existencias: Value(nuevas)));
    });
  }

  // ---------------------------------------------------------------------------
  // Técnicos
  // ---------------------------------------------------------------------------

  Future<int> crearTecnico(String nombre) async {
    final texto = nombre.trim();
    if (texto.isEmpty) {
      throw const ReglaTallerException('Escribe el nombre del técnico.');
    }
    return _db
        .into(_db.tecnicos)
        .insert(TecnicosCompanion.insert(nombre: texto));
  }

  Future<void> cambiarActivoTecnico({
    required int tecnicoId,
    required bool activo,
  }) async {
    await (_db.update(_db.tecnicos)
          ..where((tecnico) => tecnico.id.equals(tecnicoId)))
        .write(TecnicosCompanion(activo: Value(activo)));
  }

  // ---------------------------------------------------------------------------
  // Internos
  // ---------------------------------------------------------------------------

  JoinedSelectStatement<HasResultSet, dynamic> _consultaOrdenes() {
    return _db.select(_db.ordenes).join([
      innerJoin(_db.equipos, _db.equipos.id.equalsExp(_db.ordenes.equipoId)),
      innerJoin(_db.clientes, _db.clientes.id.equalsExp(_db.equipos.clienteId)),
      leftOuterJoin(
        _db.tecnicos,
        _db.tecnicos.id.equalsExp(_db.ordenes.tecnicoId),
      ),
    ]);
  }

  OrdenResumen _resumenDeFila(TypedResult fila) {
    return OrdenResumen(
      orden: fila.readTable(_db.ordenes),
      equipo: fila.readTable(_db.equipos),
      cliente: fila.readTable(_db.clientes),
      tecnico: fila.readTableOrNull(_db.tecnicos),
    );
  }

  Future<int> _buscarOCrearCliente(String nombre, String telefono) async {
    final texto = nombre.trim();
    final tel = telefono.trim();
    if (texto.isEmpty || tel.isEmpty) {
      throw const ReglaTallerException(
        'El nombre y el teléfono del dueño son obligatorios.',
      );
    }

    final existente = await (_db.select(_db.clientes)
          ..where((cliente) => cliente.telefono.equals(tel)))
        .getSingleOrNull();
    if (existente != null) {
      return existente.id;
    }

    return _db
        .into(_db.clientes)
        .insert(ClientesCompanion.insert(nombre: texto, telefono: tel));
  }

  Future<Orden> _obtenerOrden(int ordenId) async {
    final orden = await (_db.select(_db.ordenes)
          ..where((orden) => orden.id.equals(ordenId)))
        .getSingleOrNull();
    if (orden == null) {
      throw const ReglaTallerException('La orden no existe.');
    }
    return orden;
  }

  Future<String> _nombreTecnico(int tecnicoId) async {
    final tecnico = await (_db.select(_db.tecnicos)
          ..where((tecnico) => tecnico.id.equals(tecnicoId)))
        .getSingleOrNull();
    return tecnico?.nombre ?? 'otro técnico';
  }

  void _validarOrdenEditable(Orden orden) {
    final estado = EstadoOrden.desdeNombre(orden.estado);
    if (!estado.estaAbierta) {
      throw ReglaTallerException(
        'No se puede modificar una orden "${estado.etiqueta}".',
      );
    }
  }

  Future<void> _actualizarOrden(
    int ordenId,
    OrdenesCompanion cambios,
  ) async {
    await (_db.update(_db.ordenes)
          ..where((orden) => orden.id.equals(ordenId)))
        .write(
          cambios.copyWith(fechaActualizacion: Value(DateTime.now())),
        );
  }

  /// Conteo de órdenes por estado (siempre incluye todos los estados).
  Stream<Map<EstadoOrden, int>> _watchConteosPorEstado() {
    final conteo = _db.ordenes.id.count();
    final consulta = _db.selectOnly(_db.ordenes)
      ..addColumns([_db.ordenes.estado, conteo])
      ..groupBy([_db.ordenes.estado]);

    return consulta.watch().map((filas) {
      final resultado = {
        for (final estado in EstadoOrden.values) estado: 0,
      };
      for (final fila in filas) {
        final nombre = fila.read(_db.ordenes.estado);
        if (nombre == null) continue;
        resultado[EstadoOrden.desdeNombre(nombre)] = fila.read(conteo) ?? 0;
      }
      return resultado;
    });
  }

  Stream<({List<CargaTecnico> tecnicos, int sinAsignar})>
  _watchCargaTecnicos() {
    final conteo = _db.ordenes.id.count();
    final sumaManoObra = _db.ordenes.costoManoObra.sum();
    final sumaRepuestos = _db.ordenes.costoRepuestos.sum();

    final consulta = _db.selectOnly(_db.ordenes)
      ..addColumns([
        _db.ordenes.tecnicoId,
        conteo,
        sumaManoObra,
        sumaRepuestos,
      ])
      ..where(_db.ordenes.estado.isIn(_estadosAbiertos))
      ..groupBy([_db.ordenes.tecnicoId]);

    final cargas = consulta.watch().map((filas) {
      final porTecnico = <int, ({int ordenes, double total})>{};
      var sinAsignar = 0;

      for (final fila in filas) {
        final tecnicoId = fila.read(_db.ordenes.tecnicoId);
        final ordenes = fila.read(conteo) ?? 0;
        final total =
            (fila.read(sumaManoObra) ?? 0) + (fila.read(sumaRepuestos) ?? 0);

        if (tecnicoId == null) {
          sinAsignar += ordenes;
        } else {
          porTecnico[tecnicoId] = (ordenes: ordenes, total: total);
        }
      }

      return (porTecnico: porTecnico, sinAsignar: sinAsignar);
    });

    return combinar2(watchTecnicos(), cargas, (tecnicos, crudo) {
      final lista = tecnicos
          .where((tecnico) => tecnico.activo)
          .map(
            (tecnico) => CargaTecnico(
              tecnico: tecnico,
              ordenesAbiertas: crudo.porTecnico[tecnico.id]?.ordenes ?? 0,
              totalPendiente: crudo.porTecnico[tecnico.id]?.total ?? 0,
            ),
          )
          .toList(growable: false);
      return (tecnicos: lista, sinAsignar: crudo.sinAsignar);
    });
  }
}
