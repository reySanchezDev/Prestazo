part of 'loan_repository.dart';

// The mixin is a private implementation detail of LoanRepository.

/// Statistics and restriction queries for [LoanRepository].
mixin LoanRepositoryStatistics {
  DatabaseHelper get _databaseHelper;

  /// Returns active loans used by collection and reporting features.
  Future<List<Loan>> getActiveLoans();

  /// Get loan count.
  Future<int> getLoanCount({String? status}) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      status != null
          ? 'SELECT COUNT(*) as count FROM loans WHERE status = ?'
          : 'SELECT COUNT(*) as count FROM loans',
      status != null ? [status] : null,
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Get count of loans with overdue cycles.
  Future<int> getOverdueLoanCount() async {
    final db = await _databaseHelper.database;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var moratoriumDays = 0;
    final settingsResult = await db.query(
      'app_settings',
      columns: ['moratorium_days'],
      where: 'settings_id = ?',
      whereArgs: ['global'],
    );
    if (settingsResult.isNotEmpty) {
      moratoriumDays = (settingsResult.first['moratorium_days'] as int?) ?? 0;
    }
    final cutoffDate = today.subtract(Duration(days: moratoriumDays));
    final cutoffDateStr = cutoffDate.toIso8601String().split('T')[0];
    final result = await db.rawQuery(
      '''
      SELECT COUNT(DISTINCT l.loan_id) as count
      FROM loans l
      INNER JOIN billing_cycles bc ON l.loan_id = bc.loan_id
      WHERE l.status IN ('${AppStatus.loanActive}', '${AppStatus.loanOverdue}')
        AND (
          (bc.due_date <= ? AND bc.status IN ('${AppStatus.cyclePending}', '${AppStatus.cyclePartial}'))
          OR bc.status = '${AppStatus.cycleOverdue}'
        )
    ''',
      [cutoffDateStr],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Get total principal balance for active loans.
  Future<double> getTotalPrincipalBalance() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(principal_balance) as total FROM loans WHERE status = ?',
      [AppStatus.loanActive],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get total principal grouped by currency.
  Future<Map<String, double>> getTotalPrincipalBalanceByCurrency() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT currency_code, SUM(principal_balance) as total FROM loans WHERE status = ? GROUP BY currency_code',
      [AppStatus.loanActive],
    );
    return _toCurrencyTotals(result);
  }

  /// Get total principal normalized to the base currency.
  Future<double> getTotalNormalizedPrincipalBalance(String baseCurrency) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      '''
      SELECT SUM(CASE WHEN currency_code = ? THEN principal_balance
      ELSE principal_balance * COALESCE(applied_exchange_rate, 1) END) as total
      FROM loans WHERE status = ?
      ''',
      [baseCurrency, AppStatus.loanActive],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get total original principal for active loans.
  Future<double> getTotalOriginalPrincipal() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(principal_original) as total FROM loans WHERE status = ?',
      [AppStatus.loanActive],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get total original principal grouped by currency.
  Future<Map<String, double>> getTotalOriginalPrincipalByCurrency() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT currency_code, SUM(principal_original) as total FROM loans WHERE status = ? GROUP BY currency_code',
      [AppStatus.loanActive],
    );
    return _toCurrencyTotals(result);
  }

  /// Check whether a loan has valid payments.
  Future<bool> hasPayments(String loanId) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM payments WHERE loan_id = ? AND status = ?',
      [loanId, AppStatus.paymentValid],
    );
    return (Sqflite.firstIntValue(result) ?? 0) > 0;
  }

  /// Get projected monthly earnings.
  Future<double> getProjectedMonthlyEarnings() async {
    final activeLoans = await getActiveLoans();
    return activeLoans.fold<double>(
      0,
      (total, loan) =>
          total + loan.principalBalance * (loan.monthlyInterestRate / 100),
    );
  }

  /// Get projected monthly earnings grouped by currency.
  Future<Map<String, double>> getProjectedMonthlyEarningsByCurrency() async {
    final totals = <String, double>{};
    for (final loan in await getActiveLoans()) {
      final amount = loan.principalBalance * (loan.monthlyInterestRate / 100);
      totals[loan.currencyCode] = (totals[loan.currencyCode] ?? 0) + amount;
    }
    return totals;
  }

  /// Check whether a customer is restricted.
  Future<Map<String, dynamic>?> checkCustomerRestriction(
    String customerId,
  ) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'customers',
      columns: ['is_restricted', 'restriction_reason'],
      where: 'customer_id = ?',
      whereArgs: [customerId],
    );
    if (results.isEmpty || (results.first['is_restricted'] as int?) != 1) {
      return null;
    }
    return {
      'is_restricted': true,
      'reason': results.first['restriction_reason'] as String?,
    };
  }

  Map<String, double> _toCurrencyTotals(List<Map<String, Object?>> rows) {
    final totals = <String, double>{};
    for (final row in rows) {
      final currency = row['currency_code'] as String? ?? 'NIO';
      totals[currency] = (row['total'] as num?)?.toDouble() ?? 0.0;
    }
    return totals;
  }
}
