import { createContext, useCallback, useContext, useMemo, useState, type ReactNode } from 'react'
import { CheckCircle2, X, XCircle } from 'lucide-react'

type Tipo = 'exito' | 'error'

interface Aviso {
  id: string
  tipo: Tipo
  texto: string
}

interface ToastContexto {
  exito: (texto: string) => void
  error: (texto: string) => void
}

const Contexto = createContext<ToastContexto | null>(null)

export function ToastProvider({ children }: { children: ReactNode }) {
  const [avisos, setAvisos] = useState<Aviso[]>([])

  const quitar = useCallback((id: string) => {
    setAvisos((actuales) => actuales.filter((a) => a.id !== id))
  }, [])

  const agregar = useCallback(
    (tipo: Tipo, texto: string) => {
      const id = `${Date.now()}-${Math.random().toString(16).slice(2)}`
      setAvisos((actuales) => [...actuales.slice(-3), { id, tipo, texto }])
      window.setTimeout(() => quitar(id), 5000)
    },
    [quitar],
  )

  const valor = useMemo<ToastContexto>(
    () => ({
      exito: (texto) => agregar('exito', texto),
      error: (texto) => agregar('error', texto),
    }),
    [agregar],
  )

  return (
    <Contexto.Provider value={valor}>
      {children}
      <div className="pointer-events-none fixed bottom-4 right-4 z-[100] flex w-[min(92vw,380px)] flex-col gap-2">
        {avisos.map((aviso) => (
          <div
            key={aviso.id}
            className={`pointer-events-auto flex items-start gap-3 rounded-xl border bg-white p-3.5 text-sm shadow-lg ${
              aviso.tipo === 'exito' ? 'border-brand-200' : 'border-red-200'
            }`}
            role="status"
          >
            {aviso.tipo === 'exito' ? (
              <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-brand-600" />
            ) : (
              <XCircle className="mt-0.5 h-5 w-5 shrink-0 text-red-600" />
            )}
            <p className="flex-1 whitespace-pre-line text-slate-700">{aviso.texto}</p>
            <button
              type="button"
              onClick={() => quitar(aviso.id)}
              className="rounded p-0.5 text-slate-400 hover:bg-slate-100 hover:text-slate-600"
              aria-label="Cerrar aviso"
            >
              <X className="h-4 w-4" />
            </button>
          </div>
        ))}
      </div>
    </Contexto.Provider>
  )
}

export function useToast(): ToastContexto {
  const contexto = useContext(Contexto)
  if (!contexto) throw new Error('useToast debe usarse dentro de ToastProvider')
  return contexto
}
