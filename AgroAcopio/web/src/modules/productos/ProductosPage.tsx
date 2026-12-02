import { useEffect, useState, type FormEvent } from 'react'
import { Info, Package, Pencil, Plus, Scale, Timer } from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { StatCard } from '../../components/StatCard'
import { Modal } from '../../components/Modal'
import { useToast } from '../../components/Toast'
import { Cargando, EmptyState, ErrorBox } from '../../components/States'
import { actualizarProducto, crearProducto, getConfiguracion, listarProductos } from '../../services/api'
import { mensajeError } from '../../services/pocketbase'
import type { Producto } from '../../models/types'
import { useApi } from '../../utils/useApi'
import { dinero, fechaCorta, kg, numero } from '../../utils/formato'

interface FormularioProducto {
  nombre: string
  precio: string
  vida: string
}

const VACIO: FormularioProducto = { nombre: '', precio: '', vida: '' }

export function ProductosPage() {
  const { exito, error: avisarError } = useToast()
  const { data, loading, error, reload } = useApi(
    async () => {
      const [productos, configuracion] = await Promise.all([listarProductos(), getConfiguracion()])
      return { productos, configuracion }
    },
    [],
    ['productos', 'lotes'],
  )

  const [abierto, setAbierto] = useState(false)
  const [editando, setEditando] = useState<Producto | null>(null)
  const [formulario, setFormulario] = useState<FormularioProducto>(VACIO)
  const [errorFormulario, setErrorFormulario] = useState('')
  const [guardando, setGuardando] = useState(false)

  useEffect(() => {
    if (!abierto) return
    setFormulario(
      editando
        ? {
            nombre: editando.nombre,
            precio: String(editando.precio_kg),
            vida: String(editando.vida_util_dias),
          }
        : VACIO,
    )
    setErrorFormulario('')
  }, [abierto, editando])

  const abrirNuevo = () => {
    setEditando(null)
    setAbierto(true)
  }

  const abrirEditar = (producto: Producto) => {
    setEditando(producto)
    setAbierto(true)
  }

  const guardar = async (evento: FormEvent) => {
    evento.preventDefault()
    setErrorFormulario('')
    if (formulario.nombre.trim().length < 2) {
      setErrorFormulario('El nombre del producto es obligatorio.')
      return
    }
    const precio = Number(formulario.precio)
    if (!Number.isFinite(precio) || precio <= 0) {
      setErrorFormulario('El precio por kilogramo debe ser mayor que cero.')
      return
    }
    const vida = Number(formulario.vida)
    if (!Number.isInteger(vida) || vida < 1) {
      setErrorFormulario('La vida útil debe ser un número entero de al menos 1 día.')
      return
    }
    setGuardando(true)
    try {
      const datos = { nombre: formulario.nombre.trim(), precio_kg: precio, vida_util_dias: vida }
      if (editando) {
        await actualizarProducto(editando.id, datos)
        exito('Producto actualizado. Los lotes aceptados conservan su precio anterior.')
      } else {
        await crearProducto(datos)
        exito('Producto agregado al catálogo.')
      }
      setAbierto(false)
      reload()
    } catch (e) {
      avisarError(mensajeError(e))
    } finally {
      setGuardando(false)
    }
  }

  const productos = data?.productos ?? []
  const existenciaTotal = productos.reduce((suma, p) => suma + (p.existencia ?? 0), 0)
  const precioPromedio = productos.length
    ? productos.reduce((suma, p) => suma + p.precio_kg, 0) / productos.length
    : 0

  return (
    <>
      <PageHeader
        titulo="Catálogo de productos"
        descripcion="Productos que recibe el centro, con su precio vigente por kilogramo y su vida útil en días."
        acciones={
          <button type="button" className="btn-primary" onClick={abrirNuevo}>
            <Plus className="h-4 w-4" />
            Nuevo producto
          </button>
        }
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <div className="mb-6 grid gap-4 sm:grid-cols-3">
        <StatCard etiqueta="Productos" valor={numero(productos.length)} detalle="En el catálogo del centro" icono={<Package className="h-5 w-5" />} tono="azul" />
        <StatCard etiqueta="Existencia total" valor={kg(existenciaTotal)} detalle="Lotes aceptados y vigentes" icono={<Scale className="h-5 w-5" />} tono="verde" />
        <StatCard etiqueta="Precio promedio" valor={dinero(precioPromedio)} detalle="Por kilogramo" icono={<Timer className="h-5 w-5" />} tono="neutral" />
      </div>

      <div className="grid gap-6 xl:grid-cols-3">
        <section className="card xl:col-span-2">
          <div className="card-header">
            <div>
              <h2 className="section-title">Productos registrados</h2>
              <p className="mt-0.5 text-xs text-slate-500">El precio vigente se copia al lote cuando se acepta</p>
            </div>
          </div>

          {loading && !data ? (
            <div className="p-5"><Cargando filas={4} /></div>
          ) : productos.length === 0 ? (
            <div className="p-5">
              <EmptyState titulo="El catálogo está vacío" descripcion="Agrega el primer producto para poder registrar lotes." accion={<button type="button" className="btn-primary" onClick={abrirNuevo}><Plus className="h-4 w-4" />Nuevo producto</button>} />
            </div>
          ) : (
            <div className="table-wrap">
              <table className="table">
                <thead>
                  <tr>
                    <th className="th">Producto</th>
                    <th className="th text-right">Precio vigente/kg</th>
                    <th className="th text-right">Vida útil</th>
                    <th className="th text-right">Existencia</th>
                    <th className="th">Actualizado</th>
                    <th className="th text-right">Acciones</th>
                  </tr>
                </thead>
                <tbody>
                  {productos.map((producto) => (
                    <tr key={producto.id} className="row-hover">
                      <td className="td">
                        <div className="flex items-center gap-3">
                          <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-brand-50 text-brand-700">
                            <Package className="h-4 w-4" />
                          </span>
                          <div>
                            <p className="font-medium text-slate-800">{producto.nombre}</p>
                            <p className="text-xs text-slate-500">Se despacha primero el que vence antes</p>
                          </div>
                        </div>
                      </td>
                      <td className="td text-right font-semibold text-slate-800">{dinero(producto.precio_kg)}</td>
                      <td className="td text-right">{producto.vida_util_dias} días</td>
                      <td className="td text-right">{kg(producto.existencia)}</td>
                      <td className="td text-xs text-slate-500">{fechaCorta(producto.updated)}</td>
                      <td className="td text-right">
                        <button type="button" className="btn-secondary btn-sm" onClick={() => abrirEditar(producto)}>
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

        <aside className="space-y-6">
          <section className="card">
            <div className="card-header">
              <h2 className="section-title">Factores de calidad</h2>
            </div>
            <div className="p-5">
              <table className="table">
                <thead>
                  <tr>
                    <th className="th">Calidad</th>
                    <th className="th text-right">% del precio</th>
                  </tr>
                </thead>
                <tbody>
                  {(['A', 'B', 'C'] as const).map((calidad) => (
                    <tr key={calidad}>
                      <td className="td">
                        <span className={`chip ${calidad === 'A' ? 'bg-brand-50 text-brand-700 ring-brand-200' : calidad === 'B' ? 'bg-amber-50 text-amber-700 ring-amber-200' : 'bg-red-50 text-red-700 ring-red-200'}`}>
                          Calidad {calidad}
                        </span>
                      </td>
                      <td className="td text-right font-semibold">
                        {Math.round((data?.configuracion.factores_calidad[calidad] ?? 0) * 100)} %
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
              <p className="mt-4 rounded-lg bg-slate-50 p-3 text-xs text-slate-600">
                Valor del lote = peso neto × precio/kg × factor de calidad.
              </p>
            </div>
          </section>

          <section className="card border-sky-200 bg-sky-50/50">
            <div className="flex gap-3 p-4">
              <Info className="mt-0.5 h-5 w-5 shrink-0 text-sky-600" />
              <p className="text-xs leading-relaxed text-sky-900">
                Si cambia el precio del tomate, se actualiza el precio vigente para los próximos lotes, pero <strong>no cambia el precio ya fijado</strong> en los lotes aceptados anteriormente.
              </p>
            </div>
          </section>
        </aside>
      </div>

      <Modal
        abierto={abierto}
        onCerrar={() => setAbierto(false)}
        titulo={editando ? 'Editar producto' : 'Nuevo producto'}
        descripcion={editando ? 'Los cambios de precio no afectan a los lotes ya aceptados.' : 'Agrega un producto al catálogo del centro.'}
        footer={
          <>
            <button type="button" className="btn-secondary" onClick={() => setAbierto(false)} disabled={guardando}>Cancelar</button>
            <button type="submit" form="form-producto" className="btn-primary" disabled={guardando}>
              {guardando ? 'Guardando…' : editando ? 'Guardar cambios' : 'Agregar producto'}
            </button>
          </>
        }
      >
        <form id="form-producto" className="space-y-4" onSubmit={guardar} noValidate>
          <div>
            <label className="label" htmlFor="producto-nombre">Nombre del producto</label>
            <input
              id="producto-nombre"
              className="input"
              value={formulario.nombre}
              onChange={(evento) => setFormulario((actual) => ({ ...actual, nombre: evento.target.value }))}
              placeholder="Tomate"
            />
          </div>
          <div className="grid gap-4 sm:grid-cols-2">
            <div>
              <label className="label" htmlFor="producto-precio">Precio vigente por kg</label>
              <div className="relative">
                <span className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-sm font-semibold text-slate-400">$</span>
                <input
                  id="producto-precio"
                  className="input pl-7"
                  value={formulario.precio}
                  onChange={(evento) => setFormulario((actual) => ({ ...actual, precio: evento.target.value }))}
                  inputMode="decimal"
                  placeholder="45.00"
                />
              </div>
            </div>
            <div>
              <label className="label" htmlFor="producto-vida">Vida útil en días</label>
              <input
                id="producto-vida"
                className="input"
                value={formulario.vida}
                onChange={(evento) => setFormulario((actual) => ({ ...actual, vida: evento.target.value }))}
                inputMode="numeric"
                placeholder="5"
              />
              <p className="mt-1 text-xs text-slate-500">Se usa para calcular el vencimiento del lote.</p>
            </div>
          </div>
          {errorFormulario ? <p className="rounded-lg bg-red-50 px-3 py-2 text-xs font-medium text-red-700">{errorFormulario}</p> : null}
        </form>
      </Modal>
    </>
  )
}
