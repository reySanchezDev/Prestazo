part of 'plan_form_screen.dart';

// This extension is the same State implementation split across a library part.

/// Currency, limits, toggles, and category controls for the plan form.
extension _PlanFormFinancialView on _PlanFormScreenState {
  List<Widget> _buildFinancialSection(
    BuildContext context,
    ThemeData theme,
    S l10n,
  ) => <Widget>[
    const Divider(),
    const SizedBox(height: 16),
    AppText(l10n.financialData, style: theme.textTheme.labelLarge),
    const SizedBox(height: 16),

    // 5. CURRENCY SELECTION
    _buildCurrencySelector(),
    const SizedBox(height: 16),

    // RATE
    AppTextField(
      controller: _rateController,
      label: '${l10n.interestRate} (%)',
      hint: l10n.exampleInterestRate,
      prefixIcon: Icons.percent,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (v) {
        if (v?.isEmpty ?? false) return l10n.fieldRequired;
        final n = double.tryParse(v!);
        if (n == null || n < 0) return l10n.invalidAmount;
        return null;
      },
    ),
    const SizedBox(height: 16),

    // MIN/MAX AMOUNT
    Row(
      children: [
        Expanded(
          child: AppMoneyField(
            controller: _minAmountController,
            label: l10n.minAmount,
            hint: l10n.optional,
            currencyCode: _selectedCurrencyCode,
            validator: (v) {
              if (v == null || v.isEmpty) return null; // Optional
              final n = double.tryParse(v);
              if (n == null || n < 0) return l10n.invalidAmount;
              return null;
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: AppMoneyField(
            controller: _maxAmountController,
            label: l10n.maxAmount,
            hint: l10n.optional,
            currencyCode: _selectedCurrencyCode,
            validator: (v) {
              if (v == null || v.isEmpty) return null; // Optional
              final n = double.tryParse(v);
              if (n == null || n < 0) return l10n.invalidAmount;
              return null;
            },
          ),
        ),
      ],
    ),
    const SizedBox(height: 24),

    const Divider(),
    const SizedBox(height: 16),

    // 6. TOGGLES
    SwitchListTile(
      title: AppText(l10n.allowCurrencyChangeTitle),
      subtitle: AppText(l10n.allowCurrencyChangeSubtitle),
      value: _allowCurrencyChange,
      onChanged: (v) => _updateState(() => _allowCurrencyChange = v),
    ),
    SwitchListTile(
      title: AppText(l10n.distributeCapitalInterestTitle),
      subtitle: AppText(l10n.distributeCapitalInterestSubtitle),
      value: _distributeCapitalAndInterest,
      onChanged: (v) => _updateState(() => _distributeCapitalAndInterest = v),
    ),
    SwitchListTile(
      title: AppText(l10n.periodStartsOnDisbursementTitle),
      value: _periodStartsOnDisbursement,
      onChanged: (v) => _updateState(() => _periodStartsOnDisbursement = v),
    ),
    const Divider(),
    const SizedBox(height: 16),

    // 7. CATEGORY TOGGLE & SELECTOR
    SwitchListTile(
      title: AppText(l10n.limitByCategoryTitle),
      subtitle: AppText(l10n.limitByCategorySubtitle),
      value: _limitByCategories,
      onChanged: (val) {
        _updateState(() {
          _limitByCategories = val;
          if (!val) _selectedCategoryId = null;
        });
      },
    ),

    if (_limitByCategories)
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Consumer(
          builder: (ctx, ref, _) {
            final catsAsync = ref.watch(customerCategoriesProvider);
            return catsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => AppText(S.of(context).genericError('$e')),
              data: (categories) {
                if (categories.isEmpty) {
                  return AppText(
                    l10n.noCategoriesCreated,
                    style: TextStyle(color: theme.colorScheme.error),
                  );
                }
                return DropdownButtonFormField<String>(
                  initialValue: _selectedCategoryId, // Single Selection
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.labelSelectCategory,
                    border: const OutlineInputBorder(),
                  ),
                  items: categories
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.categoryId,
                          child: AppText(c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    _updateState(() => _selectedCategoryId = val);
                  },
                  validator: (v) => _limitByCategories && v == null
                      ? l10n.fieldRequired
                      : null,
                );
              },
            );
          },
        ),
      ),

    const SizedBox(height: 32),
    AppButton(label: l10n.save, onPressed: _save, isFullWidth: true),
    const SizedBox(height: 32),
  ];
}
