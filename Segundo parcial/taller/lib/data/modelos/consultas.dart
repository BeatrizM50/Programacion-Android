import '../../domain/estado_orden.dart';
import '../database/app_database.dart';

/// Orden con los datos del equipo, del cliente y del técnico responsable.
class OrdenResumen {
  const OrdenResumen({
    required this.orden,
    required this.equipo,
    required this.cliente,
    this.tecnico,
  });

  final Orden orden;
  final Equipo equipo;
  final Cliente cliente;
  final Tecnico? tecnico;

  EstadoOrden get estado => EstadoOrden.desdeNombre(orden.estado);

  double get total => orden.costoManoObra + orden.costoRepuestos;

  bool get tieneResponsable => tecnico != null;

  String get descripcionEquipo => '${equipo.marca} ${equipo.modelo}';
}

class RepuestoUsadoDetalle {
  const RepuestoUsadoDetalle({required this.uso, required this.repuesto});

  final RepuestoUsado uso;
  final Repuesto repuesto;

  double get subtotal => uso.cantidad * uso.precioUnitario;
}

/// Todo lo que se muestra en la pantalla de detalle de una orden.
class DetalleOrden {
  const DetalleOrden({
    required this.resumen,
    required this.trabajos,
    required this.repuestos,
  });

  final OrdenResumen resumen;
  final List<Trabajo> trabajos;
  final List<RepuestoUsadoDetalle> repuestos;

  double get totalManoObra =>
      trabajos.fold(0, (total, trabajo) => total + trabajo.costoManoObra);

  double get totalRepuestos =>
      repuestos.fold(0, (total, linea) => total + linea.subtotal);

  double get total => totalManoObra + totalRepuestos;
}

/// Equipo junto a su dueño y la cantidad de visitas registradas.
class EquipoConCliente {
  const EquipoConCliente({
    required this.equipo,
    required this.cliente,
    required this.cantidadOrdenes,
  });

  final Equipo equipo;
  final Cliente cliente;
  final int cantidadOrdenes;

  String get descripcion => '${equipo.marca} ${equipo.modelo}';
}

/// Datos completos del historial de un equipo.
class EquipoDetalle {
  const EquipoDetalle({
    required this.equipo,
    required this.cliente,
    required this.ordenes,
  });

  final Equipo equipo;
  final Cliente cliente;
  final List<OrdenResumen> ordenes;

  double get totalFacturado => ordenes
      .where((orden) => orden.estado == EstadoOrden.entregada)
      .fold(0, (total, orden) => total + orden.total);
}

/// Historial de un cliente: todos sus equipos con sus órdenes.
class HistorialCliente {
  const HistorialCliente({
    required this.cliente,
    required this.equipos,
    required this.ordenes,
  });

  final Cliente cliente;
  final List<Equipo> equipos;
  final List<OrdenResumen> ordenes;

  double get totalFacturado => ordenes
      .where((orden) => orden.estado == EstadoOrden.entregada)
      .fold(0, (total, orden) => total + orden.total);
}

/// Cuánto trabajo tiene asignado un técnico.
class CargaTecnico {
  const CargaTecnico({
    required this.tecnico,
    required this.ordenesAbiertas,
    required this.totalPendiente,
  });

  final Tecnico tecnico;
  final int ordenesAbiertas;
  final double totalPendiente;
}

/// Datos agregados que alimentan la pantalla de reportes.
class ResumenReportes {
  const ResumenReportes({
    required this.ordenesPorEstado,
    required this.cargaPorTecnico,
    required this.ordenesSinAsignar,
    required this.repuestosPorAgotarse,
    required this.valorInventario,
  });

  final Map<EstadoOrden, int> ordenesPorEstado;
  final List<CargaTecnico> cargaPorTecnico;
  final int ordenesSinAsignar;
  final List<Repuesto> repuestosPorAgotarse;
  final double valorInventario;

  int get totalAbiertas => ordenesPorEstado.entries
      .where((entrada) => entrada.key.estaAbierta)
      .fold(0, (total, entrada) => total + entrada.value);

  int get totalOrdenes => ordenesPorEstado.values.fold(0, (a, b) => a + b);
}
