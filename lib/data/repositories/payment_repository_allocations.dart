part of 'payment_repository.dart';

/// Payment insertion and allocation operations.
mixin PaymentRepositoryAllocations {
  DatabaseHelper get _databaseHelper;
  Future<void> _checkAndTriggerBackup(Database db);

  /// Insert payment with allocations (transaction)
  Future<Payment> insertPaymentWithAllocations(
    Payment payment,
    List<PaymentAllocation> allocations,
  ) async {
    final db = await _databaseHelper.database;

    final result = await db.transaction((txn) async {
      // 0. Idempotency Check - prevent duplicate payments
      final existingPayment = await txn.query(
        'payments',
        where: 'payload_hash = ? AND status = ?',
        whereArgs: [payment.payloadHash, 'VALID'],
        limit: 1,
      );
      if (existingPayment.isNotEmpty) {
        // Return existing payment instead of creating duplicate
        return Payment.fromMap(existingPayment.first);
      }

      // 1. Get next receipt number from settings
      final settingsResult = await txn.query(
        'app_settings',
        columns: ['receipt_next_number'],
        where: 'settings_id = ?',
        whereArgs: ['global'],
      );
      final nextNumber =
          settingsResult.first['receipt_next_number']?.toString() ?? '1';

      // 2. Assign to payment
      final paymentWithNumber = payment.copyWith(receiptNumber: nextNumber);

      // 3. Insert payment
      await txn.insert('payments', paymentWithNumber.toMap());

      // 4. Update settings (Increment)
      final newNextNumber = incrementStringCode(nextNumber);
      await txn.rawUpdate(
        'UPDATE app_settings SET receipt_next_number = ?, updated_at = ? WHERE settings_id = ?',
        [newNextNumber, DateTime.now().toIso8601String(), 'global'],
      );

      // Insert allocations
      for (final allocation in allocations) {
        await txn.insert('payment_allocations', allocation.toMap());
      }

      // Update loan principal balance if there's a principal allocation
      final principalAllocation = allocations.where(
        (a) => a.allocationType == 'PRINCIPAL',
      );
      if (principalAllocation.isNotEmpty) {
        final totalPrincipal = principalAllocation.fold<double>(
          0,
          (sum, a) => sum + a.amount,
        );
        await txn.rawUpdate(
          'UPDATE loans SET principal_balance = principal_balance - ?, updated_at = ? WHERE loan_id = ?',
          [totalPrincipal, DateTime.now().toIso8601String(), payment.loanId],
        );

        // Check if loan should be closed (principal_balance < 1)
        final loanResult = await txn.query(
          'loans',
          columns: ['principal_balance'],
          where: 'loan_id = ?',
          whereArgs: [payment.loanId],
        );
        if (loanResult.isNotEmpty) {
          final balance = (loanResult.first['principal_balance']! as num)
              .toDouble();
          if (balance < 1) {
            // Close the loan
            await txn.rawUpdate(
              'UPDATE loans SET status = ?, closed_at = ?, updated_at = ? WHERE loan_id = ?',
              [
                'CLOSED',
                DateTime.now().toIso8601String(),
                DateTime.now().toIso8601String(),
                payment.loanId,
              ],
            );
            // Also close any pending billing cycles for this loan
            // Set interest_pending = 0 and status = PAID for ALL non-paid cycles
            await txn.rawUpdate(
              'UPDATE billing_cycles SET status = ?, interest_pending = 0, updated_at = ? WHERE loan_id = ? AND status IN (?, ?, ?)',
              [
                'PAID',
                DateTime.now().toIso8601String(),
                payment.loanId,
                'PENDING',
                'PARTIAL',
                'OVERDUE',
              ],
            );
          }
        }
      }

      // Update billing cycle values (Interest AND Principal/Installment)
      for (final allocation in allocations.where(
        (a) => a.billingCycleId != null,
      )) {
        final isInterest = allocation.allocationType == 'INTEREST';

        // 1. Update Interest values (if applicable)
        if (isInterest) {
          await txn.rawUpdate(
            'UPDATE billing_cycles SET interest_paid = interest_paid + ?, interest_pending = interest_pending - ?, updated_at = ? WHERE billing_cycle_id = ?',
            [
              allocation.amount,
              allocation.amount,
              DateTime.now().toIso8601String(),
              allocation.billingCycleId,
            ],
          );
        }

        // 2. Update Installment values (For both Interest and Principal allocations)
        // installment_pending is reduced by ANY payment towards the cycle
        await txn.rawUpdate(
          'UPDATE billing_cycles SET installment_paid = COALESCE(installment_paid, 0) + ?, installment_pending = COALESCE(installment_pending, 0) - ?, updated_at = ? WHERE billing_cycle_id = ?',
          [
            allocation.amount,
            allocation.amount,
            DateTime.now().toIso8601String(),
            allocation.billingCycleId,
          ],
        );

        // 3. Check for PAID status
        // A cycle is PAID if EITHER:
        // - It's a Level Installment (installment_pending <= 0)
        // - It's a Legacy Interest-Only (interest_pending <= 0)
        // We check both for robustness.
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

      return paymentWithNumber;
    });

    // Trigger backup if enabled
    await _checkAndTriggerBackup(await _databaseHelper.database);

    return result;
  }
}
