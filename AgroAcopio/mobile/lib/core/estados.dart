/// Etapas y salidas de un lote, en el orden del proceso del centro.
const List<String> estadosLote = [
  'anunciado',
  'recibido',
  'en_control',
  'aceptado',
  'rechazado',
  'cancelado',
];

const Map<String, String> etiquetasEstado = {
  'anunciado': 'Anunciado',
  'recibido': 'Recibido',
  'en_control': 'En control',
  'aceptado': 'Aceptado',
  'rechazado': 'Rechazado',
  'cancelado': 'Cancelado',
};

const Map<String, String> descripcionesEstado = {
  'anunciado': 'El centro sabe que llevarás tu producto.',
  'recibido': 'El centro recibió y pesó el lote.',
  'en_control': 'Se está revisando la calidad.',
  'aceptado': 'El producto pasó el control y ya está en el almacén.',
  'rechazado': 'El producto no pasó el control.',
  'cancelado': 'El anuncio fue cancelado antes de llegar al centro.',
};

String etiquetaEstado(String estado) => etiquetasEstado[estado] ?? estado;

String descripcionEstado(String estado) => descripcionesEstado[estado] ?? '';
