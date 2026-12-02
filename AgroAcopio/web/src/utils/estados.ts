import type { Estado } from '../models/types'

export const ESTADOS: Estado[] = [
  'anunciado',
  'recibido',
  'en_control',
  'aceptado',
  'rechazado',
  'cancelado',
]

export const ETIQUETA_ESTADO: Record<Estado, string> = {
  anunciado: 'Anunciado',
  recibido: 'Recibido',
  en_control: 'En control',
  aceptado: 'Aceptado',
  rechazado: 'Rechazado',
  cancelado: 'Cancelado',
}

export const DESCRIPCION_ESTADO: Record<Estado, string> = {
  anunciado: 'El productor avisó que llevará el producto',
  recibido: 'El centro recibió y pesó el lote',
  en_control: 'Se está revisando la calidad',
  aceptado: 'El producto pasó el control',
  rechazado: 'El producto no pasó el control',
  cancelado: 'El anuncio fue cancelado',
}

/** Clases para el chip de estado. */
export const CLASES_ESTADO: Record<Estado, string> = {
  anunciado: 'bg-sky-50 text-sky-700 ring-sky-200',
  recibido: 'bg-amber-50 text-amber-700 ring-amber-200',
  en_control: 'bg-orange-50 text-orange-700 ring-orange-200',
  aceptado: 'bg-brand-50 text-brand-700 ring-brand-200',
  rechazado: 'bg-red-50 text-red-700 ring-red-200',
  cancelado: 'bg-slate-100 text-slate-600 ring-slate-200',
}

export const PUNTO_ESTADO: Record<Estado, string> = {
  anunciado: 'bg-sky-500',
  recibido: 'bg-amber-500',
  en_control: 'bg-orange-500',
  aceptado: 'bg-brand-500',
  rechazado: 'bg-red-500',
  cancelado: 'bg-slate-400',
}
