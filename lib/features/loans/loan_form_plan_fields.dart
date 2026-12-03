part of 'loan_form_screen.dart';

extension _LoanFormPlanFields on _LoanFormScreenState {
  Widget _buildPlanSelector() {
    final plansAsync = ref.watch(paymentPlansProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(S.of(context).paymentPlans, style: AppTypography.labelMedium),
        const SizedBox(height: 8),
        plansAsync.when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => AppText('Error loading plans: $e'),
          data: (plans) {
            // Filter active plans + valid for customer category if check enabled
            final activePlans = plans.where((p) => p.isActive).toList();

            // Filter by Customer Category
            final visiblePlans = activePlans.where((p) {
              return p.appliesToCategory(_customer?.categoryId);
            }).toList();

            return AppCard(
              child: DropdownButtonFormField<String>(
                initialValue: _selectedPlan?.planId,
                decoration: InputDecoration(
                  labelText: S.of(context).selectPlan,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  prefixIcon: const Icon(Icons.assignment_outlined),
                ),
                items: [
                  DropdownMenuItem<String>(
                    child: AppText(S.of(context).optional),
                  ),
                  ...visiblePlans.map((plan) {
                    return DropdownMenuItem<String>(
                      value: plan.planId,
                      child: AppText(plan.name),
                    );
                  }),
                ],
                onChanged: (value) {
                  if (value == null) {
                    _updateState(() {
                      _selectedPlan = null;
                      _endDate = null; // Clear calculated end date
                    });
                  } else {
                    final plan = visiblePlans.firstWhere(
                      (p) => p.planId == value,
                      orElse: () => visiblePlans.first, // Fallback safety
                    );
                    _applyPlan(plan);
                  }
                },
              ),
            );
          },
        ),
      ],
    );
  }

  // ... (keeping _applyPlan same, but updating validators below) ...

  Widget _buildEndDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(S.of(context).endDateLabel, style: AppTypography.labelMedium),
        const SizedBox(height: 4),
        AppText(
          S.of(context).endDateInformative,
          style: AppTypography.bodySmall.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate:
                  _endDate ?? _disbursementDate.add(const Duration(days: 365)),
              firstDate: _disbursementDate,
              lastDate: _disbursementDate.add(const Duration(days: 365 * 10)),
            );
            if (date != null) _updateState(() => _endDate = date);
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.outline),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.event,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                AppText(
                  _endDate != null
                      ? '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                      : S.of(context).endDateOptional,
                  style: AppTypography.bodyMedium,
                ),
                const Spacer(),
                if (_endDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: () => _updateState(() => _endDate = null),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  )
                else
                  Icon(
                    Icons.edit,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          S.of(context).disbursementDate,
          style: AppTypography.labelMedium,
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _disbursementDate,
              firstDate: DateTime.now().subtract(const Duration(days: 365)),
              lastDate: DateTime.now().add(const Duration(days: 7)),
            );
            if (date != null) {
              _updateState(() {
                _disbursementDate = date;
                // Clear end date if it becomes invalid
                if (_endDate != null && _endDate!.isBefore(date)) {
                  _endDate = null;
                }
                // Recalculate if plan is selected
                if (_selectedPlan != null) {
                  _calculatePlanEndDate(_selectedPlan!);
                }
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                AppText(
                  '${_disbursementDate.day}/${_disbursementDate.month}/${_disbursementDate.year}',
                  style: AppTypography.bodyMedium,
                ),
                const Spacer(),
                Icon(
                  Icons.edit,
                  size: 18,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    final principal =
        double.tryParse(_principalController.text.replaceAll(',', '')) ?? 0;
    final rate = double.tryParse(_rateController.text) ?? 0;

    if (principal <= 0) return const SizedBox.shrink();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(S.of(context).loanSummary, style: AppTypography.titleSmall),
          const SizedBox(height: 12),
          _SummaryRow(
            label: S.of(context).capital,
            value:
                '${CurrencyUtils.getCurrencySymbol(_selectedCurrencyCode)} '
                '${CurrencyUtils.formatAmount(principal, currencyCode: _selectedCurrencyCode)}',
          ),
          _SummaryRow(label: S.of(context).monthlyRate, value: '$rate%'),
          _SummaryRow(
            label: S.of(context).monthlyInterest,
            value:
                '${CurrencyUtils.getCurrencySymbol(_selectedCurrencyCode)} '
                '${CurrencyUtils.formatAmount(principal * rate / 100, currencyCode: _selectedCurrencyCode)}',
          ),
        ],
      ),
    );
  }
}
