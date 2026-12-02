import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { Plus, Search, UserRound, Users, Wallet } from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { StatCard } from '../../components/StatCard'
import { Cargando, EmptyState, ErrorBox } from '../../components/States'
import { listarProductores } from '../../services/api'
import type { Productor } from '../../models/types'
import { useApi } from '../../utils/useApi'
import { dinero, iniciales, numero } from '../../utils/formato'

function avatarColor(nombre: string): string {
  const colores = [
    'bg-brand-100 text-brand-800',
    'bg-sky-100 text-sky-800',
    'bg-amber-100 text-amber-800',
    'bg-violet-100 text-violet-800',
    'bg-rose-100 text-rose-800',
    'bg-teal-100 text-teal-800',
  ]
  let suma = 0
  for (const letra of nombre) suma += letra.charCodeAt(0)
  return colores[suma % colores.length]
}

export function ProductoresPage() {
  const { data, loading, error, reload } = useApi(listarProductores, [], ['productores', 'lotes', 'pagos'])
  const [busqueda, setBusqueda] = useState('')

  const productores = useMemo(() => {
    const texto = busqueda.trim().toLowerCase()
    const lista = data ?? []
    if (!texto) return lista
    return lista.filter(
      (p) =>
        p.nombre.toLowerCase().includes(texto) ||
        p.codigo.toLowerCase().includes(texto) ||
        p.telefono.includes(texto),
    )
  }, [data, busqueda])

  const deudaTotal = (data ?? []).reduce((suma, p) => suma + p.saldo, 0)
  const conSaldo = (data ?? []).filter((p) => p.saldo > 0).length

  return (
    <>
      <PageHeader
        titulo="Productores"
        descripcion="Personas registradas por el centro. El código de productor lo genera el servidor y es el que se entrega para usar la app Android."
        acciones={
          <Link to="/productores/nuevo" className="btn-primary">
            <Plus className="h-4 w-4" />
            Registrar productor
          </Link>
        }
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <div className="mb-6 grid gap-4 sm:grid-cols-3">
        <StatCard etiqueta="Productores" valor={numero(data?.length)} detalle="Registrados en el centro" icono={<Users className="h-5 w-5" />} tono="azul" />
        <StatCard etiqueta="Deuda total" valor={dinero(deudaTotal)} detalle="Saldo pendiente acumulado" icono={<Wallet className="h-5 w-5" />} tono="ambar" />
        <StatCard etiqueta="Con saldo pendiente" valor={numero(conSaldo)} detalle="Productores a los que se les debe" icono={<UserRound className="h-5 w-5" />} tono="verde" />
      </div>

      <section className="card">
        <div className="card-header">
          <div className="relative w-full max-w-sm">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
            <input
              className="input pl-9"
              placeholder="Buscar por nombre o código…"
              value={busqueda}
              onChange={(evento) => setBusqueda(evento.target.value)}
            />
          </div>
          <span className="text-xs text-slate-500">{productores.length} de {data?.length ?? 0}</span>
        </div>

        {loading && !data ? (
          <div className="p-5"><Cargando filas={5} /></div>
        ) : productores.length === 0 ? (
          <div className="p-5">
            <EmptyState
              titulo={busqueda ? 'No se encontraron productores' : 'Todavía no hay productores'}
              descripcion={busqueda ? 'Prueba con otro nombre, código o teléfono.' : 'Registra al primer productor para que pueda identificarse en la app.'}
              accion={!busqueda ? <Link to="/productores/nuevo" className="btn-primary"><Plus className="h-4 w-4" />Registrar productor</Link> : undefined}
            />
          </div>
        ) : (
          <div className="table-wrap">
            <table className="table">
              <thead>
                <tr>
                  <th className="th">Productor</th>
                  <th className="th">Código</th>
                  <th className="th">Teléfono</th>
                  <th className="th">Saldo pendiente</th>
                  <th className="th text-right">Acciones</th>
                </tr>
              </thead>
              <tbody>
                {productores.map((productor: Productor) => (
                  <tr key={productor.id} className="row-hover">
                    <td className="td">
                      <div className="flex items-center gap-3">
                        <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-full text-xs font-bold ${avatarColor(productor.nombre)}`}>
                          {iniciales(productor.nombre)}
                        </span>
                        <div className="min-w-0">
                          <p className="truncate font-medium text-slate-800">{productor.nombre}</p>
                          <p className="truncate text-xs text-slate-500">{productor.ubicacion || 'Sin ubicación'}</p>
                        </div>
                      </div>
                    </td>
                    <td className="td">
                      <span className="rounded-md bg-slate-100 px-2 py-1 font-mono text-xs font-semibold text-slate-700">
                        {productor.codigo}
                      </span>
                    </td>
                    <td className="td font-mono text-xs">{productor.telefono}</td>
                    <td className="td">
                      <span className={`font-semibold ${productor.saldo > 0 ? 'text-amber-700' : 'text-brand-700'}`}>
                        {dinero(productor.saldo)}
                      </span>
                    </td>
                    <td className="td text-right">
                      <Link to={`/productores/${productor.id}`} className="btn-secondary btn-sm">
                        Ver detalle
                      </Link>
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
