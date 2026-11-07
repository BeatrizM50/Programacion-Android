import 'package:drift/drift.dart';

import '../models.dart';
import 'database.dart';

DateTime _at(DateTime now, int dayOffset, {int hour = 9, int minute = 0}) =>
    DateTime(now.year, now.month, now.day, hour, minute)
        .add(Duration(days: dayOffset));

Future<void> seedDatabase(AppDatabase db, {required DateTime now}) async {
  final clients = <Map<String, Object?>>[
    {
      'nombre': 'Ana Lucía Rojas',
      'telefono': '8666-3030',
      'email': 'ana.rojas@correo.com',
      'direccion': 'Residencial El Roble, apto 4B',
      'nota': null,
      'creado_en': _at(now, -90).toIso8601String(),
    },
    {
      'nombre': 'Carlos Jiménez',
      'telefono': '8777-2020',
      'email': 'carlos.jimenez@correo.com',
      'direccion': 'Frente al parque central',
      'nota': null,
      'creado_en': _at(now, -120).toIso8601String(),
    },
    {
      'nombre': 'Daniela Castro',
      'telefono': '8444-5050',
      'email': 'daniela.castro@correo.com',
      'direccion': 'Urbanización Las Flores, casa 8',
      'nota': null,
      'creado_en': _at(now, -75).toIso8601String(),
    },
    {
      'nombre': 'Gabriela Núñez',
      'telefono': '8222-7070',
      'email': 'gabriela.nunez@correo.com',
      'direccion': 'Condominio Vista Hermosa, torre 2',
      'nota': null,
      'creado_en': _at(now, -60).toIso8601String(),
    },
    {
      'nombre': 'José Antonio Mora',
      'telefono': '8555-4040',
      'email': null,
      'direccion': 'Calle 5, 200 m norte del mercado',
      'nota': null,
      'creado_en': _at(now, -45).toIso8601String(),
    },
    {
      'nombre': 'María Fernández',
      'telefono': '8888-1010',
      'email': 'maria.fernandez@correo.com',
      'direccion': 'Barrio Los Pinos, casa 12',
      'nota': 'Prefiere que la contacten por WhatsApp.',
      'creado_en': _at(now, -32).toIso8601String(),
    },
    {
      'nombre': 'Óscar Herrera',
      'telefono': '8111-8080',
      'email': 'oscar.herrera@correo.com',
      'direccion': 'Barrio San José, casa 21',
      'nota': null,
      'creado_en': _at(now, -150).toIso8601String(),
    },
    {
      'nombre': 'Roberto Solano',
      'telefono': '8333-6060',
      'email': null,
      'direccion': 'Sin dirección',
      'nota': null,
      'creado_en': _at(now, -180).toIso8601String(),
    },
  ];
  final clientIds = <String, int>{};
  for (final c in clients) {
    final id = await db.into(db.clients).insert(ClientsCompanion.insert(
          nombre: c['nombre'] as String,
          telefono: c['telefono'] as String,
          email: Value(c['email'] as String?),
          direccion: Value(c['direccion'] as String?),
          nota: Value(c['nota'] as String?),
          creadoEn: DateTime.parse(c['creado_en'] as String),
        ));
    clientIds[c['nombre'] as String] = id;
  }

  final vehicles = <Map<String, Object?>>[
    {
      'placa': 'P-234567',
      'marca': 'Hyundai',
      'modelo': 'Tucson',
      'anio': 2021,
      'km': 45200,
      'cliente_id': clientIds['María Fernández'],
      'nota': null,
    },
    {
      'placa': 'P-445678',
      'marca': 'Kia',
      'modelo': 'Sportage',
      'anio': 2022,
      'km': 31000,
      'cliente_id': clientIds['Gabriela Núñez'],
      'nota': null,
    },
    {
      'placa': 'P-881234',
      'marca': 'Ford',
      'modelo': 'Ranger',
      'anio': 2020,
      'km': 91500,
      'cliente_id': clientIds['José Antonio Mora'],
      'nota': null,
    },
    {
      'placa': 'SJ-1199',
      'marca': 'Honda',
      'modelo': 'Civic',
      'anio': 2016,
      'km': 132400,
      'cliente_id': clientIds['Carlos Jiménez'],
      'nota': null,
    },
    {
      'placa': 'SJ-2233',
      'marca': 'Suzuki',
      'modelo': 'Vitara',
      'anio': 2018,
      'km': 76300,
      'cliente_id': clientIds['Carlos Jiménez'],
      'nota': null,
    },
    {
      'placa': 'SJ-3055',
      'marca': 'Mazda',
      'modelo': 'Mazda 3',
      'anio': 2017,
      'km': 112000,
      'cliente_id': clientIds['Daniela Castro'],
      'nota': null,
    },
    {
      'placa': 'SJ-4821',
      'marca': 'Toyota',
      'modelo': 'Corolla',
      'anio': 2018,
      'km': 86500,
      'cliente_id': clientIds['María Fernández'],
      'nota': null,
    },
    {
      'placa': 'SJ-6602',
      'marca': 'Chevrolet',
      'modelo': 'Spark',
      'anio': 2015,
      'km': 140200,
      'cliente_id': clientIds['Roberto Solano'],
      'nota': null,
    },
    {
      'placa': 'SJ-7740',
      'marca': 'Nissan',
      'modelo': 'Sentra',
      'anio': 2019,
      'km': 68800,
      'cliente_id': clientIds['Ana Lucía Rojas'],
      'nota': null,
    },
    {
      'placa': 'SJ-9081',
      'marca': 'Toyota',
      'modelo': 'Hilux',
      'anio': 2019,
      'km': 99700,
      'cliente_id': clientIds['Óscar Herrera'],
      'nota': null,
    },
  ];
  final vehicleIds = <String, int>{};
  for (final v in vehicles) {
    final id = await db.into(db.vehicles).insert(VehiclesCompanion.insert(
          placa: v['placa'] as String,
          marca: v['marca'] as String,
          modelo: v['modelo'] as String,
          anio: v['anio'] as int,
          km: Value(v['km'] as int),
          clienteId: v['cliente_id'] as int,
          nota: Value(v['nota'] as String?),
        ));
    vehicleIds[v['placa'] as String] = id;
  }

  final mechanics = <Map<String, Object?>>[
    {
      'nombre': 'Luis Ramírez',
      'especialidad': 'Motor y transmisión',
      'telefono': '7010-1122',
      'color': 'red',
      'nota': 'Mecánico principal, 12 años de experiencia.',
    },
    {
      'nombre': 'Marco Salas',
      'especialidad': 'Frenos y suspensión',
      'telefono': '7020-3344',
      'color': 'blue',
      'nota': null,
    },
    {
      'nombre': 'Sofía Vargas',
      'especialidad': 'Diagnóstico eléctrico',
      'telefono': '7030-5566',
      'color': 'green',
      'nota': 'Apoya también en diagnósticos computarizados.',
    },
  ];
  final mechanicIds = <String, int>{};
  for (final m in mechanics) {
    final id = await db.into(db.mechanics).insert(MechanicsCompanion.insert(
          nombre: m['nombre'] as String,
          especialidad: m['especialidad'] as String,
          telefono: m['telefono'] as String,
          color: Value(m['color'] as String),
          nota: Value(m['nota'] as String?),
        ));
    mechanicIds[m['nombre'] as String] = id;
  }

  // Existencias finales visibles en la pantalla de inventario.
  final parts = <List<Object?>>[
    ['Aceite 20W-50', 'ACE-20W50', 'Aceites y lubricantes', 'Estante A1', 12, 5, 28000],
    ['Aceite sintético 5W-30', 'ACE-5W30', 'Aceites y lubricantes', 'Estante A1', 18, 5, 32000],
    ['Amortiguador delantero', 'SUS-AMO-01', 'Suspensión', 'Estante C1', 2, 4, 65000],
    ['Banda de distribución', 'MOT-BAN-01', 'Motor', 'Estante B3', 4, 2, 35000],
    ['Batería 12V', 'ELE-BAT-01', 'Eléctrico', 'Estante C2', 3, 2, 45000],
    ['Bomba de agua', 'MOT-AGU-01', 'Motor', 'Estante B2', 3, 2, 45000],
    ['Bomba de combustible', 'MOT-BOM-01', 'Motor', 'Estante B2', 2, 4, 140000],
    ['Bujías', 'MOT-BUJ-01', 'Motor', 'Estante B3', 20, 5, 6200],
    ['Filtro de aceite', 'FIL-ACE-01', 'Filtros', 'Estante A2', 14, 5, 9000],
    ['Filtro de aire', 'FIL-AIR-02', 'Filtros', 'Estante A2', 9, 5, 12000],
    ['Filtro de combustible', 'FIL-COMB-01', 'Filtros', 'Estante A3', 5, 3, 22000],
    ['Fusible 15A', 'ELE-FUS-15', 'Eléctrico', 'Estante C3', 25, 5, 2000],
    ['Gas refrigerante', 'ACE-GAS-01', 'Aceites y lubricantes', 'Estante A1', 1, 4, 28000],
    ['Pastillas de freno delanteras', 'FRE-PAS-01', 'Frenos', 'Estante B1', 4, 6, 40000],
    ['Radiador', 'MOT-RAD-01', 'Motor', 'Estante B2', 1, 2, 80000],
    ['Refrigerante', 'ACE-REF-01', 'Aceites y lubricantes', 'Estante A1', 10, 4, 15000],
    ['Relé de luces', 'ELE-REL-01', 'Eléctrico', 'Estante C2', 3, 4, 18000],
  ];

  final itemsByFolio = _seedItems();
  final usage = <String, int>{};
  for (final items in itemsByFolio.values) {
    for (final item in items) {
      final code = item['code'] as String?;
      if (code != null) {
        usage[code] = (usage[code] ?? 0) + (item['qty'] as int);
      }
    }
  }

  final partIds = <String, int>{};
  for (final p in parts) {
    final code = p[1] as String;
    final finalStock = p[4] as int;
    final id = await db.into(db.parts).insert(PartsCompanion.insert(
          nombre: p[0] as String,
          codigo: code,
          categoria: p[2] as String,
          ubicacion: p[3] as String,
          stock: Value(finalStock + (usage[code] ?? 0)),
          stockMinimo: Value(p[5] as int),
          precio: Value(p[6] as int),
        ));
    partIds[code] = id;
  }

  final orders = _seedOrders(now);
  final orderIds = <String, int>{};
  for (final o in orders) {
    final status = o['estado'] as String;
    final folio = o['folio'] as String;
    final id = await db.into(db.orders).insert(OrdersCompanion.insert(
          folio: folio,
          clienteId: clientIds[o['cliente']]!,
          vehiculoId: vehicleIds[o['placa']]!,
          mecanicoId: Value(mechanicIds[o['mecanico']]!),
          estado: OrderStatus.fromDb(status),
          prioridad: Priority.fromDb(o['prioridad'] as String),
          problema: Value(o['problema'] as String?),
          diagnostico: Value(o['diagnostico'] as String?),
          nota: Value(o['nota'] as String?),
          fechaIngreso: _at(now, o['ingreso'] as int),
          fechaEstimada: Value(
              o['estimada'] == null ? null : _at(now, o['estimada'] as int)),
          fechaEntrega: Value(
              o['entrega'] == null ? null : _at(now, o['entrega'] as int, hour: 17)),
          kmEntrada: Value(o['km'] as int),
        ));
    orderIds[folio] = id;
  }

  for (final entry in itemsByFolio.entries) {
    for (final item in entry.value) {
      final code = item['code'] as String?;
      final partId = code == null ? null : partIds[code];
      await db.into(db.orderItems).insert(OrderItemsCompanion.insert(
            ordenId: orderIds[entry.key]!,
            tipo: item['tipo'] as String,
            descripcion: item['desc'] as String,
            cantidad: Value(item['qty'] as int),
            precioUnitario: Value(item['price'] as int),
            repuestoId: Value(partId),
          ));
      if (partId != null) {
        await db.customUpdate(
          'UPDATE parts SET stock = stock - ? WHERE id = ?',
          variables: [
            Variable.withInt(item['qty'] as int),
            Variable.withInt(partId),
          ],
        );
      }
    }
  }

  for (final p in _seedPayments()) {
    await db.into(db.payments).insert(PaymentsCompanion.insert(
          ordenId: orderIds[p['folio']]!,
          monto: p['monto'] as int,
          metodo: PaymentMethod.fromDb(p['metodo'] as String),
          fecha: _at(
            now,
            p['offset'] as int,
            hour: p['hour'] as int? ?? 9,
          ),
          nota: Value(p['nota'] as String?),
        ));
  }
}

Map<String, List<Map<String, Object?>>> _seedItems() => {
      'ORD-2026-001': [
        {'tipo': 'mano_obra', 'desc': 'Cambio de bomba de combustible', 'qty': 1, 'price': 180000, 'code': null},
        {'tipo': 'mano_obra', 'desc': 'Limpieza de inyectores', 'qty': 1, 'price': 65000, 'code': null},
        {'tipo': 'repuesto', 'desc': 'Bomba de combustible', 'qty': 1, 'price': 140000, 'code': 'MOT-BOM-01'},
        {'tipo': 'repuesto', 'desc': 'Filtro de combustible', 'qty': 1, 'price': 22000, 'code': 'FIL-COMB-01'},
      ],
      'ORD-2026-002': [
        {'tipo': 'diagnostico', 'desc': 'Diagnóstico de ruido en dirección', 'qty': 1, 'price': 0, 'code': null},
      ],
      'ORD-2026-003': [
        {'tipo': 'diagnostico', 'desc': 'Diagnóstico computarizado', 'qty': 1, 'price': 30000, 'code': null},
        {'tipo': 'repuesto', 'desc': 'Relé de luces', 'qty': 1, 'price': 18000, 'code': 'ELE-REL-01'},
        {'tipo': 'repuesto', 'desc': 'Pastillas de freno delanteras', 'qty': 1, 'price': 40000, 'code': 'FRE-PAS-01'},
      ],
      'ORD-2026-004': [
        {'tipo': 'mano_obra', 'desc': 'Cambio de pastillas de freno', 'qty': 1, 'price': 35000, 'code': null},
        {'tipo': 'repuesto', 'desc': 'Pastillas de freno delanteras', 'qty': 1, 'price': 40000, 'code': 'FRE-PAS-01'},
        {'tipo': 'repuesto', 'desc': 'Filtro de aire', 'qty': 1, 'price': 12000, 'code': 'FIL-AIR-02'},
        {'tipo': 'repuesto', 'desc': 'Fusible 15A', 'qty': 1, 'price': 2000, 'code': 'ELE-FUS-15'},
      ],
      'ORD-2026-005': [
        {'tipo': 'mano_obra', 'desc': 'Cambio de sensor de oxígeno', 'qty': 1, 'price': 45000, 'code': null},
        {'tipo': 'repuesto', 'desc': 'Sensor de oxígeno', 'qty': 1, 'price': 18000, 'code': null},
        {'tipo': 'repuesto', 'desc': 'Filtro de aceite', 'qty': 1, 'price': 9000, 'code': 'FIL-ACE-01'},
      ],
      'ORD-2026-006': [
        {'tipo': 'repuesto', 'desc': 'Kit de frenos traseros', 'qty': 1, 'price': 65000, 'code': null},
        {'tipo': 'repuesto', 'desc': 'Pastillas de freno delanteras', 'qty': 1, 'price': 40000, 'code': 'FRE-PAS-01'},
        {'tipo': 'repuesto', 'desc': 'Refrigerante', 'qty': 1, 'price': 15000, 'code': 'ACE-REF-01'},
      ],
      'ORD-2026-007': [
        {'tipo': 'repuesto', 'desc': 'Kit de suspensión', 'qty': 1, 'price': 132000, 'code': null},
        {'tipo': 'repuesto', 'desc': 'Amortiguador delantero', 'qty': 1, 'price': 65000, 'code': 'SUS-AMO-01'},
        {'tipo': 'repuesto', 'desc': 'Banda de distribución', 'qty': 1, 'price': 35000, 'code': 'MOT-BAN-01'},
        {'tipo': 'repuesto', 'desc': 'Pastillas de freno delanteras', 'qty': 1, 'price': 40000, 'code': 'FRE-PAS-01'},
        {'tipo': 'repuesto', 'desc': 'Gas refrigerante', 'qty': 1, 'price': 28000, 'code': 'ACE-GAS-01'},
      ],
      'ORD-2026-008': [
        {'tipo': 'repuesto', 'desc': 'Reparación de dirección', 'qty': 1, 'price': 74000, 'code': null},
        {'tipo': 'repuesto', 'desc': 'Bomba de agua', 'qty': 1, 'price': 45000, 'code': 'MOT-AGU-01'},
        {'tipo': 'repuesto', 'desc': 'Kit de mangueras', 'qty': 1, 'price': 22000, 'code': null},
      ],
      'ORD-2026-009': [],
      'ORD-2026-010': [],
      'ORD-2026-011': [
        {'tipo': 'repuesto', 'desc': 'Radiador', 'qty': 1, 'price': 80000, 'code': 'MOT-RAD-01'},
        {'tipo': 'repuesto', 'desc': 'Compresor de A/C', 'qty': 1, 'price': 72000, 'code': null},
        {'tipo': 'repuesto', 'desc': 'Gas refrigerante', 'qty': 1, 'price': 28000, 'code': 'ACE-GAS-01'},
        {'tipo': 'repuesto', 'desc': 'Refrigerante', 'qty': 1, 'price': 15000, 'code': 'ACE-REF-01'},
      ],
      'ORD-2026-012': [
        {'tipo': 'repuesto', 'desc': 'Compresor de A/C', 'qty': 1, 'price': 140000, 'code': null},
        {'tipo': 'repuesto', 'desc': 'Pastillas de freno delanteras', 'qty': 1, 'price': 40000, 'code': 'FRE-PAS-01'},
        {'tipo': 'repuesto', 'desc': 'Radiador', 'qty': 1, 'price': 80000, 'code': 'MOT-RAD-01'},
        {'tipo': 'repuesto', 'desc': 'Gas refrigerante', 'qty': 1, 'price': 28000, 'code': 'ACE-GAS-01'},
        {'tipo': 'repuesto', 'desc': 'Refrigerante', 'qty': 2, 'price': 15000, 'code': 'ACE-REF-01'},
      ],
      'ORD-2026-013': [
        {'tipo': 'repuesto', 'desc': 'Servicio de afinación', 'qty': 1, 'price': 52000, 'code': null},
        {'tipo': 'repuesto', 'desc': 'Fusible 15A', 'qty': 1, 'price': 2000, 'code': 'ELE-FUS-15'},
      ],
      'ORD-2026-014': [
        {'tipo': 'repuesto', 'desc': 'Filtro de aire', 'qty': 1, 'price': 12000, 'code': 'FIL-AIR-02'},
        {'tipo': 'repuesto', 'desc': 'Limpieza de inyectores', 'qty': 1, 'price': 26000, 'code': null},
      ],
    };

List<Map<String, Object?>> _seedOrders(DateTime now) => [
      {
        'folio': 'ORD-2026-001',
        'cliente': 'María Fernández',
        'placa': 'SJ-4821',
        'mecanico': 'Luis Ramírez',
        'estado': 'reparacion',
        'prioridad': 'alta',
        'problema': 'Ruido en el motor y pérdida de potencia al acelerar.',
        'diagnostico': 'Bomba de combustible desgastada y filtro obstruido.',
        'nota': 'Cliente necesita el vehículo para el fin de semana.',
        'ingreso': -2,
        'estimada': 1,
        'entrega': null,
        'km': 86500,
      },
      {
        'folio': 'ORD-2026-002',
        'cliente': 'Carlos Jiménez',
        'placa': 'SJ-1199',
        'mecanico': 'Marco Salas',
        'estado': 'diagnostico',
        'prioridad': 'media',
        'problema': 'Ruido en la dirección al girar.',
        'diagnostico': 'Revisión inicial en curso.',
        'nota': null,
        'ingreso': -1,
        'estimada': 1,
        'entrega': null,
        'km': 132400,
      },
      {
        'folio': 'ORD-2026-003',
        'cliente': 'Ana Lucía Rojas',
        'placa': 'SJ-7740',
        'mecanico': 'Sofía Vargas',
        'estado': 'lista',
        'prioridad': 'alta',
        'problema': 'El motor no enciende de forma intermitente.',
        'diagnostico': 'Relé de luces desgastado; pastillas al límite.',
        'nota': 'Repuesto solicitado, listo para entrega.',
        'ingreso': -3,
        'estimada': -1,
        'entrega': null,
        'km': 68800,
      },
      {
        'folio': 'ORD-2026-004',
        'cliente': 'José Antonio Mora',
        'placa': 'P-881234',
        'mecanico': 'Luis Ramírez',
        'estado': 'entregada',
        'prioridad': 'media',
        'problema': 'Chirrido al frenar.',
        'diagnostico': 'Pastillas delanteras desgastadas.',
        'nota': null,
        'ingreso': -9,
        'estimada': -2,
        'entrega': -1,
        'km': 91500,
      },
      {
        'folio': 'ORD-2026-005',
        'cliente': 'Daniela Castro',
        'placa': 'SJ-3055',
        'mecanico': 'Marco Salas',
        'estado': 'entregada',
        'prioridad': 'media',
        'problema': 'Testigo de motor encendido.',
        'diagnostico': 'Sensor de oxígeno defectuoso.',
        'nota': null,
        'ingreso': -7,
        'estimada': -1,
        'entrega': -1,
        'km': 112000,
      },
      {
        'folio': 'ORD-2026-006',
        'cliente': 'Roberto Solano',
        'placa': 'SJ-6602',
        'mecanico': 'Luis Ramírez',
        'estado': 'entregada',
        'prioridad': 'baja',
        'problema': 'Frenado irregular y temperatura alta.',
        'diagnostico': 'Kit de frenos y refrigerante.',
        'nota': null,
        'ingreso': -12,
        'estimada': -5,
        'entrega': -6,
        'km': 140200,
      },
      {
        'folio': 'ORD-2026-007',
        'cliente': 'Gabriela Núñez',
        'placa': 'P-445678',
        'mecanico': 'Marco Salas',
        'estado': 'entregada',
        'prioridad': 'alta',
        'problema': 'Suspensión ruidosa en camino de tierra.',
        'diagnostico': 'Amortiguador y banda de distribución.',
        'nota': null,
        'ingreso': -15,
        'estimada': -11,
        'entrega': -10,
        'km': 31000,
      },
      {
        'folio': 'ORD-2026-008',
        'cliente': 'Óscar Herrera',
        'placa': 'SJ-9081',
        'mecanico': 'Luis Ramírez',
        'estado': 'entregada',
        'prioridad': 'media',
        'problema': 'Pérdida de líquido y dirección pesada.',
        'diagnostico': 'Bomba de agua y mangueras.',
        'nota': null,
        'ingreso': -22,
        'estimada': -9,
        'entrega': -8,
        'km': 99700,
      },
      {
        'folio': 'ORD-2026-009',
        'cliente': 'Carlos Jiménez',
        'placa': 'SJ-2233',
        'mecanico': 'Marco Salas',
        'estado': 'recibida',
        'prioridad': 'media',
        'problema': 'Revisión general antes de viaje.',
        'diagnostico': null,
        'nota': null,
        'ingreso': 0,
        'estimada': 2,
        'entrega': null,
        'km': 76300,
      },
      {
        'folio': 'ORD-2026-010',
        'cliente': 'María Fernández',
        'placa': 'P-234567',
        'mecanico': 'Sofía Vargas',
        'estado': 'cancelada',
        'prioridad': 'baja',
        'problema': 'Cliente canceló la reparación del aire acondicionado.',
        'diagnostico': null,
        'nota': 'Cancelada por el cliente el mismo día.',
        'ingreso': -5,
        'estimada': -2,
        'entrega': null,
        'km': 45200,
      },
      {
        'folio': 'ORD-2026-011',
        'cliente': 'María Fernández',
        'placa': 'SJ-4821',
        'mecanico': 'Luis Ramírez',
        'estado': 'entregada',
        'prioridad': 'media',
        'problema': 'Aire acondicionado sin enfriar.',
        'diagnostico': 'Radiador y compresor.',
        'nota': null,
        'ingreso': -32,
        'estimada': -31,
        'entrega': -30,
        'km': 86500,
      },
      {
        'folio': 'ORD-2026-012',
        'cliente': 'Carlos Jiménez',
        'placa': 'SJ-1199',
        'mecanico': 'Marco Salas',
        'estado': 'entregada',
        'prioridad': 'alta',
        'problema': 'Aire acondicionado y frenos.',
        'diagnostico': 'Compresor, pastillas y radiador.',
        'nota': null,
        'ingreso': -25,
        'estimada': -22,
        'entrega': -20,
        'km': 132400,
      },
      {
        'folio': 'ORD-2026-013',
        'cliente': 'Ana Lucía Rojas',
        'placa': 'SJ-7740',
        'mecanico': 'Sofía Vargas',
        'estado': 'entregada',
        'prioridad': 'baja',
        'problema': 'Mantenimiento preventivo.',
        'diagnostico': 'Afinación general.',
        'nota': null,
        'ingreso': -47,
        'estimada': -45,
        'entrega': -44,
        'km': 68800,
      },
      {
        'folio': 'ORD-2026-014',
        'cliente': 'Daniela Castro',
        'placa': 'SJ-3055',
        'mecanico': 'Sofía Vargas',
        'estado': 'entregada',
        'prioridad': 'baja',
        'problema': 'Limpieza de inyectores.',
        'diagnostico': 'Servicio completado.',
        'nota': null,
        'ingreso': -57,
        'estimada': -55,
        'entrega': -54,
        'km': 112000,
      },
    ];

List<Map<String, Object?>> _seedPayments() => [
      {'folio': 'ORD-2026-001', 'monto': 150000, 'metodo': 'efectivo', 'offset': -2, 'hour': 10, 'nota': 'Abono inicial'},
      {'folio': 'ORD-2026-003', 'monto': 88000, 'metodo': 'tarjeta', 'offset': -3, 'hour': 12, 'nota': 'Pago completo'},
      {'folio': 'ORD-2026-004', 'monto': 89000, 'metodo': 'efectivo', 'offset': -1, 'hour': 16, 'nota': 'Pago completo'},
      {'folio': 'ORD-2026-005', 'monto': 72000, 'metodo': 'tarjeta', 'offset': -7, 'hour': 9, 'nota': 'Anticipo'},
      {'folio': 'ORD-2026-006', 'monto': 45000, 'metodo': 'tarjeta', 'offset': -12, 'hour': 10, 'nota': 'Abono'},
      {'folio': 'ORD-2026-007', 'monto': 132000, 'metodo': 'efectivo', 'offset': -10, 'hour': 17, 'nota': 'Abono en entrega'},
      {'folio': 'ORD-2026-007', 'monto': 168000, 'metodo': 'tarjeta', 'offset': -5, 'hour': 11, 'nota': 'Liquidación'},
      {'folio': 'ORD-2026-008', 'monto': 51000, 'metodo': 'tarjeta', 'offset': -22, 'hour': 10, 'nota': 'Abono'},
      {'folio': 'ORD-2026-011', 'monto': 195000, 'metodo': 'efectivo', 'offset': -32, 'hour': 17, 'nota': 'Pago completo'},
      {'folio': 'ORD-2026-012', 'monto': 318000, 'metodo': 'tarjeta', 'offset': -25, 'hour': 16, 'nota': 'Pago completo'},
      {'folio': 'ORD-2026-013', 'monto': 54000, 'metodo': 'tarjeta', 'offset': -47, 'hour': 17, 'nota': 'Pago completo'},
      {'folio': 'ORD-2026-014', 'monto': 38000, 'metodo': 'tarjeta', 'offset': -57, 'hour': 17, 'nota': 'Pago completo'},
    ];
