import { useEffect, useState, type FormEvent } from 'react'
import { Info, MapPin, Pencil, Plus, Store, Truck } from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { StatCard } from '../../components/StatCard'
import { Modal } from '../../components/Modal'
import { useToast } from '../../components/Toast'
import { Cargando, EmptyState, ErrorBox } from '../../components/States'
import {
  actualizarPuntoVenta,
  crearPuntoVenta,
  listarDespachos,
  listarPuntosVenta,
} from '../../services/api'
import { mensajeError } from '../../services/pocketbase'
import type { PuntoVenta } from '../../models/types'
import { useApi } from '../../utils/useApi'
import { fechaCorta, numero } from '../../utils/formato'

interface FormularioPunto {
  nombre: string
  ubicacion: string
}

const VACIO: FormularioPunto = { nombre: '', ubicacion: '' }

export function PuntosVentaPage() {
  const { exito, error: avisarError } = useToast()
  const { data, loading, error, reload } = useApi(
    async () => {
      const [puntos, despachos] = await Promise.all([listarPuntosVenta(), listarDespachos()])
      return { puntos, despachos }
    },
    [],
    ['puntos_venta', 'despachos'],
  )

  const [abierto, setAbierto] = useState(false)
  const [editando, setEditando] = useState<PuntoVenta | null>(null)
  const [formulario, setFormulario] = useState<FormularioPunto>(VACIO)
  const [errorFormulario, setErrorFormulario] = useState('')
  const [guardando, setGuardando] = useState(false)

  useEffect(() => {
    if (!abierto) return
    setFormulario(editando ? { nombre: editando.nombre, ubicacion: editando.ubicacion } : VACIO)
    setErrorFormulario('')
  }, [abierto, editando])

  const abrirNuevo = () => {
    setEditando(null)
    setAbierto(true)
  }

  const abrirEditar = (punto: PuntoVenta) => {
    setEditando(punto)
    setAbierto(true)
  }

  const guardar = async (evento: FormEvent) => {
    evento.preventDefault()
    setErrorFormulario('')
    if (formulario.nombre.trim().length < 2) {
      setErrorFormulario('El nombre del punto de venta es obligatorio.')
      return
    }
    setGuardando(true)
    try {
      const datos = { nombre: formulario.nombre.trim(), ubicacion: formulario.ubicacion.trim() || undefined }
      if (editando) {
        await actualizarPuntoVenta(editando.id, datos)
        exito('Punto de venta actualizado.')
      } else {
        await crearPuntoVenta(datos)
        exito('Punto de venta agregado.')
      }
      setAbierto(false)
      reload()
    } catch (e) {
      avisarError(mensajeError(e))
    } finally {
      setGuardando(false)
    }
  }

  const puntos = data?.puntos ?? []
  const despachos = data?.despachos ?? []
  const despachosPorPunto = new Map<string, number>()
  for (const despacho of despachos) {
    despachosPorPunto.set(despacho.punto_venta, (despachosPorPunto.get(despacho.punto_venta) ?? 0) + 1)
  }

  return (
    <>
      <PageHeader
        titulo="Puntos de venta"
        descripcion="Destinos a los que el centro envía los productos despachados."
        acciones={
          <button type="button" className="btn-primary" onClick={abrirNuevo}>
            <Plus className="h-4 w-4" />
            Agregar punto de venta
          </button>
        }
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <div className="mb-6 grid gap-4 sm:grid-cols-3">
        <StatCard etiqueta="Puntos de venta" valor={numero(puntos.length)} detalle="Destinos registrados" icono={<Store className="h-5 w-5" />} tono="azul" />
        <StatCard etiqueta="Despachos registrados" valor={numero(despachos.length)} detalle="Salidas hacia los puntos" icono={<Truck className="h-5 w-5" />} tono="verde" />
        <StatCard etiqueta="Puntos con despachos" valor={numero(puntos.filter((p) => (despachosPorPunto.get(p.id) ?? 0) > 0).length)} detalle="No se pueden eliminar" icono={<MapPin className="h-5 w-5" />} tono="neutral" />
      </div>

      <section className="card">
        <div className="card-header">
          <div>
            <h2 className="section-title">Puntos existentes</h2>
            <p className="mt-0.5 text-xs text-slate-500">Los puntos con despachos asociados no se eliminan: se conserva el historial.</p>
          </div>
        </div>

        {loading && !data ? (
          <div className="p-5"><Cargando filas={4} /></div>
        ) : puntos.length === 0 ? (
          <div className="p-5">
            <EmptyState titulo="No hay puntos de venta" descripcion="Agrega el primer destino para poder registrar despachos." accion={<button type="button" className="btn-primary" onClick={abrirNuevo}><Plus className="h-4 w-4" />Agregar punto</button>} />
          </div>
        ) : (
          <div className="table-wrap">
            <table className="table">
              <thead>
                <tr>
                  <th className="th">Punto de venta</th>
                  <th className="th">Dirección u otros datos</th>
                  <th className="th text-right">Despachos</th>
                  <th className="th">Registrado</th>
                  <th className="th text-right">Acciones</th>
                </tr>
              </thead>
              <tbody>
                {puntos.map((punto) => (
                  <tr key={punto.id} className="row-hover">
                    <td className="td">
                      <div className="flex items-center gap-3">
                        <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-sky-50 text-sky-700">
                          <Store className="h-4 w-4" />
                        </span>
                        <span className="font-medium text-slate-800">{punto.nombre}</span>
                      </div>
                    </td>
                    <td className="td text-slate-600">{punto.ubicacion || '—'}</td>
                    <td className="td text-right">{numero(despachosPorPunto.get(punto.id) ?? 0)}</td>
                    <td className="td text-xs text-slate-500">{fechaCorta(punto.created)}</td>
                    <td className="td text-right">
                      <button type="button" className="btn-secondary btn-sm" onClick={() => abrirEditar(punto)}>
                        <Pencil className="h-3.5 w-3.5" />
                        Editar
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </section>

      <div className="mt-4 flex items-start gap-2 rounded-xl border border-sky-200 bg-sky-50/60 p-3 text-xs text-sky-900">
        <Info className="mt-0.5 h-4 w-4 shrink-0 text-sky-600" />
        No se permite eliminar un punto de venta que tenga despachos asociados. Si un destino deja de usarse, simplemente no se selecciona en nuevos despachos.
      </div>

      <Modal
        abierto={abierto}
        onCerrar={() => setAbierto(false)}
        titulo={editando ? 'Editar punto de venta' : 'Nuevo punto de venta'}
        footer={
          <>
            <button type="button" className="btn-secondary" onClick={() => setAbierto(false)} disabled={guardando}>Cancelar</button>
            <button type="submit" form="form-punto" className="btn-primary" disabled={guardando}>
              {guardando ? 'Guardando…' : editando ? 'Guardar cambios' : 'Agregar punto'}
            </button>
          </>
        }
      >
        <form id="form-punto" className="space-y-4" onSubmit={guardar} noValidate>
          <div>
            <label className="label" htmlFor="punto-nombre">Nombre del punto de venta</label>
            <input
              id="punto-nombre"
              className="input"
              value={formulario.nombre}
              onChange={(evento) => setFormulario((actual) => ({ ...actual, nombre: evento.target.value }))}
              placeholder="Mercado Central"
            />
          </div>
          <div>
            <label className="label" htmlFor="punto-ubicacion">Dirección u otros datos <span className="font-normal normal-case text-slate-400">(opcional)</span></label>
            <input
              id="punto-ubicacion"
              className="input"
              value={formulario.ubicacion}
              onChange={(evento) => setFormulario((actual) => ({ ...actual, ubicacion: evento.target.value }))}
              placeholder="Calle 12, reparto Centro"
            />
          </div>
          {errorFormulario ? <p className="rounded-lg bg-red-50 px-3 py-2 text-xs font-medium text-red-700">{errorFormulario}</p> : null}
        </form>
      </Modal>
    </>
  )
}
