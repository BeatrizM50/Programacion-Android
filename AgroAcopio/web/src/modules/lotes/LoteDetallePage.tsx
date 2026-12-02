import { useState } from 'react'
import { Link, useNavigate, useParams } from 'react-router-dom'
import {
  ArrowLeft,
  CalendarClock,
  ClipboardCheck,
  Hash,
  ImageIcon,
  Info,
  Package,
  Scale,
  UserRound,
  Wallet,
  XCircle,
} from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { EstadoBadge } from '../../components/EstadoBadge'
import { Cargando, ErrorBox } from '../../components/States'
import { ConfirmDialog } from '../../components/Modal'
import { useToast } from '../../components/Toast'
import { LineaTiempo } from '../eventos/LineaTiempo'
import { cancelarLote, listarEventos, obtenerLote } from '../../services/api'
import { mensajeError, pb } from '../../services/pocketbase'
import { useApi } from '../../utils/useApi'
import { ETIQUETA_ESTADO } from '../../utils/estados'
import { dinero, fechaCorta, fechaHora, kg, porcentaje } from '../../utils/formato'

export function LoteDetallePage() {
  const { id = '' } = useParams()
  const navegar = useNavigate()
  const { exito, error: avisarError } = useToast()
  const { data, loading, error, reload } = useApi(
    async () => {
      const [lote, eventos] = await Promise.all([obtenerLote(id), listarEventos(id)])
      return { lote, eventos }
    },
    [id],
    ['lotes', 'eventos', 'despachos'],
  )
  const [confirmar, setConfirmar] = useState(false)
  const [cancelando, setCancelando] = useState(false)

  if (loading && !data) {
    return (
      <>
        <PageHeader titulo="Detalle del lote" />
        <Cargando filas={6} />
      </>
    )
  }

  if (error && !data) {
    return (
      <>
        <PageHeader
          titulo="Detalle del lote"
          volver={<Link to="/lotes" className="inline-flex items-center gap-1.5 text-sm font-medium text-slate-500 hover:text-slate-700"><ArrowLeft className="h-4 w-4" />Volver a lotes</Link>}
        />
        <ErrorBox mensaje={error} onReintentar={reload} />
      </>
    )
  }

  const { lote, eventos } = data!
  const producto = lote.expand?.producto
  const productor = lote.expand?.productor
  const final = ['aceptado', 'rechazado', 'cancelado'].includes(lote.estado)

  const cancelar = async () => {
    setCancelando(true)
    try {
      await cancelarLote(lote.id)
      exito(`Anuncio ${lote.codigo} cancelado.`)
      setConfirmar(false)
      reload()
    } catch (e) {
      avisarError(mensajeError(e))
    } finally {
      setCancelando(false)
    }
  }

  return (
    <>
      <PageHeader
        titulo={`Lote ${lote.codigo}`}
        descripcion={`${producto?.nombre ?? 'Producto'} · ${productor?.nombre ?? 'Productor'}`}
        volver={
          <Link to="/lotes" className="inline-flex items-center gap-1.5 text-sm font-medium text-slate-500 hover:text-slate-700">
            <ArrowLeft className="h-4 w-4" />
            Volver a lotes
          </Link>
        }
        acciones={
          <>
            {lote.estado === 'anunciado' ? (
              <button type="button" className="btn-secondary text-red-600" onClick={() => setConfirmar(true)}>
                <XCircle className="h-4 w-4" />
                Cancelar anuncio
              </button>
            ) : null}
            {!final ? (
              <Link to="/recepcion" className="btn-primary">
                <ClipboardCheck className="h-4 w-4" />
                Ir a recepción
              </Link>
            ) : null}
          </>
        }
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <div className="grid gap-6 xl:grid-cols-3">
        <div className="space-y-6 xl:col-span-2">
          <section className="card">
            <div className="card-header">
              <div className="flex items-center gap-2">
                <EstadoBadge estado={lote.estado} />
                {lote.por_vencer ? <span className="chip bg-amber-50 text-amber-700 ring-amber-200">Por vencer</span> : null}
                {lote.vencido ? <span className="chip bg-red-50 text-red-700 ring-red-200">Vencido</span> : null}
              </div>
              <span className="font-mono text-xs text-slate-400">{lote.id}</span>
            </div>
            <div className="grid gap-px overflow-hidden rounded-b-2xl bg-slate-100 sm:grid-cols-2 lg:grid-cols-3">
              <Dato etiqueta="Producto" valor={producto?.nombre ?? '—'} icono={<Package className="h-4 w-4" />} />
              <Dato etiqueta="Productor" valor={productor?.nombre ?? '—'} detalle={productor?.codigo} icono={<UserRound className="h-4 w-4" />} />
              <Dato etiqueta="Cantidad anunciada" valor={kg(lote.cantidad_estimada)} icono={<Scale className="h-4 w-4" />} />
              <Dato etiqueta="Fecha prevista de llegada" valor={fechaCorta(lote.fecha_prevista)} icono={<CalendarClock className="h-4 w-4" />} />
              <Dato etiqueta="Fecha de recepción" valor={lote.fecha_recepcion ? fechaHora(lote.fecha_recepcion) : 'Aún no recibido'} icono={<CalendarClock className="h-4 w-4" />} />
              <Dato etiqueta="Estado actual" valor={ETIQUETA_ESTADO[lote.estado]} icono={<Hash className="h-4 w-4" />} />
            </div>
          </section>

          <section className="card">
            <div className="card-header">
              <div>
                <h2 className="section-title">Pesaje y clasificación</h2>
                <p className="mt-0.5 text-xs text-slate-500">Los valores se fijan al recibir y al aceptar el lote; después no cambian.</p>
              </div>
            </div>
            <div className="grid gap-px overflow-hidden rounded-b-2xl bg-slate-100 sm:grid-cols-2 lg:grid-cols-3">
              <Dato etiqueta="Peso bruto" valor={lote.peso_bruto ? kg(lote.peso_bruto) : '—'} />
              <Dato etiqueta="Peso del recipiente" valor={lote.peso_recipiente ? kg(lote.peso_recipiente) : '—'} />
              <Dato etiqueta="Peso neto" valor={lote.peso_neto !== null ? kg(lote.peso_neto) : '—'} destacado />
              <Dato etiqueta="Calidad asignada" valor={lote.calidad ? `Calidad ${lote.calidad}` : '—'} detalle={lote.factor_calidad !== null ? `${porcentaje(lote.factor_calidad)} del precio` : undefined} />
              <Dato etiqueta="Precio por kilogramo" valor={lote.precio_kg ? dinero(lote.precio_kg) : '—'} />
              <Dato etiqueta="Valor total del lote" valor={lote.valor !== null ? dinero(lote.valor) : '—'} icono={<Wallet className="h-4 w-4" />} destacado />
            </div>
            {lote.motivo_rechazo ? (
              <div className="border-t border-red-100 bg-red-50 px-5 py-4">
                <p className="text-[11px] font-semibold uppercase tracking-wide text-red-600">Motivo del rechazo</p>
                <p className="mt-1 text-sm text-red-800">{lote.motivo_rechazo}</p>
              </div>
            ) : null}
          </section>

          {lote.estado === 'aceptado' ? (
            <section className="card">
              <div className="card-header">
                <div>
                  <h2 className="section-title">Inventario del lote</h2>
                  <p className="mt-0.5 text-xs text-slate-500">Vencimiento = fecha de recepción + vida útil del producto</p>
                </div>
              </div>
              <div className="grid gap-px overflow-hidden rounded-b-2xl bg-slate-100 sm:grid-cols-2 lg:grid-cols-4">
                <Dato etiqueta="Existencia" valor={kg(lote.existencia)} detalle="Peso neto menos despachos" />
                <Dato etiqueta="Vencimiento" valor={fechaCorta(lote.vencimiento)} />
                <Dato etiqueta="Días para vencer" valor={lote.dias_para_vencer === null ? '—' : lote.dias_para_vencer < 0 ? 'Vencido' : `${lote.dias_para_vencer} días`} />
                <Dato etiqueta="Vida útil del producto" valor={`${producto?.vida_util_dias ?? '—'} días`} />
              </div>
            </section>
          ) : null}

          {lote.fotos?.length ? (
            <section className="card">
              <div className="card-header">
                <div className="flex items-center gap-2">
                  <ImageIcon className="h-4 w-4 text-slate-400" />
                  <h2 className="section-title">Fotografías del anuncio</h2>
                </div>
                <span className="text-xs text-slate-500">{lote.fotos.length} de 3</span>
              </div>
              <div className="grid grid-cols-2 gap-3 p-5 sm:grid-cols-3">
                {lote.fotos.map((foto) => (
                  <a
                    key={foto}
                    href={pb.files.getURL(lote, foto)}
                    target="_blank"
                    rel="noreferrer"
                    className="group relative aspect-square overflow-hidden rounded-xl bg-slate-100 ring-1 ring-slate-200"
                  >
                    <img
                      src={pb.files.getURL(lote, foto, { thumb: '600x600' })}
                      alt={`Foto ${foto} del lote ${lote.codigo}`}
                      className="h-full w-full object-cover transition duration-300 group-hover:scale-105"
                    />
                  </a>
                ))}
              </div>
            </section>
          ) : null}
        </div>

        <aside className="space-y-6">
          <section className="card">
            <div className="card-header">
              <div>
                <h2 className="section-title">Línea de tiempo</h2>
                <p className="mt-0.5 text-xs text-slate-500">Cada cambio de estado con su fecha</p>
              </div>
            </div>
            <div className="p-5">
              <LineaTiempo eventos={eventos} />
            </div>
          </section>

          <section className="card border-sky-200 bg-sky-50/50 p-4">
            <p className="flex items-start gap-2 text-xs leading-relaxed text-sky-900">
              <Info className="mt-0.5 h-4 w-4 shrink-0 text-sky-600" />
              El historial lo escribe únicamente el servidor. Desde el panel no se pueden crear, editar ni borrar eventos.
            </p>
          </section>

          {lote.estado === 'anunciado' ? (
            <section className="card border-amber-200 bg-amber-50/50 p-4">
              <p className="text-xs leading-relaxed text-amber-900">
                <strong>Cancelar anuncio:</strong> solo se puede mientras el lote siga en estado Anunciado. Una vez que el centro lo recibe, el productor ya no puede cancelarlo.
              </p>
            </section>
          ) : null}
        </aside>
      </div>

      <ConfirmDialog
        abierto={confirmar}
        titulo="Cancelar el anuncio"
        mensaje={<span>Se cancelará el lote <strong>{lote.codigo}</strong>. Esta acción no se puede deshacer y el lote no se pagará.</span>}
        textoConfirmar="Sí, cancelar anuncio"
        peligro
        ocupado={cancelando}
        onConfirmar={() => void cancelar()}
        onCerrar={() => setConfirmar(false)}
      />
    </>
  )
}

function Dato({
  etiqueta,
  valor,
  detalle,
  icono,
  destacado = false,
}: {
  etiqueta: string
  valor: string
  detalle?: string
  icono?: React.ReactNode
  destacado?: boolean
}) {
  return (
    <div className="bg-white px-5 py-4">
      <p className="flex items-center gap-1.5 text-[11px] font-semibold uppercase tracking-wide text-slate-500">
        {icono}
        {etiqueta}
      </p>
      <p className={`mt-1 text-sm ${destacado ? 'text-lg font-bold text-slate-900' : 'font-medium text-slate-800'}`}>{valor}</p>
      {detalle ? <p className="mt-0.5 text-xs text-slate-500">{detalle}</p> : null}
    </div>
  )
}
