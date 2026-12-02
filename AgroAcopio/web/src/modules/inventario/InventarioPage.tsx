import { Link } from 'react-router-dom'
import { AlertTriangle, ArrowRight, CalendarClock, Package, Warehouse } from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { StatCard } from '../../components/StatCard'
import { Cargando, EmptyState, ErrorBox } from '../../components/States'
import { getInventario, listarLotes, listarProductores } from '../../services/api'
import { useApi } from '../../utils/useApi'
import { fechaCorta, kg, numero } from '../../utils/formato'

export function InventarioPage() {
  const { data, loading, error, reload } = useApi(
    async () => {
      const [inventario, productores, lotesAceptados] = await Promise.all([
        getInventario(),
        listarProductores(),
        listarLotes({ estado: 'aceptado' }),
      ])
      return { inventario, productores, lotesAceptados }
    },
    [],
    ['lotes', 'despachos', 'productos', 'productores'],
  )

  if (loading && !data) {
    return (
      <>
        <PageHeader titulo="Inventario" />
        <Cargando filas={6} />
      </>
    )
  }

  if (error && !data) {
    return (
      <>
        <PageHeader titulo="Inventario" />
        <ErrorBox mensaje={error} onReintentar={reload} />
      </>
    )
  }

  const { inventario, productores, lotesAceptados } = data!
  const nombreProductor = new Map(productores.map((p) => [p.id, p.nombre]))
  const lotePorId = new Map(lotesAceptados.map((l) => [l.id, l]))
  const totalKilos = inventario.items.reduce((suma, item) => suma + item.kilos, 0)
  const todosLosLotes = inventario.items.flatMap((item) => item.lotes)
  const porVencer = todosLosLotes.filter((lote) => lote.por_vencer).length
  const vencidos = todosLosLotes.filter((lote) => lote.vencido).length

  return (
    <>
      <PageHeader
        titulo="Inventario"
        descripcion="Cuánto hay de cada producto, de qué lotes sale y cuándo vence. Solo se consideran lotes aceptados, descontando sus despachos."
        acciones={<Link to="/despachos" className="btn-primary">Registrar despacho<ArrowRight className="h-4 w-4" /></Link>}
      />

      {error ? <div className="mb-4"><ErrorBox mensaje={error} onReintentar={reload} /></div> : null}

      <div className="mb-6 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard etiqueta="Existencia total" valor={kg(totalKilos)} detalle="Kilos disponibles (sin vencidos)" icono={<Warehouse className="h-5 w-5" />} tono="verde" />
        <StatCard etiqueta="Lotes con existencia" valor={numero(todosLosLotes.length)} detalle={`${inventario.items.filter((i) => i.kilos > 0).length} productos`} icono={<Package className="h-5 w-5" />} tono="azul" />
        <StatCard etiqueta="Por vencer" valor={numero(porVencer)} detalle="Vencen en 2 días o menos" icono={<CalendarClock className="h-5 w-5" />} tono={porVencer ? 'ambar' : 'neutral'} />
        <StatCard etiqueta="Vencidos" valor={numero(vencidos)} detalle="No se pueden despachar" icono={<AlertTriangle className="h-5 w-5" />} tono={vencidos ? 'rojo' : 'neutral'} />
      </div>

      {inventario.items.length === 0 ? (
        <EmptyState titulo="El inventario está vacío" descripcion="Todavía no hay productos registrados en el catálogo." />
      ) : (
        <section className="card overflow-hidden">
          <div className="card-header">
            <div>
              <h2 className="section-title">Existencias por producto y lote</h2>
              <p className="mt-0.5 text-xs text-slate-500">Ordenado por fecha de vencimiento: primero el que vence antes (FEFO).</p>
            </div>
            <span className="chip bg-brand-50 text-brand-700 ring-brand-200">{kg(totalKilos)}</span>
          </div>

          <div className="table-wrap">
            <table className="table min-w-[1000px]">
              <thead>
                <tr>
                  <th className="th">Producto / Lote</th>
                  <th className="th">Productor</th>
                  <th className="th">Calidad</th>
                  <th className="th">Recepción</th>
                  <th className="th">Vencimiento</th>
                  <th className="th">Días</th>
                  <th className="th text-right">Existencia</th>
                </tr>
              </thead>
              <tbody>
                {inventario.items.map((item) => (
                  <ProductoFilas
                    key={item.producto_id}
                    item={item}
                    nombreProductor={nombreProductor}
                    lotePorId={lotePorId}
                  />
                ))}
              </tbody>
              <tfoot>
                <tr className="bg-slate-50/70">
                  <td className="td font-semibold text-slate-700" colSpan={6}>Total disponible</td>
                  <td className="td text-right font-bold text-brand-700">{kg(totalKilos)}</td>
                </tr>
              </tfoot>
            </table>
          </div>
        </section>
      )}

      <div className="mt-4 flex items-start gap-2 rounded-xl border border-slate-200 bg-white p-3 text-xs text-slate-600">
        <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0 text-amber-500" />
        Los lotes vencidos siguen visibles en el historial, pero no se pueden despachar. Los kilos vencidos no cuentan como existencia disponible.
      </div>
    </>
  )
}

function ProductoFilas({
  item,
  nombreProductor,
  lotePorId,
}: {
  item: {
    producto_id: string
    producto: string
    kilos: number
    lotes: Array<{
      lote_id: string
      codigo: string
      productor: string
      calidad: string
      existencia: number
      vencimiento: string
      dias_para_vencer: number
      vencido: boolean
      por_vencer: boolean
    }>
  }
  nombreProductor: Map<string, string>
  lotePorId: Map<string, { fecha_recepcion: string }>
}) {
  return (
    <>
      <tr className="bg-brand-50/40">
        <td className="td" colSpan={6}>
          <div className="flex items-center gap-2">
            <Package className="h-4 w-4 text-brand-700" />
            <span className="font-bold text-slate-800">{item.producto}</span>
            <span className="text-xs text-slate-500">{item.lotes.length} {item.lotes.length === 1 ? 'lote' : 'lotes'}</span>
          </div>
        </td>
        <td className="td text-right font-bold text-brand-800">{kg(item.kilos)}</td>
      </tr>
      {item.lotes.length === 0 ? (
        <tr>
          <td className="td text-xs text-slate-500" colSpan={7}>Sin existencias disponibles.</td>
        </tr>
      ) : (
        item.lotes.map((lote) => {
          const fechaRecepcion = lotePorId.get(lote.lote_id)?.fecha_recepcion
          return (
            <tr
              key={lote.lote_id}
              className={`row-hover ${lote.vencido ? 'bg-red-50/40' : lote.por_vencer ? 'bg-amber-50/40' : ''}`}
            >
              <td className="td pl-9">
                <Link to={`/lotes/${lote.lote_id}`} className="font-mono text-xs font-semibold text-brand-700 hover:underline">
                  {lote.codigo}
                </Link>
                {lote.vencido ? <span className="ml-2 chip bg-red-50 text-red-700 ring-red-200">Vencido</span> : null}
                {lote.por_vencer ? <span className="ml-2 chip bg-amber-50 text-amber-700 ring-amber-200">Por vencer</span> : null}
              </td>
              <td className="td text-slate-700">{nombreProductor.get(lote.productor) ?? '—'}</td>
              <td className="td">
                <span className={`chip ${lote.calidad === 'A' ? 'bg-brand-50 text-brand-700 ring-brand-200' : lote.calidad === 'B' ? 'bg-amber-50 text-amber-700 ring-amber-200' : 'bg-red-50 text-red-700 ring-red-200'}`}>
                  {lote.calidad || '—'}
                </span>
              </td>
              <td className="td whitespace-nowrap text-xs text-slate-500">{fechaCorta(fechaRecepcion)}</td>
              <td className="td whitespace-nowrap">{fechaCorta(lote.vencimiento)}</td>
              <td className="td">
                {lote.vencido ? (
                  <span className="text-xs font-semibold text-red-600">Vencido hace {Math.abs(lote.dias_para_vencer)} d</span>
                ) : (
                  <span className={`text-xs font-medium ${lote.por_vencer ? 'text-amber-700' : 'text-slate-600'}`}>
                    {lote.dias_para_vencer === 0 ? 'Vence hoy' : `${lote.dias_para_vencer} días`}
                  </span>
                )}
              </td>
              <td className="td text-right font-semibold text-slate-800">{kg(lote.existencia)}</td>
            </tr>
          )
        })
      )}
    </>
  )
}
