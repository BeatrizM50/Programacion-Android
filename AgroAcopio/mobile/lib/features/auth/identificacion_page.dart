import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../state/providers.dart';
import 'dialogo_servidor.dart';

class IdentificacionPage extends ConsumerStatefulWidget {
  const IdentificacionPage({super.key});

  @override
  ConsumerState<IdentificacionPage> createState() => _IdentificacionPageState();
}

class _IdentificacionPageState extends ConsumerState<IdentificacionPage> {
  final _formKey = GlobalKey<FormState>();
  final _codigo = TextEditingController();
  bool _enviando = false;
  late String _servidor;

  @override
  void initState() {
    super.initState();
    _servidor = ref.read(apiProvider).baseUrl;
  }

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _abrirServidor() async {
    final guardado = await DialogoServidor.mostrar(context);
    if (!mounted) return;
    setState(() => _servidor = ref.read(apiProvider).baseUrl);
    if (guardado == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Servidor actualizado. Ya puedes identificarte.')),
      );
    }
  }

  Future<void> _entrar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _enviando = true);
    try {
      await ref.read(sessionProvider.notifier).identificar(_codigo.text);
    } on AppException catch (error) {
      _avisar(error.mensaje);
    } catch (error) {
      _avisar(mensajeDeError(error));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.agriculture,
                        size: 52,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'AgroAcopio',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Consulta tus entregas, tu cuenta y los precios del centro.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 28),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Entra con tu código de productor',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _codigo,
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.username],
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp('[A-Za-z0-9-]'),
                                ),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Código de productor',
                                hintText: 'PRO-0001',
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                              validator: (valor) {
                                if (valor == null || valor.trim().isEmpty) {
                                  return 'Escribe tu código de productor.';
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) => _entrar(),
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: _enviando ? null : _entrar,
                              icon: _enviando
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.login),
                              label: Text(_enviando ? 'Buscando…' : 'Entrar'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (session.sinConexion) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3CD),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cloud_off,
                            size: 20,
                            color: Color(0xFF7A5B12),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              session.mensaje ?? 'Sin conexión. Para entrar por primera vez necesitas el servidor.',
                              style: const TextStyle(
                                color: Color(0xFF7A5B12),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      Icon(
                        Icons.dns_outlined,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                      Text(
                        'Servidor: $_servidor',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: _enviando ? null : _abrirServidor,
                        child: const Text('Configurar servidor'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'El código te lo entrega el personal del centro. No necesitas contraseña.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
