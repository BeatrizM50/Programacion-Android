import { useEffect, useMemo, useState, type FormEvent } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { ArrowLeft, Check, ClipboardCheck, Info, PackagePlus, TriangleAlert } from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { EstadoBadge } from '../../components/EstadoBadge'
import { useToast } from '../../components/Toast'
import { Cargando, ErrorBox } from '../../components/States'
import { crearLote, listarLotes, listarProductores, listarProductos } from '../../services/api'
import { mensajeError } from '../../services/pocketbase'
import type { Lote } from '../../models/types'
import { useApi } from '../../utils/useApi'
import { fechaCorta, hoyISO, kg } from '../../utils/formato'

export function RegistrarLotePage() {
  const navegar = useNavigate()
  const { exito, error: avisarError } = useToast()
  const { data, loading, error } = useApi(
    async () => {
      const [productores, productos, lotes] = await Promise.all([
        listarProductores(),
        listarProductos(),
        listarLotes(),
      ])
      return { productores, productos, lotes }
    },
    [],
    ['productores', 'productos'],
  )

  const [productorId, setProductorId] = useState('')
  const [productoId, setProductoId] = useState('')
  const [cantidad, setCantidad] = useState('')
  const [fecha, setFecha] = useState(hoyISO())
  const [errorLocal, setErrorLocal] = useState('')
  const [enviando, setEnviando] = useState(false)
  const [creado, setCreado] = useState<Lote | null>(null)

  useEffect(() => {
    if (creado || !data) return
    if (!productoId && data.productos[0]) setProductoId(data.productos[0].id)
  }, [data, productoId, creado])

  const anunciadosDelProductor = useMemo(() => {
    if (!productorId) return [] as Lote[]
    return (data?.lotes ?? []).filter(
      (lote) => lote.productor === productorId && lote.estado === 'anunciado',
    )
  }, [data?.lotes, productorId])

  const enviar = async (evento: FormEvent) => {
    evento.preventDefault()
    setErrorLocal('')
    if (!productorId) {
      setErrorLocal('Selecciona el productor que realiza la entrega.')
      return
    }
    if (!productoId) {
      setErrorLocal('Selecciona el producto recibido.')
      return
    }
    const valor = Number(cantidad)
    if (!Number.isFinite(valor) || valor <= 0) {
      setErrorLocal('La cantidad estimada debe ser mayor que cero.')
      return
    }
    if (!fecha || fecha < hoyISO()) {
      setErrorLocal('La fecha prevista no puede ser anterior a hoy.')
      return
    }
    setEnviando(true)
    try {
      const lote = await crearLote({
        productor: productorId,
        producto: productoId,
        cantidad_estimada: Math.round(valor * 1000) / 1000,
        fecha_prevista: fecha,
      })
      setCreado(lote)
      exito(`Lote ${lote.codigo} registrado.`)
    } catch (e) {
      avisarError(mensajeError(e))
    } finally {
      setEnviando(false)
    }
  }

  const reiniciar = () => {
    setCreado(null)
    setCantidad('')
    setFecha(hoyISO())
    setProductorId('')
    setErrorLocal('')
  }

  if (loading && !data) {
    return (
      <>
        <PageHeader titulo="Registrar nuevo lote" />
        <Cargando filas={6} />
      </>
    )
  }

  if (error && !data) {
    return (
      <>
        <PageHeader
          titulo="Registrar nuevo lote"
          volver={<Link to="/lotes" className="inline-flex items-center gap-1.5 text-sm font-medium text-slate-500 hover:text-slate-700"><ArrowLeft className="h-4 w-4" />Volver a lotes</Link>}
        />
        <ErrorBox mensaje={error} />
      </>
    )
  }

  return (
    <>
      <PageHeader
        titulo="Registrar nuevo lote"
        descripcion="Registra la entrega de un productor en el centro de acopio."
        volver={
          <Link to="/lotes" className="inline-flex items-center gap-1.5 text-sm font-medium text-slate-500 hover:text-slate-700">
            <ArrowLeft className="h-4 w-4" />
            Volver a lotes
          </Link>
        }
      />

      <div className="grid gap-6 lg:grid-cols-3">
        <section className="card lg:col-span-2">
          {creado ? (
            <div className="p-6">
              <div className="rounded-2xl border border-brand-200 bg-brand-50/60 p-6 text-center">
                <span className="mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-brand-600 text-white">
                  <Check className="h-6 w-6" />
                </span>
                <h3 className="mt-3 text-lg font-bold text-brand-900">Lote registrado correctamente</h3>
                <p className="mt-1 text-sm text-brand-800/80">Código de lote</p>
                <p className="mt-1 font-mono text-4xl font-black tracking-wider text-brand-700">{creado.codigo}</p>
                <div className="mt-3 inline-flex items-center gap-2 rounded-full bg-white px-3 py-1.5 text-xs font-semibold text-brand-800 ring-1 ring-brand-200">
                  Estado <EstadoBadge estado={creado.estado} className="!px-2 !py-0.5 !text-[11px]" />
                </div>
                <p className="mt-3 text-xs text-brand-800/70">
                  El lote nace en estado <strong>Anunciado</strong>. Ahora registra el pesaje en Recepción y control para pasarlo a Recibido.
                </p>
                <div className="mt-5 flex flex-wrap justify-center gap-2">
                  <button type="button" className="btn-secondary" onClick={reiniciar}>Registrar otro lote</button>
                  <button type="button" className="btn-secondary" onClick={() => navegar('/lotes')}>Ver lotes</button>
                  <button type="button" className="btn-primary" onClick={() => navegar('/recepcion')}>
                    <ClipboardCheck className="h-4 w-4" />
                    Ir a recepción y control
                  </button>
                </div>
              </div>
            </div>
          ) : (
            <form className="card-body space-y-5" onSubmit={enviar} noValidate>
              <div>
                <label className="label" htmlFor="lote-productor">Productor</label>
                <select
                  id="lote-productor"
                  className="input"
                  value={productorId}
                  onChange={(evento) => setProductorId(evento.target.value)}
                >
                  <option value="">Selecciona el productor…</option>
                  {(data?.productores ?? []).map((productor) => (
                    <option key={productor.id} value={productor.id}>
                      {productor.codigo} · {productor.nombre}
                    </option>
                  ))}
                </select>
                <p className="mt-1 text-xs text-slate-500">El productor debe estar registrado previamente por el centro.</p>
              </div>

              {anunciadosDelProductor.length > 0 ? (
                <div className="rounded-xl border border-amber-200 bg-amber-50 p-4">
                  <p className="flex items-start gap-2 text-xs font-medium text-amber-900">
                    <TriangleAlert className="mt-0.5 h-4 w-4 shrink-0" />
                    Este productor ya anunció una entrega desde la app. No crees otro lote: localiza el anuncio y registra su recepción.
                  </p>
                  <ul className="mt-2 space-y-1.5">
                    {anunciadosDelProductor.map((lote) => (
                      <li key={lote.id} className="flex flex-wrap items-center gap-2 text-xs text-amber-900">
                        <Link to={`/lotes/${lote.id}`} className="font-mono font-semibold underline">{lote.codigo}</Link>
                        <span>·</span>
                        <span>{lote.expand?.producto?.nombre}</span>
                        <span>·</span>
                        <span>{kg(lote.cantidad_estimada)}</span>
                        <span>·</span>
                        <span>llegada {fechaCorta(lote.fecha_prevista)}</span>
                      </li>
                    ))}
                  </ul>
                </div>
              ) : null}

              <div className="grid gap-4 sm:grid-cols-2">
                <div>
                  <label className="label" htmlFor="lote-producto">Producto</label>
                  <select
                    id="lote-producto"
                    className="input"
                    value={productoId}
                    onChange={(evento) => setProductoId(evento.target.value)}
                  >
                    <option value="">Selecciona el producto…</option>
                    {(data?.productos ?? []).map((producto) => (
                      <option key={producto.id} value={producto.id}>{producto.nombre}</option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="label" htmlFor="lote-cantidad">Cantidad estimada (kg)</label>
                  <input
                    id="lote-cantidad"
                    className="input"
                    value={cantidad}
                    onChange={(evento) => setCantidad(evento.target.value)}
                    inputMode="decimal"
                    placeholder="100"
                  />
                </div>
              </div>

              <div className="max-w-xs">
                <label className="label" htmlFor="lote-fecha">Fecha prevista de llegada</label>
                <input
                  id="lote-fecha"
                  type="date"
                  className="input"
                  value={fecha}
                  min={hoyISO()}
                  onChange={(evento) => setFecha(evento.target.value)}
                />
                <p className="mt-1 text-xs text-slate-500">No puede ser anterior a hoy.</p>
              </div>

              <div className="rounded-xl bg-slate-50 p-3 text-xs text-slate-600">
                <p className="flex items-start gap-2">
                  <Info className="mt-0.5 h-4 w-4 shrink-0 text-slate-400" />
                  El código del lote lo genera el servidor. No se escribe en este formulario.
                </p>
              </div>

              {errorLocal ? <p className="rounded-lg bg-red-50 px-3 py-2 text-xs font-medium text-red-700">{errorLocal}</p> : null}

              <div className="flex flex-wrap justify-end gap-2">
                <Link to="/lotes" className="btn-secondary">Cancelar</Link>
                <button type="submit" className="btn-primary" disabled={enviando}>
                  <PackagePlus className="h-4 w-4" />
                  {enviando ? 'Registrando…' : 'Registrar lote'}
                </button>
              </div>
            </form>
          )}
        </section>

        <aside className="space-y-4">
          <section className="card">
            <div className="card-header">
              <h2 className="section-title">Qué ocurre al registrar</h2>
            </div>
            <ol className="space-y-3.5 p-5 text-sm text-slate-600">
              {[
                'Se comprueba que se haya seleccionado un productor y un producto.',
                'Se valida que la cantidad sea mayor que cero y la fecha no sea pasada.',
                'La información se envía a PocketBase.',
                'El servidor genera un código único de lote.',
                'El lote nace en estado «Anunciado».',
                'Aparece en «Lotes» y pasa al proceso de recepción y control.',
              ].map((texto, indice) => (
                <li key={texto} className="flex gap-3">
                  <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-brand-100 text-xs font-bold text-brand-700">{indice + 1}</span>
                  <span>{texto}</span>
                </li>
              ))}
            </ol>
          </section>
          <section className="card border-amber-200 bg-amber-50/50 p-4">
            <p className="flex items-start gap-2 text-xs leading-relaxed text-amber-900">
              <TriangleAlert className="mt-0.5 h-4 w-4 shrink-0 text-amber-600" />
              Si el productor anunció previamente la entrega desde Android, el lote ya existe en estado Anunciado. No crees otro: búscalo y registra su recepción.
            </p>
          </section>
        </aside>
      </div>
    </>
  )
}
