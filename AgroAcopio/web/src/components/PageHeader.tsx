import type { ReactNode } from 'react'

interface PageHeaderProps {
  titulo: string
  descripcion?: string
  acciones?: ReactNode
  volver?: ReactNode
}

export function PageHeader({ titulo, descripcion, acciones, volver }: PageHeaderProps) {
  return (
    <div className="mb-6 flex flex-wrap items-start justify-between gap-4">
      <div className="min-w-0">
        {volver ? <div className="mb-2">{volver}</div> : null}
        <h1 className="text-2xl font-bold tracking-tight text-slate-900">{titulo}</h1>
        {descripcion ? <p className="mt-1 max-w-3xl text-sm text-slate-500">{descripcion}</p> : null}
      </div>
      {acciones ? <div className="flex flex-wrap items-center gap-2">{acciones}</div> : null}
    </div>
  )
}
