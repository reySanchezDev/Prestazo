part of 'loan_detail_screen.dart';

class _PaymentCard extends ConsumerWidget {
  const _PaymentCard({required this.payment});
  final Payment payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allocationsAsync = ref.watch(
      allocationsByPaymentIdProvider(payment.paymentId),
    );

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.receipt,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      '${S.of(context).receiptNumber}${payment.receiptNumber}',
                      style: AppTypography.titleSmall,
                    ),
                    AppText(
                      _formatDate(context, payment.paymentDate),
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              MoneyDisplay(
                amount: payment.amount,
                color: Theme.of(context).colorScheme.secondary,
                currencySymbol: CurrencyUtils.getCurrencySymbol(
                  payment.paymentCurrency,
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.share,
                  size: 20,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                onPressed: () => _shareReceipt(context, ref, payment),
              ),
            ],
          ),
          const Divider(height: 16),
          AppText(S.of(context).application, style: AppTypography.labelSmall),
          const SizedBox(height: 4),

          allocationsAsync.when(
            loading: () => AppText(S.of(context).loadingDetails),
            error: (e, st) => AppText(S.of(context).errorLoadingDetails),
            data: (allocations) {
              if (allocations.isEmpty) {
                return AppText(S.of(context).noAllocationDetails);
              }

              // Group allocations logic to match PdfGeneratorService
              final interestTotal = allocations
                  .where(
                    (a) =>
                        a.allocationType == 'INTEREST' ||
                        a.allocationType == 'MORA',
                  )
                  .fold<double>(0, (sum, a) => sum + a.amount);

              final principalTotal = allocations
                  .where((a) => a.allocationType == 'PRINCIPAL')
                  .fold<double>(0, (sum, a) => sum + a.amount);

              // Check for other types (e.g. Fees)
              final otherAllocations = allocations
                  .where(
                    (a) =>
                        a.allocationType != 'INTEREST' &&
                        a.allocationType != 'MORA' &&
                        a.allocationType != 'PRINCIPAL',
                  )
                  .toList();

              final groupedItems = <Widget>[];

              if (interestTotal > 0.001) {
                groupedItems.add(
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 2),
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_right,
                          size: 16,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        Expanded(
                          child: AppText(
                            S
                                .of(context)
                                .interest, // Use generic Interest label
                            style: AppTypography.bodySmall,
                          ),
                        ),
                        MoneyDisplay(
                          amount: interestTotal,
                          size: MoneyDisplaySize.small,
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (principalTotal > 0.001) {
                groupedItems.add(
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 2),
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_right,
                          size: 16,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        Expanded(
                          child: AppText(
                            S.of(context).capital,
                            style: AppTypography.bodySmall,
                          ),
                        ),
                        MoneyDisplay(
                          amount: principalTotal,
                          size: MoneyDisplaySize.small,
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Add others individually
              for (final alloc in otherAllocations) {
                groupedItems.add(
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 2),
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_right,
                          size: 16,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        Expanded(
                          child: AppText(
                            _getAllocationLabel(context, alloc.allocationType),
                            style: AppTypography.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        MoneyDisplay(
                          amount: alloc.amount,
                          size: MoneyDisplaySize.small,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(children: groupedItems);
            },
          ),
        ],
      ),
    );
  }

  String _getAllocationLabel(BuildContext context, String type) {
    return switch (type) {
      'PRINCIPAL' => S.of(context).capital,
      'INTEREST' => S.of(context).interest,
      'MORA' => S.of(context).mora,
      _ => type,
    };
  }

  String _formatDate(BuildContext context, DateTime date) {
    return DateFormat.yMd(
      Localizations.localeOf(context).toString(),
    ).format(date);
  }
}
