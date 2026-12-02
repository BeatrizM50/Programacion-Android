import type { Evento } from '../../models/types'
import { ETIQUETA_ESTADO, PUNTO_ESTADO } from '../../utils/estados'
import { aFecha } from '../../utils/formato'

function fechaOrdenable(evento: Evento): number {
  return aFecha(evento.fecha)?.getTime() ?? 0
}

export function LineaTiempo({ eventos }: { eventos: Evento[] }) {
  const ordenados = [...eventos].sort((a, b) => fechaOrdenable(a) - fechaOrdenable(b))

  if (ordenados.length === 0) {
    return <p className="text-sm text-slate-500">Todavía no hay eventos registrados.</p>
  }

  return (
    <ol className="relative space-y-0">
      {ordenados.map((evento, indice) => {
        const ultimo = indice === ordenados.length - 1
        const fecha = aFecha(evento.fecha)
        return (
          <li key={evento.id} className="relative flex gap-4 pb-6 last:pb-0">
            {!ultimo ? (
              <span className="absolute left-[11px] top-6 h-[calc(100%-1.5rem)] w-px bg-slate-200" aria-hidden />
            ) : null}
            <span
              className={`relative z-10 mt-0.5 flex h-6 w-6 shrink-0 items-center justify-center rounded-full ring-4 ring-white ${
                ultimo ? 'bg-brand-600' : 'bg-slate-300'
              }`}
            >
              <span className="h-1.5 w-1.5 rounded-full bg-white" />
            </span>
            <div className="min-w-0 flex-1 pt-0.5">
              <div className="flex flex-wrap items-center gap-2">
                <span className={`h-1.5 w-1.5 rounded-full ${PUNTO_ESTADO[evento.estado_nuevo as keyof typeof PUNTO_ESTADO] ?? 'bg-slate-400'}`} />
                <p className={`text-sm font-semibold ${ultimo ? 'text-slate-900' : 'text-slate-700'}`}>
                  {ETIQUETA_ESTADO[evento.estado_nuevo as keyof typeof ETIQUETA_ESTADO] ?? evento.estado_nuevo}
                </p>
                {evento.estado_anterior ? (
                  <span className="text-[11px] text-slate-400">
                    desde {ETIQUETA_ESTADO[evento.estado_anterior as keyof typeof ETIQUETA_ESTADO] ?? evento.estado_anterior}
                  </span>
                ) : null}
              </div>
              {evento.detalle ? <p className="mt-0.5 text-xs text-slate-500">{evento.detalle}</p> : null}
              <p className="mt-1 text-[11px] font-medium text-slate-400">
                {fecha
                  ? `${fecha.toLocaleDateString('es-CU')} · ${String(fecha.getHours()).padStart(2, '0')}:${String(fecha.getMinutes()).padStart(2, '0')}`
                  : evento.fecha}
              </p>
            </div>
          </li>
        )
      })}
    </ol>
  )
}
