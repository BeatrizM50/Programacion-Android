import type { Estado } from '../models/types'
import { CLASES_ESTADO, ETIQUETA_ESTADO, PUNTO_ESTADO } from '../utils/estados'

export function EstadoBadge({ estado, className = '' }: { estado: Estado; className?: string }) {
  return (
    <span className={`chip ${CLASES_ESTADO[estado]} ${className}`}>
      <span className={`h-1.5 w-1.5 rounded-full ${PUNTO_ESTADO[estado]}`} />
      {ETIQUETA_ESTADO[estado]}
    </span>
  )
}
