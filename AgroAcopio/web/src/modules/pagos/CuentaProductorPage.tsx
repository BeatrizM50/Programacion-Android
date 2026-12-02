import { useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { ArrowLeft, BadgeDollarSign, CheckCircle2, ReceiptText, Wallet } from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { StatCard } from '../../components/StatCard'
import { EstadoBadge } from '../../components/EstadoBadge'
import { Cargando, EmptyState, ErrorBox } from '../../components/States'
import { RegistrarPagoModal } from './RegistrarPagoModal'
import { listarLotesDeProductor, listarPagos, obtenerProductor } from '../../services/api'
import { useApi } from '../../utils/useApi'
import { dinero, fechaCorta, fechaHora, kg } from '../../utils/formato'

export function CuentaProductorPage() {
  const { id = '' } = useParams()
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
  const [pagoAbierto, setPagoAbierto] = useState(false)

  if (loading && !data) {
    return (
      <>
        <PageHeader titulo="Cuenta del productor" />
        <Cargando filas={6} />
      </>
    )
  }

  if (error && !data) {
    return (
      <>
        <PageHeader
          titulo="Cuenta del productor"
          volver={<Link to="/cuentas" className="inline-flex items-center gap-1.5 text-sm font-medium text-slate-500 hover:text-slate-700"><ArrowLeft className="h-4 w-4" />Volver a cuentas</Link>}
        />
        <ErrorBox mensaje={error} onReintentar={reload} />
      </>
    )
  }

  const { productor, lotes, pagos } = data!
  const aceptados = lotes.filter((lote) => lote.estado === 'aceptado')

  return (
    <>
      <PageHeader
        titulo={productor.nombre}
        descripcion={`Cuenta del productor ${productor.codigo}: lotes acreditados e historial de pagos.`}
        volver={
          <Link to="/cuentas" className="inline-flex items-center gap-1.5 text-sm font-medium text-slate-500 hover:text-slate-700">
            <ArrowLeft className="h-4 w-4" />
            Volver a cuentas y pagos
          </Link>
        }
        acciones={
          <>
            <Link to={`/productores/${productor.id}`} className="btn-secondary">Ver ficha</Link>
            <button type="button" className="btn-primary" onClick={() => setPagoAbierto(true)} disabled={productor.saldo <= 0}>
              <BadgeDollarSign className="h-4 w-4" />
              Registrar pago
            </button>
          </>
        }
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <div className="mb-6 grid gap-4 sm:grid-cols-3">
        <StatCard etiqueta="Total acreditado" valor={dinero(productor.total_acreditado)} detalle="Lotes aceptados" icono={<ReceiptText className="h-5 w-5" />} tono="verde" />
        <StatCard etiqueta="Total pagado" valor={dinero(productor.total_pagado)} detalle="Pagos entregados" icono={<CheckCircle2 className="h-5 w-5" />} tono="azul" />
        <StatCard etiqueta="Saldo pendiente" valor={dinero(productor.saldo)} detalle={productor.saldo > 0 ? 'Todavía falta por pagar' : 'Cuenta al día'} icono={<Wallet className="h-5 w-5" />} tono={productor.saldo > 0 ? 'ambar' : 'neutral'} />
      </div>

      <div className="grid gap-6">
        <section className="card">
          <div className="card-header">
            <div>
              <h2 className="section-title">Lotes acreditados</h2>
              <p className="mt-0.5 text-xs text-slate-500">Lotes aceptados que suman al total acreditado</p>
            </div>
            <span className="chip bg-brand-50 text-brand-700 ring-brand-200">{aceptados.length} aceptados</span>
          </div>
          {aceptados.length === 0 ? (
            <div className="p-5">
              <EmptyState titulo="Sin lotes acreditados" descripcion="El productor todavía no tiene lotes aceptados." />
            </div>
          ) : (
            <div className="table-wrap">
              <table className="table">
                <thead>
                  <tr>
                    <th className="th">Lote</th>
                    <th className="th">Producto</th>
                    <th className="th">Peso neto</th>
                    <th className="th">Calidad</th>
                    <th className="th">Precio/kg</th>
                    <th className="th text-right">Valor</th>
                  </tr>
                </thead>
                <tbody>
                  {aceptados.map((lote) => (
                    <tr key={lote.id} className="row-hover">
                      <td className="td">
                        <Link to={`/lotes/${lote.id}`} className="font-mono text-xs font-semibold text-brand-700 hover:underline">{lote.codigo}</Link>
                        <p className="mt-0.5 text-[11px] text-slate-400">Recepción {fechaCorta(lote.fecha_recepcion)}</p>
                      </td>
                      <td className="td">{lote.expand?.producto?.nombre ?? '—'}</td>
                      <td className="td">{kg(lote.peso_neto)}</td>
                      <td className="td">{lote.calidad ? <span className="chip bg-slate-100 text-slate-700 ring-slate-200">Calidad {lote.calidad}</span> : '—'}</td>
                      <td className="td">{dinero(lote.precio_kg)}</td>
                      <td className="td text-right font-semibold text-slate-800">{dinero(lote.valor)}</td>
                    </tr>
                  ))}
                </tbody>
                <tfoot>
                  <tr className="bg-slate-50/70">
                    <td className="td font-semibold" colSpan={5}>Total acreditado</td>
                    <td className="td text-right font-bold text-brand-700">{dinero(productor.total_acreditado)}</td>
                  </tr>
                </tfoot>
              </table>
            </div>
          )}
        </section>

        <section className="card">
          <div className="card-header">
            <div>
              <h2 className="section-title">Historial de pagos</h2>
              <p className="mt-0.5 text-xs text-slate-500">Importe, fecha y referencia de cada pago</p>
            </div>
            <button type="button" className="btn-primary btn-sm" onClick={() => setPagoAbierto(true)} disabled={productor.saldo <= 0}>
              <BadgeDollarSign className="h-3.5 w-3.5" />
              Registrar pago
            </button>
          </div>
          {pagos.length === 0 ? (
            <div className="p-5">
              <EmptyState titulo="Sin pagos" descripcion="Todavía no se le ha entregado dinero a este productor." />
            </div>
          ) : (
            <div className="table-wrap">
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
                      <td className="td text-sm text-slate-500">{pago.referencia || '—'}</td>
                      <td className="td text-sm text-slate-500">{pago.concepto || '—'}</td>
                    </tr>
                  ))}
                </tbody>
                <tfoot>
                  <tr className="bg-slate-50/70">
                    <td className="td font-semibold" colSpan={1}>Total pagado</td>
                    <td className="td font-bold text-slate-800">{dinero(productor.total_pagado)}</td>
                    <td className="td" colSpan={2} />
                  </tr>
                </tfoot>
              </table>
            </div>
          )}
        </section>

        <section className="card bg-gradient-to-br from-brand-900 to-brand-950 p-5 text-white">
          <div className="flex flex-wrap items-center justify-between gap-4">
            <div>
              <p className="text-xs font-semibold uppercase tracking-[0.16em] text-brand-300">Saldo pendiente</p>
              <p className="mt-1 text-3xl font-bold">{dinero(productor.saldo)}</p>
              <p className="mt-1 text-sm text-brand-100/70">
                {productor.saldo > 0
                  ? `Total acreditado ${dinero(productor.total_acreditado)} − total pagado ${dinero(productor.total_pagado)}.`
                  : 'La cuenta está al día: no queda deuda pendiente.'}
              </p>
            </div>
            <button
              type="button"
              className="btn bg-white text-brand-800 hover:bg-brand-50"
              onClick={() => setPagoAbierto(true)}
              disabled={productor.saldo <= 0}
            >
              <BadgeDollarSign className="h-4 w-4" />
              Registrar pago
            </button>
          </div>
        </section>
      </div>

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
