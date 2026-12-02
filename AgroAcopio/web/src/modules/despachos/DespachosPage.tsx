import { useMemo, useState, type FormEvent } from 'react'
import { Link } from 'react-router-dom'
import {
  AlertTriangle,
  ArrowRight,
  CalendarClock,
  CheckCircle2,
  PackageCheck,
  Scale,
  Truck,
  Warehouse,
} from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { StatCard } from '../../components/StatCard'
import { Cargando, EmptyState, ErrorBox } from '../../components/States'
import { useToast } from '../../components/Toast'
import {
  crearDespacho,
  listarDespachos,
  listarLotes,
  listarPuntosVenta,
  listarProductos,
} from '../../services/api'
import { mensajeError } from '../../services/pocketbase'
import type { Lote } from '../../models/types'
import { useApi } from '../../utils/useApi'
import { fechaCorta, fechaHora, kg, numero } from '../../utils/formato'

export function DespachosPage() {
  const { exito, error: avisarError } = useToast()
  const { data, loading, error, reload } = useApi(
    async () => {
      const [productos, puntos, lotes, despachos] = await Promise.all([
        listarProductos(),
        listarPuntosVenta(),
        listarLotes({ estado: 'aceptado' }),
        listarDespachos(),
      ])
      return { productos, puntos, lotes, despachos }
    },
    [],
    ['lotes', 'despachos', 'productos', 'puntos_venta'],
  )

  const [productoId, setProductoId] = useState('')
  const [loteId, setLoteId] = useState('')
  const [puntoId, setPuntoId] = useState('')
  const [cantidad, setCantidad] = useState('')
  const [errorLocal, setErrorLocal] = useState('')
  const [enviando, setEnviando] = useState(false)

  const productos = data?.productos ?? []
  const puntos = data?.puntos ?? []
  const despachos = data?.despachos ?? []

  const lotesProducto = useMemo(() => {
    if (!productoId) return [] as Lote[]
    return (data?.lotes ?? [])
      .filter((lote) => lote.producto === productoId && (lote.existencia ?? 0) > 0)
      .sort((a, b) => String(a.vencimiento ?? '').localeCompare(String(b.vencimiento ?? '')))
  }, [data?.lotes, productoId])

  const loteSeleccionado = lotesProducto.find((lote) => lote.id === loteId) ?? null
  const primerLote = lotesProducto[0] ?? null
  const bloqueoFefo = Boolean(loteSeleccionado && primerLote && primerLote.id !== loteSeleccionado.id)
  const existencia = loteSeleccionado?.existencia ?? 0

  const cambiarProducto = (valor: string) => {
    setProductoId(valor)
    setLoteId('')
    setErrorLocal('')
  }

  const enviar = async (evento: FormEvent) => {
    evento.preventDefault()
    setErrorLocal('')

    if (!productoId) {
      setErrorLocal('Selecciona el producto que se va a despachar.')
      return
    }
    if (!loteSeleccionado) {
      setErrorLocal('Selecciona el lote de origen.')
      return
    }
    if (!puntoId) {
      setErrorLocal('Selecciona el punto de venta de destino.')
      return
    }
    const valor = Number(cantidad)
    if (!Number.isFinite(valor) || valor <= 0) {
      setErrorLocal('La cantidad a despachar debe ser mayor que cero.')
      return
    }
    if (loteSeleccionado.vencido) {
      setErrorLocal(`El lote ${loteSeleccionado.codigo} está vencido y no puede despacharse.`)
      return
    }
    if (valor > existencia) {
      setErrorLocal(
        `Existencia insuficiente: el lote ${loteSeleccionado.codigo} solo tiene ${kg(existencia)}.`,
      )
      return
    }
    if (bloqueoFefo && primerLote) {
      setErrorLocal(
        `FEFO: primero debe despacharse el lote ${primerLote.codigo}, que vence antes (${fechaCorta(primerLote.vencimiento)}).`,
      )
      return
    }

    setEnviando(true)
    try {
      await crearDespacho({
        lote: loteSeleccionado.id,
        punto_venta: puntoId,
        cantidad: Math.round(valor * 1000) / 1000,
      })
      exito(
        `Despacho registrado: ${kg(valor)} del lote ${loteSeleccionado.codigo}.`,
      )
      setCantidad('')
      reload()
    } catch (e) {
      avisarError(mensajeError(e))
    } finally {
      setEnviando(false)
    }
  }

  if (loading && !data) {
    return (
      <>
        <PageHeader titulo="Despachos" />
        <Cargando filas={6} />
      </>
    )
  }

  if (error && !data) {
    return (
      <>
        <PageHeader titulo="Despachos" />
        <ErrorBox mensaje={error} onReintentar={reload} />
      </>
    )
  }

  const kilosDespachados = despachos.reduce((suma, despacho) => suma + despacho.cantidad, 0)
  const puntosConDespacho = new Set(despachos.map((despacho) => despacho.punto_venta)).size

  return (
    <>
      <PageHeader
        titulo="Despachos"
        descripcion="Registra las salidas de productos hacia los puntos de venta. El servidor comprueba existencia, vencimiento y el orden FEFO."
        acciones={
          <Link to="/inventario" className="btn-secondary">
            <Warehouse className="h-4 w-4" />
            Ver inventario
          </Link>
        }
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <div className="mb-6 grid gap-4 sm:grid-cols-3">
        <StatCard
          etiqueta="Despachos registrados"
          valor={numero(despachos.length)}
          detalle="Salidas hacia puntos de venta"
          icono={<Truck className="h-5 w-5" />}
          tono="azul"
        />
        <StatCard
          etiqueta="Kilos despachados"
          valor={kg(kilosDespachados)}
          detalle="Suma de todas las salidas"
          icono={<Scale className="h-5 w-5" />}
          tono="verde"
        />
        <StatCard
          etiqueta="Puntos con despachos"
          valor={numero(puntosConDespacho)}
          detalle={`${puntos.length} puntos registrados`}
          icono={<PackageCheck className="h-5 w-5" />}
          tono="neutral"
        />
      </div>

      <div className="grid gap-6 xl:grid-cols-3">
        <section className="card xl:col-span-1">
          <div className="card-header">
            <div>
              <h2 className="section-title">Registrar despacho</h2>
              <p className="mt-0.5 text-xs text-slate-500">Salida de un lote aceptado</p>
            </div>
          </div>

          <form className="card-body space-y-4" onSubmit={enviar} noValidate>
            <div>
              <label className="label" htmlFor="despacho-producto">Producto</label>
              <select
                id="despacho-producto"
                className="input"
                value={productoId}
                onChange={(evento) => cambiarProducto(evento.target.value)}
              >
                <option value="">Selecciona el producto…</option>
                {productos.map((producto) => (
                  <option key={producto.id} value={producto.id}>{producto.nombre}</option>
                ))}
              </select>
            </div>

            <div>
              <label className="label" htmlFor="despacho-lote">Lote de origen</label>
              <select
                id="despacho-lote"
                className="input"
                value={loteId}
                onChange={(evento) => {
                  setLoteId(evento.target.value)
                  setErrorLocal('')
                }}
                disabled={!productoId || lotesProducto.length === 0}
              >
                <option value="">
                  {!productoId
                    ? 'Primero selecciona un producto'
                    : lotesProducto.length === 0
                      ? 'Sin lotes con existencia'
                      : 'Selecciona el lote…'}
                </option>
                {lotesProducto.map((lote) => (
                  <option key={lote.id} value={lote.id}>
                    {lote.codigo} · vence {fechaCorta(lote.vencimiento)} · {kg(lote.existencia)}
                  </option>
                ))}
              </select>
              <p className="mt-1 text-xs text-slate-500">
                Solo aparecen lotes aceptados, vigentes y con existencia.
              </p>
            </div>

            {loteSeleccionado ? (
              <div className="rounded-xl bg-slate-50 p-3 text-xs text-slate-600">
                <div className="flex items-center justify-between gap-2">
                  <span>Existencia disponible</span>
                  <strong className="text-slate-800">{kg(existencia)}</strong>
                </div>
                <div className="mt-1 flex items-center justify-between gap-2">
                  <span>Vencimiento</span>
                  <strong className="text-slate-800">{fechaCorta(loteSeleccionado.vencimiento)}</strong>
                </div>
                <div className="mt-1 flex items-center justify-between gap-2">
                  <span>Calidad</span>
                  <strong className="text-slate-800">{loteSeleccionado.calidad || '—'}</strong>
                </div>
              </div>
            ) : null}

            {bloqueoFefo && primerLote ? (
              <div className="flex items-start gap-2 rounded-xl border border-amber-200 bg-amber-50 p-3 text-xs text-amber-900">
                <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0" />
                <p>
                  Por la regla FEFO debe salir primero el lote <strong>{primerLote.codigo}</strong>,
                  que vence el {fechaCorta(primerLote.vencimiento)} y tiene {kg(primerLote.existencia)}.
                </p>
              </div>
            ) : null}

            <div>
              <label className="label" htmlFor="despacho-punto">Punto de venta</label>
              <select
                id="despacho-punto"
                className="input"
                value={puntoId}
                onChange={(evento) => setPuntoId(evento.target.value)}
              >
                <option value="">Selecciona el destino…</option>
                {puntos.map((punto) => (
                  <option key={punto.id} value={punto.id}>{punto.nombre}</option>
                ))}
              </select>
            </div>

            <div>
              <label className="label" htmlFor="despacho-cantidad">Cantidad en kilogramos</label>
              <input
                id="despacho-cantidad"
                className="input"
                value={cantidad}
                onChange={(evento) => setCantidad(evento.target.value)}
                inputMode="decimal"
                placeholder="0"
              />
              {loteSeleccionado ? (
                <p className="mt-1 text-xs text-slate-500">Máximo disponible: {kg(existencia)}</p>
              ) : null}
            </div>

            {errorLocal ? (
              <p className="rounded-lg bg-red-50 px-3 py-2 text-xs font-medium text-red-700">{errorLocal}</p>
            ) : null}

            <div className="flex justify-end">
              <button type="submit" className="btn-primary" disabled={enviando}>
                <Truck className="h-4 w-4" />
                {enviando ? 'Registrando…' : 'Registrar despacho'}
              </button>
            </div>
          </form>

          <div className="border-t border-slate-100 px-5 py-4">
            <p className="flex items-start gap-2 text-xs leading-relaxed text-slate-500">
              <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-brand-600" />
              El servidor vuelve a comprobar todas las condiciones. Si algo falla, no se registra el despacho.
            </p>
          </div>
        </section>

        <section className="card xl:col-span-2">
          <div className="card-header">
            <div>
              <h2 className="section-title">Salidas registradas</h2>
              <p className="mt-0.5 text-xs text-slate-500">
                Cada despacho conserva el lote de origen, el destino, la cantidad y la fecha.
              </p>
            </div>
            <span className="chip bg-brand-50 text-brand-700 ring-brand-200">
              {kg(kilosDespachados)}
            </span>
          </div>

          {despachos.length === 0 ? (
            <div className="p-5">
              <EmptyState
                titulo="Todavía no hay despachos"
                descripcion="Registra la primera salida de un lote aceptado hacia un punto de venta."
                icono={<Truck className="h-6 w-6" />}
              />
            </div>
          ) : (
            <div className="table-wrap">
              <table className="table min-w-[760px]">
                <thead>
                  <tr>
                    <th className="th">Fecha</th>
                    <th className="th">Lote</th>
                    <th className="th">Producto</th>
                    <th className="th">Punto de venta</th>
                    <th className="th text-right">Cantidad</th>
                  </tr>
                </thead>
                <tbody>
                  {despachos.map((despacho) => (
                    <tr key={despacho.id} className="row-hover">
                      <td className="td whitespace-nowrap text-xs text-slate-500">
                        {fechaHora(despacho.fecha)}
                      </td>
                      <td className="td">
                        <Link
                          to={`/lotes/${despacho.lote}`}
                          className="font-mono text-xs font-semibold text-brand-700 hover:underline"
                        >
                          {despacho.expand?.lote?.codigo ?? '—'}
                        </Link>
                      </td>
                      <td className="td">{despacho.expand?.lote?.expand?.producto?.nombre ?? '—'}</td>
                      <td className="td">{despacho.expand?.punto_venta?.nombre ?? '—'}</td>
                      <td className="td text-right font-semibold text-slate-800">{kg(despacho.cantidad)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}

          <div className="border-t border-slate-100 px-5 py-3">
            <Link
              to="/inventario"
              className="inline-flex items-center gap-1.5 text-xs font-semibold text-brand-700 hover:text-brand-800"
            >
              Consultar existencias actualizadas
              <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          </div>
        </section>
      </div>

      <div className="mt-4 flex items-start gap-2 rounded-xl border border-sky-200 bg-sky-50/60 p-3 text-xs text-sky-900">
        <CalendarClock className="mt-0.5 h-4 w-4 shrink-0 text-sky-600" />
        <p>
          <strong>Regla FEFO:</strong> no se puede despachar un lote mientras exista otro del mismo
          producto, con existencia, que venza antes. Tampoco se pueden despachar lotes vencidos.
        </p>
      </div>
    </>
  )
}
