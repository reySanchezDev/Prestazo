import 'package:prestamos_app/core/constants/app_status.dart';
import 'package:prestamos_app/core/utils/string_utils.dart';
import 'package:prestamos_app/data/database/database_helper.dart';
import 'package:prestamos_app/data/models/loan.dart';
import 'package:prestamos_app/services/backup_service.dart';
import 'package:sqflite/sqflite.dart';

part 'loan_repository_statistics.dart';

/// Repository for Loan CRUD operations
class LoanRepository with LoanRepositoryStatistics {
  /// Crea un [LoanRepository] con el [DatabaseHelper] proporcionado.
  LoanRepository({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper();
  @override
  final DatabaseHelper _databaseHelper;

  /// Get all loans
  Future<List<Loan>> getAllLoans() async {
    final db = await _databaseHelper.database;
    final maps = await db.query('loans', orderBy: 'created_at DESC');
    return maps.map(Loan.fromMap).toList();
  }

  /// Get active loans only
  @override
  Future<List<Loan>> getActiveLoans() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'loans',
      where: 'status = ?',
      whereArgs: [AppStatus.loanActive],
      orderBy: 'disbursement_date DESC',
    );
    return maps.map(Loan.fromMap).toList();
  }

  /// Get loan by ID
  Future<Loan?> getLoanById(String loanId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'loans',
      where: 'loan_id = ?',
      whereArgs: [loanId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Loan.fromMap(maps.first);
  }

  /// Get loans by customer ID
  Future<List<Loan>> getLoansByCustomerId(String customerId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'loans',
      where: 'customer_id = ?',
      whereArgs: [customerId],
      orderBy: 'created_at DESC',
    );
    return maps.map(Loan.fromMap).toList();
  }

  /// Get active loans by customer ID
  Future<List<Loan>> getActiveLoansByCustomerId(String customerId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'loans',
      where: 'customer_id = ? AND status = ?',
      whereArgs: [customerId, AppStatus.loanActive],
      orderBy: 'disbursement_date DESC',
    );
    return maps.map(Loan.fromMap).toList();
  }

  /// Get loans with customer info (JOIN query)
  Future<List<Map<String, dynamic>>> getLoansWithCustomer({
    String? status,
    int? limit,
    int? offset,
  }) async {
    final db = await _databaseHelper.database;
    var query = '''
      SELECT 
        l.*,
        c.full_name as customer_name,
        c.alias as customer_alias,
        c.phone as customer_phone,
        c.billing_frequency as customer_frequency
      FROM loans l
      INNER JOIN customers c ON l.customer_id = c.customer_id
    ''';

    final args = <dynamic>[];
    if (status != null) {
      query += ' WHERE l.status = ?';
      args.add(status);
    }

    query += ' ORDER BY l.disbursement_date DESC';

    if (limit != null) {
      query += ' LIMIT ?';
      args.add(limit);
      if (offset != null) {
        query += ' OFFSET ?';
        args.add(offset);
      }
    }

    return db.rawQuery(query, args);
  }

  /// Get consolidated active loans with customer info
  Future<List<Map<String, dynamic>>> getConsolidatedActiveLoans() async {
    final db = await _databaseHelper.database;
    // Includes ACTIVE and IN_MORA (Overdue)
    // Assuming 'ACTIVE' covers both in typical status flow, or we explicitly include Overdue
    // Based on user request "vigentes"
    return db.rawQuery('''
      SELECT 
        l.*,
        c.full_name as customer_name,
        c.dni as customer_dni,
        c.phone as customer_phone,
        c.address as customer_address
      FROM loans l
      INNER JOIN customers c ON l.customer_id = c.customer_id
      WHERE l.status IN ('ACTIVE', 'OVERDUE', 'IN_MORA') 
      ORDER BY l.disbursement_date ASC
    ''');
  }

  /// Insert new loan (auto-assigns loan number and policy snapshot)
  Future<Loan> insertLoan(Loan loan) async {
    final db = await _databaseHelper.database;
    Loan? resultLoan;

    await db.transaction((txn) async {
      // 1. Get next loan number
      final settingsResult = await txn.query(
        'app_settings',
        columns: ['loan_next_number'],
        where: 'settings_id = ?',
        whereArgs: ['global'],
      );
      final nextNumber =
          settingsResult.first['loan_next_number']?.toString() ?? '1';

      // 2. Get active financial policy for snapshot (V32)
      final policyResult = await txn.query(
        'business_financial_policies',
        where: 'is_active = ?',
        whereArgs: [1],
        limit: 1,
      );

      // Apply policy snapshot only if fields are not already set on loan
      var loanWithPolicy = loan;
      if (policyResult.isNotEmpty && loan.loanDaysPerMonth == null) {
        final p = policyResult.first;
        loanWithPolicy = loan.copyWith(
          loanDayCountConvention: p['day_count_convention'] as String?,
          loanDaysPerMonth: p['days_per_month'] as int?,
          loanDaysPerYear: p['days_per_year'] as int?,
          loanProrationRule: p['proration_rule'] as String?,
          loanRoundingDecimals: p['rounding_decimals'] as int?,
          loanRoundingMode: p['rounding_mode'] as String?,
        );
      }

      // 3. Assign number to loan
      final loanWithNumber = loanWithPolicy.copyWith(loanNumber: nextNumber);

      // 4. Insert loan
      await txn.insert(
        'loans',
        loanWithNumber.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // 5. Increment setting
      final newNextNumber = incrementStringCode(nextNumber);
      await txn.rawUpdate(
        'UPDATE app_settings SET loan_next_number = ?, updated_at = ? WHERE settings_id = ?',
        [newNextNumber, DateTime.now().toIso8601String(), 'global'],
      );

      resultLoan = loanWithNumber;
    });

    // Trigger backup if enabled
    await _checkAndTriggerBackup(await _databaseHelper.database);

    return resultLoan!;
  }

  /// Helper to check and trigger auto-backup
  Future<void> _checkAndTriggerBackup(Database db) async {
    try {
      final settingsResult = await db.query(
        'app_settings',
        columns: ['backup_on_loan_creation', 'backup_custom_name'],
        where: 'settings_id = ?',
        whereArgs: ['global'],
      );

      if (settingsResult.isNotEmpty) {
        final shouldBackup =
            (settingsResult.first['backup_on_loan_creation'] as int? ?? 0) == 1;
        if (shouldBackup) {
          final customName =
              settingsResult.first['backup_custom_name'] as String?;
          // Run in background, don't await
          // ignore: unawaited_futures
          BackupService.instance.createBackup(customName: customName);
        }
      }
    } on Exception catch (_) {
      // Ignore backup errors to not affect loan creation flow
    }
  }

  /// Get the current maximum loan number
  Future<String?> getMaxLoanNumber() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT MAX(loan_number) as max_number FROM loans',
    );
    return result.first['max_number']?.toString();
  }

  /// Update existing loan
  Future<int> updateLoan(Loan loan) async {
    final db = await _databaseHelper.database;
    return db.update(
      'loans',
      loan.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'loan_id = ?',
      whereArgs: [loan.loanId],
    );
  }

  /// Update principal balance
  Future<int> updatePrincipalBalance(String loanId, double newBalance) async {
    final db = await _databaseHelper.database;
    return db.update(
      'loans',
      {
        'principal_balance': newBalance,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'loan_id = ?',
      whereArgs: [loanId],
    );
  }

  /// Close loan (mark as PAID_OFF or CANCELLED)
  Future<int> closeLoan(String loanId, String closeStatus) async {
    final db = await _databaseHelper.database;
    return db.update(
      'loans',
      {
        'status': closeStatus,
        'closed_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'loan_id = ?',
      whereArgs: [loanId],
    );
  }

  /// Delete loan (use with caution)
  Future<int> deleteLoan(String loanId) async {
    final db = await _databaseHelper.database;
    return db.delete('loans', where: 'loan_id = ?', whereArgs: [loanId]);
  }
}
