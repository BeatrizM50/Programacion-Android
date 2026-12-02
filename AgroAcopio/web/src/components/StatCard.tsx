import type { ReactNode } from 'react'

interface StatCardProps {
  etiqueta: string
  valor: ReactNode
  detalle?: ReactNode
  icono?: ReactNode
  tono?: 'neutral' | 'verde' | 'ambar' | 'rojo' | 'azul'
}

const TONOS = {
  neutral: 'bg-slate-100 text-slate-600',
  verde: 'bg-brand-50 text-brand-700',
  ambar: 'bg-amber-50 text-amber-700',
  rojo: 'bg-red-50 text-red-700',
  azul: 'bg-sky-50 text-sky-700',
}

export function StatCard({ etiqueta, valor, detalle, icono, tono = 'neutral' }: StatCardProps) {
  return (
    <div className="card p-4">
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <p className="text-xs font-semibold uppercase tracking-wide text-slate-500">{etiqueta}</p>
          <p className="mt-1 truncate text-2xl font-bold tracking-tight text-slate-900">{valor}</p>
          {detalle ? <p className="mt-1 text-xs text-slate-500">{detalle}</p> : null}
        </div>
        {icono ? (
          <div className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ${TONOS[tono]}`}>
            {icono}
          </div>
        ) : null}
      </div>
    </div>
  )
}
