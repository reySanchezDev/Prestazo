part of 'database_helper.dart';

mixin _DatabaseInterestRepair on DatabaseHelperBase {
  @override
  Future<int> fixInterestCalculations({Database? db}) async {
    final activeDb = db ?? await database;
    var fixedCount = 0;

    final cycles = await activeDb.rawQuery('''
      SELECT bc.billing_cycle_id, bc.interest_expected, bc.interest_paid, bc.interest_pending,
             l.principal_balance, l.monthly_interest_rate, c.billing_frequency
      FROM billing_cycles bc
      INNER JOIN loans l ON bc.loan_id = l.loan_id
      INNER JOIN customers c ON l.customer_id = c.customer_id
      WHERE bc.status IN ('${AppStatus.cyclePending}', '${AppStatus.cyclePartial}')
    ''');

    for (final cycle in cycles) {
      final billingCycleId = cycle['billing_cycle_id']! as String;
      final currentExpected = (cycle['interest_expected']! as num).toDouble();
      final interestPaid = (cycle['interest_paid']! as num).toDouble();
      final principalBalance = (cycle['principal_balance']! as num).toDouble();
      final monthlyRate = (cycle['monthly_interest_rate']! as num).toDouble();
      final frequency = cycle['billing_frequency']! as String;

      // Calculate correct interest (rate as decimal)
      double correctInterest;
      if (frequency == 'BIWEEKLY') {
        correctInterest = principalBalance * (monthlyRate / 2 / 100);
      } else {
        correctInterest = principalBalance * (monthlyRate / 100);
      }
      correctInterest = (correctInterest * 100).round() / 100;

      // Only update if current value seems to be 100x too high
      if (currentExpected > correctInterest * 50 && correctInterest > 0) {
        final correctPending = (correctInterest - interestPaid).clamp(
          0.0,
          correctInterest,
        );

        await activeDb.update(
          'billing_cycles',
          {
            'interest_expected': correctInterest,
            'interest_pending': correctPending,
            'updated_at': DateTime.now().toIso8601String(),
          },
          where: 'billing_cycle_id = ?',
          whereArgs: [billingCycleId],
        );
        fixedCount++;
      }
    }

    return fixedCount;
  }

  /// Upgrade a restored database to ensure it has all latest columns
  /// This is called after restoring from a backup to add any missing columns
  /// Opens the database directly without using the cached connection
}
