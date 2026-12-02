import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { BadgeDollarSign, CheckCircle2, Search, Wallet } from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { StatCard } from '../../components/StatCard'
import { Cargando, EmptyState, ErrorBox } from '../../components/States'
import { RegistrarPagoModal } from './RegistrarPagoModal'
import { listarPagos, listarProductores } from '../../services/api'
import { useApi } from '../../utils/useApi'
import { dinero, numero } from '../../utils/formato'

export function CuentasPage() {
  const { data, loading, error, reload } = useApi(
    async () => {
      const [productores, pagos] = await Promise.all([listarProductores(), listarPagos()])
      return { productores, pagos }
    },
    [],
    ['productores', 'pagos', 'lotes'],
  )
  const [busqueda, setBusqueda] = useState('')
  const [pagoAbierto, setPagoAbierto] = useState(false)

  const productores = useMemo(() => {
    const texto = busqueda.trim().toLowerCase()
    const lista = data?.productores ?? []
    if (!texto) return lista
    return lista.filter((p) => p.nombre.toLowerCase().includes(texto) || p.codigo.toLowerCase().includes(texto))
  }, [data, busqueda])

  const totales = (data?.productores ?? []).reduce(
    (acc, p) => ({
      acreditado: acc.acreditado + p.total_acreditado,
      pagado: acc.pagado + p.total_pagado,
      saldo: acc.saldo + p.saldo,
    }),
    { acreditado: 0, pagado: 0, saldo: 0 },
  )

  const pagosPorProductor = useMemo(() => {
    const mapa = new Map<string, number>()
    for (const pago of data?.pagos ?? []) mapa.set(pago.productor, (mapa.get(pago.productor) ?? 0) + 1)
    return mapa
  }, [data?.pagos])

  return (
    <>
      <PageHeader
        titulo="Cuentas y pagos"
        descripcion="Consulta cuánto se le debe a cada productor y registra los pagos. Los pagos no se pueden editar ni borrar."
        acciones={
          <button type="button" className="btn-primary" onClick={() => setPagoAbierto(true)} disabled={!data?.productores.some((p) => p.saldo > 0)}>
            <BadgeDollarSign className="h-4 w-4" />
            Registrar pago
          </button>
        }
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <div className="mb-6 grid gap-4 sm:grid-cols-3">
        <StatCard etiqueta="Total acreditado" valor={dinero(totales.acreditado)} detalle="Valor de todos los lotes aceptados" icono={<CheckCircle2 className="h-5 w-5" />} tono="verde" />
        <StatCard etiqueta="Total pagado" valor={dinero(totales.pagado)} detalle={`${numero(data?.pagos.length)} pagos registrados`} icono={<BadgeDollarSign className="h-5 w-5" />} tono="azul" />
        <StatCard etiqueta="Saldo pendiente" valor={dinero(totales.saldo)} detalle="Deuda total con los productores" icono={<Wallet className="h-5 w-5" />} tono={totales.saldo > 0 ? 'ambar' : 'neutral'} />
      </div>

      <section className="card">
        <div className="card-header">
          <div className="relative w-full max-w-sm">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
            <input
              className="input pl-9"
              placeholder="Buscar productor por nombre o código…"
              value={busqueda}
              onChange={(evento) => setBusqueda(evento.target.value)}
            />
          </div>
          <span className="text-xs text-slate-500">{productores.length} productores</span>
        </div>

        {loading && !data ? (
          <div className="p-5"><Cargando filas={5} /></div>
        ) : productores.length === 0 ? (
          <div className="p-5">
            <EmptyState titulo="No se encontraron productores" descripcion="Prueba con otro nombre o código." />
          </div>
        ) : (
          <div className="table-wrap">
            <table className="table">
              <thead>
                <tr>
                  <th className="th">Productor</th>
                  <th className="th">Código</th>
                  <th className="th text-right">Total acreditado</th>
                  <th className="th text-right">Total pagado</th>
                  <th className="th text-right">Saldo pendiente</th>
                  <th className="th text-right">Acciones</th>
                </tr>
              </thead>
              <tbody>
                {productores.map((productor) => (
                  <tr key={productor.id} className="row-hover">
                    <td className="td">
                      <p className="font-medium text-slate-800">{productor.nombre}</p>
                      <p className="text-xs text-slate-500">{pagosPorProductor.get(productor.id) ?? 0} pagos registrados</p>
                    </td>
                    <td className="td">
                      <span className="rounded-md bg-slate-100 px-2 py-1 font-mono text-xs font-semibold text-slate-700">{productor.codigo}</span>
                    </td>
                    <td className="td text-right">{dinero(productor.total_acreditado)}</td>
                    <td className="td text-right">{dinero(productor.total_pagado)}</td>
                    <td className="td text-right">
                      <span className={`chip ${productor.saldo > 0 ? 'bg-amber-50 text-amber-700 ring-amber-200' : 'bg-brand-50 text-brand-700 ring-brand-200'}`}>
                        {productor.saldo > 0 ? dinero(productor.saldo) : 'Al día'}
                      </span>
                    </td>
                    <td className="td text-right">
                      <Link to={`/cuentas/${productor.id}`} className="btn-secondary btn-sm">Ver cuenta</Link>
                    </td>
                  </tr>
                ))}
              </tbody>
              <tfoot>
                <tr className="bg-slate-50/70">
                  <td className="td font-semibold text-slate-700" colSpan={2}>Totales</td>
                  <td className="td text-right font-semibold">{dinero(totales.acreditado)}</td>
                  <td className="td text-right font-semibold">{dinero(totales.pagado)}</td>
                  <td className="td text-right font-bold text-amber-700">{dinero(totales.saldo)}</td>
                  <td className="td" />
                </tr>
              </tfoot>
            </table>
          </div>
        )}
      </section>

      <RegistrarPagoModal
        abierto={pagoAbierto}
        onCerrar={() => setPagoAbierto(false)}
        productores={data?.productores ?? []}
        onRegistrado={reload}
      />
    </>
  )
}
