import { useState } from 'react'
import { Check, ClipboardCheck, Scale, X } from 'lucide-react'
import type { Calidad, Lote } from '../../models/types'
import { aceptarLote, cancelarLote, iniciarControl, recibirLote, rechazarLote } from '../../services/api'
import { mensajeError } from '../../services/pocketbase'
import { useToast } from '../../components/Toast'
import { ConfirmDialog } from '../../components/Modal'
import { Spinner } from '../../components/States'
import { kg } from '../../utils/formato'

export function AccionesLote({ lote, onHecho }: { lote: Lote; onHecho?: () => void }) {
  const { exito, error: avisarError } = useToast()
  const [bruto, setBruto] = useState('')
  const [recipiente, setRecipiente] = useState('')
  const [calidad, setCalidad] = useState<Calidad | ''>('')
  const [motivo, setMotivo] = useState('')
  const [trabajando, setTrabajando] = useState(false)
  const [confirmarCancelacion, setConfirmarCancelacion] = useState(false)

  const ejecutar = async (accion: () => Promise<unknown>, mensaje: string) => {
    setTrabajando(true)
    try {
      await accion()
      exito(mensaje)
      setBruto('')
      setRecipiente('')
      setCalidad('')
      setMotivo('')
      onHecho?.()
    } catch (e) {
      avisarError(mensajeError(e))
    } finally {
      setTrabajando(false)
      setConfirmarCancelacion(false)
    }
  }

  const recibir = () => {
    const pesoBruto = Number(bruto)
    const tara = Number(recipiente)
    if (!Number.isFinite(pesoBruto) || pesoBruto <= 0) {
      avisarError('El peso bruto debe ser mayor que cero.')
      return
    }
    if (!Number.isFinite(tara) || tara < 0) {
      avisarError('El peso del recipiente no puede ser negativo.')
      return
    }
    if (tara > pesoBruto) {
      avisarError('El peso del recipiente no puede ser mayor que el peso bruto.')
      return
    }
    if (Math.round((pesoBruto - tara) * 1000) / 1000 <= 0) {
      avisarError('El peso neto debe ser mayor que cero.')
      return
    }
    void ejecutar(
      () => recibirLote(lote.id, Math.round(pesoBruto * 1000) / 1000, Math.round(tara * 1000) / 1000),
      `Lote ${lote.codigo} recibido. Peso neto ${kg(pesoBruto - tara)}.`,
    )
  }

  const aceptar = () => {
    if (!calidad) {
      avisarError('Selecciona la calidad (A, B o C) antes de aceptar el lote.')
      return
    }
    void ejecutar(() => aceptarLote(lote.id, calidad), `Lote ${lote.codigo} aceptado con calidad ${calidad}.`)
  }

  const rechazar = () => {
    if (!motivo.trim()) {
      avisarError('El motivo del rechazo es obligatorio.')
      return
    }
    void ejecutar(() => rechazarLote(lote.id, motivo), `Lote ${lote.codigo} rechazado.`)
  }

  if (lote.estado === 'anunciado') {
    const neto = Number(bruto) - Number(recipiente)
    return (
      <div className="flex min-w-[230px] flex-col gap-1.5">
        <div className="flex gap-1.5">
          <input
            className="input w-[92px] px-2 py-1 text-xs"
            placeholder="Bruto kg"
            inputMode="decimal"
            aria-label={`Peso bruto del lote ${lote.codigo}`}
            value={bruto}
            onChange={(evento) => setBruto(evento.target.value)}
          />
          <input
            className="input w-[92px] px-2 py-1 text-xs"
            placeholder="Recip. kg"
            inputMode="decimal"
            aria-label={`Peso del recipiente del lote ${lote.codigo}`}
            value={recipiente}
            onChange={(evento) => setRecipiente(evento.target.value)}
          />
        </div>
        <p className="text-[11px] text-slate-500">
          {bruto && recipiente ? <>Neto: <strong className="text-slate-700">{kg(neto)}</strong></> : 'Registra ambos pesos'}
        </p>
        <div className="flex flex-wrap gap-1.5">
          <button type="button" className="btn-primary btn-sm" onClick={recibir} disabled={trabajando}>
            {trabajando ? <Spinner className="h-3.5 w-3.5" /> : <Scale className="h-3.5 w-3.5" />}
            Recibir
          </button>
          <button type="button" className="btn-secondary btn-sm text-red-600" onClick={() => setConfirmarCancelacion(true)} disabled={trabajando}>
            <X className="h-3.5 w-3.5" />
            Cancelar
          </button>
        </div>
        <ConfirmDialog
          abierto={confirmarCancelacion}
          titulo="Cancelar el anuncio"
          mensaje={<span>Se cancelará el lote <strong>{lote.codigo}</strong>. Un anuncio cancelado no se puede volver a activar.</span>}
          textoConfirmar="Sí, cancelar anuncio"
          peligro
          ocupado={trabajando}
          onConfirmar={() => void ejecutar(() => cancelarLote(lote.id), `Anuncio ${lote.codigo} cancelado.`)}
          onCerrar={() => setConfirmarCancelacion(false)}
        />
      </div>
    )
  }

  if (lote.estado === 'recibido') {
    return (
      <button
        type="button"
        className="btn-primary btn-sm"
        onClick={() => void ejecutar(() => iniciarControl(lote.id), `Lote ${lote.codigo} en control de calidad.`)}
        disabled={trabajando}
      >
        {trabajando ? <Spinner className="h-3.5 w-3.5" /> : <ClipboardCheck className="h-3.5 w-3.5" />}
        Iniciar control
      </button>
    )
  }

  if (lote.estado === 'en_control') {
    return (
      <div className="flex min-w-[230px] flex-col gap-1.5">
        <div className="flex gap-1.5">
          <select
            className="input w-[92px] px-2 py-1 text-xs"
            aria-label={`Calidad del lote ${lote.codigo}`}
            value={calidad}
            onChange={(evento) => setCalidad(evento.target.value as Calidad | '')}
          >
            <option value="">Calidad</option>
            <option value="A">A</option>
            <option value="B">B</option>
            <option value="C">C</option>
          </select>
          <button type="button" className="btn-primary btn-sm" onClick={aceptar} disabled={trabajando}>
            {trabajando ? <Spinner className="h-3.5 w-3.5" /> : <Check className="h-3.5 w-3.5" />}
            Aceptar
          </button>
        </div>
        <div className="flex gap-1.5">
          <input
            className="input w-[142px] px-2 py-1 text-xs"
            placeholder="Motivo del rechazo"
            aria-label={`Motivo de rechazo del lote ${lote.codigo}`}
            value={motivo}
            onChange={(evento) => setMotivo(evento.target.value)}
          />
          <button type="button" className="btn-secondary btn-sm text-red-600" onClick={rechazar} disabled={trabajando}>
            <X className="h-3.5 w-3.5" />
            Rechazar
          </button>
        </div>
        <p className="text-[11px] text-slate-500">El servidor fija el precio al aceptar.</p>
      </div>
    )
  }

  return <span className="text-xs text-slate-400">Sin acciones · etapa final</span>
}
