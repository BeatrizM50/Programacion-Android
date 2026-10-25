import '../models/cliente.dart';
import '../models/enums.dart';
import '../models/estilista.dart';
import '../models/servicio.dart';
import '../models/turno.dart';

/// Conjunto de datos de prueba que se carga en memoria al iniciar la app.
class DatosPrueba {
  const DatosPrueba({
    required this.servicios,
    required this.estilistas,
    required this.clientes,
    required this.turnos,
    required this.siguienteSecuencia,
  });

  final List<Servicio> servicios;
  final List<Estilista> estilistas;
  final List<Cliente> clientes;
  final List<Turno> turnos;
  final int siguienteSecuencia;
}

const _notaLarga =
    'La clienta pidió reservar media hora extra si el secado se complica. '
    'Prefiere que le laven el cabello con agua tibia y un champú sin sulfatos, '
    'porque tiene el cuero cabelludo sensible. Usa siempre la máquina número 2 '
    'a los lados y nunca la navaja. Llega casi siempre diez minutos antes de la '
    'cita y suele pedir agua con hielo mientras espera. Si hay que reprogramar, '
    'avisa por teléfono el día anterior, nunca el mismo día.';

/// Construye los datos de prueba relativos a la fecha actual.
DatosPrueba construirDatosPrueba() {
  final ahora = DateTime.now();
  final hoy = DateTime(ahora.year, ahora.month, ahora.day);

  DateTime fecha(int offsetDias, int hora, int minuto) {
    final base = hoy.add(Duration(days: offsetDias));
    return DateTime(base.year, base.month, base.day, hora, minuto);
  }

  final servicios = <Servicio>[
    // Corte
    const Servicio(
      id: 'srv-01',
      nombre: 'Corte mujer',
      categoria: CategoriaServicio.corte,
      duracionMinutos: 60,
      precio: 30,
      publico: Publico.mujeres,
    ),
    const Servicio(
      id: 'srv-02',
      nombre: 'Corte caballero',
      categoria: CategoriaServicio.corte,
      duracionMinutos: 45,
      precio: 25,
      publico: Publico.hombres,
    ),
    const Servicio(
      id: 'srv-03',
      nombre: 'Corte clásico',
      categoria: CategoriaServicio.corte,
      duracionMinutos: 45,
      precio: 22,
      publico: Publico.unisex,
    ),
    // Color
    const Servicio(
      id: 'srv-04',
      nombre: 'Color completo',
      categoria: CategoriaServicio.color,
      duracionMinutos: 120,
      precio: 70,
      publico: Publico.mujeres,
    ),
    const Servicio(
      id: 'srv-05',
      nombre: 'Retoque de raíces',
      categoria: CategoriaServicio.color,
      duracionMinutos: 90,
      precio: 45,
      publico: Publico.mujeres,
    ),
    const Servicio(
      id: 'srv-06',
      nombre: 'Tinte de barba',
      categoria: CategoriaServicio.color,
      duracionMinutos: 30,
      precio: 18,
      publico: Publico.hombres,
    ),
    // Barba
    const Servicio(
      id: 'srv-07',
      nombre: 'Barba',
      categoria: CategoriaServicio.barba,
      duracionMinutos: 45,
      precio: 20,
      publico: Publico.hombres,
    ),
    const Servicio(
      id: 'srv-08',
      nombre: 'Afeitado',
      categoria: CategoriaServicio.barba,
      duracionMinutos: 30,
      precio: 15,
      publico: Publico.hombres,
    ),
    // Peinado
    const Servicio(
      id: 'srv-09',
      nombre: 'Peinado evento',
      categoria: CategoriaServicio.peinado,
      duracionMinutos: 60,
      precio: 40,
      publico: Publico.unisex,
    ),
    const Servicio(
      id: 'srv-10',
      nombre: 'Secado con ondas',
      categoria: CategoriaServicio.peinado,
      duracionMinutos: 45,
      precio: 28,
      publico: Publico.mujeres,
    ),
    // Tratamiento
    const Servicio(
      id: 'srv-11',
      nombre: 'Hidratación',
      categoria: CategoriaServicio.tratamiento,
      duracionMinutos: 45,
      precio: 28,
      publico: Publico.unisex,
    ),
    const Servicio(
      id: 'srv-12',
      nombre: 'Keratina',
      categoria: CategoriaServicio.tratamiento,
      duracionMinutos: 120,
      precio: 90,
      publico: Publico.mujeres,
    ),
  ];

  final estilistas = <Estilista>[
    const Estilista(
      id: 'est-1',
      nombre: 'Marta Salazar',
      avatar: '',
      serviciosIds: [
        'srv-01',
        'srv-03',
        'srv-04',
        'srv-05',
        'srv-10',
        'srv-12',
      ],
    ),
    const Estilista(
      id: 'est-2',
      nombre: 'Pedro Vega',
      avatar: '',
      serviciosIds: ['srv-02', 'srv-06', 'srv-07', 'srv-08'],
    ),
    const Estilista(
      id: 'est-3',
      nombre: 'Lucía Torres',
      avatar: '',
      serviciosIds: ['srv-01', 'srv-03', 'srv-09', 'srv-11', 'srv-12'],
    ),
    const Estilista(
      id: 'est-4',
      nombre: 'Rafael Núñez',
      avatar: '',
      serviciosIds: ['srv-02', 'srv-03', 'srv-07', 'srv-08'],
    ),
    const Estilista(
      id: 'est-5',
      nombre: 'Sonia Ramos',
      avatar: '',
      serviciosIds: [
        'srv-01',
        'srv-02',
        'srv-03',
        'srv-04',
        'srv-07',
        'srv-09',
      ],
    ),
  ];

  final clientes = <Cliente>[
    Cliente(
      id: 'cli-01',
      nombre: 'Laura Gómez',
      telefono: '52111222',
      genero: Genero.mujer,
      correo: 'laura.gomez@correo.com',
      fechaRegistro: fecha(-120, 9, 0),
    ),
    Cliente(
      id: 'cli-02',
      nombre: 'Carlos Ruiz',
      telefono: '52345678',
      genero: Genero.hombre,
      correo: 'carlos.ruiz@correo.com',
      fechaRegistro: fecha(-95, 10, 0),
    ),
    Cliente(
      id: 'cli-03',
      nombre: 'Ana Martín',
      telefono: '53220140',
      genero: Genero.mujer,
      correo: 'ana.martin@correo.com',
      fechaRegistro: fecha(-80, 11, 0),
    ),
    Cliente(
      id: 'cli-04',
      nombre: 'Diego Pérez',
      telefono: '55908771',
      genero: Genero.hombre,
      fechaRegistro: fecha(-60, 12, 0),
    ),
    Cliente(
      id: 'cli-05',
      nombre: 'Sofía Díaz',
      telefono: '54667310',
      genero: Genero.mujer,
      correo: 'sofia.diaz@correo.com',
      fechaRegistro: fecha(-54, 9, 30),
    ),
    Cliente(
      id: 'cli-06',
      nombre: 'Javier Soto',
      telefono: '52774009',
      genero: Genero.hombre,
      fechaRegistro: fecha(-30, 16, 0),
    ),
    Cliente(
      id: 'cli-07',
      nombre: 'Marta Peña',
      telefono: '53441902',
      genero: Genero.mujer,
      correo: 'marta.pena@correo.com',
      fechaRegistro: fecha(-25, 15, 0),
    ),
    Cliente(
      id: 'cli-08',
      nombre: 'Rocío Vargas',
      telefono: '52881345',
      genero: Genero.mujer,
      fechaRegistro: fecha(-18, 14, 0),
    ),
    Cliente(
      id: 'cli-09',
      nombre: 'Luis Herrera',
      telefono: '54120987',
      genero: Genero.hombre,
      correo: 'luis.herrera@correo.com',
      fechaRegistro: fecha(-12, 10, 30),
    ),
    Cliente(
      id: 'cli-10',
      nombre: 'Andrés Blanco',
      telefono: '53670112',
      genero: Genero.hombre,
      fechaRegistro: fecha(-6, 17, 0),
    ),
  ];

  var contador = 0;
  final turnos = <Turno>[];

  EstadoTurno estadoPorDefecto(int offsetDias, DateTime inicio, bool cancelado) {
    if (cancelado) return EstadoTurno.cancelado;
    if (offsetDias < 0) return EstadoTurno.completado;
    if (offsetDias == 0) {
      return inicio.isAfter(ahora)
          ? EstadoTurno.programado
          : EstadoTurno.completado;
    }
    return EstadoTurno.programado;
  }

  void agregar({
    required int offsetDias,
    required int hora,
    required int minuto,
    required String estilistaId,
    required String clienteId,
    required List<String> serviciosIds,
    String? notas,
    bool cancelado = false,
  }) {
    contador++;
    final inicio = fecha(offsetDias, hora, minuto);
    final creado = inicio.subtract(const Duration(days: 3));
    final modificado = inicio.subtract(const Duration(days: 1));
    turnos.add(
      Turno(
        id: 'tur-${contador.toString().padLeft(3, '0')}',
        clienteId: clienteId,
        estilistaId: estilistaId,
        serviciosIds: serviciosIds,
        inicio: inicio,
        notas: notas,
        estado: estadoPorDefecto(offsetDias, inicio, cancelado),
        creadoEn: creado.isAfter(ahora) ? ahora : creado,
        modificadoEn: modificado.isAfter(ahora) ? ahora : modificado,
      ),
    );
  }

  // --- Días pasados ---
  agregar(
    offsetDias: -3,
    hora: 9,
    minuto: 0,
    estilistaId: 'est-1',
    clienteId: 'cli-01',
    serviciosIds: ['srv-01', 'srv-10'],
    notas: 'Prefiere la máquina en el número 2 a los lados.',
  );
  agregar(
    offsetDias: -3,
    hora: 10,
    minuto: 0,
    estilistaId: 'est-2',
    clienteId: 'cli-02',
    serviciosIds: ['srv-02', 'srv-07'],
  );
  agregar(
    offsetDias: -3,
    hora: 12,
    minuto: 0,
    estilistaId: 'est-3',
    clienteId: 'cli-03',
    serviciosIds: ['srv-11'],
  );
  agregar(
    offsetDias: -2,
    hora: 9,
    minuto: 30,
    estilistaId: 'est-4',
    clienteId: 'cli-04',
    serviciosIds: ['srv-02', 'srv-08'],
    cancelado: true,
  );
  agregar(
    offsetDias: -2,
    hora: 11,
    minuto: 0,
    estilistaId: 'est-1',
    clienteId: 'cli-05',
    serviciosIds: ['srv-04'],
  );
  agregar(
    offsetDias: -1,
    hora: 10,
    minuto: 0,
    estilistaId: 'est-2',
    clienteId: 'cli-09',
    serviciosIds: ['srv-02'],
  );
  agregar(
    offsetDias: -1,
    hora: 15,
    minuto: 0,
    estilistaId: 'est-3',
    clienteId: 'cli-07',
    serviciosIds: ['srv-12'],
    cancelado: true,
  );
  agregar(
    offsetDias: -1,
    hora: 16,
    minuto: 0,
    estilistaId: 'est-5',
    clienteId: 'cli-10',
    serviciosIds: ['srv-02', 'srv-07'],
  );

  // --- Hoy (al menos cuatro turnos) ---
  agregar(
    offsetDias: 0,
    hora: 9,
    minuto: 0,
    estilistaId: 'est-1',
    clienteId: 'cli-01',
    serviciosIds: ['srv-01'],
  );
  agregar(
    offsetDias: 0,
    hora: 10,
    minuto: 0,
    estilistaId: 'est-2',
    clienteId: 'cli-02',
    serviciosIds: ['srv-02', 'srv-07'],
    notas: _notaLarga,
  );
  agregar(
    offsetDias: 0,
    hora: 11,
    minuto: 0,
    estilistaId: 'est-3',
    clienteId: 'cli-03',
    serviciosIds: ['srv-04', 'srv-09'],
  );
  agregar(
    offsetDias: 0,
    hora: 17,
    minuto: 0,
    estilistaId: 'est-1',
    clienteId: 'cli-05',
    serviciosIds: ['srv-10'],
  );

  // --- Días futuros ---
  agregar(
    offsetDias: 1,
    hora: 9,
    minuto: 30,
    estilistaId: 'est-5',
    clienteId: 'cli-08',
    serviciosIds: ['srv-01', 'srv-09'],
  );
  agregar(
    offsetDias: 1,
    hora: 12,
    minuto: 0,
    estilistaId: 'est-2',
    clienteId: 'cli-09',
    serviciosIds: ['srv-07'],
  );
  agregar(
    offsetDias: 2,
    hora: 17,
    minuto: 0,
    estilistaId: 'est-3',
    clienteId: 'cli-03',
    serviciosIds: ['srv-12'],
  );
  agregar(
    offsetDias: 3,
    hora: 9,
    minuto: 0,
    estilistaId: 'est-5',
    clienteId: 'cli-07',
    serviciosIds: ['srv-01', 'srv-04', 'srv-09'],
  );

  return DatosPrueba(
    servicios: servicios,
    estilistas: estilistas,
    clientes: clientes,
    turnos: turnos,
    siguienteSecuencia: 200,
  );
}
