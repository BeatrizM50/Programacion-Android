import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/errors.dart';
import '../../state/providers.dart';

/// Permite cambiar la dirección del servidor desde el teléfono, sin recompilar.
class DialogoServidor extends ConsumerStatefulWidget {
  const DialogoServidor({super.key});

  /// Devuelve `true` si se guardó una dirección que respondió correctamente.
  static Future<bool?> mostrar(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const DialogoServidor(),
    );
  }

  @override
  ConsumerState<DialogoServidor> createState() => _DialogoServidorState();
}

class _DialogoServidorState extends ConsumerState<DialogoServidor> {
  late final TextEditingController _url;
  bool _ocupado = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _url = TextEditingController(text: ref.read(apiProvider).baseUrl);
  }

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final texto = _url.text.trim();
    if (texto.isEmpty) {
      setState(() => _error = 'Escribe la dirección del servidor.');
      return;
    }

    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).configurarServidor(texto);
      if (mounted) Navigator.of(context).pop(true);
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error.mensaje);
    } catch (error) {
      if (mounted) setState(() => _error = mensajeDeError(error));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _buscar() async {
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      final encontrado = await ref
          .read(sessionProvider.notifier)
          .buscarServidorEnRed();
      if (!mounted) return;
      if (encontrado == null) {
        setState(
          () => _error =
              'No se encontró el servidor. Verifica que el teléfono y el PC estén '
              'en la misma red Wi-Fi.',
        );
      } else {
        Navigator.of(context).pop(true);
      }
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error.mensaje);
    } catch (error) {
      if (mounted) setState(() => _error = mensajeDeError(error));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mensajeSesion = ref.watch(sessionProvider).mensaje;
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: const Text('Servidor de AgroAcopio'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Escribe la dirección del PC donde corre PocketBase. Debe incluir '
              'el puerto ${AppConfig.puertoServidor}, por ejemplo '
              'http://192.168.1.10:${AppConfig.puertoServidor}',
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _url,
              enabled: !_ocupado,
              autocorrect: false,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _guardar(),
              decoration: const InputDecoration(
                labelText: 'Dirección del servidor',
                hintText: 'http://192.168.1.10:8090',
                prefixIcon: Icon(Icons.dns_outlined),
              ),
            ),
            if (_ocupado) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      mensajeSesion ?? 'Comprobando…',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(
                _error!,
                style: TextStyle(fontSize: 12, color: scheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _ocupado ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        TextButton.icon(
          onPressed: _ocupado ? null : _buscar,
          icon: const Icon(Icons.wifi_find),
          label: const Text('Buscar en la red'),
        ),
        FilledButton(
          onPressed: _ocupado ? null : _guardar,
          child: const Text('Probar y guardar'),
        ),
      ],
    );
  }
}
