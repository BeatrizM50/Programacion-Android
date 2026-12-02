import { useEffect, useMemo, useState } from 'react'
import { Link, useSearchParams } from 'react-router-dom'
import { Boxes, Filter, Plus, Search, X } from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { EstadoBadge } from '../../components/EstadoBadge'
import { Cargando, EmptyState, ErrorBox } from '../../components/States'
import { AccionesLote } from './AccionesLote'
import { listarLotes, listarProductores, listarProductos } from '../../services/api'
import type { Estado } from '../../models/types'
import { useApi } from '../../utils/useApi'
import { ETIQUETA_ESTADO, ESTADOS } from '../../utils/estados'
import { fechaCorta, kg } from '../../utils/formato'

export function LotesPage() {
  const [params, setParams] = useSearchParams()
  const estadoUrl = (params.get('estado') ?? '') as Estado | ''
  const [estado, setEstado] = useState<Estado | ''>(estadoUrl)
  const [producto, setProducto] = useState('')
  const [productor, setProductor] = useState('')
  const [busqueda, setBusqueda] = useState('')

  useEffect(() => {
    setEstado(estadoUrl)
  }, [estadoUrl])

  const { data, loading, error, reload } = useApi(
    async () => {
      const [lotes, productores, productos] = await Promise.all([
        listarLotes({ estado, producto, productor }),
        listarProductores(),
        listarProductos(),
      ])
      return { lotes, productores, productos }
    },
    [estado, producto, productor],
    ['lotes', 'eventos', 'productores', 'productos', 'despachos'],
  )

  const cambiarEstado = (valor: Estado | '') => {
    setEstado(valor)
    const nuevos = new URLSearchParams(params)
    if (valor) nuevos.set('estado', valor)
    else nuevos.delete('estado')
    setParams(nuevos, { replace: true })
  }

  const limpiar = () => {
    setEstado('')
    setProducto('')
    setProductor('')
    setBusqueda('')
    const nuevos = new URLSearchParams(params)
    nuevos.delete('estado')
    setParams(nuevos, { replace: true })
  }

  const lotes = useMemo(() => {
    const texto = busqueda.trim().toLowerCase()
    const lista = data?.lotes ?? []
    if (!texto) return lista
    return lista.filter(
      (lote) =>
        lote.codigo.toLowerCase().includes(texto) ||
        (lote.expand?.productor?.nombre ?? '').toLowerCase().includes(texto) ||
        (lote.expand?.producto?.nombre ?? '').toLowerCase().includes(texto),
    )
  }, [data?.lotes, busqueda])

  const hayFiltros = Boolean(estado || producto || productor || busqueda)

  return (
    <>
      <PageHeader
        titulo="Lotes"
        descripcion="Todos los lotes anunciados desde Android o registrados por el personal. Cada fila muestra las acciones permitidas según su etapa."
        acciones={
          <Link to="/lotes/nuevo" className="btn-primary">
            <Plus className="h-4 w-4" />
            Registrar lote
          </Link>
        }
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <section className="card">
        <div className="card-header">
          <div className="flex flex-wrap items-center gap-2">
            <div className="relative w-full sm:w-72">
              <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
              <input
                className="input pl-9"
                placeholder="Buscar por código o nombre…"
                value={busqueda}
                onChange={(evento) => setBusqueda(evento.target.value)}
              />
            </div>
            <select
              className="input w-auto"
              aria-label="Filtrar por estado"
              value={estado}
              onChange={(evento) => cambiarEstado(evento.target.value as Estado | '')}
            >
              <option value="">Todos los estados</option>
              {ESTADOS.map((e) => (
                <option key={e} value={e}>{ETIQUETA_ESTADO[e]}</option>
              ))}
            </select>
            <select
              className="input w-auto"
              aria-label="Filtrar por producto"
              value={producto}
              onChange={(evento) => setProducto(evento.target.value)}
            >
              <option value="">Todos los productos</option>
              {(data?.productos ?? []).map((p) => (
                <option key={p.id} value={p.id}>{p.nombre}</option>
              ))}
            </select>
            <select
              className="input w-auto"
              aria-label="Filtrar por productor"
              value={productor}
              onChange={(evento) => setProductor(evento.target.value)}
            >
              <option value="">Todos los productores</option>
              {(data?.productores ?? []).map((p) => (
                <option key={p.id} value={p.id}>{p.nombre}</option>
              ))}
            </select>
            {hayFiltros ? (
              <button type="button" className="btn-ghost btn-sm" onClick={limpiar}>
                <X className="h-3.5 w-3.5" />
                Limpiar
              </button>
            ) : null}
          </div>
          <span className="inline-flex items-center gap-1.5 text-xs text-slate-500">
            <Filter className="h-3.5 w-3.5" />
            {lotes.length} {lotes.length === 1 ? 'lote' : 'lotes'}
          </span>
        </div>

        {loading && !data ? (
          <div className="p-5"><Cargando filas={6} /></div>
        ) : lotes.length === 0 ? (
          <div className="p-5">
            <EmptyState
              titulo="No hay lotes que coincidan"
              descripcion={hayFiltros ? 'Cambia los filtros o limpia la búsqueda.' : 'Registra el primer lote o espera un anuncio desde Android.'}
              icono={<Boxes className="h-6 w-6" />}
              accion={!hayFiltros ? <Link to="/lotes/nuevo" className="btn-primary"><Plus className="h-4 w-4" />Registrar lote</Link> : undefined}
            />
          </div>
        ) : (
          <div className="table-wrap">
            <table className="table min-w-[1100px]">
              <thead>
                <tr>
                  <th className="th">Lote</th>
                  <th className="th">Productor</th>
                  <th className="th">Producto</th>
                  <th className="th text-right">Cant. estimada</th>
                  <th className="th">Fecha prevista</th>
                  <th className="th">Estado</th>
                  <th className="th">Acciones</th>
                </tr>
              </thead>
              <tbody>
                {lotes.map((lote) => (
                  <tr key={lote.id} className="row-hover align-top">
                    <td className="td">
                      <Link to={`/lotes/${lote.id}`} className="font-mono text-xs font-semibold text-brand-700 hover:underline">
                        {lote.codigo}
                      </Link>
                      {lote.expand?.productor ? (
                        <p className="mt-0.5 text-[11px] text-slate-400">{lote.expand.productor.codigo}</p>
                      ) : null}
                    </td>
                    <td className="td">
                      <p className="font-medium text-slate-800">{lote.expand?.productor?.nombre ?? '—'}</p>
                      <p className="text-xs text-slate-500">{lote.expand?.productor?.telefono ?? ''}</p>
                    </td>
                    <td className="td">{lote.expand?.producto?.nombre ?? '—'}</td>
                    <td className="td text-right">{kg(lote.cantidad_estimada)}</td>
                    <td className="td whitespace-nowrap">{fechaCorta(lote.fecha_prevista)}</td>
                    <td className="td"><EstadoBadge estado={lote.estado} /></td>
                    <td className="td">
                      <AccionesLote lote={lote} onHecho={reload} />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </>
  )
}
