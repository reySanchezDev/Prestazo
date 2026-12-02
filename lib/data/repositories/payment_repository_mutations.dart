part of 'payment_repository.dart';

/// Payment update and void operations.
mixin PaymentRepositoryMutations {
  DatabaseHelper get _databaseHelper;
  Future<void> _checkAndTriggerBackup(Database db);

  /// Insert simple payment (no allocations)
  Future<Payment> insertPayment(Payment payment) async {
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

      // 2. Assign to payment
      final paymentWithNumber = payment.copyWith(receiptNumber: nextNumber);

      // 3. Insert
      await txn.insert(
        'payments',
        paymentWithNumber.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // 4. Increment setting
      final newNextNumber = incrementStringCode(nextNumber);
      await txn.rawUpdate(
        'UPDATE app_settings SET receipt_next_number = ?, updated_at = ? WHERE settings_id = ?',
        [newNextNumber, DateTime.now().toIso8601String(), 'global'],
      );

      return paymentWithNumber;
    });

    // Trigger backup if enabled
    await _checkAndTriggerBackup(await _databaseHelper.database);

    return result;
  }

  /// Void payment with deep reversal logic
  /// Reverses allocations and creates credit ledger entry
  Future<int> voidPayment(String paymentId, String reason) async {
    final db = await _databaseHelper.database;

    return db.transaction((txn) async {
      // 1. Get the payment details
      final paymentResult = await txn.query(
        'payments',
        where: 'payment_id = ?',
        whereArgs: [paymentId],
        limit: 1,
      );
      if (paymentResult.isEmpty) return 0;

      final payment = Payment.fromMap(paymentResult.first);
      if (payment.status == 'VOIDED') return 0; // Already voided

      // 2. Get loan info to find customer
      final loanResult = await txn.query(
        'loans',
        columns: ['customer_id', 'principal_balance'],
        where: 'loan_id = ?',
        whereArgs: [payment.loanId],
        limit: 1,
      );
      final customerId = loanResult.isNotEmpty
          ? loanResult.first['customer_id']! as String
          : '';

      // 3. Get allocations to reverse
      final allocations = await txn.query(
        'payment_allocations',
        where: 'payment_id = ?',
        whereArgs: [paymentId],
      );

      // 4. Reverse principal allocations (add back to loan balance)
      var principalReversed = 0;
      for (final alloc in allocations) {
        if (alloc['allocation_type'] == 'PRINCIPAL') {
          final amount = alloc['amount_loan_minor']! as int;
          principalReversed += amount;
        }
      }

      if (principalReversed > 0) {
        await txn.rawUpdate(
          'UPDATE loans SET principal_balance = principal_balance + ?, updated_at = ? WHERE loan_id = ?',
          [
            principalReversed / 100.0,
            DateTime.now().toIso8601String(),
            payment.loanId,
          ],
        );
      }

      // 5. Reverse interest allocations (add back to billing cycles)
      for (final alloc in allocations) {
        if (alloc['allocation_type'] == 'INTEREST' &&
            alloc['billing_cycle_id'] != null) {
          final amount = alloc['amount_loan_minor']! as int;
          await txn.rawUpdate(
            'UPDATE billing_cycles SET interest_paid = interest_paid - ?, interest_pending = interest_pending + ?, status = ?, updated_at = ? WHERE billing_cycle_id = ?',
            [
              amount / 100.0,
              amount / 100.0,
              'PENDING',
              DateTime.now().toIso8601String(),
              alloc['billing_cycle_id'],
            ],
          );
        }
      }

      // 6. Create credit ledger entry for void reversal
      if (customerId.isNotEmpty) {
        final ledgerEntry = ClientCreditLedger(
          entryId: const Uuid().v4(),
          customerId: customerId,
          referencePaymentId: paymentId,
          transactionType: 'VOID_REVERSAL',
          amountMinor: -payment.amountLoanMinor, // Negative = debit
          createdAt: DateTime.now(),
        );
        await txn.insert('client_credits_ledger', ledgerEntry.toMap());
      }

      // 7. Mark payment as voided
      final updateCount = await txn.update(
        'payments',
        {
          'status': 'VOIDED',
          'void_reason_key': reason,
          'voided_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'payment_id = ?',
        whereArgs: [paymentId],
      );

      return updateCount;
    });
  }

  /// Update exchange profit
  Future<int> updateExchangeProfit(String paymentId, double profit) async {
    final db = await _databaseHelper.database;
    return db.update(
      'payments',
      {
        'exchange_profit': profit,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'payment_id = ?',
      whereArgs: [paymentId],
    );
  }

  /// Get next receipt number
  Future<String> getNextReceiptNumber() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT receipt_next_number FROM app_settings WHERE settings_id = ?',
      ['global'],
    );
    return result.first['receipt_next_number']?.toString() ?? '1';
  }
}
