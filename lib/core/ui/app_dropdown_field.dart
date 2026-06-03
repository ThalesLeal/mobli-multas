import 'package:flutter/material.dart';

class AppSelectOption<T> {
  const AppSelectOption({required this.value, required this.label});
  final T? value;
  final String label;
}

/// Campo de seleção (lista na parte inferior) — sem FormField para evitar loop de semantics.
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.label,
    required this.options,
    required this.onChanged,
    this.selected,
    this.errorText,
    this.hint = 'Selecione...',
  });

  final String label;
  final T? selected;
  final List<AppSelectOption<T>> options;
  final ValueChanged<T?> onChanged;
  final String? errorText;
  final String hint;

  T? get _safeValue {
    final valid = options.map((e) => e.value).toSet();
    return valid.contains(selected) ? selected : null;
  }

  Future<void> _abrirSeletor(BuildContext context) async {
    final current = _safeValue;
    final picked = await showModalBottomSheet<T?>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final opt in options)
              ListTile(
                title: Text(opt.label),
                trailing: opt.value == current
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () => Navigator.pop(ctx, opt.value),
              ),
          ],
        ),
      ),
    );
    if (picked != current) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _safeValue;
    final texto = current == null
        ? hint
        : options
            .firstWhere(
              (o) => o.value == current,
              orElse: () => AppSelectOption<T>(value: current, label: '$current'),
            )
            .label;

    return InkWell(
      onTap: () => _abrirSeletor(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          errorText: errorText,
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: Text(
          texto,
          style: TextStyle(
            fontSize: 16,
            color: current == null ? Colors.grey.shade600 : null,
          ),
        ),
      ),
    );
  }
}
