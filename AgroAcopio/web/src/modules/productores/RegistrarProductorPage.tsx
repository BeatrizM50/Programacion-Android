import { useState, type FormEvent } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { ArrowLeft, Check, Copy, Info } from 'lucide-react'
import { PageHeader } from '../../components/PageHeader'
import { useToast } from '../../components/Toast'
import { crearProductor, buscarProductorPorTelefono } from '../../services/api'
import { mensajeError } from '../../services/pocketbase'
import type { Productor } from '../../models/types'
import { normalizarTelefono, telefonoValido } from '../../utils/validacion'

interface Errores {
  nombre?: string
  apellidos?: string
  telefono?: string
}

export function RegistrarProductorPage() {
  const navegar = useNavigate()
  const { exito, error: avisarError } = useToast()
  const [nombre, setNombre] = useState('')
  const [apellidos, setApellidos] = useState('')
  const [telefono, setTelefono] = useState('')
  const [ubicacion, setUbicacion] = useState('')
  const [errores, setErrores] = useState<Errores>({})
  const [enviando, setEnviando] = useState(false)
  const [creado, setCreado] = useState<Productor | null>(null)
  const [copiado, setCopiado] = useState(false)

  const validar = (): boolean => {
    const nuevos: Errores = {}
    if (nombre.trim().length < 2) nuevos.nombre = 'Escribe el nombre del productor.'
    if (apellidos.trim().length < 2) nuevos.apellidos = 'Escribe los apellidos del productor.'
    if (!telefonoValido(telefono)) nuevos.telefono = 'El teléfono debe tener exactamente 8 dígitos.'
    setErrores(nuevos)
    return Object.keys(nuevos).length === 0
  }

  const enviar = async (evento: FormEvent) => {
    evento.preventDefault()
    if (!validar()) return
    setEnviando(true)
    try {
      const existente = await buscarProductorPorTelefono(telefono)
      if (existente) {
        setErrores({ telefono: 'Ese teléfono ya está registrado por otro productor.' })
        return
      }
      const productor = await crearProductor({
        nombre: `${nombre.trim()} ${apellidos.trim()}`.replace(/\s+/g, ' '),
        telefono,
        ubicacion: ubicacion.trim() || undefined,
      })
      setCreado(productor)
      exito('Productor registrado correctamente.')
    } catch (e) {
      avisarError(mensajeError(e))
    } finally {
      setEnviando(false)
    }
  }

  const copiarCodigo = async () => {
    if (!creado) return
    try {
      await navigator.clipboard.writeText(creado.codigo)
      setCopiado(true)
      window.setTimeout(() => setCopiado(false), 2000)
    } catch {
      avisarError('No se pudo copiar el código. Anótalo manualmente.')
    }
  }

  const reiniciar = () => {
    setCreado(null)
    setNombre('')
    setApellidos('')
    setTelefono('')
    setUbicacion('')
    setErrores({})
  }

  return (
    <>
      <PageHeader
        titulo="Registrar productor"
        descripcion="Completa los datos para incorporar un nuevo productor al sistema."
        volver={
          <Link to="/productores" className="inline-flex items-center gap-1.5 text-sm font-medium text-slate-500 hover:text-slate-700">
            <ArrowLeft className="h-4 w-4" />
            Volver a productores
          </Link>
        }
      />

      <div className="grid gap-6 lg:grid-cols-3">
        <section className="card lg:col-span-2">
          <div className="card-header">
            <div>
              <h2 className="section-title">Datos del productor</h2>
              <p className="mt-0.5 text-xs text-slate-500">Todos los campos son obligatorios, excepto la ubicación.</p>
            </div>
          </div>

          {creado ? (
            <div className="p-5">
              <div className="rounded-2xl border border-brand-200 bg-brand-50/60 p-6 text-center">
                <span className="mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-brand-600 text-white">
                  <Check className="h-6 w-6" />
                </span>
                <h3 className="mt-3 text-lg font-bold text-brand-900">Productor registrado correctamente</h3>
                <p className="mt-1 text-sm text-brand-800/80">Código asignado al productor:</p>
                <p className="mt-2 font-mono text-4xl font-black tracking-wider text-brand-700">{creado.codigo}</p>
                <p className="mt-1 text-xs text-brand-800/70">
                  Ejemplo real generado por el servidor para {creado.nombre}. Entrégalo al productor para que pueda identificarse en la app Android.
                </p>
                <div className="mt-5 flex flex-wrap justify-center gap-2">
                  <button type="button" className="btn-secondary" onClick={copiarCodigo}>
                    {copiado ? <Check className="h-4 w-4 text-brand-600" /> : <Copy className="h-4 w-4" />}
                    {copiado ? 'Código copiado' : 'Copiar código'}
                  </button>
                  <button type="button" className="btn-secondary" onClick={reiniciar}>
                    Registrar otro
                  </button>
                  <button type="button" className="btn-primary" onClick={() => navegar(`/productores/${creado.id}`)}>
                    Ver ficha del productor
                  </button>
                </div>
              </div>
            </div>
          ) : (
            <form className="card-body space-y-4" onSubmit={enviar} noValidate>
              <div className="grid gap-4 sm:grid-cols-2">
                <div>
                  <label className="label" htmlFor="nombre">Nombre</label>
                  <input
                    id="nombre"
                    className="input"
                    value={nombre}
                    onChange={(evento) => setNombre(evento.target.value)}
                    placeholder="Juan Carlos"
                    autoComplete="off"
                  />
                  {errores.nombre ? <p className="mt-1 text-xs font-medium text-red-600">{errores.nombre}</p> : null}
                </div>
                <div>
                  <label className="label" htmlFor="apellidos">Apellidos</label>
                  <input
                    id="apellidos"
                    className="input"
                    value={apellidos}
                    onChange={(evento) => setApellidos(evento.target.value)}
                    placeholder="Pérez Gómez"
                    autoComplete="off"
                  />
                  {errores.apellidos ? <p className="mt-1 text-xs font-medium text-red-600">{errores.apellidos}</p> : null}
                </div>
              </div>

              <div className="grid gap-4 sm:grid-cols-2">
                <div>
                  <label className="label" htmlFor="telefono">Teléfono</label>
                  <input
                    id="telefono"
                    className="input font-mono"
                    value={telefono}
                    onChange={(evento) => setTelefono(normalizarTelefono(evento.target.value))}
                    placeholder="52000001"
                    inputMode="numeric"
                    maxLength={8}
                  />
                  {errores.telefono ? (
                    <p className="mt-1 text-xs font-medium text-red-600">{errores.telefono}</p>
                  ) : (
                    <p className="mt-1 text-xs text-slate-500">Exactamente 8 dígitos. No puede repetirse.</p>
                  )}
                </div>
                <div>
                  <label className="label" htmlFor="ubicacion">Ubicación <span className="font-normal normal-case text-slate-400">(opcional)</span></label>
                  <input
                    id="ubicacion"
                    className="input"
                    value={ubicacion}
                    onChange={(evento) => setUbicacion(evento.target.value)}
                    placeholder="Finca La Esperanza"
                    autoComplete="off"
                  />
                </div>
              </div>

              <div className="rounded-xl bg-slate-50 p-3 text-xs text-slate-600">
                <p className="flex items-start gap-2">
                  <Info className="mt-0.5 h-4 w-4 shrink-0 text-slate-400" />
                  El código de productor lo genera el servidor automáticamente. No se escribe en este formulario.
                </p>
              </div>

              <div className="flex flex-wrap justify-end gap-2 pt-1">
                <Link to="/productores" className="btn-secondary">Cancelar</Link>
                <button type="submit" className="btn-primary" disabled={enviando}>
                  {enviando ? 'Registrando…' : 'Registrar productor'}
                </button>
              </div>
            </form>
          )}
        </section>

        <aside className="card h-fit">
          <div className="card-header">
            <h2 className="section-title">Qué ocurre al registrar</h2>
          </div>
          <ol className="space-y-4 p-5 text-sm text-slate-600">
            {[
              'Se comprueba que los campos estén completos.',
              'Se valida que el teléfono tenga 8 dígitos y no esté registrado.',
              'Los datos se envían al servidor PocketBase.',
              'El servidor genera un código único para el productor.',
              'El personal entrega ese código para que se identifique en la app Android.',
            ].map((texto, indice) => (
              <li key={texto} className="flex gap-3">
                <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-brand-100 text-xs font-bold text-brand-700">
                  {indice + 1}
                </span>
                <span>{texto}</span>
              </li>
            ))}
          </ol>
        </aside>
      </div>
    </>
  )
}
