export function normalizarTelefono(valor: string): string {
  return valor.replace(/\D/g, '').slice(0, 8)
}

export function telefonoValido(valor: string): boolean {
  return /^\d{8}$/.test(valor)
}

export function textoRequerido(valor: string, minimo = 2): boolean {
  return valor.trim().length >= minimo
}

export function numeroPositivo(valor: string): boolean {
  const n = Number(valor)
  return Number.isFinite(n) && n > 0
}

export function numeroNoNegativo(valor: string): boolean {
  const n = Number(valor)
  return Number.isFinite(n) && n >= 0
}

/** Recorta y devuelve un número con hasta 3 decimales. */
export function aNumero(valor: string): number {
  return Math.round(Number(valor) * 1000) / 1000
}

export function mensajeCampo(valor: string, obligatorio = true): string {
  if (!valor.trim()) return obligatorio ? 'Este campo es obligatorio.' : ''
  return ''
}
