import { useEffect, useRef } from 'react'
import { pb } from '../services/pocketbase'

/**
 * Se suscribe a los cambios de una o varias colecciones de PocketBase.
 * Cada evento dispara `onChange` (con un pequeño retardo para agrupar ráfagas).
 */
export function useRealtime(collections: string[], onChange: () => void) {
  const callback = useRef(onChange)
  callback.current = onChange
  const clave = collections.join('|')

  useEffect(() => {
    let cancelado = false
    const bajas: Array<() => void> = []
    let temporizador: number | undefined
    let pendiente = false

    const avisar = () => {
      pendiente = true
      window.clearTimeout(temporizador)
      temporizador = window.setTimeout(() => {
        if (!pendiente || cancelado) return
        pendiente = false
        callback.current()
      }, 250)
    }

    const iniciar = async () => {
      for (const coleccion of collections) {
        try {
          const baja = await pb.collection(coleccion).subscribe('*', avisar)
          if (cancelado) {
            baja()
          } else {
            bajas.push(baja)
          }
        } catch (error) {
          console.warn(`No se pudo activar la actualización en vivo de "${coleccion}".`, error)
        }
      }
    }

    void iniciar()

    return () => {
      cancelado = true
      window.clearTimeout(temporizador)
      for (const baja of bajas) {
        try {
          baja()
        } catch {
          /* la conexión ya se cerró */
        }
      }
    }
  }, [clave]) // eslint-disable-line react-hooks/exhaustive-deps
}
