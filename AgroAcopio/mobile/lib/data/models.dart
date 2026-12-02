double _double(dynamic valor) {
  if (valor is num) return valor.toDouble();
  return double.tryParse('${valor ?? ''}') ?? 0;
}

double? _doubleNulo(dynamic valor) {
  if (valor == null || valor == '') return null;
  if (valor is num) return valor.toDouble();
  return double.tryParse('$valor');
}

int _int(dynamic valor) {
  if (valor is num) return valor.toInt();
  return int.tryParse('${valor ?? ''}') ?? 0;
}

int? _intNulo(dynamic valor) {
  if (valor == null || valor == '') return null;
  if (valor is num) return valor.toInt();
  return int.tryParse('$valor');
}

String _texto(dynamic valor) => valor?.toString() ?? '';

bool _bool(dynamic valor) => valor == true || valor == 'true' || valor == 1;

List<String> _listaTexto(dynamic valor) {
  if (valor is List) return valor.map((e) => e.toString()).toList();
  return const [];
}

Map<String, dynamic> _mapa(dynamic valor) {
  if (valor is Map) return Map<String, dynamic>.from(valor);
  return <String, dynamic>{};
}

class Productor {
  const Productor({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.telefono,
    required this.ubicacion,
    required this.totalAcreditado,
    required this.totalPagado,
    required this.saldo,
    required this.datos,
  });

  final String id;
  final String codigo;
  final String nombre;
  final String telefono;
  final String ubicacion;
  final double totalAcreditado;
  final double totalPagado;
  final double saldo;
  final Map<String, dynamic> datos;

  factory Productor.fromJson(Map<String, dynamic> json) {
    return Productor(
      id: _texto(json['id']),
      codigo: _texto(json['codigo']),
      nombre: _texto(json['nombre']),
      telefono: _texto(json['telefono']),
      ubicacion: _texto(json['ubicacion']),
      totalAcreditado: _double(json['total_acreditado']),
      totalPagado: _double(json['total_pagado']),
      saldo: _double(json['saldo']),
      datos: json,
    );
  }

  bool get tieneSaldoPendiente => saldo > 0.004;
}

class Producto {
  const Producto({
    required this.id,
    required this.nombre,
    required this.precioKg,
    required this.vidaUtilDias,
    required this.existencia,
    required this.datos,
  });

  final String id;
  final String nombre;
  final double precioKg;
  final int vidaUtilDias;
  final double existencia;
  final Map<String, dynamic> datos;

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: _texto(json['id']),
      nombre: _texto(json['nombre']),
      precioKg: _double(json['precio_kg']),
      vidaUtilDias: _int(json['vida_util_dias']),
      existencia: _double(json['existencia']),
      datos: json,
    );
  }
}

class Configuracion {
  const Configuracion({
    required this.factoresCalidad,
    required this.diasPorVencer,
    required this.hoy,
    required this.datos,
  });

  final Map<String, double> factoresCalidad;
  final int diasPorVencer;
  final String hoy;
  final Map<String, dynamic> datos;

  factory Configuracion.fromJson(Map<String, dynamic> json) {
    final crudos = _mapa(json['factores_calidad']);
    return Configuracion(
      factoresCalidad: {
        'A': crudos['A'] == null ? 1 : _double(crudos['A']),
        'B': crudos['B'] == null ? 0.7 : _double(crudos['B']),
        'C': crudos['C'] == null ? 0.4 : _double(crudos['C']),
      },
      diasPorVencer: _int(json['dias_por_vencer']),
      hoy: _texto(json['hoy']),
      datos: json,
    );
  }

  double factor(String calidad) => factoresCalidad[calidad] ?? 0;
}

class Lote {
  const Lote({
    required this.id,
    required this.codigo,
    required this.productor,
    required this.producto,
    required this.productoNombre,
    required this.estado,
    required this.cantidadEstimada,
    required this.fechaPrevista,
    required this.fotos,
    required this.created,
    required this.fechaRecepcion,
    required this.pesoBruto,
    required this.pesoRecipiente,
    required this.calidad,
    required this.precioKg,
    required this.motivoRechazo,
    required this.pesoNeto,
    required this.factorCalidad,
    required this.valor,
    required this.vencimiento,
    required this.existencia,
    required this.diasParaVencer,
    required this.vencido,
    required this.porVencer,
    required this.datos,
  });

  final String id;
  final String codigo;
  final String productor;
  final String producto;
  final String productoNombre;
  final String estado;
  final double cantidadEstimada;
  final String fechaPrevista;
  final List<String> fotos;
  final String created;
  final String fechaRecepcion;
  final double pesoBruto;
  final double pesoRecipiente;
  final String calidad;
  final double precioKg;
  final String motivoRechazo;
  final double? pesoNeto;
  final double? factorCalidad;
  final double? valor;
  final String vencimiento;
  final double? existencia;
  final int? diasParaVencer;
  final bool vencido;
  final bool porVencer;
  final Map<String, dynamic> datos;

  factory Lote.fromJson(Map<String, dynamic> json) {
    final expand = _mapa(json['expand']);
    final productoExpandido = _mapa(expand['producto']);

    return Lote(
      id: _texto(json['id']),
      codigo: _texto(json['codigo']),
      productor: _texto(json['productor']),
      producto: _texto(json['producto']),
      productoNombre: _texto(productoExpandido['nombre']),
      estado: _texto(json['estado']),
      cantidadEstimada: _double(json['cantidad_estimada']),
      fechaPrevista: _texto(json['fecha_prevista']),
      fotos: _listaTexto(json['fotos']),
      created: _texto(json['created']),
      fechaRecepcion: _texto(json['fecha_recepcion']),
      pesoBruto: _double(json['peso_bruto']),
      pesoRecipiente: _double(json['peso_recipiente']),
      calidad: _texto(json['calidad']),
      precioKg: _double(json['precio_kg']),
      motivoRechazo: _texto(json['motivo_rechazo']),
      pesoNeto: _doubleNulo(json['peso_neto']),
      factorCalidad: _doubleNulo(json['factor_calidad']),
      valor: _doubleNulo(json['valor']),
      vencimiento: _texto(json['vencimiento']),
      existencia: _doubleNulo(json['existencia']),
      diasParaVencer: _intNulo(json['dias_para_vencer']),
      vencido: _bool(json['vencido']),
      porVencer: _bool(json['por_vencer']),
      datos: json,
    );
  }

  bool get puedeCancelar => estado == 'anunciado';
  bool get estaAceptado => estado == 'aceptado';
  bool get estaRechazado => estado == 'rechazado';
  bool get fuePesado => pesoNeto != null;

  String urlFoto(String baseUrl, String archivo, {String? thumb}) {
    final base = baseUrl.replaceAll(RegExp(r'/$'), '');
    final miniatura = thumb == null ? '' : '?thumb=$thumb';
    return '$base/api/files/lotes/$id/${Uri.encodeComponent(archivo)}$miniatura';
  }
}

class Evento {
  const Evento({
    required this.id,
    required this.lote,
    required this.productor,
    required this.estadoAnterior,
    required this.estadoNuevo,
    required this.fecha,
    required this.detalle,
    required this.datos,
  });

  final String id;
  final String lote;
  final String productor;
  final String estadoAnterior;
  final String estadoNuevo;
  final String fecha;
  final String detalle;
  final Map<String, dynamic> datos;

  factory Evento.fromJson(Map<String, dynamic> json) {
    return Evento(
      id: _texto(json['id']),
      lote: _texto(json['lote']),
      productor: _texto(json['productor']),
      estadoAnterior: _texto(json['estado_anterior']),
      estadoNuevo: _texto(json['estado_nuevo']),
      fecha: _texto(json['fecha']),
      detalle: _texto(json['detalle']),
      datos: json,
    );
  }
}

class Pago {
  const Pago({
    required this.id,
    required this.productor,
    required this.importe,
    required this.fecha,
    required this.concepto,
    required this.referencia,
    required this.datos,
  });

  final String id;
  final String productor;
  final double importe;
  final String fecha;
  final String concepto;
  final String referencia;
  final Map<String, dynamic> datos;

  factory Pago.fromJson(Map<String, dynamic> json) {
    return Pago(
      id: _texto(json['id']),
      productor: _texto(json['productor']),
      importe: _double(json['importe']),
      fecha: _texto(json['fecha']),
      concepto: _texto(json['concepto']),
      referencia: _texto(json['referencia']),
      datos: json,
    );
  }
}
