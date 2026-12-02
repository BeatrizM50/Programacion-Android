const FORMATO_NUMERO = new Intl.NumberFormat('es-CU', {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
})

const FORMATO_ENTERO = new Intl.NumberFormat('es-CU', {
  maximumFractionDigits: 0,
})

const FORMATO_KG = new Intl.NumberFormat('es-CU', {
  minimumFractionDigits: 0,
  maximumFractionDigits: 3,
})

/** Convierte una fecha de PocketBase ("2026-12-01 00:00:00.000Z") a Date local. */
export function aFecha(valor?: string | null): Date | null {
  if (!valor) return null
  const conT = valor.includes('T') ? valor : valor.replace(' ', 'T')
  const iso = /Z$|[+-]\d{2}:?\d{2}$/.test(conT) ? conT : `${conT}Z`
  const fecha = new Date(iso)
  return Number.isNaN(fecha.getTime()) ? null : fecha
}

export function fechaCorta(valor?: string | null): string {
  const fecha = aFecha(valor)
  if (!fecha) return '—'
  return `${String(fecha.getDate()).padStart(2, '0')}/${String(fecha.getMonth() + 1).padStart(2, '0')}/${fecha.getFullYear()}`
}

export function fechaHora(valor?: string | null): string {
  const fecha = aFecha(valor)
  if (!fecha) return '—'
  return `${fechaCorta(valor)} · ${String(fecha.getHours()).padStart(2, '0')}:${String(fecha.getMinutes()).padStart(2, '0')}`
}

/** Fecha de hoy en formato YYYY-MM-DD según la zona horaria del navegador. */
export function hoyISO(): string {
  const d = new Date()
  const mes = String(d.getMonth() + 1).padStart(2, '0')
  const dia = String(d.getDate()).padStart(2, '0')
  return `${d.getFullYear()}-${mes}-${dia}`
}

/** Fecha YYYY-MM-DD -> formato de campo date de PocketBase (mediodía UTC, conserva el día). */
export function aFechaPocketBase(valor: string): string {
  if (!valor) return ''
  if (valor.includes(' ')) return valor
  return `${valor} 12:00:00.000Z`
}

/** YYYY-MM-DD de un valor de fecha de PocketBase (útil para <input type="date">). */
export function aInputFecha(valor?: string | null): string {
  const fecha = aFecha(valor)
  if (!fecha) return ''
  const mes = String(fecha.getMonth() + 1).padStart(2, '0')
  const dia = String(fecha.getDate()).padStart(2, '0')
  return `${fecha.getFullYear()}-${mes}-${dia}`
}

export function dinero(valor?: number | null): string {
  if (valor === null || valor === undefined || Number.isNaN(valor)) return '$ 0.00'
  return `$ ${FORMATO_NUMERO.format(valor)}`
}

export function numero(valor?: number | null): string {
  if (valor === null || valor === undefined || Number.isNaN(valor)) return '—'
  return FORMATO_ENTERO.format(valor)
}

export function kg(valor?: number | null): string {
  if (valor === null || valor === undefined || Number.isNaN(valor)) return '—'
  return `${FORMATO_KG.format(valor)} kg`
}

export function porcentaje(valor?: number | null): string {
  if (valor === null || valor === undefined) return '—'
  return `${Math.round(valor * 100)} %`
}

/** Fecha larga para encabezados: "domingo, 29 de noviembre de 2026". */
export function fechaLarga(): string {
  return new Intl.DateTimeFormat('es-CU', { dateStyle: 'full' }).format(new Date())
}

export function iniciales(nombre: string): string {
  return nombre
    .trim()
    .split(/\s+/)
    .slice(0, 2)
    .map((p) => p[0]?.toUpperCase() ?? '')
    .join('')
}
