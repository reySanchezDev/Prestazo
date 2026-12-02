part of 'loan_detail_screen.dart';

Future<void> _shareStatement(
  BuildContext context,
  WidgetRef ref,
  String loanId,
) async {
  try {
    final s = S.of(context);
    final locale = Localizations.localeOf(context);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: AppText(s.generatingStatement)));

    // Force refresh the loan to ensure we have the latest balance
    final loan = await ref.refresh(loanByIdProvider(loanId).future);
    if (loan == null) throw Exception(s.loanNotLoaded);

    final customer = await ref.read(
      customerByIdProvider(loan.customerId).future,
    );
    if (customer == null) throw Exception(s.customerNotFound);

    final payments = await ref.read(paymentsByLoanProvider(loanId).future);

    // Fetch all allocations for this loan
    final paymentRepo = ref.read(paymentRepositoryProvider);
    final allocations = await paymentRepo.getAllAllocationsForLoan(loanId);

    final settings = ref.read(appSettingsProvider).value;
    if (settings == null) throw Exception(s.configNotLoaded);

    await WhatsAppService.shareLoanStatement(
      loan: loan,
      customer: customer,
      payments: payments,
      allocations: allocations,
      settings: settings,
      locale: locale,
      currencySymbol: CurrencyUtils.getCurrencySymbol(loan.currencyCode),
    );
  } on Exception catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(S.of(context).errorGeneratingPdf(e.toString())),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}

Future<void> _shareDisbursementReceipt(
  BuildContext context,
  WidgetRef ref,
  String loanId,
) async {
  try {
    final s = S.of(context);
    final locale = Localizations.localeOf(context);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: AppText(s.generatingDisbursement)));

    final loan = await ref.read(loanByIdProvider(loanId).future);
    if (loan == null) throw Exception(s.loanNotFound);

    final customer = await ref.read(
      customerByIdProvider(loan.customerId).future,
    );
    if (customer == null) throw Exception(s.customerNotFound);

    final settings = ref.read(appSettingsProvider).value;
    if (settings == null) throw Exception(s.configNotLoaded);

    final pdfService = ref.read(pdfGeneratorServiceProvider);
    // Use LOAN currency for client-facing documents, not global settings
    final currencySymbol = CurrencyUtils.getCurrencySymbol(loan.currencyCode);

    // Fetch next installment date
    final nextCycle = await ref
        .read(billingCycleRepositoryProvider)
        .getCurrentCycle(loanId);
    final nextInstallmentDate = nextCycle?.dueDate;

    // Get frequency name
    final frequencies = await ref.read(paymentFrequenciesProvider.future);
    final frequency = frequencies
        .where((f) => f.id == loan.billingFrequency)
        .firstOrNull;

    if (loan.planId != null) {
      // Fetch cycles for the plan report
      final cycles = await ref.read(billingCyclesByLoanProvider(loanId).future);
      await pdfService.generateDisbursementWithPlanReceipt(
        loan: loan,
        customer: customer,
        cycles: cycles,
        settings: settings,
        locale: locale,
        currencySymbol: currencySymbol,
        frequencyName: frequency?.name,
        nextInstallmentDate: nextInstallmentDate,
      );
    } else {
      await pdfService.generateDisbursementReceipt(
        loan: loan,
        customer: customer,
        settings: settings,
        locale: locale,
        currencySymbol: currencySymbol,
        frequencyName: frequency?.name,
        nextInstallmentDate: nextInstallmentDate,
      );
    }
  } on Exception catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(S.of(context).errorGeneratingReceipt(e.toString())),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}

Future<void> _shareReceipt(
  BuildContext context,
  WidgetRef ref,
  Payment payment,
) async {
  try {
    final s = S.of(context);
    final locale = Localizations.localeOf(context);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: AppText(s.generatingReceipt)));

    // Force refresh loan to get updated balance
    final loan = await ref.refresh(loanByIdProvider(payment.loanId).future);
    if (loan == null) throw Exception(s.loanNotFound);

    final customer = await ref.read(
      customerByIdProvider(loan.customerId).future,
    );
    if (customer == null) throw Exception(s.customerNotFound);

    final allocations = await ref.read(
      allocationsByPaymentIdProvider(payment.paymentId).future,
    );

    final settings = ref.read(appSettingsProvider).value;
    if (settings == null) throw Exception(s.configNotLoaded);

    // Fetch next installment date and relevant cycles
    final billingRepo = ref.read(billingCycleRepositoryProvider);
    final nextCycle = await billingRepo.getCurrentCycle(loan.loanId);
    final nextInstallmentDate = nextCycle?.dueDate;

    // Calculate Payment Period and Installment Number
    String? paymentPeriod;
    String? installmentNumber;
    String? paymentStatus;

    final allCycles = await billingRepo.getBillingCyclesByLoan(loan.loanId);
    final paidCycleIds = allocations
        .map((a) => a.billingCycleId)
        .where((id) => id != null)
        .toSet();

    final paidCycles = allCycles
        .where((c) => paidCycleIds.contains(c.billingCycleId))
        .toList();

    if (paidCycles.isNotEmpty) {
      paidCycles.sort((a, b) => a.periodStartDate.compareTo(b.periodStartDate));
      final fmt = DateFormat('dd/MM/yyyy');
      final start = fmt.format(paidCycles.first.periodStartDate);
      final end = fmt.format(paidCycles.last.periodEndDate);
      paymentPeriod = '$start - $end';

      final numbers = paidCycles.map((c) => c.cycleNumber).toList()..sort();
      if (numbers.isNotEmpty) {
        installmentNumber = numbers.length == 1
            ? numbers.first.toString()
            : '${numbers.first} - ${numbers.last}';
      }

      // Calculate Payment Status (Completo vs Parcial)
      var allCompleted = true;
      for (final cycle in paidCycles) {
        final cycleAllocations = allocations.where(
          (a) => a.billingCycleId == cycle.billingCycleId,
        );
        final totalAllocated = cycleAllocations.fold<double>(
          0,
          (sum, a) => sum + a.amount,
        );

        final pending = cycle.installmentPending ?? cycle.interestPending;
        if (totalAllocated < pending - 0.01) {
          allCompleted = false;
          break;
        }
      }
      paymentStatus = allCompleted ? s.paymentComplete : s.paymentPartial;
    }

    await ref
        .read(pdfGeneratorServiceProvider)
        .generatePaymentReceipt(
          payment,
          loan,
          customer,
          allocations,
          settings,
          locale: locale,
          nextInstallmentDate: nextInstallmentDate,
          paymentPeriod: paymentPeriod,
          installmentNumber: installmentNumber,
          paymentStatus: paymentStatus,
        );
  } on Exception catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(S.of(context).errorGeneratingVoucher(e.toString())),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}
