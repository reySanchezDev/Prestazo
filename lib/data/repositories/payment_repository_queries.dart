part of 'payment_repository.dart';

/// Read-only payment queries.
mixin PaymentRepositoryQueries {
  DatabaseHelper get _databaseHelper;

  /// Get all payments
  Future<List<Payment>> getAllPayments() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'payments',
      where: 'status = ?',
      whereArgs: ['VALID'],
      orderBy: 'created_at DESC', // V25: payment_date -> created_at
    );
    return maps.map(Payment.fromMap).toList();
  }

  /// Get payment by ID
  Future<Payment?> getPaymentById(String paymentId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'payments',
      where: 'payment_id = ?',
      whereArgs: [paymentId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Payment.fromMap(maps.first);
  }

  /// Get payments by loan ID
  Future<List<Payment>> getPaymentsByLoanId(String loanId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'payments',
      where: 'loan_id = ? AND status = ?',
      whereArgs: [loanId, 'VALID'],
      orderBy: 'created_at DESC', // V25
    );
    return maps.map(Payment.fromMap).toList();
  }

  /// Get payments by customer ID
  Future<List<Payment>> getPaymentsByCustomerId(String customerId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'payments',
      where: 'customer_id = ? AND status = ?',
      whereArgs: [customerId, 'VALID'],
      orderBy: 'created_at DESC', // V25
    );
    return maps.map(Payment.fromMap).toList();
  }

  /// Get payments by date range
  Future<List<Payment>> getPaymentsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _databaseHelper.database;
    // Use rawQuery with date() for proper date comparison
    final maps = await db.rawQuery(
      '''
      SELECT * FROM payments 
      WHERE date(created_at) >= date(?) AND date(created_at) <= date(?) AND status = ?
      ORDER BY created_at DESC
      ''',
      [
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0],
        'VALID',
      ],
    );
    return maps.map(Payment.fromMap).toList();
  }

  /// Get today's payments
  Future<List<Payment>> getTodayPayments() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return getPaymentsByDateRange(startOfDay, endOfDay);
  }

  /// Get payments with customer and loan info
  Future<List<Map<String, dynamic>>> getPaymentsWithDetails({
    String? loanId,
    String? customerId,
    DateTime? fromDate,
    DateTime? toDate,
    int? limit,
  }) async {
    final db = await _databaseHelper.database;
    var query = '''
      SELECT 
        p.*,
        c.full_name as customer_name,
        c.alias as customer_alias,
        l.principal_original,
        l.principal_balance,
        l.currency_code,
        (SELECT COALESCE(SUM(amount_loan_minor), 0) / 100.0 FROM payment_allocations WHERE payment_id = p.payment_id AND allocation_type = 'INTEREST') as interest_paid,
        (SELECT COALESCE(SUM(amount_loan_minor), 0) / 100.0 FROM payment_allocations WHERE payment_id = p.payment_id AND allocation_type = 'MORA') as mora_paid,
        (SELECT COALESCE(SUM(amount_loan_minor), 0) / 100.0 FROM payment_allocations WHERE payment_id = p.payment_id AND allocation_type = 'PRINCIPAL') as principal_paid
      FROM payments p
      INNER JOIN customers c ON p.customer_id = c.customer_id
      INNER JOIN loans l ON p.loan_id = l.loan_id
      WHERE p.status = 'VALID'
    ''';

    final args = <dynamic>[];

    if (loanId != null) {
      query += ' AND p.loan_id = ?';
      args.add(loanId);
    }

    if (customerId != null) {
      query += ' AND p.customer_id = ?';
      args.add(customerId);
    }

    if (fromDate != null) {
      query += ' AND p.created_at >= ?';
      args.add(fromDate.toIso8601String());
    }

    if (toDate != null) {
      query += ' AND p.created_at <= ?';
      args.add(toDate.toIso8601String());
    }

    query += ' ORDER BY p.created_at DESC';

    if (limit != null) {
      query += ' LIMIT ?';
      args.add(limit);
    }

    return db.rawQuery(query, args);
  }

  /// Get all payments with customer info (for history screen)
  Future<List<Map<String, dynamic>>> getAllPaymentsWithCustomer() async {
    final db = await _databaseHelper.database;
    return db.rawQuery('''
      SELECT 
        p.*,
        c.full_name as customer_name,
        c.alias as customer_alias,
        l.currency_code as loan_currency_code,
        COALESCE((SELECT SUM(pa.amount_loan_minor) FROM payment_allocations pa WHERE pa.payment_id = p.payment_id AND allocation_type = 'INTEREST'), 0) / 100.0 as interest_paid,
        COALESCE((SELECT SUM(pa.amount_loan_minor) FROM payment_allocations pa WHERE pa.payment_id = p.payment_id AND allocation_type = 'PRINCIPAL'), 0) / 100.0 as principal_paid
      FROM payments p
      INNER JOIN customers c ON p.customer_id = c.customer_id
      INNER JOIN loans l ON p.loan_id = l.loan_id
      WHERE p.status = 'VALID'
      ORDER BY p.created_at DESC
      LIMIT 100
    ''');
  }
}
