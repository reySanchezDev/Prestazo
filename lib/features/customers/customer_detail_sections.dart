part of 'customer_detail_screen.dart';

/// Header and account summary sections for the customer detail screen.
extension _CustomerDetailSections on CustomerDetailScreen {
  Widget _buildSliverAppBar(
    BuildContext context,
    Customer customer,
    WidgetRef ref,
  ) {
    final initials = _getInitials(customer.displayName);
    // Use StatusBadge logic or S manually.
    // Since we used StatusBadge for UI, here we might need manual string or use StatusBadge widget?
    // But this is part of a complex header. Let's use S directly for Active/Inactive
    final statusLabel = customer.isActive
        ? S.of(context).statusActive
        : S.of(context).statusInactive;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: Theme.of(context).colorScheme.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.surface,
                    ],
                  )
                : AppColors.primaryGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.textOnPrimary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: AppText(
                            initials,
                            style: const TextStyle(
                              color: AppColors.textOnPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              customer.displayName,
                              style: context.textStyles.headlineMedium.copyWith(
                                color: AppColors.textOnPrimary,
                              ),
                            ),
                            AppText(
                              statusLabel,
                              style: context.textStyles.bodyMedium.copyWith(
                                color: AppColors.onPrimaryMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Registration date
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 14,
                        color: Color.fromARGB(179, 255, 255, 255),
                      ),
                      const SizedBox(width: 6),
                      AppText(
                        '${S.of(context).registeredDate} ${_formatDate(customer.createdAt)}',
                        style: context.textStyles.bodySmall.copyWith(
                          color: AppColors.onPrimaryMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () async {
            await context.push('/customer/$customerId/edit');
            // Refresh data after editing
            ref.invalidate(customerByIdProvider(customerId));
          },
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            // Handle menu actions
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'deactivate',
              child: AppText(S.of(context).deactivateCustomer),
            ),
            PopupMenuItem(
              value: 'history',
              child: AppText(S.of(context).viewFullHistory),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAccountSummary(
    BuildContext context,
    AsyncValue<List<Loan>> loansAsync,
    Customer customer,
  ) {
    return loansAsync.when(
      loading: () => AppCard(
        title: S.of(context).accountSummary,
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => AppCard(
        title: S.of(context).accountSummary,
        child: AppText(S.of(context).genericError(e.toString())),
      ),
      data: (loans) {
        final activeLoans = loans
            .where((l) => l.status == AppStatus.loanActive)
            .toList();
        final totalCapital = activeLoans.fold<double>(
          0,
          (sum, l) => sum + l.principalBalance,
        );
        // Calculate expected monthly interest for active loans
        final totalInterestExpected = activeLoans.fold<double>(
          0,
          (sum, l) => sum + l.calculateMonthlyInterest(),
        );

        // Count closed loans
        final closedLoansCount = loans
            .where((l) => l.status == AppStatus.loanClosed)
            .length;

        // Determine currency symbol (Use first active loan's currency or fallback)
        final currencyCode = activeLoans.isNotEmpty
            ? activeLoans.first.currencyCode
            : (loans.isNotEmpty ? loans.first.currencyCode : 'NIO');
        final currencySymbol = CurrencyUtils.getCurrencySymbol(currencyCode);

        return AppCard(
          title: S.of(context).accountSummary,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SummaryItem(
                      label: S.of(context).totalCapital,
                      value: totalCapital,
                      currencySymbol: currencySymbol,
                      icon: Icons.account_balance_wallet,
                      iconColor: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.info
                          : AppColors.primary,
                    ),
                  ),
                  Expanded(
                    child: _SummaryItem(
                      label: S.of(context).monthlyInterest,
                      value: totalInterestExpected,
                      currencySymbol: currencySymbol,
                      icon: Icons.schedule,
                      iconColor: AppColors.warning,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          S.of(context).closedLoansTitle,
                          style: context.textStyles.labelSmall,
                        ),
                        const SizedBox(height: 4),
                        AppText(
                          '$closedLoansCount',
                          style: context.textStyles.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          S.of(context).activeLoansTitle,
                          style: context.textStyles.labelSmall,
                        ),
                        const SizedBox(height: 4),
                        AppText(
                          '${activeLoans.length}',
                          style: context.textStyles.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
