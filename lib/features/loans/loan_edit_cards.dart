part of 'loan_edit_screen.dart';

// This extension is the same State implementation split across a library part.

/// Information and editable field cards.
extension _LoanEditCards on _LoanEditScreenState {
  Widget _buildLoanInfoCard() {
    final symbol = ref.watch(currencyProvider).symbol;
    final currencyFormat = NumberFormat.currency(
      locale: Localizations.localeOf(context).toString(),
      symbol: '$symbol ',
      decimalDigits: 2,
    );

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(S.of(context).loanStatus, style: AppTypography.titleMedium),
            const Divider(height: 24),
            _buildInfoRow(
              S.of(context).currentBalance,
              currencyFormat.format(_loan.principalBalance),
            ),
            _buildInfoRow(
              S.of(context).loanStatus,
              _getStatusLabel(_loan.status),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText(
            label,
            style: AppTypography.bodyMedium.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppText(
              value,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableFieldsCard() {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Principal
            AppMoneyField(
              label: S.of(context).originalCapital,
              controller: _principalController,
              currencyCode: _loan.currencyCode,
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return S.of(context).requiredField;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Disbursement Date
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _disbursementDate ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (date != null) _updateState(() => _disbursementDate = date);
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: S.of(context).disbursementDate,
                  border: const OutlineInputBorder(),
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                child: AppText(
                  _disbursementDate != null
                      ? DateFormat.yMd(
                          Localizations.localeOf(context).toString(),
                        ).format(_disbursementDate!)
                      : S.of(context).select,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Interest rate
            AppText(
              '${S.of(context).monthlyRate} (%)',
              style: AppTypography.labelMedium,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _rateController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                helperText: S.of(context).recalculateInterest,
                suffixText: '%',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return S.of(context).requiredField;
                }
                final rate = double.tryParse(v);
                if (rate == null || rate <= 0) {
                  return S.of(context).invalidRateError;
                }
                if (rate > 100) return S.of(context).maxRate;
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Billing Frequency
            _buildFrequencySelector(),
            const SizedBox(height: 24),

            // End Date
            _buildEndDatePicker(),
            const SizedBox(height: 24),

            // Notes
            AppText(S.of(context).notes, style: AppTypography.labelMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: S.of(context).additionalLoanNotes,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
