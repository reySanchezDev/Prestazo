part of 'customers_screen.dart';

// Dynamic category colors are user-configured; contrast text uses centralized tokens.

class _CustomerListItem extends ConsumerWidget {
  const _CustomerListItem({required this.customer, required this.onTap});
  final Customer customer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isActive = customer.status == 'ACTIVE';
    final displayName = customer.alias ?? customer.fullName;
    final isQuincenal = customer.billingFrequency == 'BIWEEKLY';

    // Get customer's most recent active loan currency
    final loansAsync = ref.watch(loansByCustomerProvider(customer.customerId));

    // Determine avatar text: currency symbol or first initial
    var avatarText = displayName.isNotEmpty
        ? displayName[0].toUpperCase()
        : '?';

    loansAsync.whenData((loans) {
      // Filter active loans and sort by disbursement date (most recent first)
      final activeLoans = loans
          .where(
            (loan) =>
                loan.status == 'ACTIVE' ||
                loan.status == 'OVERDUE' ||
                loan.status == 'IN_MORA',
          )
          .toList();

      if (activeLoans.isNotEmpty) {
        // Sort by disbursement date descending (most recent first)
        activeLoans.sort(
          (a, b) => b.disbursementDate.compareTo(a.disbursementDate),
        );
        final mostRecentLoan = activeLoans.first;

        // Get currency symbol dynamically
        final currency = FiatCurrency.maybeFromCode(
          mostRecentLoan.currencyCode,
        );
        avatarText = currency?.symbol ?? mostRecentLoan.currencyCode;
      }
    });

    // Get category color and calculate contrast
    Color? categoryColor;
    Color? contrastTextColor;
    if (customer.categoryId != null) {
      ref.watch(customerCategoriesProvider).whenData((categories) {
        final category = categories
            .where((c) => c.categoryId == customer.categoryId)
            .firstOrNull;
        if (category?.colorHex != null) {
          try {
            final hex = category!.colorHex!.replaceFirst('#', '');
            categoryColor = Color(int.parse('FF$hex', radix: 16));
            // Calculate luminance to determine text color
            final luminance = categoryColor!.computeLuminance();
            contrastTextColor = luminance < 0.5
                ? AppColors.textOnPrimary
                : Theme.of(context).colorScheme.onSurface;
          } on Object catch (_) {}
        }
      });
    }

    final iconColor = contrastTextColor ?? theme.colorScheme.onSurface;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Container(
        decoration: categoryColor != null
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [
                    categoryColor!.withValues(alpha: 0.85),
                    categoryColor!.withValues(alpha: 0.4),
                  ],
                ),
              )
            : null,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: contrastTextColor != null
                    ? contrastTextColor!.withValues(alpha: 0.15)
                    : isActive
                    ? theme.colorScheme.primary.withValues(alpha: 0.15)
                    : theme.colorScheme.outline.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: AppText(
                  avatarText,
                  variant: avatarText.length > 2
                      ? TextVariant.labelSmall
                      : TextVariant.headlineSmall,
                  color:
                      contrastTextColor ??
                      (isActive
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppText(
                          displayName,
                          variant: TextVariant.titleMedium,
                          color: contrastTextColor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _FrequencyBadge(
                        isQuincenal: isQuincenal,
                        textColor: contrastTextColor,
                      ),
                    ],
                  ),
                  if (customer.alias != null)
                    AppText(
                      customer.fullName,
                      variant: TextVariant.bodySmall,
                      color: contrastTextColor?.withValues(alpha: 0.85),
                    ),
                  if (customer.phone != null)
                    AppText(
                      customer.phone!,
                      variant: TextVariant.bodySmall,
                      color: contrastTextColor != null
                          ? contrastTextColor!.withValues(alpha: 0.85)
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
            ),

            // Edit Action
            IconButton(
              icon: Icon(Icons.edit, size: 20, color: iconColor),
              onPressed: () =>
                  context.push('/customer/${customer.customerId}/edit'),
              tooltip: S.of(context).editCustomer,
            ),

            // Status indicator
            if (!isActive)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: StatusBadge(
                  status: AppStatus.customerInactive,
                  isCompact: true,
                ),
              ),

            Icon(Icons.chevron_right, color: iconColor),
          ],
        ),
      ),
    );
  }
}

class _FrequencyBadge extends StatelessWidget {
  const _FrequencyBadge({required this.isQuincenal, this.textColor});
  final bool isQuincenal;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: textColor != null
            ? textColor!.withValues(alpha: 0.15)
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(4),
      ),
      child: AppText(
        isQuincenal ? '15d' : '30d',
        variant: TextVariant.labelSmall,
        color: textColor,
      ),
    );
  }
}
