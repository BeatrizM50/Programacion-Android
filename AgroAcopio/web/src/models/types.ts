export type Estado =
  | 'anunciado'
  | 'recibido'
  | 'en_control'
  | 'aceptado'
  | 'rechazado'
  | 'cancelado'

export type Calidad = 'A' | 'B' | 'C'

export interface BaseRecord {
  id: string
  collectionId?: string
  collectionName?: string
  created: string
  updated: string
}

export interface Productor extends BaseRecord {
  codigo: string
  nombre: string
  telefono: string
  ubicacion: string
  total_acreditado: number
  total_pagado: number
  saldo: number
}

export interface Producto extends BaseRecord {
  nombre: string
  precio_kg: number
  vida_util_dias: number
  existencia: number
}

export interface PuntoVenta extends BaseRecord {
  nombre: string
  ubicacion: string
}

export interface Lote extends BaseRecord {
  codigo: string
  productor: string
  producto: string
  estado: Estado
  cantidad_estimada: number
  fecha_prevista: string
  fotos: string[]
  fecha_recepcion: string
  peso_bruto: number
  peso_recipiente: number
  calidad: Calidad | ''
  precio_kg: number
  motivo_rechazo: string
  peso_neto: number | null
  factor_calidad: number | null
  valor: number | null
  vencimiento: string | null
  existencia: number | null
  dias_para_vencer: number | null
  vencido: boolean
  por_vencer: boolean
  expand?: {
    productor?: Productor
    producto?: Producto
  }
}

export interface Evento extends BaseRecord {
  lote: string
  productor: string
  estado_anterior: string
  estado_nuevo: string
  fecha: string
  detalle: string
  expand?: {
    lote?: Lote
    productor?: Productor
  }
}

export interface Despacho extends BaseRecord {
  lote: string
  punto_venta: string
  cantidad: number
  fecha: string
  expand?: {
    lote?: Lote
    punto_venta?: PuntoVenta
  }
}

export interface Pago extends BaseRecord {
  productor: string
  importe: number
  fecha: string
  concepto: string
  referencia: string
  expand?: {
    productor?: Productor
  }
}

export interface Configuracion {
  factores_calidad: Record<Calidad, number>
  dias_por_vencer: number
  hoy: string
}

export interface Resumen {
  lotes_por_etapa: Record<Estado, number>
  kilos_por_producto: Array<{ producto_id: string; producto: string; kilos: number }>
  lotes_por_vencer: Array<{
    codigo: string
    producto: string
    existencia: number
    vencimiento: string
    dias_para_vencer: number
  }>
  deuda_total: number
}

export interface InventarioLote {
  lote_id: string
  codigo: string
  productor: string
  calidad: Calidad
  existencia: number
  vencimiento: string
  dias_para_vencer: number
  vencido: boolean
  por_vencer: boolean
}

export interface InventarioProducto {
  producto_id: string
  producto: string
  kilos: number
  lotes: InventarioLote[]
}

export interface Inventario {
  items: InventarioProducto[]
}
