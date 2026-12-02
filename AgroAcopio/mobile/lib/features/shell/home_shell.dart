import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/estados.dart';
import '../../state/providers.dart';
import '../../state/session_state.dart';
import '../../shared/widgets/comunes.dart';
import '../cuenta/mi_cuenta_page.dart';
import '../lotes/anunciar_entrega_page.dart';
import '../lotes/mis_lotes_page.dart';
import '../precios/precios_page.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _indice = 0;

  void _avisar(String texto) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));
    });
  }

  Future<void> _confirmarCambio() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Cambiar productor'),
        content: const Text(
          'Se borrarán los datos guardados en este teléfono y tendrás que identificarte de nuevo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Cambiar'),
          ),
        ],
      ),
    );

    if (confirmado == true) {
      await ref.read(sessionProvider.notifier).cerrarSesion();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final productor = session.productor;
    if (productor == null) {
      return const SizedBox.shrink();
    }

    ref.listen<SessionState>(sessionProvider, (anterior, siguiente) {
      if (anterior == null ||
          anterior.productor?.id != siguiente.productor?.id) {
        return;
      }
      for (final lote in siguiente.lotes) {
        final antes = anterior.lotePorId(lote.id);
        if (antes != null && antes.estado != lote.estado) {
          _avisar('${lote.codigo} pasó a ${etiquetaEstado(lote.estado)}');
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AgroAcopio',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              '${productor.nombre} · ${productor.codigo}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
        actions: [
          if (session.sincronizando)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else
            IconButton(
              tooltip: 'Actualizar',
              onPressed: () => ref.read(sessionProvider.notifier).sincronizar(),
              icon: const Icon(Icons.sync),
            ),
          PopupMenuButton<String>(
            tooltip: 'Opciones',
            onSelected: (valor) {
              if (valor == 'actualizar') {
                ref.read(sessionProvider.notifier).sincronizar();
              } else if (valor == 'cambiar') {
                _confirmarCambio();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'actualizar',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.sync),
                  title: Text('Actualizar ahora'),
                ),
              ),
              PopupMenuItem(
                value: 'cambiar',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.logout),
                  title: Text('Cambiar productor'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (session.sinConexion)
            AvisoOffline(
              ultimaSincronizacion: session.ultimaSincronizacion,
              mensaje: session.mensaje,
            ),
          Expanded(
            child: IndexedStack(
              index: _indice,
              children: const [
                MisLotesPage(),
                AnunciarEntregaPage(),
                MiCuentaPage(),
                PreciosPage(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (indice) => setState(() => _indice = indice),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Lotes',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_box_outlined),
            selectedIcon: Icon(Icons.add_box),
            label: 'Anunciar',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Cuenta',
          ),
          NavigationDestination(
            icon: Icon(Icons.sell_outlined),
            selectedIcon: Icon(Icons.sell),
            label: 'Precios',
          ),
        ],
      ),
    );
  }
}
