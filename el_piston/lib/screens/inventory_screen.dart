import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/dialog_base.dart';
import '../widgets/form_dialogs.dart';
import '../widgets/order_dialogs.dart';
import '../widgets/ui.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _search = TextEditingController();
  String _query = '';
  String? _category;
  bool _onlyLow = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Part> _filtered(AppState state) {
    final q = _query.trim().toLowerCase();
    return state.parts.where((p) {
      if (_onlyLow && !p.bajoStock) return false;
      if (_category != null && p.categoria != _category) return false;
      if (q.isEmpty) return true;
      return '${p.nombre} ${p.codigo} ${p.categoria} ${p.ubicacion}'
          .toLowerCase()
          .contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final filtered = _filtered(state);
    final low = state.lowStockParts;
    final categories = state.parts.map((p) => p.categoria).toSet().toList()
      ..sort();

    return PageScaffold(
      current: 'inventario',
      pageName: 'Inventario',
      onNewOrder: () => showNewOrderDialog(context),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 24, 12, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ALMACÉN',
                style: inter(9.5,
                    weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
            const SizedBox(height: 5),
            Text('Inventario de repuestos',
                style: barlow(31, weight: FontWeight.w800, height: 0.98)),
            const SizedBox(height: 7),
            Text('Controla existencias, precios y alertas de reposición.',
                style: inter(12.5, color: C.muted, height: 1.45)),
            const SizedBox(height: 15),
            RedButton(
              label: 'Nuevo repuesto',
              icon: Icons.add_rounded,
              onTap: () async {
                await showPartDialog(context);
              },
            ),
            const SizedBox(height: 15),
            StatCard(
              label: 'Repuestos registrados',
              value: '${state.parts.length}',
              sub: '${categories.length} categorías',
            ),
            StatCard(
              label: 'Valor del inventario',
              value: money(state.inventoryValue),
              sub: 'Precio de venta × existencias',
            ),
            StatCard(
              label: 'Bajo stock',
              value: '${state.lowStockCount}',
              sub: 'En o por debajo del mínimo',
              valueColor: C.amberInk,
            ),
            StatCard(
              label: 'Agotados',
              value: '${state.outOfStockCount}',
              sub: 'Requieren compra urgente',
              valueColor: C.red,
            ),
            if (low.isNotEmpty) _LowAlert(
              parts: low,
              onlyLow: _onlyLow,
              onToggle: () => setState(() => _onlyLow = !_onlyLow),
            ),
            const SizedBox(height: 9),
            Container(
              decoration: BoxDecoration(
                color: C.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: C.line),
                boxShadow: C.cardShadow,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 9),
                      child: Column(
                        children: [
                          SearchBox(
                            hint: 'Buscar por nombre, código, categoría o ubicación…',
                            controller: _search,
                            onChanged: (v) => setState(() => _query = v),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _CategorySelect(
                                value: _category,
                                categories: categories,
                                onChanged: (v) => setState(() => _category = v),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 22,
                                height: 22,
                                child: Checkbox(
                                  value: _onlyLow,
                                  onChanged: (v) =>
                                      setState(() => _onlyLow = v ?? false),
                                  side: const BorderSide(
                                      color: C.muted2, width: 1.2),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4)),
                                  activeColor: C.red,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Text('Solo bajo stock',
                                  style: inter(10.5, color: C.ink2)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _PartsTable(parts: filtered, state: state),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 11),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: C.lineSoft)),
                      ),
                      child: Text(
                        'Mostrando ${filtered.length} de ${state.parts.length} repuestos',
                        style: inter(11, color: C.muted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LowAlert extends StatelessWidget {
  const _LowAlert({
    required this.parts,
    required this.onlyLow,
    required this.onToggle,
  });

  final List<Part> parts;
  final bool onlyLow;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final names = parts.take(3).map((p) => p.nombre).join(', ');
    final extra = parts.length > 3 ? ' y ${parts.length - 3} más.' : '.';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E8),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFF0DDB4)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: C.amberSoft,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: const Color(0xFFF0D9A8)),
            ),
            child: const Icon(Icons.warning_amber_rounded,
                size: 18, color: C.amberInk),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${parts.length} repuesto(s) requieren reposición',
                    style: inter(11.5,
                        weight: FontWeight.w700, color: const Color(0xFF6B4A00))),
                const SizedBox(height: 2),
                Text('$names$extra',
                    style: inter(9.5, color: const Color(0xFF8A6A2A), height: 1.35)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GhostButton(
            label: onlyLow ? 'Ver todos' : 'Ver solo bajos',
            height: 30,
            fontSize: 9.5,
            onTap: onToggle,
          ),
        ],
      ),
    );
  }
}

class _CategorySelect extends StatelessWidget {
  const _CategorySelect({
    required this.value,
    required this.categories,
    required this.onChanged,
  });

  final String? value;
  final List<String> categories;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PopupMenuButton<String?>(
        tooltip: '',
        onSelected: onChanged,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: C.line),
        ),
        itemBuilder: (_) => [
          PopupMenuItem<String?>(
            value: null,
            height: 40,
            child: Text('Todas las categorías', style: inter(12)),
          ),
          for (final category in categories)
            PopupMenuItem<String?>(
              value: category,
              height: 40,
              child: Text(category, style: inter(12)),
            ),
        ],
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: C.line),
          ),
          child: Row(
            children: [
              const Icon(Icons.local_offer_outlined, size: 14, color: C.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  value ?? 'Todas las categorías',
                  overflow: TextOverflow.ellipsis,
                  style: inter(10.5, weight: FontWeight.w500, color: C.ink2),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded,
                  size: 14, color: C.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartsTable extends StatelessWidget {
  const _PartsTable({required this.parts, required this.state});

  final List<Part> parts;
  final AppState state;

  static const _widths = [205.0, 128.0, 96.0];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: _widths.reduce((a, b) => a + b) + 24,
        child: Column(
          children: [
            Container(
              height: 32,
              decoration: const BoxDecoration(
                color: C.surface3,
                border: Border(
                  top: BorderSide(color: C.line),
                  bottom: BorderSide(color: C.line),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  _header('REPUESTO', _widths[0]),
                  _header('CATEGORÍA', _widths[1]),
                  _header('EXISTENCIAS', _widths[2]),
                ],
              ),
            ),
            if (parts.isEmpty)
              SizedBox(
                width: _widths.reduce((a, b) => a + b),
                child: Padding(
                  padding: const EdgeInsets.all(26),
                  child: Text('No hay repuestos que coincidan.',
                      style: inter(11.5, color: C.muted)),
                ),
              ),
            for (final part in parts)
              InkWell(
                onTap: () async {
                  await showPartDialog(context, part: part);
                },
                onLongPress: () async {
                  final ok = await showConfirmDialog(
                    context,
                    eyebrow: 'INVENTARIO',
                    title: '¿Eliminar ${part.nombre}?',
                    message:
                        'Solo se puede eliminar un repuesto que no haya sido usado en órdenes.',
                  );
                  if (ok && context.mounted) {
                    try {
                      await AppScope.of(context).deletePart(part);
                    } on AppException catch (e) {
                      if (context.mounted) {
                        showAppSnack(context, e.message, error: true);
                      }
                    }
                  }
                },
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: C.lineSoft)),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: _widths[0],
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(part.nombre,
                                overflow: TextOverflow.ellipsis,
                                style: inter(11.5,
                                    weight: FontWeight.w600, height: 1.1)),
                            const SizedBox(height: 3),
                            Text('${part.codigo} · ${part.ubicacion}',
                                overflow: TextOverflow.ellipsis,
                                style: inter(8.5, color: C.muted)),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: _widths[1],
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: C.surface3,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: C.lineSoft),
                            ),
                            child: Text(
                              part.categoria,
                              overflow: TextOverflow.ellipsis,
                              style: inter(8, color: C.ink2),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: _widths[2],
                        child: _StockCell(part: part),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _header(String text, double width) => SizedBox(
        width: width,
        child: Text(text,
            style: inter(7.5,
                weight: FontWeight.w700,
                color: C.muted,
                letterSpacing: 0.6)),
      );
}

class _StockCell extends StatelessWidget {
  const _StockCell({required this.part});
  final Part part;

  @override
  Widget build(BuildContext context) {
    final low = part.bajoStock;
    final color = part.agotado
        ? C.red
        : low
            ? C.amber
            : C.ink;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('${part.stock}',
                style: barlow(16, weight: FontWeight.w700, color: color, height: 1)),
            const SizedBox(width: 3),
            Text('unid.', style: inter(8, color: C.muted)),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 42,
          child: ProgressLine(
            value: part.stockMinimo == 0
                ? 1
                : (part.stock / (part.stockMinimo * 2)).clamp(0, 1),
            height: 3.5,
            color: color,
            background: C.line,
          ),
        ),
      ],
    );
  }
}
