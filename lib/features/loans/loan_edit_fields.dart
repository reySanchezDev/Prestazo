part of 'loan_edit_screen.dart';

// This extension is the same State implementation split across a library part.

/// Frequency and end-date field builders.
extension _LoanEditFields on _LoanEditScreenState {
  Widget _buildFrequencySelector() {
    final frequenciesAsync = ref.watch(activePaymentFrequenciesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          S.of(context).billingFrequency,
          style: AppTypography.labelMedium,
        ),
        const SizedBox(height: 8),
        frequenciesAsync.when(
          loading: () => const SizedBox(
            height: 50,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (err, _) => AppText(
            S.of(context).genericError('$err'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          data: (frequencies) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = (constraints.maxWidth - 8) / 2;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: frequencies.map((freq) {
                    final isSelected = _billingFrequency == freq.id;
                    return SizedBox(
                      width: itemWidth,
                      child: _FrequencyOption(
                        label: freq.name,
                        subtitle:
                            '${freq.daysInterval} ${S.of(context).daysInterval.toLowerCase()}',
                        icon: Icons.calendar_today,
                        isSelected: isSelected,
                        onTap: () {
                          _updateState(() {
                            _billingFrequency = freq.id;
                            _paymentFrequencyDays = freq.daysInterval;
                          });
                        },
                        isCompact: true,
                      ),
                    );
                  }).toList(),
                );
              },
            );
          },
        ),
      ],
    );
  }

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
                  _endDate ??
                  (_disbursementDate ?? DateTime.now()).add(
                    const Duration(days: 365),
                  ),
              firstDate: _disbursementDate ?? DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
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
                      ? DateFormat.yMd(
                          Localizations.localeOf(context).toString(),
                        ).format(_endDate!)
                      : S.of(context).notAvailable,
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
}
