import PocketBase, { ClientResponseError } from 'pocketbase'

const url = (import.meta.env.VITE_POCKETBASE_URL as string | undefined)?.replace(/\/$/, '') || 'http://127.0.0.1:8090'

export const pb = new PocketBase(url)
pb.autoCancellation(false)

export const POCKETBASE_URL = url

/** Mensaje de error legible a partir de un error del SDK o del servidor. */
export function mensajeError(error: unknown): string {
  if (error instanceof ClientResponseError) {
    const datos = error.response?.data as
      | Record<string, { message?: string; code?: string } | string>
      | undefined

    if (datos) {
      const detalles: string[] = []
      for (const [campo, valor] of Object.entries(datos)) {
        if (campo === 'message' || campo === 'code' || campo === 'data') continue
        if (valor && typeof valor === 'object' && 'message' in valor && valor.message) {
          detalles.push(valor.message)
        }
      }
      if (detalles.length) return detalles.join(' ')
    }
    if (error.status === 0) {
      return 'No se puede conectar con el servidor. Comprueba que PocketBase esté encendido.'
    }
    return error.message || 'Ocurrió un error al comunicarse con el servidor.'
  }
  if (error instanceof Error) {
    if (/Failed to fetch|NetworkError|fetch/i.test(error.message)) {
      return 'No se puede conectar con el servidor. Comprueba que PocketBase esté encendido.'
    }
    return error.message
  }
  return 'Ocurrió un error inesperado.'
}
