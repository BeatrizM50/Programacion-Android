import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import {
  Boxes,
  CalendarClock,
  History,
  Info,
  ReceiptText,
  Search,
  Store,
  Truck,
  Users,
  Wallet,
} from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { StatCard } from '../../components/StatCard'
import { EstadoBadge } from '../../components/EstadoBadge'
import { Cargando, EmptyState, ErrorBox } from '../../components/States'
import { LineaTiempo } from './LineaTiempo'
import {
  listarDespachos,
  listarEventos,
  listarLotes,
  listarPagos,
  listarProductores,
  listarPuntosVenta,
} from '../../services/api'
import { useApi } from '../../utils/useApi'
import { DESCRIPCION_ESTADO, ETIQUETA_ESTADO, ESTADOS } from '../../utils/estados'
import { dinero, fechaCorta, fechaHora, kg, numero } from '../../utils/formato'
import type { Estado } from '../../models/types'

type Pestana = 'lotes' | 'productores' | 'puntos'

const PESTANAS: Array<{ id: Pestana; etiqueta: string; icono: typeof History }> = [
  { id: 'lotes', etiqueta: 'Lotes', icono: Boxes },
  { id: 'productores', etiqueta: 'Productores', icono: Users },
  { id: 'puntos', etiqueta: 'Puntos de venta', icono: Store },
]

export function HistorialPage() {
  const { data, loading, error, reload } = useApi(
    async () => {
      const [eventos, lotes, productores, puntos, pagos, despachos] = await Promise.all([
        listarEventos(),
        listarLotes(),
        listarProductores(),
        listarPuntosVenta(),
        listarPagos(),
        listarDespachos(),
      ])
      return { eventos, lotes, productores, puntos, pagos, despachos }
    },
    [],
    ['eventos', 'lotes', 'productores', 'puntos_venta', 'pagos', 'despachos'],
  )

  const [pestana, setPestana] = useState<Pestana>('lotes')
  const [busqueda, setBusqueda] = useState('')
  const [estado, setEstado] = useState<Estado | ''>('')
  const [loteId, setLoteId] = useState('')
  const [productorId, setProductorId] = useState('')
  const [puntoId, setPuntoId] = useState('')

  const lotes = data?.lotes ?? []
  const productores = data?.productores ?? []
  const puntos = data?.puntos ?? []
  const eventos = data?.eventos ?? []
  const pagos = data?.pagos ?? []
  const despachos = data?.despachos ?? []

  const lotesFiltrados = useMemo(() => {
    const texto = busqueda.trim().toLowerCase()
    return lotes.filter((lote) => {
      if (estado && lote.estado !== estado) return false
      if (!texto) return true
      return (
        lote.codigo.toLowerCase().includes(texto) ||
        (lote.expand?.productor?.nombre ?? '').toLowerCase().includes(texto) ||
        (lote.expand?.producto?.nombre ?? '').toLowerCase().includes(texto)
      )
    })
  }, [lotes, busqueda, estado])

  const loteSeleccionado = lotesFiltrados.find((lote) => lote.id === loteId) ?? lotesFiltrados[0] ?? null
  const eventosLote = loteSeleccionado
    ? eventos.filter((evento) => evento.lote === loteSeleccionado.id)
    : []

  const productorSeleccionado =
    productores.find((productor) => productor.id === productorId) ?? productores[0] ?? null
  const lotesProductor = productorSeleccionado
    ? lotes.filter((lote) => lote.productor === productorSeleccionado.id)
    : []
  const pagosProductor = productorSeleccionado
    ? pagos.filter((pago) => pago.productor === productorSeleccionado.id)
    : []

  const puntoSeleccionado = puntos.find((punto) => punto.id === puntoId) ?? puntos[0] ?? null
  const despachosPunto = puntoSeleccionado
    ? despachos.filter((despacho) => despacho.punto_venta === puntoSeleccionado.id)
    : []
  const kilosPunto = despachosPunto.reduce((suma, despacho) => suma + despacho.cantidad, 0)

  if (loading && !data) {
    return (
      <>
        <PageHeader titulo="Historial" />
        <Cargando filas={6} />
      </>
    )
  }

  if (error && !data) {
    return (
      <>
        <PageHeader titulo="Historial" />
        <ErrorBox mensaje={error} onReintentar={reload} />
      </>
    )
  }

  return (
    <>
      <PageHeader
        titulo="Historial"
        descripcion="Consulta los cambios de estado de cada lote, los lotes y pagos de cada productor y los despachos de cada punto de venta. El historial lo escribe el servidor y no se puede modificar."
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <div className="mb-6 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard
          etiqueta="Eventos registrados"
          valor={numero(eventos.length)}
          detalle="Cambios de etapa del servidor"
          icono={<History className="h-5 w-5" />}
          tono="azul"
        />
        <StatCard
          etiqueta="Lotes"
          valor={numero(lotes.length)}
          detalle="Con su línea de tiempo"
          icono={<Boxes className="h-5 w-5" />}
          tono="verde"
        />
        <StatCard
          etiqueta="Productores"
          valor={numero(productores.length)}
          detalle="Lotes y pagos asociados"
          icono={<Users className="h-5 w-5" />}
          tono="neutral"
        />
        <StatCard
          etiqueta="Puntos de venta"
          valor={numero(puntos.length)}
          detalle="Despachos asociados"
          icono={<Store className="h-5 w-5" />}
          tono="ambar"
        />
      </div>

      <div className="mb-5 flex flex-wrap gap-2">
        {PESTANAS.map(({ id, etiqueta, icono: Icono }) => (
          <button
            key={id}
            type="button"
            onClick={() => setPestana(id)}
            className={`btn ${pestana === id ? 'bg-brand-700 text-white shadow-sm hover:bg-brand-800' : 'border border-slate-200 bg-white text-slate-700 hover:bg-slate-50'}`}
          >
            <Icono className="h-4 w-4" />
            {etiqueta}
          </button>
        ))}
      </div>

      {pestana === 'lotes' ? (
        <div className="grid gap-6 xl:grid-cols-3">
          <section className="card xl:col-span-1">
            <div className="card-header">
              <div>
                <h2 className="section-title">Lotes</h2>
                <p className="mt-0.5 text-xs text-slate-500">Selecciona un lote para ver su historial</p>
              </div>
              <span className="text-xs text-slate-500">{lotesFiltrados.length}</span>
            </div>
            <div className="space-y-2 border-b border-slate-100 p-3">
              <div className="relative">
                <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
                <input
                  className="input pl-9"
                  placeholder="Buscar por código, productor o producto…"
                  value={busqueda}
                  onChange={(evento) => setBusqueda(evento.target.value)}
                />
              </div>
              <select
                className="input"
                aria-label="Filtrar por estado"
                value={estado}
                onChange={(evento) => setEstado(evento.target.value as Estado | '')}
              >
                <option value="">Todos los estados</option>
                {ESTADOS.map((e) => (
                  <option key={e} value={e}>{ETIQUETA_ESTADO[e]}</option>
                ))}
              </select>
            </div>

            {lotesFiltrados.length === 0 ? (
              <div className="p-4">
                <EmptyState titulo="Sin lotes" descripcion="No hay lotes que coincidan con la búsqueda." />
              </div>
            ) : (
              <ul className="max-h-[560px] divide-y divide-slate-100 overflow-y-auto">
                {lotesFiltrados.map((lote) => {
                  const activo = loteSeleccionado?.id === lote.id
                  return (
                    <li key={lote.id}>
                      <button
                        type="button"
                        onClick={() => setLoteId(lote.id)}
                        className={`flex w-full items-start gap-3 px-4 py-3 text-left transition ${activo ? 'bg-brand-50/70' : 'hover:bg-slate-50'}`}
                      >
                        <span className={`mt-1 h-2 w-2 shrink-0 rounded-full ${activo ? 'bg-brand-600' : 'bg-slate-300'}`} />
                        <span className="min-w-0 flex-1">
                          <span className="flex flex-wrap items-center gap-2">
                            <span className="font-mono text-xs font-semibold text-slate-800">{lote.codigo}</span>
                            <EstadoBadge estado={lote.estado} />
                          </span>
                          <span className="mt-0.5 block truncate text-xs text-slate-500">
                            {lote.expand?.producto?.nombre ?? 'Producto'} · {lote.expand?.productor?.nombre ?? 'Productor'}
                          </span>
                          <span className="mt-0.5 block text-[11px] text-slate-400">
                            Previsto {fechaCorta(lote.fecha_prevista)}
                          </span>
                        </span>
                      </button>
                    </li>
                  )
                })}
              </ul>
            )}
          </section>

          <section className="space-y-6 xl:col-span-2">
            {!loteSeleccionado ? (
              <EmptyState titulo="Selecciona un lote" descripcion="Elige un lote de la lista para consultar su historial." />
            ) : (
              <>
                <div className="card">
                  <div className="card-header">
                    <div>
                      <div className="flex flex-wrap items-center gap-2">
                        <h2 className="font-mono text-sm font-bold text-slate-900">{loteSeleccionado.codigo}</h2>
                        <EstadoBadge estado={loteSeleccionado.estado} />
                      </div>
                      <p className="mt-0.5 text-xs text-slate-500">
                        {loteSeleccionado.expand?.producto?.nombre ?? 'Producto'} ·{' '}
                        {loteSeleccionado.expand?.productor?.nombre ?? 'Productor'}
                      </p>
                    </div>
                    <Link to={`/lotes/${loteSeleccionado.id}`} className="btn-secondary btn-sm">
                      Ver detalle del lote
                    </Link>
                  </div>
                  <div className="grid gap-px overflow-hidden rounded-b-2xl bg-slate-100 sm:grid-cols-2 lg:grid-cols-4">
                    <Dato etiqueta="Estado actual" valor={ETIQUETA_ESTADO[loteSeleccionado.estado]} detalle={DESCRIPCION_ESTADO[loteSeleccionado.estado]} />
                    <Dato etiqueta="Cantidad anunciada" valor={kg(loteSeleccionado.cantidad_estimada)} />
                    <Dato etiqueta="Fecha prevista" valor={fechaCorta(loteSeleccionado.fecha_prevista)} />
                    <Dato
                      etiqueta="Último evento"
                      valor={eventosLote.length ? fechaHora(eventosLote[0].fecha) : '—'}
                      detalle={eventosLote.length ? `${eventosLote.length} eventos` : undefined}
                    />
                  </div>
                </div>

                <div className="card">
                  <div className="card-header">
                    <div>
                      <h2 className="section-title">Línea de tiempo del lote</h2>
                      <p className="mt-0.5 text-xs text-slate-500">Cada cambio de estado con su fecha, en orden cronológico</p>
                    </div>
                    <span className="chip bg-slate-100 text-slate-600 ring-slate-200">
                      <CalendarClock className="h-3.5 w-3.5" />
                      {eventosLote.length} eventos
                    </span>
                  </div>
                  <div className="p-5">
                    <LineaTiempo eventos={eventosLote} />
                  </div>
                </div>
              </>
            )}
          </section>
        </div>
      ) : null}

      {pestana === 'productores' ? (
        <section className="card">
          <div className="card-header">
            <div>
              <h2 className="section-title">Historial por productor</h2>
              <p className="mt-0.5 text-xs text-slate-500">Lotes entregados y pagos recibidos</p>
            </div>
            <select
              className="input w-auto min-w-[260px]"
              aria-label="Seleccionar productor"
              value={productorSeleccionado?.id ?? ''}
              onChange={(evento) => setProductorId(evento.target.value)}
            >
              {productores.map((productor) => (
                <option key={productor.id} value={productor.id}>
                  {productor.codigo} · {productor.nombre}
                </option>
              ))}
            </select>
          </div>

          {!productorSeleccionado ? (
            <div className="p-5">
              <EmptyState titulo="Sin productores" descripcion="Registra productores para consultar su historial." />
            </div>
          ) : (
            <div className="space-y-6 p-5">
              <div className="grid gap-4 sm:grid-cols-3">
                <MiniDato etiqueta="Total acreditado" valor={dinero(productorSeleccionado.total_acreditado)} icono={<ReceiptText className="h-4 w-4" />} />
                <MiniDato etiqueta="Total pagado" valor={dinero(productorSeleccionado.total_pagado)} icono={<Wallet className="h-4 w-4" />} />
                <MiniDato etiqueta="Saldo pendiente" valor={dinero(productorSeleccionado.saldo)} icono={<Wallet className="h-4 w-4" />} />
              </div>

              <div>
                <div className="mb-2 flex items-center justify-between">
                  <h3 className="text-sm font-semibold text-slate-800">Lotes del productor</h3>
                  <span className="text-xs text-slate-500">{lotesProductor.length} entregas</span>
                </div>
                {lotesProductor.length === 0 ? (
                  <p className="rounded-xl border border-dashed border-slate-200 px-4 py-4 text-sm text-slate-500">
                    Este productor no tiene lotes registrados.
                  </p>
                ) : (
                  <div className="table-wrap rounded-xl border border-slate-100">
                    <table className="table">
                      <thead>
                        <tr>
                          <th className="th">Lote</th>
                          <th className="th">Producto</th>
                          <th className="th">Cantidad</th>
                          <th className="th">Estado</th>
                          <th className="th">Previsto / recepción</th>
                          <th className="th text-right">Valor</th>
                        </tr>
                      </thead>
                      <tbody>
                        {lotesProductor.map((lote) => (
                          <tr key={lote.id} className="row-hover">
                            <td className="td">
                              <Link to={`/lotes/${lote.id}`} className="font-mono text-xs font-semibold text-brand-700 hover:underline">
                                {lote.codigo}
                              </Link>
                            </td>
                            <td className="td">{lote.expand?.producto?.nombre ?? '—'}</td>
                            <td className="td">{kg(lote.cantidad_estimada)}</td>
                            <td className="td"><EstadoBadge estado={lote.estado} /></td>
                            <td className="td text-xs text-slate-500">
                              {lote.fecha_recepcion ? fechaCorta(lote.fecha_recepcion) : fechaCorta(lote.fecha_prevista)}
                            </td>
                            <td className="td text-right font-medium">{lote.valor !== null ? dinero(lote.valor) : '—'}</td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                )}
              </div>

              <div>
                <div className="mb-2 flex items-center justify-between">
                  <h3 className="text-sm font-semibold text-slate-800">Pagos recibidos</h3>
                  <span className="text-xs text-slate-500">{pagosProductor.length} pagos</span>
                </div>
                {pagosProductor.length === 0 ? (
                  <p className="rounded-xl border border-dashed border-slate-200 px-4 py-4 text-sm text-slate-500">
                    Todavía no se le han registrado pagos.
                  </p>
                ) : (
                  <div className="table-wrap rounded-xl border border-slate-100">
                    <table className="table">
                      <thead>
                        <tr>
                          <th className="th">Fecha</th>
                          <th className="th">Importe</th>
                          <th className="th">Referencia</th>
                          <th className="th">Concepto</th>
                        </tr>
                      </thead>
                      <tbody>
                        {pagosProductor.map((pago) => (
                          <tr key={pago.id} className="row-hover">
                            <td className="td whitespace-nowrap text-xs text-slate-500">{fechaHora(pago.fecha)}</td>
                            <td className="td font-semibold text-slate-800">{dinero(pago.importe)}</td>
                            <td className="td text-xs text-slate-500">{pago.referencia || '—'}</td>
                            <td className="td text-xs text-slate-500">{pago.concepto || '—'}</td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                )}
              </div>

              <div className="flex justify-end">
                <Link to={`/productores/${productorSeleccionado.id}`} className="btn-secondary btn-sm">
                  Ver ficha completa del productor
                </Link>
              </div>
            </div>
          )}
        </section>
      ) : null}

      {pestana === 'puntos' ? (
        <section className="card">
          <div className="card-header">
            <div>
              <h2 className="section-title">Historial por punto de venta</h2>
              <p className="mt-0.5 text-xs text-slate-500">Despachos enviados a cada destino</p>
            </div>
            <select
              className="input w-auto min-w-[260px]"
              aria-label="Seleccionar punto de venta"
              value={puntoSeleccionado?.id ?? ''}
              onChange={(evento) => setPuntoId(evento.target.value)}
            >
              {puntos.map((punto) => (
                <option key={punto.id} value={punto.id}>{punto.nombre}</option>
              ))}
            </select>
          </div>

          {!puntoSeleccionado ? (
            <div className="p-5">
              <EmptyState titulo="Sin puntos de venta" descripcion="Agrega puntos de venta para consultar sus despachos." />
            </div>
          ) : (
            <div className="space-y-5 p-5">
              <div className="grid gap-4 sm:grid-cols-3">
                <MiniDato etiqueta="Despachos" valor={numero(despachosPunto.length)} icono={<Truck className="h-4 w-4" />} />
                <MiniDato etiqueta="Kilos recibidos" valor={kg(kilosPunto)} icono={<Boxes className="h-4 w-4" />} />
                <MiniDato etiqueta="Ubicación" valor={puntoSeleccionado.ubicacion || 'Sin ubicación'} icono={<Store className="h-4 w-4" />} />
              </div>

              {despachosPunto.length === 0 ? (
                <p className="rounded-xl border border-dashed border-slate-200 px-4 py-5 text-sm text-slate-500">
                  Este punto de venta todavía no tiene despachos.
                </p>
              ) : (
                <div className="table-wrap rounded-xl border border-slate-100">
                  <table className="table">
                    <thead>
                      <tr>
                        <th className="th">Fecha</th>
                        <th className="th">Lote</th>
                        <th className="th">Producto</th>
                        <th className="th">Productor</th>
                        <th className="th text-right">Cantidad</th>
                      </tr>
                    </thead>
                    <tbody>
                      {despachosPunto.map((despacho) => (
                        <tr key={despacho.id} className="row-hover">
                          <td className="td whitespace-nowrap text-xs text-slate-500">{fechaHora(despacho.fecha)}</td>
                          <td className="td">
                            <Link to={`/lotes/${despacho.lote}`} className="font-mono text-xs font-semibold text-brand-700 hover:underline">
                              {despacho.expand?.lote?.codigo ?? '—'}
                            </Link>
                          </td>
                          <td className="td">{despacho.expand?.lote?.expand?.producto?.nombre ?? '—'}</td>
                          <td className="td">{despacho.expand?.lote?.expand?.productor?.nombre ?? '—'}</td>
                          <td className="td text-right font-semibold text-slate-800">{kg(despacho.cantidad)}</td>
                        </tr>
                      ))}
                    </tbody>
                    <tfoot>
                      <tr className="bg-slate-50/70">
                        <td className="td font-semibold text-slate-700" colSpan={4}>Total despachado</td>
                        <td className="td text-right font-bold text-brand-700">{kg(kilosPunto)}</td>
                      </tr>
                    </tfoot>
                  </table>
                </div>
              )}
            </div>
          )}
        </section>
      ) : null}

      <div className="mt-4 flex items-start gap-2 rounded-xl border border-sky-200 bg-sky-50/60 p-3 text-xs text-sky-900">
        <Info className="mt-0.5 h-4 w-4 shrink-0 text-sky-600" />
        <p>
          Los eventos de los lotes los genera el servidor automáticamente al validar cada cambio de
          estado. El personal no puede crearlos, modificarlos ni eliminarlos.
        </p>
      </div>
    </>
  )
}

function Dato({ etiqueta, valor, detalle }: { etiqueta: string; valor: string; detalle?: string }) {
  return (
    <div className="bg-white px-5 py-4">
      <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-500">{etiqueta}</p>
      <p className="mt-1 text-sm font-medium text-slate-800">{valor}</p>
      {detalle ? <p className="mt-0.5 text-xs text-slate-500">{detalle}</p> : null}
    </div>
  )
}

function MiniDato({ etiqueta, valor, icono }: { etiqueta: string; valor: string; icono: React.ReactNode }) {
  return (
    <div className="rounded-xl border border-slate-100 bg-slate-50/60 px-4 py-3">
      <p className="flex items-center gap-1.5 text-[11px] font-semibold uppercase tracking-wide text-slate-500">
        {icono}
        {etiqueta}
      </p>
      <p className="mt-1 text-lg font-bold text-slate-900">{valor}</p>
    </div>
  )
}
