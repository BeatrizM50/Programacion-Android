import { useEffect, useMemo, useState, type FormEvent } from 'react'
import { Wallet } from 'lucide-react'
import { Modal } from '../../components/Modal'
import { useToast } from '../../components/Toast'
import { crearPago } from '../../services/api'
import { mensajeError } from '../../services/pocketbase'
import type { Productor } from '../../models/types'
import { dinero, hoyISO } from '../../utils/formato'

interface Props {
  abierto: boolean
  onCerrar: () => void
  productores: Productor[]
  productorFijo?: Productor | null
  onRegistrado?: () => void
}

export function RegistrarPagoModal({ abierto, onCerrar, productores, productorFijo, onRegistrado }: Props) {
  const { exito, error: avisarError } = useToast()
  const [productorId, setProductorId] = useState('')
  const [importe, setImporte] = useState('')
  const [fecha, setFecha] = useState(hoyISO())
  const [referencia, setReferencia] = useState('')
  const [concepto, setConcepto] = useState('Pago de lotes aceptados')
  const [errorLocal, setErrorLocal] = useState('')
  const [enviando, setEnviando] = useState(false)

  const conSaldo = useMemo(() => productores.filter((p) => p.saldo > 0), [productores])

  useEffect(() => {
    if (!abierto) return
    setProductorId(productorFijo?.id ?? conSaldo[0]?.id ?? '')
    setImporte('')
    setFecha(hoyISO())
    setReferencia('')
    setConcepto('Pago de lotes aceptados')
    setErrorLocal('')
  }, [abierto, productorFijo?.id]) // eslint-disable-line react-hooks/exhaustive-deps

  const productor = productores.find((p) => p.id === productorId) ?? productorFijo ?? null
  const saldo = productor?.saldo ?? 0

  const enviar = async (evento: FormEvent) => {
    evento.preventDefault()
    setErrorLocal('')
    if (!productor) {
      setErrorLocal('Selecciona el productor al que se le registra el pago.')
      return
    }
    const valor = Number(importe)
    if (!Number.isFinite(valor) || valor <= 0) {
      setErrorLocal('El importe del pago debe ser mayor que cero.')
      return
    }
    if (valor > saldo) {
      setErrorLocal(`El pago no puede superar el saldo pendiente (${dinero(saldo)}).`)
      return
    }
    if (!fecha) {
      setErrorLocal('La fecha del pago es obligatoria.')
      return
    }
    if (fecha > hoyISO()) {
      setErrorLocal('La fecha del pago no puede ser futura.')
      return
    }

    setEnviando(true)
    try {
      await crearPago({
        productor: productor.id,
        importe: Math.round(valor * 100) / 100,
        fecha,
        referencia: referencia.trim() || undefined,
        concepto: concepto.trim() || undefined,
      })
      exito(`Pago de ${dinero(valor)} registrado a ${productor.nombre}.`)
      onRegistrado?.()
      onCerrar()
    } catch (e) {
      avisarError(mensajeError(e))
    } finally {
      setEnviando(false)
    }
  }

  return (
    <Modal
      abierto={abierto}
      onCerrar={onCerrar}
      titulo="Registrar pago"
      descripcion="El pago queda registrado de forma permanente: no se puede editar ni borrar."
      footer={
        <>
          <button type="button" className="btn-secondary" onClick={onCerrar} disabled={enviando}>
            Cancelar
          </button>
          <button type="submit" form="form-pago" className="btn-primary" disabled={enviando || !productor || saldo <= 0}>
            {enviando ? 'Registrando…' : 'Registrar pago'}
          </button>
        </>
      }
    >
      <form id="form-pago" className="space-y-4" onSubmit={enviar} noValidate>
        {!productorFijo ? (
          <div>
            <label className="label" htmlFor="pago-productor">Productor</label>
            <select
              id="pago-productor"
              className="input"
              value={productorId}
              onChange={(evento) => setProductorId(evento.target.value)}
            >
              <option value="">Selecciona un productor…</option>
              {conSaldo.map((p) => (
                <option key={p.id} value={p.id}>
                  {p.codigo} · {p.nombre} — debe {dinero(p.saldo)}
                </option>
              ))}
            </select>
            {conSaldo.length === 0 ? (
              <p className="mt-1 text-xs text-slate-500">No hay productores con saldo pendiente.</p>
            ) : null}
          </div>
        ) : (
          <div className="flex items-center justify-between rounded-xl bg-slate-50 px-4 py-3 text-sm">
            <div>
              <p className="font-semibold text-slate-800">{productorFijo.nombre}</p>
              <p className="font-mono text-xs text-slate-500">{productorFijo.codigo}</p>
            </div>
            <div className="text-right">
              <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-500">Saldo pendiente</p>
              <p className={`font-bold ${saldo > 0 ? 'text-amber-700' : 'text-brand-700'}`}>{dinero(saldo)}</p>
            </div>
          </div>
        )}

        <div className="grid gap-4 sm:grid-cols-2">
          <div>
            <label className="label" htmlFor="pago-importe">Importe</label>
            <div className="relative">
              <span className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-sm font-semibold text-slate-400">$</span>
              <input
                id="pago-importe"
                className="input pl-7"
                value={importe}
                onChange={(evento) => setImporte(evento.target.value)}
                inputMode="decimal"
                placeholder="0.00"
              />
            </div>
            {productor ? (
              <p className="mt-1 text-xs text-slate-500">Máximo a pagar: {dinero(saldo)}</p>
            ) : null}
          </div>
          <div>
            <label className="label" htmlFor="pago-fecha">Fecha</label>
            <input
              id="pago-fecha"
              type="date"
              className="input"
              value={fecha}
              max={hoyISO()}
              onChange={(evento) => setFecha(evento.target.value)}
            />
          </div>
        </div>

        <div>
          <label className="label" htmlFor="pago-referencia">Referencia <span className="font-normal normal-case text-slate-400">(opcional)</span></label>
          <input
            id="pago-referencia"
            className="input"
            value={referencia}
            onChange={(evento) => setReferencia(evento.target.value)}
            placeholder="Transferencia, recibo o comprobante"
            maxLength={100}
          />
        </div>
        <div>
          <label className="label" htmlFor="pago-concepto">Concepto <span className="font-normal normal-case text-slate-400">(opcional)</span></label>
          <input
            id="pago-concepto"
            className="input"
            value={concepto}
            onChange={(evento) => setConcepto(evento.target.value)}
            placeholder="Pago de lotes aceptados"
            maxLength={200}
          />
        </div>

        {errorLocal ? (
          <p className="rounded-lg bg-red-50 px-3 py-2 text-xs font-medium text-red-700">{errorLocal}</p>
        ) : (
          <p className="flex items-start gap-2 rounded-lg bg-slate-50 px-3 py-2 text-xs text-slate-600">
            <Wallet className="mt-0.5 h-4 w-4 shrink-0 text-slate-400" />
            El servidor comprueba el saldo otra vez. Un pago nunca puede superar lo que se debe.
          </p>
        )}
      </form>
    </Modal>
  )
}
