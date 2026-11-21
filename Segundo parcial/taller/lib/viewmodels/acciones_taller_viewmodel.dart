import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../data/repositorios/taller_repositorio.dart';
import '../domain/estado_orden.dart';

/// Acciones de escritura del taller.
///
/// Cada método devuelve `null` si la operación fue correcta o el mensaje de
/// error de negocio que la interfaz debe mostrar.
class AccionesTallerViewModel extends Notifier<bool> {
  @override
  bool build() => false;

  TallerRepositorio get _repositorio => ref.read(tallerRepositorioProvider);

  Future<String?> tomarOrden({
    required int ordenId,
    required int tecnicoId,
  }) {
    return _ejecutar(
      () => _repositorio.tomarOrden(ordenId: ordenId, tecnicoId: tecnicoId),
    );
  }

  Future<String?> cambiarEstado({
    required int ordenId,
    required EstadoOrden nuevoEstado,
  }) {
    return _ejecutar(
      () => _repositorio.cambiarEstado(
        ordenId: ordenId,
        nuevoEstado: nuevoEstado,
      ),
    );
  }

  Future<String?> actualizarDiagnostico({
    required int ordenId,
    required String diagnostico,
  }) {
    return _ejecutar(
      () => _repositorio.actualizarDiagnostico(
        ordenId: ordenId,
        diagnostico: diagnostico,
      ),
    );
  }

  Future<String?> agregarTrabajo({
    required int ordenId,
    required String descripcion,
    required double costoManoObra,
  }) {
    return _ejecutar(
      () => _repositorio.agregarTrabajo(
        ordenId: ordenId,
        descripcion: descripcion,
        costoManoObra: costoManoObra,
      ),
    );
  }

  Future<String?> eliminarTrabajo(int trabajoId) {
    return _ejecutar(() => _repositorio.eliminarTrabajo(trabajoId));
  }

  Future<String?> agregarRepuesto({
    required int ordenId,
    required int repuestoId,
    required int cantidad,
  }) {
    return _ejecutar(
      () => _repositorio.agregarRepuesto(
        ordenId: ordenId,
        repuestoId: repuestoId,
        cantidad: cantidad,
      ),
    );
  }

  Future<String?> eliminarRepuestoUsado(int repuestoUsadoId) {
    return _ejecutar(
      () => _repositorio.eliminarRepuestoUsado(repuestoUsadoId),
    );
  }

  Future<String?> guardarRepuesto({
    int? id,
    required String nombre,
    required String codigo,
    required double precio,
    required int existencias,
    required int stockMinimo,
  }) {
    return _ejecutar(
      () => _repositorio.guardarRepuesto(
        id: id,
        nombre: nombre,
        codigo: codigo,
        precio: precio,
        existencias: existencias,
        stockMinimo: stockMinimo,
      ),
    );
  }

  Future<String?> ajustarExistencias({
    required int repuestoId,
    required int delta,
  }) {
    return _ejecutar(
      () => _repositorio.ajustarExistencias(
        repuestoId: repuestoId,
        delta: delta,
      ),
    );
  }

  Future<String?> crearTecnico(String nombre) {
    return _ejecutar(() => _repositorio.crearTecnico(nombre));
  }

  Future<String?> cambiarActivoTecnico({
    required int tecnicoId,
    required bool activo,
  }) {
    return _ejecutar(
      () => _repositorio.cambiarActivoTecnico(
        tecnicoId: tecnicoId,
        activo: activo,
      ),
    );
  }

  Future<String?> _ejecutar(Future<Object?> Function() accion) async {
    state = true;
    try {
      await accion();
      return null;
    } on ErrorTaller catch (error) {
      return error.mensaje;
    } catch (error) {
      return 'Ocurrió un error inesperado: $error';
    } finally {
      if (ref.mounted) {
        state = false;
      }
    }
  }
}

final accionesTallerProvider =
    NotifierProvider<AccionesTallerViewModel, bool>(
      AccionesTallerViewModel.new,
    );
