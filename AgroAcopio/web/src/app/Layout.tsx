import { useState } from 'react'
import { NavLink, Outlet, useLocation } from 'react-router-dom'
import {
  Boxes,
  ClipboardCheck,
  History,
  LayoutDashboard,
  Menu,
  Package,
  Store,
  Truck,
  Users,
  Wallet,
  Warehouse,
  X,
} from 'lucide-react'
import { Logo } from '../components/Logo'
import { POCKETBASE_URL } from '../services/pocketbase'
import { fechaLarga } from '../utils/formato'

const NAVEGACION = [
  { ruta: '/', etiqueta: 'Panel principal', icono: LayoutDashboard, exacto: true },
  { ruta: '/productores', etiqueta: 'Productores', icono: Users },
  { ruta: '/productos', etiqueta: 'Productos', icono: Package },
  { ruta: '/puntos-venta', etiqueta: 'Puntos de venta', icono: Store },
  { ruta: '/lotes', etiqueta: 'Lotes', icono: Boxes },
  { ruta: '/recepcion', etiqueta: 'Recepción y control', icono: ClipboardCheck },
  { ruta: '/inventario', etiqueta: 'Inventario', icono: Warehouse },
  { ruta: '/despachos', etiqueta: 'Despachos', icono: Truck },
  { ruta: '/cuentas', etiqueta: 'Cuentas y pagos', icono: Wallet },
  { ruta: '/historial', etiqueta: 'Historial', icono: History },
]

const TITULOS: Record<string, string> = {
  '/': 'Panel principal',
  '/productores': 'Productores',
  '/productos': 'Productos',
  '/puntos-venta': 'Puntos de venta',
  '/lotes': 'Lotes',
  '/recepcion': 'Recepción y control',
  '/inventario': 'Inventario',
  '/despachos': 'Despachos',
  '/cuentas': 'Cuentas y pagos',
  '/historial': 'Historial',
}

function seccionActual(pathname: string): string {
  if (pathname === '/') return 'Panel principal'
  const base = `/${pathname.split('/')[1] ?? ''}`
  return TITULOS[base] ?? 'AgroAcopio'
}

function ContenidoSidebar({ alNavegar }: { alNavegar?: () => void }) {
  return (
    <>
      <div className="px-5 pb-6 pt-5">
        <Logo claro />
      </div>
      <nav className="flex-1 space-y-1 overflow-y-auto px-3 pb-4">
        {NAVEGACION.map(({ ruta, etiqueta, icono: Icono, exacto }) => (
          <NavLink
            key={ruta}
            to={ruta}
            end={exacto}
            onClick={alNavegar}
            className={({ isActive }) =>
              `group flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition ${
                isActive
                  ? 'bg-white/12 text-white shadow-sm ring-1 ring-white/10'
                  : 'text-brand-100/80 hover:bg-white/8 hover:text-white'
              }`
            }
          >
            {({ isActive }) => (
              <>
                <Icono
                  className={`h-[18px] w-[18px] shrink-0 ${isActive ? 'text-brand-300' : 'text-brand-200/70 group-hover:text-brand-200'}`}
                  strokeWidth={1.9}
                />
                <span className="truncate">{etiqueta}</span>
                {isActive ? <span className="ml-auto h-1.5 w-1.5 rounded-full bg-brand-400" /> : null}
              </>
            )}
          </NavLink>
        ))}
      </nav>
      <div className="border-t border-white/10 px-5 py-4">
        <p className="text-[10px] font-semibold uppercase tracking-[0.16em] text-brand-300/70">Servidor PocketBase</p>
        <p className="mt-1 truncate font-mono text-[11px] text-brand-100/70" title={POCKETBASE_URL}>
          {POCKETBASE_URL}
        </p>
        <p className="mt-3 text-[10px] leading-relaxed text-brand-200/50">
          Panel del personal del centro. Sin inicio de sesión, según el alcance de la prueba.
        </p>
      </div>
    </>
  )
}

export function Layout() {
  const [menuMovil, setMenuMovil] = useState(false)
  const ubicacion = useLocation()
  const seccion = seccionActual(ubicacion.pathname)

  return (
    <div className="min-h-screen">
      <aside className="fixed inset-y-0 left-0 z-40 hidden w-64 flex-col bg-gradient-to-b from-brand-900 via-brand-900 to-brand-950 lg:flex">
        <ContenidoSidebar />
      </aside>

      {menuMovil ? (
        <div className="fixed inset-0 z-50 lg:hidden">
          <button
            type="button"
            className="absolute inset-0 bg-slate-950/50 backdrop-blur-sm"
            onClick={() => setMenuMovil(false)}
            aria-label="Cerrar menú"
          />
          <aside className="relative flex h-full w-72 flex-col bg-gradient-to-b from-brand-900 to-brand-950 shadow-2xl">
            <button
              type="button"
              onClick={() => setMenuMovil(false)}
              className="absolute right-3 top-3 rounded-lg p-1.5 text-brand-100 hover:bg-white/10"
              aria-label="Cerrar menú"
            >
              <X className="h-5 w-5" />
            </button>
            <ContenidoSidebar alNavegar={() => setMenuMovil(false)} />
          </aside>
        </div>
      ) : null}

      <div className="lg:pl-64">
        <header className="sticky top-0 z-30 border-b border-slate-200/80 bg-white/85 backdrop-blur">
          <div className="flex h-16 items-center gap-3 px-4 sm:px-6 lg:px-8">
            <button
              type="button"
              className="rounded-lg p-2 text-slate-600 hover:bg-slate-100 lg:hidden"
              onClick={() => setMenuMovil(true)}
              aria-label="Abrir menú"
            >
              <Menu className="h-5 w-5" />
            </button>
            <div className="min-w-0 flex-1">
              <p className="truncate text-sm font-semibold text-slate-800">{seccion}</p>
              <p className="hidden truncate text-xs capitalize text-slate-500 sm:block">{fechaLarga()}</p>
            </div>
            <span className="hidden items-center gap-2 rounded-full border border-brand-200 bg-brand-50 px-3 py-1.5 text-xs font-semibold text-brand-700 sm:inline-flex">
              <span className="relative flex h-2 w-2">
                <span className="absolute inline-flex h-full w-full animate-ping rounded-full bg-brand-500 opacity-60" />
                <span className="relative inline-flex h-2 w-2 rounded-full bg-brand-600" />
              </span>
              Actualización en vivo
            </span>
            <div className="flex h-9 w-9 items-center justify-center rounded-full bg-brand-100 text-xs font-bold text-brand-800 ring-1 ring-brand-200">
              AC
            </div>
          </div>
        </header>

        <main className="mx-auto w-full max-w-[1440px] px-4 py-6 sm:px-6 lg:px-8 lg:py-8">
          <Outlet />
        </main>
      </div>
    </div>
  )
}
