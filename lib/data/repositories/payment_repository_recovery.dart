part of 'payment_repository.dart';

/// Recovery payments and backup integration.
mixin PaymentRepositoryRecovery {
  DatabaseHelper get _databaseHelper;

  /// Register recovery payment (Capital only), close loan, and optionally restrict customer
  Future<Payment> registerRecoveryPayment({
    required Payment payment,
    required List<PaymentAllocation> allocations,
    required bool restrictCustomer,
    required String? restrictionReason,
  }) async {
    final db = await _databaseHelper.database;

    final result = await db.transaction((txn) async {
      // 1. Get next receipt number
      final settingsResult = await txn.query(
        'app_settings',
        columns: ['receipt_next_number'],
        where: 'settings_id = ?',
        whereArgs: ['global'],
      );
      final nextNumber =
          settingsResult.first['receipt_next_number']?.toString() ?? '1';
      final paymentWithNumber = payment.copyWith(receiptNumber: nextNumber);

      // 2. Insert payment
      await txn.insert('payments', paymentWithNumber.toMap());

      // 3. Increment receipt number
      final newNextNumber = incrementStringCode(nextNumber);
      await txn.rawUpdate(
        'UPDATE app_settings SET receipt_next_number = ?, updated_at = ? WHERE settings_id = ?',
        [newNextNumber, DateTime.now().toIso8601String(), 'global'],
      );

      // 4. Insert allocations and update cycles
      for (final allocation in allocations) {
        await txn.insert('payment_allocations', allocation.toMap());

        // Update billing cycle values if mapped
        if (allocation.billingCycleId != null) {
          final isInterest = allocation.allocationType == 'INTEREST';

          // 1. Update Interest values
          if (isInterest) {
            await txn.rawUpdate(
              'UPDATE billing_cycles SET interest_paid = interest_paid + ?, interest_pending = ROUND(MAX(0, interest_pending - ?), 2), updated_at = ? WHERE billing_cycle_id = ?',
              [
                allocation.amount,
                allocation.amount,
                DateTime.now().toIso8601String(),
                allocation.billingCycleId,
              ],
            );
          }

          // 2. Update Installment values (Total Payment reduces installment balance)
          await txn.rawUpdate(
            'UPDATE billing_cycles SET installment_paid = COALESCE(installment_paid, 0) + ?, installment_pending = ROUND(MAX(0, COALESCE(installment_pending, 0) - ?), 2), updated_at = ? WHERE billing_cycle_id = ?',
            [
              allocation.amount,
              allocation.amount,
              DateTime.now().toIso8601String(),
              allocation.billingCycleId,
            ],
          );

          // 3. Check for PAID status
          await txn.rawUpdate(
            '''
              UPDATE billing_cycles 
              SET status = ? 
              WHERE billing_cycle_id = ? 
                AND (
                  (installment_expected IS NOT NULL AND installment_pending <= 0.01)
                  OR 
                  (installment_expected IS NULL AND interest_pending <= 0.01)
                )
            ''',
            ['PAID', allocation.billingCycleId],
          );
        }
      }

      // 5. Update loan - DEDUCT Principal
      final principalAllocation = allocations
          .where((a) => a.allocationType == 'PRINCIPAL')
          .fold<double>(0, (sum, a) => sum + a.amount);

      if (principalAllocation > 0) {
        await txn.rawUpdate(
          'UPDATE loans SET principal_balance = principal_balance - ?, updated_at = ? WHERE loan_id = ?',
          [
            principalAllocation,
            DateTime.now().toIso8601String(),
            payment.loanId,
          ],
        );
      }

      // 6. FORCE CLOSE LOAN (Recovered/Cancelled)
      await txn.rawUpdate(
        'UPDATE loans SET status = ?, closed_at = ?, updated_at = ? WHERE loan_id = ?',
        [
          'CLOSED',
          DateTime.now().toIso8601String(),
          DateTime.now().toIso8601String(),
          payment.loanId,
        ],
      );

      // 7. FORCE CLOSE/ANNUL CYCLES
      // "Cancelar el prestamo sin considerar los intereses"
      // Also clear installment_pending so UI shows 0 pending
      await txn.rawUpdate(
        'UPDATE billing_cycles SET status = ?, interest_pending = 0, installment_pending = 0, closed_at = ?, updated_at = ? WHERE loan_id = ? AND status != ?',
        [
          'ANULLED',
          DateTime.now().toIso8601String(),
          DateTime.now().toIso8601String(),
          payment.loanId,
          'PAID',
        ],
      );

      // 8. RESTRICT CUSTOMER
      if (restrictCustomer) {
        await txn.rawUpdate(
          'UPDATE customers SET is_restricted = 1, restriction_reason = ?, updated_at = ? WHERE customer_id = ?',
          [
            restrictionReason ?? 'Restringido por recuperaciÃ³n de capital',
            DateTime.now().toIso8601String(),
            payment.customerId,
          ],
        );
      }

      return paymentWithNumber;
    });

    // Trigger backup if enabled
    await _checkAndTriggerBackup(await _databaseHelper.database);

    return result;
  }

  /// Helper to check and trigger auto-backup
  Future<void> _checkAndTriggerBackup(Database db) async {
    try {
      final settingsResult = await db.query(
        'app_settings',
        columns: ['backup_on_payment', 'backup_custom_name'],
        where: 'settings_id = ?',
        whereArgs: ['global'],
      );

      if (settingsResult.isNotEmpty) {
        final shouldBackup =
            (settingsResult.first['backup_on_payment'] as int? ?? 0) == 1;
        if (shouldBackup) {
          final customName =
              settingsResult.first['backup_custom_name'] as String?;
          // Run in background
          // ignore: unawaited_futures
          BackupService.instance.createBackup(customName: customName);
        }
      }
    } on Exception catch (_) {
      // Ignore backup errors
    }
  }
}
