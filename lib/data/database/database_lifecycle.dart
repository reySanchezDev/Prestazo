part of 'database_helper.dart';

mixin _DatabaseLifecycle on DatabaseHelperBase {
  Future<void> close() async {
    if (DatabaseHelperBase._database != null) {
      if (DatabaseHelperBase._database!.isOpen) {
        await DatabaseHelperBase._database!.close();
      }
      DatabaseHelperBase._database = null;
    }
  }

  /// Force reset database connection after restore
  /// This ensures the next database access will reinitialize and run onOpen
  Future<void> forceReset() async {
    debugPrint('=== FORCE RESET DATABASE CONNECTION ===');
    try {
      if (DatabaseHelperBase._database != null) {
        if (DatabaseHelperBase._database!.isOpen) {
          await DatabaseHelperBase._database!.close();
        }
      }
    } on Exception catch (e) {
      debugPrint('Error closing database during reset: $e');
    }
    DatabaseHelperBase._database = null;
    maintenanceMode = false;
    debugPrint('Database connection reset, will reinitialize on next access');
  }

  /// Force WAL checkpoint to merge data into the main file
  Future<void> checkpoint() async {
    try {
      final db = await database;
      await db.rawQuery('PRAGMA wal_checkpoint(FULL)');
    } on Exception catch (e) {
      debugPrint('Error checkpointing WAL: $e');
    }
  }

  /// Get database path (for backup)
  /// CRITICAL: Must match exactly where the database is actually stored
  @override
  Future<String> getDatabasePath() async {
    // On Android/iOS, sqflite by default stores databases in getDatabasesPath()
    // NOT in getApplicationSupportDirectory()
    // We must use the same path that openDatabase uses by default
    if (io.Platform.isAndroid || io.Platform.isIOS) {
      // Use sqflite's getDatabasesPath() which is the default location
      final databasesPath = await getDatabasesPath();
      return join(databasesPath, AppConstants.databaseName);
    }

    // Desktop platforms (Windows, Linux, macOS) - use ApplicationSupportDirectory
    final documentsDirectory = await getApplicationSupportDirectory();
    return join(documentsDirectory.path, AppConstants.databaseName);
  }

  /// Delete all data (for testing)
  Future<void> deleteAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('audit_logs');
      await txn.delete('loan_events');
      await txn.delete('payment_allocations');
      await txn.delete('payments');
      await txn.delete('billing_cycles');
      await txn.delete('loans');
      await txn.delete('customers');
      // Delete settings to reset consecutive numbers
      await txn.delete('app_settings');
      // Re-insert defaults to prevent UI breakage
      await txn.insert('app_settings', AppSettings.defaults().toMap());
    });
  }

  /// Delete only payments and reset loans/cycles status
  Future<void> deletePaymentsOnly() async {
    final db = await database;
    await db.transaction((txn) async {
      // 1. Delete payment related data
      await txn.delete('payment_allocations');
      await txn.delete('payments');
      await txn.delete('loan_events'); // Events often relate to payments
      await txn.delete('audit_logs');

      // 2. Reset Billing Cycles
      // - interest_paid -> 0
      // - interest_pending -> interest_expected
      // - closed_at -> NULL
      // - status -> OVERDUE if older than today, else PENDING
      await txn.rawUpdate(
        '''
        UPDATE billing_cycles 
        SET interest_paid = 0,
            interest_pending = interest_expected,
            installment_paid = 0,
            installment_pending = installment_expected,
            closed_at = NULL,
            status = CASE 
              WHEN due_date < date('now') THEN '${AppStatus.cycleOverdue}'
              ELSE '${AppStatus.cyclePending}'
            END,
            updated_at = ?
      ''',
        [DateTime.now().toIso8601String()],
      );

      // 3. Reset Loans
      // - principal_balance -> principal_original
      // - closed_at -> NULL
      // - status -> IN_MORA if any overdue cycle exists, else ACTIVE
      await txn.rawUpdate(
        '''
        UPDATE loans
        SET principal_balance = principal_original,
            closed_at = NULL,
            status = CASE 
              WHEN EXISTS (
                SELECT 1 FROM billing_cycles bc 
                WHERE bc.loan_id = loans.loan_id 
                AND bc.status = '${AppStatus.cycleOverdue}'
              ) THEN '${AppStatus.loanOverdue}'
              ELSE '${AppStatus.loanActive}'
            END,
            updated_at = ?
      ''',
        [DateTime.now().toIso8601String()],
      );
    });
  }

  /// Delete loans and all related data (cycles, payments)
  Future<void> deleteLoansAndRelated() async {
    final db = await database;
    await db.transaction((txn) async {
      // Delete children first
      await txn.delete('payment_allocations');
      await txn.delete('payments');
      await txn.delete('billing_cycles');
      await txn.delete('loan_events');
      await txn.delete('audit_logs');
      await txn.delete('loans');
    });
  }

  /// Delete customers and all related data
  Future<void> deleteCustomersAndRelated() async {
    final db = await database;
    // Check for active loans effectively handled by "delete related" logic
    // but user requirement says: "if at least 1 customer has active loans, then cannot, but indicate..."
    // This check should ideally happen in UI or repository before calling this.
    // But if we force delete "Customers", we must delete loans too due to FKs.
    // So this method effectively wipes everything except settings.

    await db.transaction((txn) async {
      await txn.delete('payment_allocations');
      await txn.delete('payments');
      await txn.delete('billing_cycles');
      await txn.delete('loan_events');
      await txn.delete('audit_logs');
      await txn.delete('loans');
      await txn.delete('customers');
    });
  }

  /// Verifica si existe al menos un prÃ©stamo activo o en mora en el sistema.
  Future<bool> hasActiveLoans() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        "SELECT COUNT(*) FROM loans WHERE status = '${AppStatus.loanActive}' OR status = '${AppStatus.loanOverdue}'",
      ),
    );
    return (count ?? 0) > 0;
  }
}
