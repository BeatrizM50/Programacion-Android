import { Navigate, Route, Routes } from 'react-router-dom'
import { Layout } from './Layout'
import { DashboardPage } from '../modules/dashboard/DashboardPage'
import { ProductoresPage } from '../modules/productores/ProductoresPage'
import { RegistrarProductorPage } from '../modules/productores/RegistrarProductorPage'
import { ProductorDetallePage } from '../modules/productores/ProductorDetallePage'
import { ProductosPage } from '../modules/productos/ProductosPage'
import { PuntosVentaPage } from '../modules/puntos_venta/PuntosVentaPage'
import { LotesPage } from '../modules/lotes/LotesPage'
import { RegistrarLotePage } from '../modules/lotes/RegistrarLotePage'
import { LoteDetallePage } from '../modules/lotes/LoteDetallePage'
import { RecepcionPage } from '../modules/recepcion/RecepcionPage'
import { InventarioPage } from '../modules/inventario/InventarioPage'
import { DespachosPage } from '../modules/despachos/DespachosPage'
import { CuentasPage } from '../modules/pagos/CuentasPage'
import { CuentaProductorPage } from '../modules/pagos/CuentaProductorPage'
import { HistorialPage } from '../modules/eventos/HistorialPage'

export default function App() {
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route index element={<DashboardPage />} />
        <Route path="productores" element={<ProductoresPage />} />
        <Route path="productores/nuevo" element={<RegistrarProductorPage />} />
        <Route path="productores/:id" element={<ProductorDetallePage />} />
        <Route path="productos" element={<ProductosPage />} />
        <Route path="puntos-venta" element={<PuntosVentaPage />} />
        <Route path="lotes" element={<LotesPage />} />
        <Route path="lotes/nuevo" element={<RegistrarLotePage />} />
        <Route path="lotes/:id" element={<LoteDetallePage />} />
        <Route path="recepcion" element={<RecepcionPage />} />
        <Route path="inventario" element={<InventarioPage />} />
        <Route path="despachos" element={<DespachosPage />} />
        <Route path="cuentas" element={<CuentasPage />} />
        <Route path="cuentas/:id" element={<CuentaProductorPage />} />
        <Route path="historial" element={<HistorialPage />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Route>
    </Routes>
  )
}
