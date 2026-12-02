import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/config.dart';
import '../../core/errors.dart';
import '../../core/formato.dart';
import '../../shared/widgets/comunes.dart';
import '../../state/providers.dart';

class AnunciarEntregaPage extends ConsumerStatefulWidget {
  const AnunciarEntregaPage({super.key});

  @override
  ConsumerState<AnunciarEntregaPage> createState() =>
      _AnunciarEntregaPageState();
}

class _AnunciarEntregaPageState extends ConsumerState<AnunciarEntregaPage> {
  final _formKey = GlobalKey<FormState>();
  final _cantidad = TextEditingController();
  final _picker = ImagePicker();

  String? _productoId;
  DateTime _fecha = hoySinHora();
  final List<XFile> _fotos = [];
  bool _enviando = false;

  @override
  void dispose() {
    _cantidad.dispose();
    super.dispose();
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _elegirFecha() async {
    final hoy = hoySinHora();
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha.isBefore(hoy) ? hoy : _fecha,
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 365)),
      helpText: 'Fecha prevista de llegada',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (elegida != null) {
      setState(() => _fecha = elegida);
    }
  }

  Future<void> _agregarFoto() async {
    if (_fotos.length >= AppConfig.maxFotosAnuncio) {
      _avisar('Puedes adjuntar como máximo 3 fotos.');
      return;
    }

    final fuente = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (contexto) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tomar una foto'),
              onTap: () => Navigator.of(contexto).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.of(contexto).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (fuente == null) return;

    try {
      final foto = await _picker.pickImage(
        source: fuente,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (foto != null && _fotos.length < AppConfig.maxFotosAnuncio) {
        setState(() => _fotos.add(foto));
      }
    } catch (_) {
      _avisar('No se pudo abrir la cámara o la galería.');
    }
  }

  Future<void> _enviar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final productoId = _productoId;
    if (productoId == null) {
      _avisar('Selecciona un producto.');
      return;
    }

    final cantidad = double.tryParse(_cantidad.text.replaceAll(',', '.'));
    if (cantidad == null || cantidad <= 0) {
      _avisar('La cantidad debe ser mayor que cero.');
      return;
    }

    setState(() => _enviando = true);
    try {
      final lote = await ref
          .read(sessionProvider.notifier)
          .anunciar(
            productoId: productoId,
            cantidadEstimada: cantidad,
            fechaPrevista: _fecha,
            fotos: _fotos,
          );

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (contexto) => AlertDialog(
          title: const Text('Anuncio registrado'),
          content: Text(
            'Tu lote ${lote.codigo} quedó anunciado. El centro lo verá cuando llegues.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(contexto).pop(),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      _formKey.currentState?.reset();
      setState(() {
        _productoId = null;
        _fecha = hoySinHora();
        _fotos.clear();
      });
      _cantidad.clear();
    } on AppException catch (error) {
      _avisar(error.mensaje);
    } catch (error) {
      _avisar(mensajeDeError(error));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final productos = session.productos;
    final scheme = Theme.of(context).colorScheme;

    if (productos.isEmpty) {
      return const EstadoVacio(
        icono: Icons.sell_outlined,
        titulo: 'No hay productos disponibles',
        mensaje: 'Actualiza los datos cuando tengas conexión para ver el catálogo del centro.',
      );
    }

    final habilitado = session.enLinea && !_enviando;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.local_shipping_outlined, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Anuncia tu entrega',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'El centro sabrá qué producto llevarás y cuándo. El anuncio no aumenta el inventario: eso ocurre cuando llega el lote y se pesa.',
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!session.enLinea) ...[
          const SizedBox(height: 12),
          AvisoOffline(
            ultimaSincronizacion: session.ultimaSincronizacion,
            mensaje: 'Necesitas conexión para anunciar una entrega. Los datos que ves son los últimos guardados.',
          ),
        ],
        const SizedBox(height: 12),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Datos de la entrega',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _productoId,
                        decoration: const InputDecoration(
                          labelText: 'Producto',
                          prefixIcon: Icon(Icons.eco_outlined),
                        ),
                        items: [
                          for (final producto in productos)
                            DropdownMenuItem(
                              value: producto.id,
                              child: Text(
                                '${producto.nombre} · ${dinero(producto.precioKg)}/kg',
                              ),
                            ),
                        ],
                        onChanged: habilitado
                            ? (valor) => setState(() => _productoId = valor)
                            : null,
                        validator: (valor) => valor == null
                            ? 'Selecciona el producto que vas a llevar.'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _cantidad,
                        enabled: habilitado,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Cantidad estimada',
                          suffixText: 'kg',
                          prefixIcon: Icon(Icons.scale_outlined),
                        ),
                        validator: (valor) {
                          final numero = double.tryParse(
                            (valor ?? '').replaceAll(',', '.'),
                          );
                          if (numero == null || numero <= 0) {
                            return 'Escribe una cantidad mayor que cero.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: habilitado ? _elegirFecha : null,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Fecha prevista de llegada',
                            prefixIcon: Icon(Icons.event_outlined),
                          ),
                          child: Text(
                            fechaLarga(_fecha),
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Fotos del lote',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Text(
                            '${_fotos.length}/${AppConfig.maxFotosAnuncio}',
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Opcional. Hasta 3 fotos para que el centro vea el producto.',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var indice = 0; indice < _fotos.length; indice++)
                            _Miniatura(
                              foto: _fotos[indice],
                              onQuitar: habilitado
                                  ? () =>
                                        setState(() => _fotos.removeAt(indice))
                                  : null,
                            ),
                          if (_fotos.length < AppConfig.maxFotosAnuncio)
                            _AgregarFoto(
                              onTap: habilitado ? _agregarFoto : null,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: habilitado ? _enviar : null,
                icon: _enviando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_outlined),
                label: Text(_enviando ? 'Enviando…' : 'Anunciar entrega'),
              ),
              const SizedBox(height: 8),
              Text(
                'El servidor te devolverá el código del lote al confirmar.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Miniatura extends StatelessWidget {
  const _Miniatura({required this.foto, this.onQuitar});

  final XFile foto;
  final VoidCallback? onQuitar;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(foto.path),
            width: 92,
            height: 92,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              width: 92,
              height: 92,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
        if (onQuitar != null)
          Positioned(
            top: 4,
            right: 4,
            child: Material(
              color: Colors.black54,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onQuitar,
                child: const Padding(
                  padding: EdgeInsets.all(3),
                  child: Icon(Icons.close, size: 16, color: Colors.white),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AgregarFoto extends StatelessWidget {
  const _AgregarFoto({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: 92,
        height: 92,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.outlineVariant),
          color: scheme.surfaceContainerLowest,
        ),
        child: Icon(
          Icons.add_a_photo_outlined,
          color: onTap == null ? scheme.outline : scheme.primary,
        ),
      ),
    );
  }
}
