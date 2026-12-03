import 'package:flutter/material.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/core/widgets/app_text.dart';
import 'package:sealed_currencies/sealed_currencies.dart';

/// Selector de moneda reutilizable con búsqueda y selección accesible.
class CurrencyPickerField extends StatelessWidget {
  /// Crea un selector que devuelve el código ISO elegido.
  const CurrencyPickerField({
    required this.value,
    required this.onChanged,
    super.key,
    this.label,
  });

  /// Código ISO de la moneda seleccionada.
  final String value;

  /// Callback ejecutado cuando el usuario selecciona otra moneda.
  final ValueChanged<String> onChanged;

  /// Etiqueta opcional del campo.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final currency = FiatCurrency.maybeFromCode(value);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _openPicker(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: AppText(
                '${currency?.name ?? value} (${currency?.code ?? value})',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _CurrencyPickerSheet(selectedCode: value),
    );
    if (selected != null) onChanged(selected);
  }
}

class _CurrencyPickerSheet extends StatefulWidget {
  const _CurrencyPickerSheet({required this.selectedCode});
  final String selectedCode;

  @override
  State<_CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<_CurrencyPickerSheet> {
  final _searchController = TextEditingController();
  List<FiatCurrency> _currencies = FiatCurrency.list;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filter);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_filter)
      ..dispose();
    super.dispose();
  }

  void _filter() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _currencies = FiatCurrency.list.where((currency) {
        return currency.code.toLowerCase().contains(query) ||
            currency.name.toLowerCase().contains(query) ||
            (currency.symbol?.toLowerCase().contains(query) ?? false);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: S.of(context).searchCurrencyHint,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: _currencies.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final currency = _currencies[index];
                  final selected = currency.code == widget.selectedCode;
                  return ListTile(
                    title: AppText(currency.name),
                    subtitle: AppText(
                      '${currency.code} · ${currency.symbol ?? CurrencyUtils.getCurrencySymbol(currency.code)}',
                    ),
                    trailing: selected
                        ? Icon(Icons.check, color: theme.colorScheme.primary)
                        : null,
                    onTap: () => Navigator.pop(context, currency.code),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
