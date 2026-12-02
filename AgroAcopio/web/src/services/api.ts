import { pb } from './pocketbase'
import type {
  Calidad,
  Configuracion,
  Despacho,
  Estado,
  Evento,
  Inventario,
  Lote,
  Pago,
  Producto,
  Productor,
  PuntoVenta,
  Resumen,
} from '../models/types'
import { aFechaPocketBase } from '../utils/formato'

// ---------- configuración y vistas agregadas ----------
export const getConfiguracion = () => pb.send<Configuracion>('/api/agroacopio/configuracion', {})
export const getResumen = () => pb.send<Resumen>('/api/agroacopio/resumen', {})
export const getInventario = () => pb.send<Inventario>('/api/agroacopio/inventario', {})

// ---------- productores ----------
export const listarProductores = () =>
  pb.collection('productores').getFullList<Productor>({ sort: 'codigo' })

export const obtenerProductor = (id: string) =>
  pb.collection('productores').getOne<Productor>(id)

export const buscarProductorPorCodigo = async (codigo: string) => {
  try {
    return await pb
      .collection('productores')
      .getFirstListItem<Productor>(pb.filter('codigo = {:codigo}', { codigo: codigo.trim().toUpperCase() }))
  } catch {
    return null
  }
}

export const buscarProductorPorTelefono = async (telefono: string, excluirId?: string) => {
  const filtro = excluirId
    ? pb.filter('telefono = {:telefono} && id != {:id}', { telefono, id: excluirId })
    : pb.filter('telefono = {:telefono}', { telefono })
  const lista = await pb.collection('productores').getFullList<Productor>({ filter: filtro })
  return lista[0] ?? null
}

export interface DatosProductor {
  nombre: string
  telefono: string
  ubicacion?: string
}

export const crearProductor = (datos: DatosProductor) =>
  pb.collection('productores').create<Productor>({ ...datos })

export const actualizarProductor = (id: string, datos: DatosProductor) =>
  pb.collection('productores').update<Productor>(id, { ...datos })

// ---------- productos ----------
export const listarProductos = () =>
  pb.collection('productos').getFullList<Producto>({ sort: 'nombre' })

export interface DatosProducto {
  nombre: string
  precio_kg: number
  vida_util_dias: number
}

export const crearProducto = (datos: DatosProducto) =>
  pb.collection('productos').create<Producto>({ ...datos })

export const actualizarProducto = (id: string, datos: DatosProducto) =>
  pb.collection('productos').update<Producto>(id, { ...datos })

// ---------- puntos de venta ----------
export const listarPuntosVenta = () =>
  pb.collection('puntos_venta').getFullList<PuntoVenta>({ sort: 'nombre' })

export interface DatosPuntoVenta {
  nombre: string
  ubicacion?: string
}

export const crearPuntoVenta = (datos: DatosPuntoVenta) =>
  pb.collection('puntos_venta').create<PuntoVenta>({ ...datos })

export const actualizarPuntoVenta = (id: string, datos: DatosPuntoVenta) =>
  pb.collection('puntos_venta').update<PuntoVenta>(id, { ...datos })

// ---------- lotes ----------
export interface FiltroLotes {
  estado?: Estado | ''
  producto?: string
  productor?: string
}

export function filtroLotes({ estado, producto, productor }: FiltroLotes): string {
  const partes: string[] = []
  if (estado) partes.push(pb.filter('estado = {:estado}', { estado }))
  if (producto) partes.push(pb.filter('producto = {:producto}', { producto }))
  if (productor) partes.push(pb.filter('productor = {:productor}', { productor }))
  return partes.join(' && ')
}

export const listarLotes = (filtro: FiltroLotes = {}) => {
  const filter = filtroLotes(filtro)
  return pb.collection('lotes').getFullList<Lote>({
    sort: '-created',
    expand: 'productor,producto',
    ...(filter ? { filter } : {}),
  })
}

export const obtenerLote = (id: string) =>
  pb.collection('lotes').getOne<Lote>(id, { expand: 'productor,producto' })

export interface DatosLote {
  productor: string
  producto: string
  cantidad_estimada: number
  fecha_prevista: string
}

export const crearLote = (datos: DatosLote) =>
  pb.collection('lotes').create<Lote>({
    ...datos,
    fecha_prevista: aFechaPocketBase(datos.fecha_prevista),
  })

export const recibirLote = (id: string, pesoBruto: number, pesoRecipiente: number) =>
  pb.collection('lotes').update<Lote>(id, {
    estado: 'recibido',
    peso_bruto: pesoBruto,
    peso_recipiente: pesoRecipiente,
  })

export const iniciarControl = (id: string) =>
  pb.collection('lotes').update<Lote>(id, { estado: 'en_control' })

export const aceptarLote = (id: string, calidad: Calidad) =>
  pb.collection('lotes').update<Lote>(id, { estado: 'aceptado', calidad })

export const rechazarLote = (id: string, motivo: string) =>
  pb.collection('lotes').update<Lote>(id, { estado: 'rechazado', motivo_rechazo: motivo.trim() })

export const cancelarLote = (id: string) =>
  pb.collection('lotes').update<Lote>(id, { estado: 'cancelado' })

export const listarLotesDeProductor = (productor: string) =>
  pb.collection('lotes').getFullList<Lote>({
    sort: '-created',
    filter: pb.filter('productor = {:productor}', { productor }),
    expand: 'productor,producto',
  })

// ---------- eventos ----------
export const listarEventos = (lote?: string) =>
  pb.collection('eventos').getFullList<Evento>({
    sort: '-fecha',
    filter: lote ? pb.filter('lote = {:lote}', { lote }) : undefined,
    expand: 'lote,lote.productor,lote.producto',
  })

export const listarEventosDeProductor = (productor: string) =>
  pb.collection('eventos').getFullList<Evento>({
    sort: '-fecha',
    filter: pb.filter('productor = {:productor}', { productor }),
    expand: 'lote,lote.productor,lote.producto',
  })

// ---------- despachos ----------
export const listarDespachos = () =>
  pb.collection('despachos').getFullList<Despacho>({
    sort: '-fecha',
    expand: 'lote,lote.producto,lote.productor,punto_venta',
  })

export const listarDespachosDePunto = (punto: string) =>
  pb.collection('despachos').getFullList<Despacho>({
    sort: '-fecha',
    filter: pb.filter('punto_venta = {:punto}', { punto }),
    expand: 'lote,lote.producto,lote.productor,punto_venta',
  })

export interface DatosDespacho {
  lote: string
  punto_venta: string
  cantidad: number
}

export const crearDespacho = (datos: DatosDespacho) =>
  pb.collection('despachos').create<Despacho>({ ...datos })

// ---------- pagos ----------
export const listarPagos = (productor?: string) =>
  pb.collection('pagos').getFullList<Pago>({
    sort: '-fecha',
    filter: productor ? pb.filter('productor = {:productor}', { productor }) : undefined,
    expand: 'productor',
  })

export interface DatosPago {
  productor: string
  importe: number
  fecha: string
  concepto?: string
  referencia?: string
}

export const crearPago = (datos: DatosPago) =>
  pb.collection('pagos').create<Pago>({
    ...datos,
    fecha: aFechaPocketBase(datos.fecha),
  })
