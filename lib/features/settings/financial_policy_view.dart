part of 'financial_policy_screen.dart';

extension _FinancialPolicyView on _FinancialPolicyScreenState {
  Widget _buildPolicyView(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);
    final baseCurrency = ref.watch(appSettingsProvider).value?.baseCurrency;
    final currencySymbol = CurrencyUtils.getCurrencySymbol(
      baseCurrency ?? 'NIO',
    );
    return Scaffold(
      appBar: AppBar(
        title: AppText(l10n.financialConvention),
        actions: [
          if (!_isLoading)
            TextButton.icon(
              onPressed: _isSaving ? null : _savePolicy,
              icon: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: AppText(l10n.save),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppText(
                                l10n.financialConventionDescription,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppText(
                      l10n.dayCountConvention,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _dayCountConvention,
                      decoration: InputDecoration(
                        hintText: l10n.selectConvention,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: '30/360',
                          child: AppText(l10n.standardCommercial),
                        ),
                        DropdownMenuItem(
                          value: 'ACTUAL/360',
                          child: AppText(l10n.actual360),
                        ),
                        DropdownMenuItem(
                          value: 'ACTUAL/365',
                          child: AppText(l10n.actual365),
                        ),
                        DropdownMenuItem(
                          value: '30/365',
                          child: AppText(l10n.thirty365),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          _updateState(() {
                            _dayCountConvention = value;
                            if (value == '30/360') {
                              _daysPerMonth = 30;
                              _daysPerYear = 360;
                            } else if (value == 'ACTUAL/360') {
                              _daysPerYear = 360;
                            } else if (value == 'ACTUAL/365') {
                              _daysPerYear = 365;
                            } else if (value == '30/365') {
                              _daysPerMonth = 30;
                              _daysPerYear = 365;
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(l10n.daysPerMonth),
                              const SizedBox(height: 8),
                              TextFormField(
                                initialValue: _daysPerMonth.toString(),
                                decoration: InputDecoration(
                                  border: const OutlineInputBorder(),
                                  hintText: l10n.daysPerMonthHint,
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  final v = int.tryParse(value ?? '');
                                  if (v == null || v <= 0 || v > 31) {
                                    return l10n.betweenOneAndThirtyOne;
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  final v = int.tryParse(value);
                                  if (v != null) {
                                    _updateState(() => _daysPerMonth = v);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(l10n.daysPerYear),
                              const SizedBox(height: 8),
                              TextFormField(
                                initialValue: _daysPerYear.toString(),
                                decoration: InputDecoration(
                                  border: const OutlineInputBorder(),
                                  hintText: l10n.daysPerYearHint,
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  final v = int.tryParse(value ?? '');
                                  if (v == null || v < 360 || v > 366) {
                                    return l10n
                                        .betweenThreeSixtyAndThreeSixtySix;
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  final v = int.tryParse(value);
                                  if (v != null) {
                                    _updateState(() => _daysPerYear = v);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    AppText(
                      l10n.prorationRule,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _prorationRule,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'EXACT_DAYS',
                          child: AppText(l10n.actualDays),
                        ),
                        DropdownMenuItem(
                          value: 'CYCLE_PROPORTION',
                          child: AppText(l10n.cycleProportion),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          _updateState(() => _prorationRule = value);
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    AppText(
                      l10n.roundingPolicy,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(l10n.decimals),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<int>(
                                initialValue: _roundingDecimals,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 2,
                                    child: AppText('2'),
                                  ),
                                  DropdownMenuItem(
                                    value: 3,
                                    child: AppText('3'),
                                  ),
                                  DropdownMenuItem(
                                    value: 4,
                                    child: AppText('4'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    _updateState(
                                      () => _roundingDecimals = value,
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(l10n.roundingMode),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                initialValue: _roundingMode,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: 'HALF_UP',
                                    child: AppText(l10n.halfUp),
                                  ),
                                  DropdownMenuItem(
                                    value: 'HALF_EVEN',
                                    child: AppText(l10n.bankersRounding),
                                  ),
                                  DropdownMenuItem(
                                    value: 'DOWN',
                                    child: AppText(l10n.truncate),
                                  ),
                                  DropdownMenuItem(
                                    value: 'UP',
                                    child: AppText(l10n.roundUp),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    _updateState(() => _roundingMode = value);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    ..._buildPolicyPreview(
                      context,
                      theme,
                      l10n,
                      currencySymbol,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
