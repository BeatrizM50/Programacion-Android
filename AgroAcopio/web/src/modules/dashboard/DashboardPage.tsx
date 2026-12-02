import { Link } from 'react-router-dom'
import { AlertTriangle, Boxes, CalendarClock, TrendingUp, Wallet, Warehouse } from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { StatCard } from '../../components/StatCard'
import { EstadoBadge } from '../../components/EstadoBadge'
import { Cargando, ErrorBox } from '../../components/States'
import { getResumen, listarEventos } from '../../services/api'
import { useApi } from '../../utils/useApi'
import { ETIQUETA_ESTADO, ESTADOS, PUNTO_ESTADO } from '../../utils/estados'
import { fechaCorta, fechaHora, kg, dinero, numero } from '../../utils/formato'

export function DashboardPage() {
  const { data, loading, error, reload } = useApi(
    async () => {
      const [resumen, eventos] = await Promise.all([getResumen(), listarEventos()])
      return { resumen, eventos: eventos.slice(0, 9) }
    },
    [],
    ['lotes', 'eventos', 'productores', 'despachos', 'pagos', 'productos', 'puntos_venta'],
  )

  if (loading && !data) {
    return (
      <>
        <PageHeader titulo="Panel principal" descripcion="Visión general del centro de acopio en tiempo real." />
        <Cargando filas={6} />
      </>
    )
  }

  if (error && !data) {
    return (
      <>
        <PageHeader titulo="Panel principal" />
        <ErrorBox mensaje={error} onReintentar={reload} />
      </>
    )
  }

  const resumen = data!.resumen
  const eventos = data!.eventos
  const totalLotes = ESTADOS.reduce((suma, estado) => suma + (resumen.lotes_por_etapa[estado] ?? 0), 0)
  const kilosTotales = resumen.kilos_por_producto.reduce((suma, p) => suma + p.kilos, 0)
  const maxKilos = Math.max(1, ...resumen.kilos_por_producto.map((p) => p.kilos))
  const porVencerKg = resumen.lotes_por_vencer.reduce((suma, l) => suma + l.existencia, 0)

  return (
    <>
      <PageHeader
        titulo="Panel principal"
        descripcion="Lotes por etapa, kilos disponibles, vencimientos y deuda con los productores. Los datos se actualizan solos cuando alguien cambia algo desde otro navegador o desde Android."
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard
          etiqueta="Deuda total"
          valor={dinero(resumen.deuda_total)}
          detalle="Saldo pendiente con los productores"
          icono={<Wallet className="h-5 w-5" />}
          tono="ambar"
        />
        <StatCard
          etiqueta="Kilos disponibles"
          valor={kg(kilosTotales)}
          detalle="Solo lotes aceptados, sin vencidos"
          icono={<Warehouse className="h-5 w-5" />}
          tono="verde"
        />
        <StatCard
          etiqueta="Lotes por vencer"
          valor={numero(resumen.lotes_por_vencer.length)}
          detalle={`${kg(porVencerKg)} en riesgo`}
          icono={<CalendarClock className="h-5 w-5" />}
          tono={resumen.lotes_por_vencer.length ? 'ambar' : 'neutral'}
        />
        <StatCard
          etiqueta="Lotes registrados"
          valor={numero(totalLotes)}
          detalle="Todas las etapas del proceso"
          icono={<Boxes className="h-5 w-5" />}
          tono="azul"
        />
      </div>

      <div className="mt-6 grid gap-6 xl:grid-cols-3">
        <div className="space-y-6 xl:col-span-2">
          <section className="card">
            <div className="card-header">
              <div>
                <h2 className="section-title">Lotes por etapa</h2>
                <p className="mt-0.5 text-xs text-slate-500">Dónde está cada entrega en este momento</p>
              </div>
              <Link to="/lotes" className="text-xs font-semibold text-brand-700 hover:text-brand-800">
                Ver todos los lotes →
              </Link>
            </div>
            <div className="grid grid-cols-2 gap-3 p-4 sm:grid-cols-3">
              {ESTADOS.map((estado) => (
                <Link
                  key={estado}
                  to={`/lotes?estado=${estado}`}
                  className="group rounded-xl border border-slate-100 bg-slate-50/50 p-3 transition hover:border-brand-200 hover:bg-brand-50/40"
                >
                  <div className="flex items-center gap-2">
                    <span className={`h-2 w-2 rounded-full ${PUNTO_ESTADO[estado]}`} />
                    <span className="text-xs font-semibold text-slate-600 group-hover:text-brand-800">
                      {ETIQUETA_ESTADO[estado]}
                    </span>
                  </div>
                  <p className="mt-1.5 text-2xl font-bold tracking-tight text-slate-900">
                    {resumen.lotes_por_etapa[estado] ?? 0}
                  </p>
                </Link>
              ))}
            </div>
          </section>

          <section className="card">
            <div className="card-header">
              <div>
                <h2 className="section-title">Kilos disponibles por producto</h2>
                <p className="mt-0.5 text-xs text-slate-500">Existencias de lotes aceptados y vigentes</p>
              </div>
              <span className="chip bg-brand-50 text-brand-700 ring-brand-200">
                <TrendingUp className="h-3.5 w-3.5" />
                {kg(kilosTotales)}
              </span>
            </div>
            <div className="space-y-4 p-5">
              {resumen.kilos_por_producto.length === 0 ? (
                <p className="text-sm text-slate-500">Todavía no hay productos registrados.</p>
              ) : (
                resumen.kilos_por_producto.map((producto) => (
                  <div key={producto.producto_id}>
                    <div className="mb-1.5 flex items-center justify-between text-sm">
                      <span className="font-medium text-slate-700">{producto.producto}</span>
                      <span className="font-semibold text-slate-900">{kg(producto.kilos)}</span>
                    </div>
                    <div className="h-2.5 overflow-hidden rounded-full bg-slate-100">
                      <div
                        className="h-full rounded-full bg-gradient-to-r from-brand-500 to-brand-700 transition-all"
                        style={{ width: `${Math.max(2, (producto.kilos / maxKilos) * 100)}%` }}
                      />
                    </div>
                  </div>
                ))
              )}
            </div>
          </section>

          <section className="card">
            <div className="card-header">
              <div>
                <h2 className="section-title">Lotes próximos a vencer</h2>
                <p className="mt-0.5 text-xs text-slate-500">Conviene despacharlos primero (FEFO)</p>
              </div>
              <Link to="/inventario" className="text-xs font-semibold text-brand-700 hover:text-brand-800">
                Ir al inventario →
              </Link>
            </div>
            {resumen.lotes_por_vencer.length === 0 ? (
              <div className="px-5 py-8 text-center text-sm text-slate-500">
                No hay lotes próximos a vencer.
              </div>
            ) : (
              <div className="table-wrap">
                <table className="table">
                  <thead>
                    <tr>
                      <th className="th">Lote</th>
                      <th className="th">Producto</th>
                      <th className="th">Existencia</th>
                      <th className="th">Vence</th>
                      <th className="th">Días</th>
                    </tr>
                  </thead>
                  <tbody>
                    {resumen.lotes_por_vencer.map((lote) => (
                      <tr key={lote.codigo} className="row-hover">
                        <td className="td font-mono text-xs font-semibold text-slate-800">{lote.codigo}</td>
                        <td className="td">{lote.producto}</td>
                        <td className="td">{kg(lote.existencia)}</td>
                        <td className="td">{fechaCorta(lote.vencimiento)}</td>
                        <td className="td">
                          <span className={`chip ${lote.dias_para_vencer <= 1 ? 'bg-red-50 text-red-700 ring-red-200' : 'bg-amber-50 text-amber-700 ring-amber-200'}`}>
                            <AlertTriangle className="h-3.5 w-3.5" />
                            {lote.dias_para_vencer === 0 ? 'Vence hoy' : `${lote.dias_para_vencer} día${lote.dias_para_vencer === 1 ? '' : 's'}`}
                          </span>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </section>
        </div>

        <section className="card h-fit">
          <div className="card-header">
            <div>
              <h2 className="section-title">Actividad reciente</h2>
              <p className="mt-0.5 text-xs text-slate-500">Últimos cambios registrados por el servidor</p>
            </div>
            <Link to="/historial" className="text-xs font-semibold text-brand-700 hover:text-brand-800">
              Historial →
            </Link>
          </div>
          {eventos.length === 0 ? (
            <p className="px-5 py-8 text-center text-sm text-slate-500">Sin actividad todavía.</p>
          ) : (
            <ol className="divide-y divide-slate-100">
              {eventos.map((evento) => (
                <li key={evento.id} className="flex gap-3 px-5 py-3.5">
                  <span className={`mt-1.5 h-2 w-2 shrink-0 rounded-full ${PUNTO_ESTADO[evento.estado_nuevo as keyof typeof PUNTO_ESTADO] ?? 'bg-slate-300'}`} />
                  <div className="min-w-0 flex-1">
                    <div className="flex flex-wrap items-center gap-x-2 gap-y-1">
                      <span className="font-mono text-xs font-semibold text-slate-800">
                        {evento.expand?.lote?.codigo ?? 'Lote'}
                      </span>
                      <span className="text-xs text-slate-400">·</span>
                      <span className="text-xs font-medium text-slate-600">
                        {ETIQUETA_ESTADO[evento.estado_nuevo as keyof typeof ETIQUETA_ESTADO] ?? evento.estado_nuevo}
                      </span>
                    </div>
                    <p className="mt-0.5 truncate text-xs text-slate-500">
                      {evento.expand?.lote?.expand?.producto?.nombre ?? evento.detalle ?? 'Cambio de etapa'}
                    </p>
                    <p className="mt-0.5 text-[11px] text-slate-400">{fechaHora(evento.fecha)}</p>
                  </div>
                </li>
              ))}
            </ol>
          )}
        </section>
      </div>
    </>
  )
}
