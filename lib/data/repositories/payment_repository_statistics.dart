part of 'payment_repository.dart';

/// Payment allocation and reporting statistics.
mixin PaymentRepositoryStatistics {
  DatabaseHelper get _databaseHelper;

  /// Get payment allocations
  Future<List<PaymentAllocation>> getPaymentAllocations(
    String paymentId,
  ) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'payment_allocations',
      where: 'payment_id = ?',
      whereArgs: [paymentId],
    );
    return maps.map(PaymentAllocation.fromMap).toList();
  }

  /// Get all allocations for a specific loan (for statement report)
  /// V25: payment_allocations no longer has loan_id, must JOIN through payments
  Future<List<PaymentAllocation>> getAllAllocationsForLoan(
    String loanId,
  ) async {
    final db = await _databaseHelper.database;
    final maps = await db.rawQuery(
      '''
      SELECT pa.*
      FROM payment_allocations pa
      INNER JOIN payments p ON pa.payment_id = p.payment_id
      WHERE p.loan_id = ? AND p.status = 'VALID'
      ORDER BY pa.created_at ASC
    ''',
      [loanId],
    );
    return maps.map(PaymentAllocation.fromMap).toList();
  }

  /// Get total collected today
  /// Returns the sum of amounts applied to loans (in loan currency)
  /// This excludes any unapplied FX differential
  Future<double> getTotalCollectedToday() async {
    final db = await _databaseHelper.database;
    final today = DateTime.now().toIso8601String().split('T')[0];
    final result = await db.rawQuery(
      '''
      SELECT SUM(amount_loan_minor - COALESCE(unapplied_minor, 0)) / 100.0 as total 
      FROM payments 
      WHERE date(created_at) = date(?) AND status = ?
      ''',
      [today, 'VALID'],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get total collected today grouped by currency (loan currency)
  /// Returns amounts applied to loans, excluding FX differential
  Future<Map<String, double>> getTotalCollectedTodayByCurrency() async {
    final db = await _databaseHelper.database;
    final today = DateTime.now().toIso8601String().split('T')[0];
    final result = await db.rawQuery(
      '''
      SELECT p.loan_currency, 
             COALESCE(SUM(p.amount_loan_minor - COALESCE(p.unapplied_minor, 0)), 0) / 100.0 as total
      FROM payments p
      WHERE date(p.created_at) = date(?) AND p.status = 'VALID'
      GROUP BY p.loan_currency
    ''',
      [today],
    );

    final totals = <String, double>{};
    for (final row in result) {
      final currency = row['loan_currency'] as String? ?? 'NIO';
      final total = (row['total'] as num?)?.toDouble() ?? 0.0;
      totals[currency] = total;
    }
    return totals;
  }

  /// Get capital (principal) recovered today
  Future<double> getCapitalRecoveredToday() async {
    final db = await _databaseHelper.database;
    final today = DateTime.now().toIso8601String().split('T')[0];
    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(pa.amount_loan_minor), 0) / 100.0 as total
      FROM payment_allocations pa
      INNER JOIN payments p ON pa.payment_id = p.payment_id
      WHERE date(p.created_at) = date(?) AND p.status = 'VALID' AND pa.allocation_type = 'PRINCIPAL'
    ''',
      [today],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get capital recovered today grouped by currency
  Future<Map<String, double>> getCapitalRecoveredTodayByCurrency() async {
    final db = await _databaseHelper.database;
    final today = DateTime.now().toIso8601String().split('T')[0];
    final result = await db.rawQuery(
      '''
      SELECT l.currency_code, COALESCE(SUM(pa.amount_loan_minor), 0) / 100.0 as total
      FROM payment_allocations pa
      INNER JOIN payments p ON pa.payment_id = p.payment_id
      INNER JOIN loans l ON p.loan_id = l.loan_id
      WHERE date(p.created_at) = date(?) AND p.status = 'VALID' AND pa.allocation_type = 'PRINCIPAL'
      GROUP BY l.currency_code
    ''',
      [today],
    );

    final totals = <String, double>{};
    for (final row in result) {
      final currency = row['currency_code'] as String? ?? 'NIO';
      final total = (row['total'] as num?)?.toDouble() ?? 0.0;
      totals[currency] = total;
    }
    return totals;
  }

  /// Get total collected in date range
  Future<double> getTotalCollectedInRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(amount_payment_minor) / 100.0 as total FROM payments WHERE date(created_at) >= date(?) AND date(created_at) <= date(?) AND status = ?',
      [
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0],
        'VALID',
      ],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get payment count
  Future<int> getPaymentCount({String? status}) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      status != null
          ? 'SELECT COUNT(*) as count FROM payments WHERE status = ?'
          : 'SELECT COUNT(*) as count FROM payments',
      status != null ? [status] : null,
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Get realized earnings (Interest + Fees) in date range
  Future<double> getRealizedEarnings({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final db = await _databaseHelper.database;
    // Use date() function to compare only date parts, ignoring time
    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(pa.amount_loan_minor), 0) / 100.0 as total
      FROM payment_allocations pa
      INNER JOIN payments p ON pa.payment_id = p.payment_id
      WHERE p.created_at >= ? AND p.created_at <= ? 
        AND p.status = 'VALID' 
        AND pa.allocation_type IN ('INTEREST', 'MORA', 'FEES')
    ''',
      [startDate.toIso8601String(), endDate.toIso8601String()],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get realized earnings (Interest + Fees) in date range grouped by currency
  Future<Map<String, double>> getRealizedEarningsByCurrency({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      '''
      SELECT l.currency_code, COALESCE(SUM(pa.amount_loan_minor), 0) / 100.0 as total
      FROM payment_allocations pa
      INNER JOIN payments p ON pa.payment_id = p.payment_id
      INNER JOIN loans l ON p.loan_id = l.loan_id
      WHERE p.created_at >= ? AND p.created_at <= ? 
        AND p.status = 'VALID' 
        AND pa.allocation_type IN ('INTEREST', 'MORA', 'FEES')
      GROUP BY l.currency_code
    ''',
      [startDate.toIso8601String(), endDate.toIso8601String()],
    );

    final totals = <String, double>{};
    for (final row in result) {
      final currency = row['currency_code'] as String? ?? 'NIO';
      final total = (row['total'] as num?)?.toDouble() ?? 0.0;
      totals[currency] = total;
    }
    return totals;
  }

  /// Get max receipt number
  Future<String?> getMaxReceiptNumber() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT MAX(receipt_number) as max_number FROM payments',
    );
    return result.first['max_number']?.toString();
  }
}
