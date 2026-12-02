import { Leaf } from 'lucide-react'

export function Logo({ compacto = false, claro = false }: { compacto?: boolean; claro?: boolean }) {
  return (
    <div className="flex items-center gap-2.5">
      <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-brand-600 text-white shadow-sm">
        <Leaf className="h-5 w-5" strokeWidth={2.2} />
      </span>
      {!compacto ? (
        <span className="leading-tight">
          <span className={`block text-[15px] font-bold tracking-tight ${claro ? 'text-white' : 'text-slate-900'}`}>
            AgroAcopio
          </span>
          <span className={`block text-[10px] font-medium uppercase tracking-[0.16em] ${claro ? 'text-brand-200' : 'text-slate-500'}`}>
            Centro de acopio
          </span>
        </span>
      ) : null}
    </div>
  )
}
