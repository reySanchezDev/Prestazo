part of 'loan_form_screen.dart';
extension _LoanFormSubmission on _LoanFormScreenState {
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_customer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const AppText('Esperando datos del cliente...'),
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? AppColors.warningDark
              : AppColors.warning,
        ),
      );
      return;
    }
    if (_selectedFrequency == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const AppText('Por favor seleccione una frecuencia de pago'),
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? AppColors.warningDark
              : AppColors.warning,
        ),
      );
      return;
    }
    final principal = double.parse(
      _principalController.text.replaceAll(',', ''),
    );
    try {
      final settingsRepo = ref.read(settingsRepositoryProvider);
      final settings = await settingsRepo.getSettings();
      if (settings.validateCapital && settings.availableCapital > 0) {
        final loanRepo = ref.read(loanRepositoryProvider);
        final capitalColocado = await loanRepo.getTotalPrincipalBalance();
        final saldoDisponible = settings.availableCapital - capitalColocado;
        if (principal > saldoDisponible) {
          if (mounted) {
            final currencySymbol = CurrencyUtils.getCurrencySymbol(
              _selectedCurrencyCode,
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: AppText(
                  S
                      .of(context)
                      .loanAmountExceedsAvailableCapital(
                        '$currencySymbol ${principal.toStringAsFixed(2)}',
                        '$currencySymbol ${saldoDisponible.toStringAsFixed(2)}',
                      ),
                ),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
          return;
        }
      }
      final oneYearAgo = DateTime.now().subtract(const Duration(days: 365));
      if (_disbursementDate.isBefore(oneYearAgo)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const AppText(
                'La fecha de desembolso no puede ser mayor a un aÃƒÆ’Ã‚Â±o de antigÃƒÆ’Ã‚Â¼edad.',
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        return;
      }
      if (_endDate != null && _endDate!.isBefore(_disbursementDate)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const AppText(
                'La fecha fin no puede ser anterior a la fecha de desembolso.',
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        return;
      }
      if (!settings.allowMultipleLoans) {
        final loanRepo = ref.read(loanRepositoryProvider);
        final existingLoans = await loanRepo.getLoansByCustomerId(
          widget.customerId,
        );
        final activeLoans = existingLoans
            .where((l) => l.status == 'ACTIVE' || l.status == 'IN_MORA')
            .toList();
        if (activeLoans.isNotEmpty) {
          if (mounted) {
            await showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Row(
                  children: [
                    Icon(
                      Icons.warning_amber,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.warningDark
                          : AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(child: AppText('PrÃƒÆ’Ã‚Â©stamo Activo')),
                  ],
                ),
                content: const AppText(
                  'Este cliente ya tiene un prÃƒÆ’Ã‚Â©stamo activo.\n\n'
                  'Para permitir mÃƒÆ’Ã‚Âºltiples prÃƒÆ’Ã‚Â©stamos por cliente, '
                  'habilite la opciÃƒÆ’Ã‚Â³n en ConfiguraciÃƒÆ’Ã‚Â³n ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ PolÃƒÆ’Ã‚Â­ticas del Negocio.',
                ),
                actions: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const AppText('Entendido'),
                  ),
                ],
              ),
            );
          }
          return;
        }
      }
      if (_selectedPlan != null) {
        var hasError = false;
        var errorMessage = '';
        if (_selectedPlan!.minAmount != null &&
            principal < _selectedPlan!.minAmount!) {
          hasError = true;
          errorMessage =
              'El monto es inferior al mÃƒÆ’Ã‚Â­nimo permitido por el plan (${_selectedPlan!.minAmount}).';
        }
        if (_selectedPlan!.maxAmount != null &&
            principal > _selectedPlan!.maxAmount!) {
          hasError = true;
          errorMessage =
              'El monto excede el mÃƒÆ’Ã‚Â¡ximo permitido por el plan (${_selectedPlan!.maxAmount}).';
        }
        if (hasError) {
          if (mounted) {
            await showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: 8),
                    const AppText('Monto InvÃƒÆ’Ã‚Â¡lido'),
                  ],
                ),
                content: AppText(errorMessage),
                actions: [
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const AppText('OK'),
                  ),
                ],
              ),
            );
          }
          return;
        }
      }
    } on Exception catch (_) {}
    _updateState(() => _isLoading = true);
    try {
      final rate = double.parse(_rateController.text);
      final now = DateTime.now();
      final loan = Loan(
        loanId: const Uuid().v4(),
        customerId: widget.customerId,
        principalOriginal: principal,
        principalBalance: principal,
        monthlyInterestRate: rate,
        billingFrequency: _selectedFrequency?.id ?? 'MONTHLY',
        paymentFrequencyDays: _selectedFrequency?.daysInterval,
        disbursementDate: _disbursementDate,
        endDate: _endDate,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        currencyCode: _selectedCurrencyCode,
        appliedExchangeRate: _appliedExchangeRate, // Exchange rate snapshot
        createdAt: now,
        updatedAt: now,
        planId: _selectedPlan?.planId,
        planInstallmentsTotal: _selectedPlan?.installmentsTotal,
        distributeCapitalAndInterest:
            _selectedPlan?.distributeCapitalAndInterest,
        endDateCalculated: _endDate, // Snapshot calculated end date
      );
      final createdLoan = await ref
          .read(loansProvider.notifier)
          .addSimpleLoan(loan);
      if (mounted) {
        if (createdLoan != null) {
          await ref.read(dashboardProvider.notifier).refresh();
          ref..invalidate(loansByCustomerProvider(widget.customerId))..invalidate(appSettingsProvider);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const AppText('PrÃƒÆ’Ã‚Â©stamo creado exitosamente'),
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.successDark
                    : AppColors.success,
              ),
            );
          }
          final settings = ref.read(appSettingsProvider).value;
          if (settings != null && settings.backupOnLoanCreation) {
            await BackupService.instance.checkScheduledBackup(
              frequency: settings.backupFrequency,
              retentionDays: settings.backupRetentionDays,
              retries: settings.backupRetries,
              customName: settings.backupCustomName,
            );
          }
          if (settings != null &&
              settings.shareReceiptsWhatsApp &&
              _customer != null) {
            final phone = _customer!.phone ?? '';
            if (WhatsAppService.isValidNumber(phone)) {
              FiatCurrency loanCurrency;
              try {
                loanCurrency = FiatCurrency.fromCode(createdLoan.currencyCode);
              } on Exception catch (_) {
                loanCurrency = FiatCurrency.fromCode('NIO');
              }
              if (mounted) {
                final nextCycle = await ref
                    .read(billingCycleRepositoryProvider)
                    .getCurrentCycle(createdLoan.loanId);
                final nextInstallmentDate = nextCycle?.dueDate;
                if (createdLoan.planId != null) {
                  final cycles = await ref
                      .read(billingCycleRepositoryProvider)
                      .getBillingCyclesByLoan(createdLoan.loanId);
                  if (mounted) {
                    await WhatsAppService.shareDisbursementWithPlanReceipt(
                      loan: createdLoan,
                      customer: _customer!,
                      cycles: cycles,
                      settings: settings,
                      locale: Localizations.localeOf(context),
                      currencySymbol: loanCurrency.symbol ?? loanCurrency.code,
                      nextInstallmentDate: nextInstallmentDate,
                    );
                  }
                } else if (mounted) {
                  await WhatsAppService.shareDisbursementReceipt(
                    loan: createdLoan,
                    customer: _customer!,
                    settings: settings,
                    locale: Localizations.localeOf(context),
                    currencySymbol: loanCurrency.symbol ?? loanCurrency.code,
                    nextInstallmentDate: nextInstallmentDate,
                  );
                }
              }
            } else if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: AppText(S.of(context).noValidWhatsAppNumber),
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.dark
                      ? AppColors.warningDark
                      : AppColors.warning,
                ),
              );
            }
          }
          if (!mounted) return;
          context.pop();
        } else {
          final error = ref.read(loansProvider).error;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: AppText('Error: ${error ?? "Desconocido"}'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    } on Exception catch (e) {
      if (mounted) _showLoanCreationError(e);
    } finally {
      if (mounted) {
        _updateState(() => _isLoading = false);
      }
    }
  }
}
