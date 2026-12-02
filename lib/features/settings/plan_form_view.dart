part of 'plan_form_screen.dart';

// This extension is the same State implementation split across a library part.

/// Form view extracted from the state class.
extension _PlanFormView on _PlanFormScreenState {
  Widget _buildPlanView(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: AppText(
          widget.planId == null ? l10n.newPaymentPlan : l10n.editPaymentPlan,
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 1. NAME
                  AppTextField(
                    controller: _nameController,
                    label: l10n.planName,
                    hint: l10n.planNameHint,
                    validator: (v) =>
                        v?.isEmpty ?? false ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: 16),

                  // 2. TERM & UNIT
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 4,
                        child: TextFormField(
                          controller: _termValueController,
                          decoration: InputDecoration(
                            labelText: l10n.planTerm,
                            hintText: l10n.planTermHint,
                            prefixIcon: const Icon(Icons.timelapse),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (_) => _calculateInstallments(),
                          validator: (v) {
                            if (v?.isEmpty ?? false) return l10n.fieldRequired;
                            if (int.tryParse(v!) == null) {
                              return l10n.invalidAmount;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 5,
                        child: DropdownButtonFormField<String>(
                          initialValue: _termUnit,
                          decoration: InputDecoration(
                            labelText: l10n.planTermUnit,
                            prefixIcon: const Icon(Icons.category),
                          ),
                          items: _termUnits.map((u) {
                            var label = u;
                            if (u == 'Days') label = l10n.termDays;
                            if (u == 'Weeks') label = l10n.termWeeks;
                            if (u == 'Months') label = l10n.termMonths;
                            if (u == 'Years') label = l10n.termYears;
                            return DropdownMenuItem(
                              value: u,
                              child: AppText(label),
                            );
                          }).toList(),
                          onChanged: (v) {
                            _updateState(() => _termUnit = v!);
                            _calculateInstallments();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 3. FREQUENCY
                  Consumer(
                    builder: (context, ref, child) {
                      final frequenciesAsync = ref.watch(
                        activePaymentFrequenciesProvider,
                      );
                      return frequenciesAsync.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (e, _) =>
                            AppText(S.of(context).genericError('$e')),
                        data: (frequencies) {
                          return DropdownButtonFormField<PaymentFrequency>(
                            initialValue: _selectedFrequency,
                            decoration: InputDecoration(
                              labelText: l10n.billingFrequency,
                              prefixIcon: const Icon(Icons.calendar_month),
                              hintText: l10n.selectFrequency,
                            ),
                            items: frequencies
                                .map(
                                  (f) => DropdownMenuItem(
                                    value: f,
                                    child: AppText(
                                      '${f.name} (${f.daysInterval} ${l10n.daysUnit})',
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              _updateState(() => _selectedFrequency = v);
                              _calculateInstallments();
                            },
                            validator: (v) =>
                                v == null ? l10n.fieldRequired : null,
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // 4. CALCULATED INSTALLMENTS (Readonly Display)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText(
                          l10n.installmentsTotal,
                          style: theme.textTheme.titleMedium,
                        ),
                        AppText(
                          '$_calculatedInstallments',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  ..._buildFinancialSection(context, theme, l10n),
                ],
              ),
            ),
    );
  }
}
