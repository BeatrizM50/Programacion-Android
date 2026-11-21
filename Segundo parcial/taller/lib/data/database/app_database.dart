import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

part 'app_database.g.dart';

/// Técnicos del taller. No hay autenticación: la app solo registra quién es el
/// responsable de cada orden.
@DataClassName('Tecnico')
class Tecnicos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().withLength(min: 1, max: 80)();
  BoolColumn get activo => boolean().withDefault(const Constant(true))();
}

@DataClassName('Cliente')
class Clientes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().withLength(min: 1, max: 120)();
  TextColumn get telefono => text().withLength(min: 1, max: 40)();
  DateTimeColumn get creadoEn => dateTime().withDefault(currentDateAndTime)();
}

/// Un mismo dueño puede tener varios equipos y un equipo puede volver muchas
/// veces al taller. Por eso el equipo es una entidad independiente de la orden.
@DataClassName('Equipo')
class Equipos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tipo => text().withDefault(const Constant('celular'))();
  TextColumn get marca => text().withLength(min: 1, max: 60)();
  TextColumn get modelo => text().withLength(min: 1, max: 80)();
  TextColumn get numeroSerie => text().withLength(min: 1, max: 80).unique()();
  IntColumn get clienteId => integer().references(Clientes, #id)();
  DateTimeColumn get creadoEn => dateTime().withDefault(currentDateAndTime)();
}

/// Una visita al taller. Cada visita es una orden de reparación.
@DataClassName('Orden')
class Ordenes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get equipoId => integer().references(Equipos, #id)();
  IntColumn get tecnicoId => integer().nullable().references(Tecnicos, #id)();
  TextColumn get fallaReportada => text().withLength(min: 1, max: 600)();
  TextColumn get diagnostico => text().nullable()();
  TextColumn get estado => text().withDefault(const Constant('recibida'))();

  /// Costos denormalizados para poder listar las órdenes con su total sin
  /// recalcular todas las líneas. Se mantienen en la misma transacción que las
  /// altas y bajas de trabajos y repuestos.
  RealColumn get costoManoObra => real().withDefault(const Constant(0))();
  RealColumn get costoRepuestos => real().withDefault(const Constant(0))();

  DateTimeColumn get fechaRecepcion => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get fechaEntrega => dateTime().nullable()();
  DateTimeColumn get fechaActualizacion =>
      dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('Repuesto')
class Repuestos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().withLength(min: 1, max: 120)();
  TextColumn get codigo => text().withLength(min: 1, max: 40).unique()();
  RealColumn get precio => real()();
  IntColumn get existencias => integer()();

  /// Umbral a partir del cual el repuesto se considera "por agotarse".
  IntColumn get stockMinimo => integer().withDefault(const Constant(3))();
}

@DataClassName('Trabajo')
class Trabajos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ordenId => integer().references(Ordenes, #id, onDelete: KeyAction.cascade)();
  TextColumn get descripcion => text().withLength(min: 1, max: 300)();
  RealColumn get costoManoObra => real()();
  DateTimeColumn get fecha => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('RepuestoUsado')
class RepuestosUsados extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ordenId =>
      integer().references(Ordenes, #id, onDelete: KeyAction.cascade)();
  IntColumn get repuestoId => integer().references(Repuestos, #id)();
  IntColumn get cantidad => integer()();

  /// Precio congelado al momento del uso, para que el historial no cambie si
  /// luego se actualiza el precio del repuesto.
  RealColumn get precioUnitario => real()();
  DateTimeColumn get fecha => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [
    Tecnicos,
    Clientes,
    Equipos,
    Ordenes,
    Repuestos,
    Trabajos,
    RepuestosUsados,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? ejecutor])
    : super(
        ejecutor ??
            driftDatabase(
              name: 'taller',
              // La app está pensada para Android. Igual dejamos configurado el
              // soporte web (sqlite3.wasm y drift_worker.js en `web/`) para
              // poder ejecutarla en Chrome durante el desarrollo.
              web: kIsWeb
                  ? DriftWebOptions(
                      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                      driftWorker: Uri.parse('drift_worker.js'),
                    )
                  : null,
            ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrador) async {
      await migrador.createAll();
    },
    beforeOpen: (detalles) async {
      await customStatement('PRAGMA foreign_keys = ON');
      if (detalles.wasCreated) {
        await _sembrarDatosIniciales();
      }
    },
  );

  /// Datos iniciales: los tres técnicos del taller, el catálogo de repuestos y
  /// algunas órdenes de ejemplo que permiten ver el historial de un equipo y el
  /// comportamiento de los estados desde la primera ejecución.
  Future<void> _sembrarDatosIniciales() async {
    final ahora = DateTime.now();

    final carlos = await into(tecnicos).insertReturning(
      TecnicosCompanion.insert(nombre: 'Carlos Pérez'),
    );
    final ana = await into(tecnicos).insertReturning(
      TecnicosCompanion.insert(nombre: 'Ana Gómez'),
    );
    await into(tecnicos).insertReturning(
      TecnicosCompanion.insert(nombre: 'Luis Fernández'),
    );

    final maria = await into(clientes).insertReturning(
      ClientesCompanion.insert(nombre: 'María López', telefono: '5551-2345'),
    );
    final jorge = await into(clientes).insertReturning(
      ClientesCompanion.insert(nombre: 'Jorge Ramírez', telefono: '5559-8765'),
    );
    final lucia = await into(clientes).insertReturning(
      ClientesCompanion.insert(nombre: 'Lucía Torres', telefono: '5554-3210'),
    );

    final galaxy = await into(equipos).insertReturning(
      EquiposCompanion.insert(
        tipo: const Value('celular'),
        marca: 'Samsung',
        modelo: 'Galaxy A52',
        numeroSerie: 'SM-A525-001',
        clienteId: maria.id,
      ),
    );
    final iphone = await into(equipos).insertReturning(
      EquiposCompanion.insert(
        tipo: const Value('celular'),
        marca: 'Apple',
        modelo: 'iPhone 11',
        numeroSerie: 'APL-IP11-778',
        clienteId: jorge.id,
      ),
    );
    final lenovo = await into(equipos).insertReturning(
      EquiposCompanion.insert(
        tipo: const Value('laptop'),
        marca: 'Lenovo',
        modelo: 'IdeaPad 3',
        numeroSerie: 'LNV-IP3-452',
        clienteId: lucia.id,
      ),
    );
    final ipad = await into(equipos).insertReturning(
      EquiposCompanion.insert(
        tipo: const Value('tablet'),
        marca: 'Apple',
        modelo: 'iPad 9na generación',
        numeroSerie: 'APL-IPAD-990',
        clienteId: maria.id,
      ),
    );

    await into(repuestos).insertReturning(
      RepuestosCompanion.insert(
        nombre: 'Pantalla OLED 6.1"',
        codigo: 'PANT-OLED-61',
        precio: 85,
        existencias: 8,
      ),
    );
    await into(repuestos).insertReturning(
      RepuestosCompanion.insert(
        nombre: 'Batería Li-ion 4000 mAh',
        codigo: 'BAT-4000',
        precio: 25,
        existencias: 2,
        stockMinimo: const Value(4),
      ),
    );
    final conectorUsbc = await into(repuestos).insertReturning(
      RepuestosCompanion.insert(
        nombre: 'Conector de carga USB-C',
        codigo: 'CON-USBC',
        precio: 12.5,
        existencias: 1,
      ),
    );
    await into(repuestos).insertReturning(
      RepuestosCompanion.insert(
        nombre: 'Módulo de cámara trasera',
        codigo: 'CAM-TRAS',
        precio: 35,
        existencias: 5,
        stockMinimo: const Value(2),
      ),
    );
    final bateriaIphone = await into(repuestos).insertReturning(
      RepuestosCompanion.insert(
        nombre: 'Batería iPhone 11',
        codigo: 'BAT-IP11',
        precio: 30,
        existencias: 2,
      ),
    );
    await into(repuestos).insertReturning(
      RepuestosCompanion.insert(
        nombre: 'Pantalla LCD 15.6"',
        codigo: 'PANT-LCD-156',
        precio: 95,
        existencias: 4,
        stockMinimo: const Value(2),
      ),
    );
    final tecladoLaptop = await into(repuestos).insertReturning(
      RepuestosCompanion.insert(
        nombre: 'Teclado para laptop',
        codigo: 'TEC-LAP',
        precio: 22,
        existencias: 5,
        stockMinimo: const Value(2),
      ),
    );
    await into(repuestos).insertReturning(
      RepuestosCompanion.insert(
        nombre: 'Pasta térmica',
        codigo: 'PASTA-T',
        precio: 5,
        existencias: 10,
      ),
    );
    await into(repuestos).insertReturning(
      RepuestosCompanion.insert(
        nombre: 'Altavoz universal',
        codigo: 'ALT-U',
        precio: 8,
        existencias: 7,
      ),
    );
    await into(repuestos).insertReturning(
      RepuestosCompanion.insert(
        nombre: 'Flex de carga',
        codigo: 'FLEX-CARGA',
        precio: 6,
        existencias: 3,
      ),
    );

    // Historial de María con su Galaxy: una visita anterior ya entregada...
    final ordenEntregada = await into(ordenes).insertReturning(
      OrdenesCompanion.insert(
        equipoId: galaxy.id,
        tecnicoId: Value(carlos.id),
        fallaReportada: 'Se mojó y no carga',
        diagnostico: const Value('Conector de carga oxidado. Se reemplazó.'),
        estado: const Value('entregada'),
        costoManoObra: const Value(25),
        costoRepuestos: const Value(12.5),
        fechaRecepcion: Value(ahora.subtract(const Duration(days: 25))),
        fechaEntrega: Value(ahora.subtract(const Duration(days: 20))),
      ),
    );
    await into(trabajos).insertReturning(
      TrabajosCompanion.insert(
        ordenId: ordenEntregada.id,
        descripcion: 'Limpieza de placa y cambio de conector',
        costoManoObra: 25,
        fecha: Value(ahora.subtract(const Duration(days: 22))),
      ),
    );
    await into(repuestosUsados).insertReturning(
      RepuestosUsadosCompanion.insert(
        ordenId: ordenEntregada.id,
        repuestoId: conectorUsbc.id,
        cantidad: 1,
        precioUnitario: 12.5,
        fecha: Value(ahora.subtract(const Duration(days: 22))),
      ),
    );

    // ...y la visita actual, todavía recibida y sin técnico.
    await into(ordenes).insertReturning(
      OrdenesCompanion.insert(
        equipoId: galaxy.id,
        fallaReportada: 'Pantalla estrellada y no responde al tacto',
        fechaRecepcion: Value(ahora.subtract(const Duration(hours: 2))),
      ),
    );

    final ordenIphone = await into(ordenes).insertReturning(
      OrdenesCompanion.insert(
        equipoId: iphone.id,
        tecnicoId: Value(carlos.id),
        fallaReportada: 'La batería se descarga en menos de dos horas',
        diagnostico: const Value('Batería degradada, se recomienda sustitución.'),
        estado: const Value('enReparacion'),
        costoManoObra: const Value(15),
        costoRepuestos: const Value(30),
        fechaRecepcion: Value(ahora.subtract(const Duration(days: 1))),
      ),
    );
    await into(trabajos).insertReturning(
      TrabajosCompanion.insert(
        ordenId: ordenIphone.id,
        descripcion: 'Sustitución de batería',
        costoManoObra: 15,
      ),
    );
    await into(repuestosUsados).insertReturning(
      RepuestosUsadosCompanion.insert(
        ordenId: ordenIphone.id,
        repuestoId: bateriaIphone.id,
        cantidad: 1,
        precioUnitario: 30,
      ),
    );

    final ordenLenovo = await into(ordenes).insertReturning(
      OrdenesCompanion.insert(
        equipoId: lenovo.id,
        tecnicoId: Value(ana.id),
        fallaReportada: 'No enciende. Posible falla en el teclado',
        diagnostico: const Value('Teclado con teclas hundidas. Equipo listo.'),
        estado: const Value('lista'),
        costoManoObra: const Value(20),
        costoRepuestos: const Value(22),
        fechaRecepcion: Value(ahora.subtract(const Duration(days: 3))),
      ),
    );
    await into(trabajos).insertReturning(
      TrabajosCompanion.insert(
        ordenId: ordenLenovo.id,
        descripcion: 'Diagnóstico y limpieza interna',
        costoManoObra: 20,
        fecha: Value(ahora.subtract(const Duration(days: 2))),
      ),
    );
    await into(repuestosUsados).insertReturning(
      RepuestosUsadosCompanion.insert(
        ordenId: ordenLenovo.id,
        repuestoId: tecladoLaptop.id,
        cantidad: 1,
        precioUnitario: 22,
        fecha: Value(ahora.subtract(const Duration(days: 2))),
      ),
    );

    await into(ordenes).insertReturning(
      OrdenesCompanion.insert(
        equipoId: ipad.id,
        fallaReportada: 'Pantalla rota',
        estado: const Value('cancelada'),
        fechaRecepcion: Value(ahora.subtract(const Duration(days: 4))),
      ),
    );
  }
}
