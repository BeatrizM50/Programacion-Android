import { useEffect, useState, type FormEvent } from 'react'
import { Link, useParams } from 'react-router-dom'
import {
  ArrowLeft,
  BadgeDollarSign,
  CheckCircle2,
  MapPin,
  Pencil,
  Phone,
  Plus,
  ReceiptText,
  Wallet,
} from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { StatCard } from '../../components/StatCard'
import { EstadoBadge } from '../../components/EstadoBadge'
import { Modal } from '../../components/Modal'
import { useToast } from '../../components/Toast'
import { Cargando, EmptyState, ErrorBox } from '../../components/States'
import {
  actualizarProductor,
  buscarProductorPorTelefono,
  listarLotesDeProductor,
  listarPagos,
  obtenerProductor,
} from '../../services/api'
import { mensajeError } from '../../services/pocketbase'
import type { Productor } from '../../models/types'
import { useApi } from '../../utils/useApi'
import { dinero, fechaCorta, fechaHora, iniciales, kg, numero } from '../../utils/formato'
import { normalizarTelefono, telefonoValido } from '../../utils/validacion'
import { RegistrarPagoModal } from '../pagos/RegistrarPagoModal'

function avatarColor(nombre: string): string {
  const colores = ['bg-brand-100 text-brand-800', 'bg-sky-100 text-sky-800', 'bg-amber-100 text-amber-800', 'bg-violet-100 text-violet-800']
  let suma = 0
  for (const letra of nombre) suma += letra.charCodeAt(0)
  return colores[suma % colores.length]
}

export function ProductorDetallePage() {
  const { id = '' } = useParams()
  const { exito, error: avisarError } = useToast()
  const { data, loading, error, reload } = useApi(
    async () => {
      const [productor, lotes, pagos] = await Promise.all([
        obtenerProductor(id),
        listarLotesDeProductor(id),
        listarPagos(id),
      ])
      return { productor, lotes, pagos }
    },
    [id],
    ['productores', 'lotes', 'pagos'],
  )

  const [editarAbierto, setEditarAbierto] = useState(false)
  const [pagoAbierto, setPagoAbierto] = useState(false)
  const [nombre, setNombre] = useState('')
  const [telefono, setTelefono] = useState('')
  const [ubicacion, setUbicacion] = useState('')
  const [errorEdicion, setErrorEdicion] = useState('')
  const [guardando, setGuardando] = useState(false)

  useEffect(() => {
    if (!editarAbierto || !data?.productor) return
    setNombre(data.productor.nombre)
    setTelefono(data.productor.telefono)
    setUbicacion(data.productor.ubicacion)
    setErrorEdicion('')
  }, [editarAbierto, data?.productor])

  if (loading && !data) {
    return (
      <>
        <PageHeader titulo="Detalle del productor" />
        <Cargando filas={6} />
      </>
    )
  }

  if (error && !data) {
    return (
      <>
        <PageHeader
          titulo="Detalle del productor"
          volver={<Link to="/productores" className="inline-flex items-center gap-1.5 text-sm font-medium text-slate-500 hover:text-slate-700"><ArrowLeft className="h-4 w-4" />Volver a productores</Link>}
        />
        <ErrorBox mensaje={error} onReintentar={reload} />
      </>
    )
  }

  const { productor, lotes, pagos } = data!
  const aceptados = lotes.filter((l) => l.estado === 'aceptado')

  const guardarEdicion = async (evento: FormEvent) => {
    evento.preventDefault()
    setErrorEdicion('')
    if (nombre.trim().length < 2) {
      setErrorEdicion('El nombre del productor es obligatorio.')
      return
    }
    if (!telefonoValido(telefono)) {
      setErrorEdicion('El teléfono debe tener exactamente 8 dígitos.')
      return
    }
    setGuardando(true)
    try {
      const existente = await buscarProductorPorTelefono(telefono, productor.id)
      if (existente) {
        setErrorEdicion('Ese teléfono ya está registrado por otro productor.')
        return
      }
      await actualizarProductor(productor.id, {
        nombre: nombre.trim(),
        telefono,
        ubicacion: ubicacion.trim() || undefined,
      })
      exito('Datos del productor actualizados.')
      setEditarAbierto(false)
      reload()
    } catch (e) {
      avisarError(mensajeError(e))
    } finally {
      setGuardando(false)
    }
  }

  return (
    <>
      <PageHeader
        titulo={productor.nombre}
        descripcion="Ficha del productor, sus lotes y el estado de su cuenta."
        volver={
          <Link to="/productores" className="inline-flex items-center gap-1.5 text-sm font-medium text-slate-500 hover:text-slate-700">
            <ArrowLeft className="h-4 w-4" />
            Volver a productores
          </Link>
        }
        acciones={
          <>
            <button type="button" className="btn-secondary" onClick={() => setEditarAbierto(true)}>
              <Pencil className="h-4 w-4" />
              Editar datos
            </button>
            <button type="button" className="btn-primary" onClick={() => setPagoAbierto(true)} disabled={productor.saldo <= 0}>
              <BadgeDollarSign className="h-4 w-4" />
              Registrar pago
            </button>
          </>
        }
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <section className="card mb-6 p-5">
        <div className="flex flex-wrap items-center gap-4">
          <span className={`flex h-14 w-14 items-center justify-center rounded-2xl text-lg font-bold ${avatarColor(productor.nombre)}`}>
            {iniciales(productor.nombre)}
          </span>
          <div className="min-w-0 flex-1">
            <div className="flex flex-wrap items-center gap-2">
              <h2 className="text-lg font-bold text-slate-900">{productor.nombre}</h2>
              <span className="rounded-md bg-slate-100 px-2 py-0.5 font-mono text-xs font-semibold text-slate-700">{productor.codigo}</span>
              {productor.saldo > 0 ? (
                <span className="chip bg-amber-50 text-amber-700 ring-amber-200">Con saldo pendiente</span>
              ) : (
                <span className="chip bg-brand-50 text-brand-700 ring-brand-200"><CheckCircle2 className="h-3.5 w-3.5" />Cuenta al día</span>
              )}
            </div>
            <div className="mt-1.5 flex flex-wrap gap-x-5 gap-y-1 text-sm text-slate-500">
              <span className="inline-flex items-center gap-1.5"><Phone className="h-3.5 w-3.5" />{productor.telefono}</span>
              <span className="inline-flex items-center gap-1.5"><MapPin className="h-3.5 w-3.5" />{productor.ubicacion || 'Sin ubicación'}</span>
              <span className="text-xs">Registrado el {fechaCorta(productor.created)}</span>
            </div>
          </div>
        </div>
      </section>

      <div className="mb-6 grid gap-4 sm:grid-cols-3">
        <StatCard etiqueta="Total acreditado" valor={dinero(productor.total_acreditado)} detalle={`${numero(aceptados.length)} lotes aceptados`} icono={<ReceiptText className="h-5 w-5" />} tono="verde" />
        <StatCard etiqueta="Total pagado" valor={dinero(productor.total_pagado)} detalle={`${numero(pagos.length)} pagos registrados`} icono={<CheckCircle2 className="h-5 w-5" />} tono="azul" />
        <StatCard etiqueta="Saldo pendiente" valor={dinero(productor.saldo)} detalle={productor.saldo > 0 ? 'Falta por pagar' : 'Sin deuda'} icono={<Wallet className="h-5 w-5" />} tono={productor.saldo > 0 ? 'ambar' : 'neutral'} />
      </div>

      <div className="grid gap-6 xl:grid-cols-2">
        <section className="card">
          <div className="card-header">
            <div>
              <h2 className="section-title">Lotes del productor</h2>
              <p className="mt-0.5 text-xs text-slate-500">{lotes.length} entregas registradas</p>
            </div>
            <Link to="/lotes" className="text-xs font-semibold text-brand-700 hover:text-brand-800">Ir a lotes →</Link>
          </div>
          {lotes.length === 0 ? (
            <div className="p-5">
              <EmptyState titulo="Este productor no tiene lotes" descripcion="Todavía no ha anunciado ni entregado cosechas." />
            </div>
          ) : (
            <div className="table-wrap max-h-[460px] overflow-y-auto">
              <table className="table">
                <thead>
                  <tr>
                    <th className="th">Lote</th>
                    <th className="th">Producto</th>
                    <th className="th">Cantidad</th>
                    <th className="th">Estado</th>
                    <th className="th text-right">Valor</th>
                  </tr>
                </thead>
                <tbody>
                  {lotes.map((lote) => (
                    <tr key={lote.id} className="row-hover">
                      <td className="td">
                        <Link to={`/lotes/${lote.id}`} className="font-mono text-xs font-semibold text-brand-700 hover:underline">
                          {lote.codigo}
                        </Link>
                        <p className="mt-0.5 text-[11px] text-slate-400">{fechaCorta(lote.fecha_prevista)}</p>
                      </td>
                      <td className="td">{lote.expand?.producto?.nombre ?? '—'}</td>
                      <td className="td">{kg(lote.cantidad_estimada)}</td>
                      <td className="td"><EstadoBadge estado={lote.estado} /></td>
                      <td className="td text-right font-medium">{lote.valor !== null ? dinero(lote.valor) : '—'}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </section>

        <section className="card">
          <div className="card-header">
            <div>
              <h2 className="section-title">Historial de pagos</h2>
              <p className="mt-0.5 text-xs text-slate-500">Pagos recibidos por el productor</p>
            </div>
            <button type="button" className="btn-secondary btn-sm" onClick={() => setPagoAbierto(true)} disabled={productor.saldo <= 0}>
              <Plus className="h-3.5 w-3.5" />
              Registrar pago
            </button>
          </div>
          {pagos.length === 0 ? (
            <div className="p-5">
              <EmptyState titulo="Sin pagos registrados" descripcion="Cuando se le pague al productor, aparecerá aquí." />
            </div>
          ) : (
            <div className="table-wrap max-h-[460px] overflow-y-auto">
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
                  {pagos.map((pago) => (
                    <tr key={pago.id} className="row-hover">
                      <td className="td whitespace-nowrap">{fechaHora(pago.fecha)}</td>
                      <td className="td font-semibold text-slate-800">{dinero(pago.importe)}</td>
                      <td className="td text-xs text-slate-500">{pago.referencia || '—'}</td>
                      <td className="td text-xs text-slate-500">{pago.concepto || '—'}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </section>
      </div>

      <Modal
        abierto={editarAbierto}
        onCerrar={() => setEditarAbierto(false)}
        titulo="Editar productor"
        descripcion="El código de productor no se puede cambiar."
        footer={
          <>
            <button type="button" className="btn-secondary" onClick={() => setEditarAbierto(false)} disabled={guardando}>Cancelar</button>
            <button type="submit" form="form-editar-productor" className="btn-primary" disabled={guardando}>
              {guardando ? 'Guardando…' : 'Guardar cambios'}
            </button>
          </>
        }
      >
        <form id="form-editar-productor" className="space-y-4" onSubmit={guardarEdicion} noValidate>
          <div className="rounded-xl bg-slate-50 px-4 py-3">
            <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-500">Código</p>
            <p className="font-mono text-sm font-semibold text-slate-800">{productor.codigo}</p>
          </div>
          <div>
            <label className="label" htmlFor="edit-nombre">Nombre completo</label>
            <input id="edit-nombre" className="input" value={nombre} onChange={(e) => setNombre(e.target.value)} />
          </div>
          <div className="grid gap-4 sm:grid-cols-2">
            <div>
              <label className="label" htmlFor="edit-telefono">Teléfono</label>
              <input id="edit-telefono" className="input font-mono" value={telefono} maxLength={8} inputMode="numeric" onChange={(e) => setTelefono(normalizarTelefono(e.target.value))} />
            </div>
            <div>
              <label className="label" htmlFor="edit-ubicacion">Ubicación</label>
              <input id="edit-ubicacion" className="input" value={ubicacion} onChange={(e) => setUbicacion(e.target.value)} />
            </div>
          </div>
          {errorEdicion ? <p className="rounded-lg bg-red-50 px-3 py-2 text-xs font-medium text-red-700">{errorEdicion}</p> : null}
        </form>
      </Modal>

      <RegistrarPagoModal
        abierto={pagoAbierto}
        onCerrar={() => setPagoAbierto(false)}
        productores={[productor]}
        productorFijo={productor}
        onRegistrado={reload}
      />
    </>
  )
}
