import { Link } from 'react-router-dom'
import { ArrowLeft, ClipboardCheck, Scale, ShieldCheck } from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { EstadoBadge } from '../../components/EstadoBadge'
import { StatCard } from '../../components/StatCard'
import { Cargando, EmptyState, ErrorBox } from '../../components/States'
import { AccionesLote } from '../lotes/AccionesLote'
import { listarLotes } from '../../services/api'
import type { Lote } from '../../models/types'
import { useApi } from '../../utils/useApi'
import { fechaCorta, kg } from '../../utils/formato'

function TarjetaLote({ lote, onHecho }: { lote: Lote; onHecho: () => void }) {
  return (
    <article className="rounded-xl border border-slate-200 bg-white p-4 shadow-sm">
      <div className="mb-2 flex flex-wrap items-start justify-between gap-2">
        <div>
          <Link to={`/lotes/${lote.id}`} className="font-mono text-sm font-bold text-brand-700 hover:underline">
            {lote.codigo}
          </Link>
          <p className="mt-0.5 text-xs text-slate-500">{lote.expand?.productor?.nombre}</p>
        </div>
        <EstadoBadge estado={lote.estado} />
      </div>
      <div className="mb-3 grid grid-cols-2 gap-2 rounded-lg bg-slate-50 px-3 py-2 text-xs">
        <div>
          <p className="text-[10px] font-semibold uppercase tracking-wide text-slate-400">Producto</p>
          <p className="font-medium text-slate-700">{lote.expand?.producto?.nombre ?? '—'}</p>
        </div>
        <div>
          <p className="text-[10px] font-semibold uppercase tracking-wide text-slate-400">Cantidad anunciada</p>
          <p className="font-medium text-slate-700">{kg(lote.cantidad_estimada)}</p>
        </div>
        <div className="col-span-2">
          <p className="text-[10px] font-semibold uppercase tracking-wide text-slate-400">Fecha prevista de llegada</p>
          <p className="font-medium text-slate-700">{fechaCorta(lote.fecha_prevista)}</p>
        </div>
      </div>
      <AccionesLote lote={lote} onHecho={onHecho} />
    </article>
  )
}

export function RecepcionPage() {
  const { data, loading, error, reload } = useApi(
    () => listarLotes({}),
    [],
    ['lotes', 'eventos', 'despachos'],
  )

  if (loading && !data) {
    return (
      <>
        <PageHeader titulo="Recepción y control de calidad" />
        <Cargando filas={6} />
      </>
    )
  }

  if (error && !data) {
    return (
      <>
        <PageHeader titulo="Recepción y control de calidad" />
        <ErrorBox mensaje={error} onReintentar={reload} />
      </>
    )
  }

  const lotes = data ?? []
  const anunciados = lotes.filter((lote) => lote.estado === 'anunciado')
  const recibidos = lotes.filter((lote) => lote.estado === 'recibido')
  const enControl = lotes.filter((lote) => lote.estado === 'en_control')

  return (
    <>
      <PageHeader
        titulo="Recepción y control de calidad"
        descripcion="Aquí el personal procesa los lotes que llegan al centro: pesaje, revisión y decisión final."
        volver={
          <Link to="/lotes" className="inline-flex items-center gap-1.5 text-sm font-medium text-slate-500 hover:text-slate-700">
            <ArrowLeft className="h-4 w-4" />
            Ver todos los lotes
          </Link>
        }
        acciones={
          <Link to="/lotes/nuevo" className="btn-primary">Registrar lote sin anuncio</Link>
        }
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <div className="mb-6 grid gap-4 sm:grid-cols-3">
        <StatCard etiqueta="Por recibir" valor={anunciados.length} detalle="Lotes anunciados" icono={<Scale className="h-5 w-5" />} tono="azul" />
        <StatCard etiqueta="Pesados" valor={recibidos.length} detalle="Listos para iniciar control" icono={<ClipboardCheck className="h-5 w-5" />} tono="ambar" />
        <StatCard etiqueta="En control" valor={enControl.length} detalle="Pendientes de aceptar o rechazar" icono={<ShieldCheck className="h-5 w-5" />} tono="verde" />
      </div>

      <div className="mb-6 grid gap-3 rounded-2xl border border-slate-200 bg-white p-4 text-xs text-slate-600 sm:grid-cols-3">
        <div className="flex gap-2">
          <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-sky-100 text-[11px] font-bold text-sky-700">1</span>
          <p><strong>Recibir:</strong> registra peso bruto y peso del recipiente. El sistema calcula el peso neto y pasa el lote a Recibido.</p>
        </div>
        <div className="flex gap-2">
          <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-amber-100 text-[11px] font-bold text-amber-700">2</span>
          <p><strong>Control:</strong> el personal inicia la revisión y el lote pasa a En control.</p>
        </div>
        <div className="flex gap-2">
          <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-brand-100 text-[11px] font-bold text-brand-700">3</span>
          <p><strong>Decidir:</strong> aceptar con calidad A, B o C, o rechazar con un motivo obligatorio.</p>
        </div>
      </div>

      {anunciados.length === 0 && recibidos.length === 0 && enControl.length === 0 ? (
        <EmptyState
          titulo="No hay lotes pendientes de recepción"
          descripcion="Cuando un productor anuncie una entrega desde Android o el personal registre un lote, aparecerá aquí."
          icono={<ClipboardCheck className="h-6 w-6" />}
        />
      ) : (
        <div className="space-y-8">
          <section>
            <div className="mb-3 flex items-center gap-2">
              <span className="h-2 w-2 rounded-full bg-sky-500" />
              <h2 className="text-sm font-bold text-slate-800">1. Recibir el lote</h2>
              <span className="chip bg-sky-50 text-sky-700 ring-sky-200">{anunciados.length}</span>
            </div>
            {anunciados.length === 0 ? (
              <p className="rounded-xl border border-dashed border-slate-200 bg-white px-4 py-5 text-sm text-slate-500">No hay anuncios esperando recepción.</p>
            ) : (
              <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
                {anunciados.map((lote) => <TarjetaLote key={lote.id} lote={lote} onHecho={reload} />)}
              </div>
            )}
          </section>

          <section>
            <div className="mb-3 flex items-center gap-2">
              <span className="h-2 w-2 rounded-full bg-amber-500" />
              <h2 className="text-sm font-bold text-slate-800">2. Iniciar control de calidad</h2>
              <span className="chip bg-amber-50 text-amber-700 ring-amber-200">{recibidos.length}</span>
            </div>
            {recibidos.length === 0 ? (
              <p className="rounded-xl border border-dashed border-slate-200 bg-white px-4 py-5 text-sm text-slate-500">No hay lotes pesados esperando control.</p>
            ) : (
              <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
                {recibidos.map((lote) => <TarjetaLote key={lote.id} lote={lote} onHecho={reload} />)}
              </div>
            )}
          </section>

          <section>
            <div className="mb-3 flex items-center gap-2">
              <span className="h-2 w-2 rounded-full bg-orange-500" />
              <h2 className="text-sm font-bold text-slate-800">3. Decisión final</h2>
              <span className="chip bg-orange-50 text-orange-700 ring-orange-200">{enControl.length}</span>
            </div>
            {enControl.length === 0 ? (
              <p className="rounded-xl border border-dashed border-slate-200 bg-white px-4 py-5 text-sm text-slate-500">No hay lotes en control de calidad.</p>
            ) : (
              <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
                {enControl.map((lote) => <TarjetaLote key={lote.id} lote={lote} onHecho={reload} />)}
              </div>
            )}
          </section>
        </div>
      )}
    </>
  )
}
