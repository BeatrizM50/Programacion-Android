import type { ReactNode } from 'react'
import { AlertCircle, Inbox, Loader2, RefreshCw } from 'lucide-react'

export function Cargando({ filas = 4, className = '' }: { filas?: number; className?: string }) {
  return (
    <div className={`space-y-3 ${className}`} aria-label="Cargando">
      {Array.from({ length: filas }).map((_, indice) => (
        <div key={indice} className="skeleton h-12 w-full" />
      ))}
    </div>
  )
}

export function Spinner({ className = 'h-4 w-4' }: { className?: string }) {
  return <Loader2 className={`animate-spin ${className}`} />
}

export function ErrorBox({ mensaje, onReintentar }: { mensaje: string; onReintentar?: () => void }) {
  return (
    <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
      <div className="flex items-start gap-2">
        <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" />
        <span>{mensaje}</span>
      </div>
      {onReintentar ? (
        <button type="button" className="btn-secondary btn-sm" onClick={onReintentar}>
          <RefreshCw className="h-3.5 w-3.5" />
          Reintentar
        </button>
      ) : null}
    </div>
  )
}

export function EmptyState({
  titulo,
  descripcion,
  accion,
  icono,
}: {
  titulo: string
  descripcion?: string
  accion?: ReactNode
  icono?: ReactNode
}) {
  return (
    <div className="flex flex-col items-center justify-center rounded-xl border border-dashed border-slate-200 bg-slate-50/60 px-6 py-12 text-center">
      <div className="mb-3 flex h-12 w-12 items-center justify-center rounded-full bg-white text-slate-400 shadow-sm">
        {icono ?? <Inbox className="h-6 w-6" />}
      </div>
      <p className="text-sm font-semibold text-slate-700">{titulo}</p>
      {descripcion ? <p className="mt-1 max-w-md text-sm text-slate-500">{descripcion}</p> : null}
      {accion ? <div className="mt-4">{accion}</div> : null}
    </div>
  )
}
