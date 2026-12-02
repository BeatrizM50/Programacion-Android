import { useCallback, useEffect, useRef, useState } from 'react'
import { mensajeError } from '../services/pocketbase'
import { useRealtime } from './useRealtime'

interface Resultado<T> {
  data: T | null
  loading: boolean
  error: string
  reload: () => void
}

/**
 * Carga datos de un servicio y se mantiene al día con los cambios de PocketBase.
 * `deps` controla cuándo se recarga; `realtime` indica las colecciones que se escuchan.
 */
export function useApi<T>(
  cargarFn: () => Promise<T>,
  deps: unknown[],
  realtime: string[] = [],
): Resultado<T> {
  const [data, setData] = useState<T | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const fn = useRef(cargarFn)
  fn.current = cargarFn

  const secuencia = useRef(0)
  const temporizador = useRef<number | undefined>(undefined)

  const ejecutar = useCallback(async (mostrarCarga: boolean) => {
    const id = ++secuencia.current
    if (mostrarCarga) setLoading(true)
    try {
      const resultado = await fn.current()
      if (secuencia.current !== id) return
      setData(resultado)
      setError('')
    } catch (e) {
      if (secuencia.current !== id) return
      setError(mensajeError(e))
    } finally {
      if (secuencia.current === id) setLoading(false)
    }
  }, [])

  const programar = useCallback(() => {
    window.clearTimeout(temporizador.current)
    temporizador.current = window.setTimeout(() => {
      void ejecutar(false)
    }, 300)
  }, [ejecutar])

  useEffect(() => {
    void ejecutar(true)
    return () => {
      secuencia.current += 1
      window.clearTimeout(temporizador.current)
    }
  }, deps) // eslint-disable-line react-hooks/exhaustive-deps

  useRealtime(realtime, programar)

  return {
    data,
    loading,
    error,
    reload: () => void ejecutar(true),
  }
}
