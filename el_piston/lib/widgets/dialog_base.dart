import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../utils/format.dart';

Future<T?> showSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black.withValues(alpha: 0.52),
    builder: builder,
  );
}

class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    this.eyebrow,
    required this.title,
    this.subtitle,
    required this.child,
    required this.actions,
    this.maxWidth = 430,
  });

  final String? eyebrow;
  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget> actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height - 60;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 30),
      backgroundColor: C.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (eyebrow != null) ...[
                          Text(
                            eyebrow!.toUpperCase(),
                            style: inter(10.5,
                                weight: FontWeight.w700,
                                color: C.red,
                                letterSpacing: 1.5),
                          ),
                          const SizedBox(height: 5),
                        ],
                        Text(title,
                            style: barlow(26, weight: FontWeight.w800, height: 1.03)),
                        if (subtitle != null) ...[
                          const SizedBox(height: 5),
                          Text(subtitle!, style: inter(12.5, color: C.muted)),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 20, color: C.ink2),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: C.line),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: child,
              ),
            ),
            const Divider(height: 1, color: C.line),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    actions[i],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel({super.key, required this.label, this.required = false});
  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text.rich(
        TextSpan(
          text: label.toUpperCase(),
          style: inter(10.5, weight: FontWeight.w700, color: C.ink2, letterSpacing: 0.2),
          children: [
            if (required)
              TextSpan(
                text: ' *',
                style: inter(10.5, weight: FontWeight.w700, color: C.red),
              ),
          ],
        ),
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.required = false,
    this.maxLines = 1,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.sentences,
    this.onChanged,
    this.suffix,
    this.validator,
    this.enabled = true,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool required;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;
  final String? Function(String?)? validator;
  final bool enabled;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label: label, required: required),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            onChanged: onChanged,
            enabled: enabled,
            validator: validator,
            inputFormatters: inputFormatters,
            style: inter(13.5),
            decoration: _fieldDecoration(hint).copyWith(suffixIcon: suffix),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration(String? hint) {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      hintText: hint,
      hintStyle: inter(13.5, color: C.muted2),
      contentPadding:
          EdgeInsets.symmetric(horizontal: 13, vertical: maxLines > 1 ? 12 : 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: C.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: C.red, width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: C.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: C.red, width: 1.2),
      ),
      errorStyle: inter(9.5, color: C.red),
    );
  }
}

class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.required = false,
    this.hint = 'Seleccionar',
    this.validator,
  });

  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;
  final bool required;
  final String hint;
  final String? Function(T?)? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label: label, required: required),
          DropdownButtonFormField<T>(
            initialValue: value,
            isExpanded: true,
            validator: validator,
            style: inter(13.5),
            hint: Text(hint, style: inter(13.5, color: C.muted2)),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: C.muted),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: C.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: C.red, width: 1.2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: C.red, width: 1),
              ),
              errorStyle: inter(9.5, color: C.red),
            ),
            items: items
                .map(
                  (item) => DropdownMenuItem<T>(
                    value: item,
                    child: Text(
                      itemLabel(item),
                      overflow: TextOverflow.ellipsis,
                      style: inter(13.5),
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.hint = 'dd/mm/aaaa',
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final bool required;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label: label, required: required),
          InkWell(
            onTap: () async {
              final initial = value ?? DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: initial,
                firstDate: DateTime(2015),
                lastDate: DateTime(2100),
                helpText: label,
                cancelText: 'Cancelar',
                confirmText: 'Aceptar',
              );
              if (picked != null) onChanged(picked);
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: C.line),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value == null ? hint : inputDate(value!),
                      style: inter(13.5,
                          color: value == null ? C.muted2 : C.ink),
                    ),
                  ),
                  const Icon(Icons.calendar_today_outlined, size: 17, color: C.ink2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.label,
    required this.values,
    required this.value,
    required this.itemLabel,
    required this.onChanged,
    this.required = false,
  });

  final String label;
  final List<T> values;
  final T value;
  final String Function(T) itemLabel;
  final ValueChanged<T> onChanged;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label: label, required: required),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: C.surface3,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: C.line),
            ),
            child: Row(
              children: [
                for (final item in values)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onChanged(item),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: item == value ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: item == value
                              ? Border.all(color: C.line)
                              : null,
                          boxShadow: item == value
                              ? const [
                                  BoxShadow(
                                    color: Color(0x0F000000),
                                    blurRadius: 4,
                                    offset: Offset(0, 1),
                                  )
                                ]
                              : null,
                        ),
                        child: Text(
                          itemLabel(item),
                          style: inter(11,
                              weight: item == value ? FontWeight.w600 : FontWeight.w500,
                              color: item == value ? C.ink : C.muted),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DialogCancelButton extends StatelessWidget {
  const DialogCancelButton({super.key, this.label = 'Cancelar', this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: OutlinedButton(
        onPressed: onTap ?? () => Navigator.pop(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: C.ink,
          backgroundColor: Colors.white,
          side: const BorderSide(color: C.line),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
          textStyle: inter(12.5, weight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }
}

class DialogPrimaryButton extends StatelessWidget {
  const DialogPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.check_rounded,
    this.width,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData icon;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: const Color(0xFFB4161E)),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE4373C), C.red2],
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x33D8232A), blurRadius: 12, offset: Offset(0, 5)),
          ],
        ),
        child: TextButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 17, color: Colors.white),
          label: Text(label,
              style: inter(12.5, weight: FontWeight.w600, color: Colors.white)),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
          ),
        ),
      ),
    );
  }
}

class DangerButton extends StatelessWidget {
  const DangerButton({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: TextButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.delete_outline_rounded, size: 16, color: C.red),
        label: Text(label,
            style: inter(12.5, weight: FontWeight.w600, color: C.red)),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          backgroundColor: C.redSoft2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
            side: const BorderSide(color: Color(0xFFEED4D5)),
          ),
        ),
      ),
    );
  }
}

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Eliminar',
  String eyebrow = 'CONFIRMAR',
  bool danger = true,
}) async {
  final result = await showSheet<bool>(
    context,
    (_) => AppDialog(
      eyebrow: eyebrow,
      title: title,
      subtitle: message,
      child: const SizedBox.shrink(),
      actions: [
        const DialogCancelButton(),
        DialogPrimaryButton(
          label: confirmLabel,
          icon: danger ? Icons.delete_outline_rounded : Icons.check_rounded,
          onTap: () => Navigator.pop(context, true),
        ),
      ],
    ),
  );
  return result ?? false;
}

void showAppSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? const Color(0xFF7F1218) : const Color(0xFF1B1B1E),
      duration: const Duration(seconds: 3),
    ),
  );
}
