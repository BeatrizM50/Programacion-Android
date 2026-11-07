import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';
import '../screens/home_shell.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'dialogs.dart';

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope no encontrado');
    return scope!.notifier!;
  }
}

// -----------------------------------------------------------------------------
// Botones
// -----------------------------------------------------------------------------

class RedButton extends StatelessWidget {
  const RedButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.height = 48,
    this.fontSize = 15,
    this.expand = true,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double height;
  final double fontSize;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = Opacity(
      opacity: onTap == null ? 0.55 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: Ink(
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: const Color(0xFFB4161E), width: 1),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE4373C), C.red2],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x3DD8232A),
                  blurRadius: 16,
                  offset: Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: Colors.white),
                  const SizedBox(width: 7),
                ],
                Text(
                  label,
                  style: inter(fontSize, weight: FontWeight.w600, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.height = 34,
    this.fontSize = 11.5,
    this.danger = false,
    this.expand = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double height;
  final double fontSize;
  final bool danger;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: danger ? const Color(0xFFE9C6C8) : C.line),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon,
                    size: 14,
                    color: danger ? C.red : C.ink2),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: inter(
                  fontSize,
                  weight: FontWeight.w600,
                  color: danger ? C.red : C.ink2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: child) : child;
  }
}

class IconSquareButton extends StatelessWidget {
  const IconSquareButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 36,
    this.color = C.ink2,
    this.background = Colors.white,
    this.border = C.line,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color color;
  final Color background;
  final Color border;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final child = Material(
      color: background,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: border),
          ),
          child: Icon(icon, size: size * 0.48, color: color),
        ),
      ),
    );
    if (tooltip == null) return child;
    return Tooltip(message: tooltip!, child: child);
  }
}

// -----------------------------------------------------------------------------
// Tarjetas
// -----------------------------------------------------------------------------

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin,
    this.color = C.surface,
  });

  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(C.radius),
        border: Border.all(color: C.line),
        boxShadow: C.cardShadow,
      ),
      child: child,
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.sub,
    this.valueColor = C.ink,
    this.margin,
  });

  final String label;
  final String value;
  final String? sub;
  final Color valueColor;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: margin ?? const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: inter(12.5, weight: FontWeight.w600, color: C.ink2)),
          const SizedBox(height: 5),
          Text(
            value,
            style: barlow(30, weight: FontWeight.w700, color: valueColor, height: 0.95)
                .copyWith(letterSpacing: -0.4),
          ),
          if (sub != null) ...[
            const SizedBox(height: 5),
            Text(sub!, style: inter(11, color: C.muted)),
          ],
        ],
      ),
    );
  }
}

class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    this.sub,
    this.icon,
    this.iconColor = C.red,
    this.iconBg = C.redSoft,
    this.chip,
    this.chipColor = C.red,
    this.chipBg = C.redSoft,
  });

  final String label;
  final String value;
  final String? sub;
  final IconData? icon;
  final Color iconColor;
  final Color iconBg;
  final String? chip;
  final Color chipColor;
  final Color chipBg;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
      decoration: const BoxDecoration(color: C.surface),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null)
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: iconColor.withValues(alpha: 0.18)),
                  ),
                  child: Icon(icon, size: 16, color: iconColor),
                ),
              const Spacer(),
              if (chip != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    chip!,
                    style: inter(9, weight: FontWeight.w600, color: chipColor),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 13),
          Text(label, style: inter(12.5, weight: FontWeight.w600, color: C.ink2)),
          const SizedBox(height: 6),
          Text(
            value,
            style: barlow(30, weight: FontWeight.w700, height: 0.95)
                .copyWith(letterSpacing: -0.4),
          ),
          if (sub != null) ...[
            const SizedBox(height: 6),
            Text(sub!, style: inter(10.5, color: C.muted)),
          ],
        ],
      ),
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(C.radius),
        border: Border.all(color: C.line),
        boxShadow: C.cardShadow,
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(C.radius), child: card),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.trailing,
    this.margin = const EdgeInsets.only(top: 14, bottom: 9),
  });

  final String eyebrow;
  final String title;
  final Widget? trailing;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow.toUpperCase(),
                  style: inter(9, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: barlow(19, weight: FontWeight.w800, height: 1.05),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Etiquetas y avatares
// -----------------------------------------------------------------------------

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.small = false});

  final OrderStatus status;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    final bg = statusSoftColor(status);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 5 : 7, vertical: small ? 2 : 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 4.5,
            height: 4.5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              status.label,
              overflow: TextOverflow.ellipsis,
              style: inter(small ? 8 : 9.5, weight: FontWeight.w600, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class PlateChip extends StatelessWidget {
  const PlateChip({super.key, required this.placa, this.small = false});

  final String placa;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 5 : 7, vertical: small ? 2 : 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: C.ink, width: 1.1),
      ),
      child: Text(
        placa,
        style: inter(small ? 8.5 : 10.5, weight: FontWeight.w700, letterSpacing: 0.3),
      ),
    );
  }
}

class AvatarBox extends StatelessWidget {
  const AvatarBox({
    super.key,
    required this.name,
    this.size = 38,
    this.color = C.red,
    this.radius = 10,
    this.fontSize,
  });

  final String name;
  final double size;
  final Color color;
  final double radius;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.black, 0.18)!],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        initials(name),
        style: barlow(fontSize ?? size * 0.34,
            weight: FontWeight.w800, color: Colors.white, height: 1),
      ),
    );
  }
}

Color mechanicColor(String key) {
  switch (key) {
    case 'blue':
      return const Color(0xFF2F6BFF);
    case 'green':
      return const Color(0xFF0E8A5F);
    case 'purple':
      return const Color(0xFF7A3FE4);
    case 'amber':
      return const Color(0xFFDD8A06);
    default:
      return C.red;
  }
}

class MechanicAvatar extends StatelessWidget {
  const MechanicAvatar({super.key, required this.mechanic, this.size = 38});

  final Mechanic mechanic;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AvatarBox(
      name: mechanic.nombre,
      size: size,
      color: mechanicColor(mechanic.color),
      fontSize: size * 0.36,
    );
  }
}

class Dot extends StatelessWidget {
  const Dot({super.key, required this.color, this.size = 6});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class TrendChip extends StatelessWidget {
  const TrendChip({
    super.key,
    required this.value,
    this.positive = false,
  });

  final int value;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final color = positive ? C.green : C.red;
    final bg = positive ? C.greenSoft : C.redSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(value <= 0 ? Icons.south_east_rounded : Icons.north_east_rounded,
              size: 10, color: color),
          const SizedBox(width: 2),
          Text('${value.abs()}%',
              style: inter(9, weight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Topbar
// -----------------------------------------------------------------------------

class AppTopbar extends StatelessWidget {
  const AppTopbar({
    super.key,
    required this.page,
    this.onMenu,
    this.showBackToRoot = false,
  });

  final String page;
  final VoidCallback? onMenu;
  final bool showBackToRoot;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: C.bgTop,
        border: Border(bottom: BorderSide(color: C.lineSoft)),
      ),
      child: Row(
        children: [
          IconSquareButton(
            icon: Icons.menu_rounded,
            background: Colors.transparent,
            border: Colors.transparent,
            onTap: onMenu ?? () => Scaffold.of(context).openDrawer(),
            tooltip: 'Menú',
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Row(
              children: [
                Text('Taller',
                    style: inter(12, weight: FontWeight.w400, color: C.muted)),
                Text('  /  ',
                    style: inter(12, weight: FontWeight.w400, color: C.muted2)),
                Flexible(
                  child: Text(
                    page,
                    overflow: TextOverflow.ellipsis,
                    style: inter(12, weight: FontWeight.w600, color: C.ink),
                  ),
                ),
              ],
            ),
          ),
          _TopbarBell(count: state.outOfStockCount + state.lowStockCount),
          const SizedBox(width: 8),
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE4373C), C.red2],
              ),
              borderRadius: BorderRadius.circular(9),
              boxShadow: const [
                BoxShadow(color: Color(0x33D8232A), blurRadius: 10, offset: Offset(0, 4)),
              ],
            ),
            child: Text('R',
                style: barlow(15, weight: FontWeight.w800, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _TopbarBell extends StatelessWidget {
  const _TopbarBell({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconSquareButton(
          icon: Icons.notifications_none_rounded,
          color: C.ink2,
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => const _NotificationsDialog(),
          ),
        ),
        Positioned(
          right: -3,
          top: -3,
          child: Container(
            constraints: const BoxConstraints(minWidth: 17),
            height: 17,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: C.red,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: C.bgTop, width: 1.5),
            ),
            child: Text('$count',
                style: inter(8.5, weight: FontWeight.w700, color: Colors.white)),
          ),
        ),
      ],
    );
  }
}

class _NotificationsDialog extends StatelessWidget {
  const _NotificationsDialog();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final low = state.lowStockParts.take(4).toList();
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 60),
      backgroundColor: C.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Avisos del taller',
                      style: barlow(22, weight: FontWeight.w800)),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('${state.delayedOrders.length} orden(es) atrasada(s) · ${state.lowStockCount} repuesto(s) por agotarse',
                style: inter(11.5, color: C.muted)),
            const SizedBox(height: 14),
            ...low.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: C.amberSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.inventory_2_outlined,
                          size: 14, color: C.amberInk),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(p.nombre,
                          style: inter(12, weight: FontWeight.w600)),
                    ),
                    Text('${p.stock} / ${p.stockMinimo}',
                        style: inter(11, weight: FontWeight.w700, color: C.amberInk)),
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

// -----------------------------------------------------------------------------
// Drawer
// -----------------------------------------------------------------------------

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.current,
    required this.onNavigate,
    required this.onNewOrder,
  });

  final String current;
  final ValueChanged<String> onNavigate;
  final VoidCallback onNewOrder;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Drawer(
      width: 270,
      backgroundColor: const Color(0xFF171617),
      shape: const RoundedRectangleBorder(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xFF171617)),
          Positioned(
            top: -120,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Color(0x55C01920), Color(0x00171617)]),
              ),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(painter: _DrawerStripesPainter()),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _DrawerLogo(),
                  const SizedBox(height: 26),
                  _DrawerNewOrder(onTap: onNewOrder),
                  const SizedBox(height: 26),
                  _DrawerSection('OPERACIÓN'),
                  _DrawerItem(
                    icon: Icons.grid_view_rounded,
                    label: 'Panel',
                    active: current == 'panel',
                    onTap: () => onNavigate('panel'),
                  ),
                  _DrawerItem(
                    icon: Icons.receipt_long_outlined,
                    label: 'Órdenes',
                    active: current == 'ordenes',
                    badge: state.openOrdersCount,
                    badgeColor: C.red,
                    onTap: () => onNavigate('ordenes'),
                  ),
                  _DrawerItem(
                    icon: Icons.people_outline_rounded,
                    label: 'Clientes',
                    active: current == 'clientes',
                    onTap: () => onNavigate('clientes'),
                  ),
                  _DrawerItem(
                    icon: Icons.directions_car_outlined,
                    label: 'Vehículos',
                    active: current == 'vehiculos',
                    onTap: () => onNavigate('vehiculos'),
                  ),
                  const SizedBox(height: 18),
                  _DrawerSection('TALLER'),
                  _DrawerItem(
                    icon: Icons.inventory_2_outlined,
                    label: 'Inventario',
                    active: current == 'inventario',
                    badge: state.lowStockCount,
                    badgeColor: const Color(0xFFD98A00),
                    onTap: () => onNavigate('inventario'),
                  ),
                  _DrawerItem(
                    icon: Icons.build_outlined,
                    label: 'Mecánicos',
                    active: current == 'mecanicos',
                    onTap: () => onNavigate('mecanicos'),
                  ),
                  _DrawerItem(
                    icon: Icons.bar_chart_rounded,
                    label: 'Reportes',
                    active: current == 'reportes',
                    onTap: () => onNavigate('reportes'),
                  ),
                  const Spacer(),
                  _DrawerHours(mechanics: state.mechanics.length),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text('El Pistón · v1.0',
                          style: inter(9.5, color: Colors.white30)),
                      const Spacer(),
                      Text('SQLite · Flutter',
                          style: inter(9.5, color: Colors.white30)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerLogo extends StatelessWidget {
  const _DrawerLogo();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF04448), C.red2],
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x66D8232A), blurRadius: 18, offset: Offset(0, 8)),
            ],
          ),
          child: Text('EP',
              style: barlow(23, weight: FontWeight.w800, color: Colors.white, height: 1)),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('EL PISTÓN',
                style: barlow(23, weight: FontWeight.w800, color: Colors.white, height: 1)),
            const SizedBox(height: 5),
            Text('TALLER AUTOMOTRIZ',
                style: inter(8, weight: FontWeight.w600, color: Colors.white38, letterSpacing: 2)),
          ],
        ),
      ],
    );
  }
}

class _DrawerNewOrder extends StatelessWidget {
  const _DrawerNewOrder({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE04A4E)),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE4373C), C.red2],
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x55D8232A), blurRadius: 18, offset: Offset(0, 7)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                ),
                child: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Text('Nueva orden',
                  style: inter(15, weight: FontWeight.w600, color: Colors.white)),
              const Spacer(),
              Container(
                width: 21,
                height: 21,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                child: Text('N',
                    style: inter(9, weight: FontWeight.w600, color: Colors.white70)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerSection extends StatelessWidget {
  const _DrawerSection(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Text(label,
          style: inter(9, weight: FontWeight.w700, color: Colors.white38, letterSpacing: 1.7)),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.badge,
    this.badgeColor = C.red,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final int? badge;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: active ? const Color(0x24D8232A) : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            height: 45,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: active
                  ? Border.all(color: const Color(0x55D8232A))
                  : null,
            ),
            child: Row(
              children: [
                if (active)
                  Container(
                    width: 3,
                    height: 22,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: C.red,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  )
                else
                  const SizedBox(width: 13),
                Icon(icon, size: 20, color: active ? const Color(0xFFF0565A) : Colors.white54),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: inter(15,
                        weight: active ? FontWeight.w600 : FontWeight.w500,
                        color: active ? Colors.white : Colors.white70),
                  ),
                ),
                if (badge != null && badge! > 0)
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text('$badge',
                        style: inter(10, weight: FontWeight.w700, color: Colors.white)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerHours extends StatelessWidget {
  const _DrawerHours({required this.mechanics});
  final int mechanics;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
        color: Colors.white.withValues(alpha: 0.02),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Dot(color: Color(0xFF22C55E), size: 7),
              const SizedBox(width: 7),
              Text('Taller abierto',
                  style: inter(12.5, weight: FontWeight.w600, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Lunes a sábado',
              style: inter(11.5, color: Colors.white54)),
          const SizedBox(height: 2),
          Text('8:00 a.m. — 6:00 p.m.',
              style: inter(11.5, color: Colors.white54)),
          const SizedBox(height: 10),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 9),
          Text('$mechanics mecánicos · 1 recepción',
              style: inter(10.5, color: Colors.white38)),
        ],
      ),
    );
  }
}

class _DrawerStripesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.022)
      ..strokeWidth = 1.2;
    const step = 14.0;
    for (var x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// -----------------------------------------------------------------------------
// Varios
// -----------------------------------------------------------------------------

class SearchBox extends StatelessWidget {
  const SearchBox({
    super.key,
    required this.hint,
    required this.controller,
    this.onChanged,
  });

  final String hint;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: inter(12.5),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: C.surface,
          hintText: hint,
          hintStyle: inter(12.5, color: C.muted2),
          prefixIcon: const Icon(Icons.search_rounded, size: 18, color: C.muted),
          prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 38),
          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(color: C.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(color: C.red, width: 1.2),
          ),
        ),
      ),
    );
  }
}

class ProgressLine extends StatelessWidget {
  const ProgressLine({
    super.key,
    required this.value,
    this.height = 5,
    this.color = C.red,
    this.background = const Color(0xFFE9E6E0),
  });

  final double value;
  final double height;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        color: background,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value.clamp(0, 1),
          child: Container(color: color),
        ),
      ),
    );
  }
}

class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.current,
    required this.pageName,
    required this.child,
    this.onNewOrder,
    this.drawer = true,
  });

  final String current;
  final String pageName;
  final Widget child;
  final VoidCallback? onNewOrder;
  final bool drawer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      drawer: drawer
          ? AppDrawer(
              current: current,
              onNavigate: (key) => openSection(context, key),
              onNewOrder: onNewOrder ?? () => showNewOrderDialog(context),
            )
          : null,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              AppTopbar(page: pageName),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

void openSection(BuildContext context, String key) {
  Navigator.pop(context);
  if (key == 'panel') {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeShell(initialTab: 'panel')),
      (route) => false,
    );
  } else {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => HomeShell(initialTab: key)),
      (route) => false,
    );
  }
}

// -----------------------------------------------------------------------------
// Gráficas
// -----------------------------------------------------------------------------

class MiniBars extends StatelessWidget {
  const MiniBars({
    super.key,
    required this.values,
    required this.labels,
    this.height = 104,
    this.highlightIndex,
  });

  final List<int> values;
  final List<String> labels;
  final double height;
  final int? highlightIndex;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.isEmpty ? 1 : math.max(values.reduce(math.max), 1);
    return SizedBox(
      height: height + 22,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++) ...[
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: values[i] == 0
                        ? 3
                        : math.max(6, height * values[i] / maxValue),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: (highlightIndex == null || highlightIndex == i)
                          ? C.red
                          : const Color(0xFFEAE7E1),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(labels[i],
                      style: inter(8.5, color: C.muted),
                      maxLines: 1,
                      overflow: TextOverflow.clip),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
