part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk23 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk23(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v28 to v29: Payment Plans feature
    if (oldVersion < 29) {
      debugPrint('Running V29 migration: Payment Plans');

      // Create payment_plans table
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS payment_plans (
            plan_id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            payment_frequency_id TEXT NOT NULL,
            payment_frequency_days INTEGER NOT NULL,
            term_value INTEGER NOT NULL DEFAULT 0,
            term_unit TEXT NOT NULL DEFAULT 'Months',
            installments_total INTEGER NOT NULL,
            monthly_interest_rate REAL NOT NULL,
            currency_code TEXT NOT NULL DEFAULT 'NIO',
            allow_currency_change INTEGER NOT NULL DEFAULT 0,
            min_amount REAL,
            max_amount REAL,
            distribute_capital_and_interest INTEGER NOT NULL DEFAULT 0,
            period_starts_on_disbursement INTEGER NOT NULL DEFAULT 1,
            applicable_category_ids TEXT,
            is_active INTEGER NOT NULL DEFAULT 1,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (payment_frequency_id) REFERENCES payment_frequencies(id)
          )
        ''');
      } on Exception catch (e) {
        debugPrint('Error creating payment_plans table: $e');
      }

      // Add plan snapshot columns to loans table
      final loanPlanColumns = [
        {'name': 'plan_id', 'def': 'TEXT'},
        {'name': 'plan_installments_total', 'def': 'INTEGER'},
        {'name': 'distribute_capital_and_interest', 'def': 'INTEGER DEFAULT 0'},
        {'name': 'end_date_calculated', 'def': 'TEXT'},
      ];

      for (final col in loanPlanColumns) {
        try {
          final result = await db.rawQuery(
            "SELECT COUNT(*) as cnt FROM pragma_table_info('loans') WHERE name='${col['name']}'",
          );
          final hasColumn = (result.first['cnt']! as int) > 0;
          if (!hasColumn) {
            await db.execute(
              'ALTER TABLE loans ADD COLUMN ${col['name']} ${col['def']}',
            );
          }
        } on Exception catch (e) {
          debugPrint('Error adding ${col['name']} to loans: $e');
        }
      }

      // Add installment columns to billing_cycles table
      final cycleInstallmentColumns = [
        {'name': 'installment_expected', 'def': 'REAL'},
        {'name': 'installment_paid', 'def': 'REAL DEFAULT 0'},
        {'name': 'installment_pending', 'def': 'REAL'},
        {'name': 'principal_portion', 'def': 'REAL'},
      ];

      for (final col in cycleInstallmentColumns) {
        try {
          final result = await db.rawQuery(
            "SELECT COUNT(*) as cnt FROM pragma_table_info('billing_cycles') WHERE name='${col['name']}'",
          );
          final hasColumn = (result.first['cnt']! as int) > 0;
          if (!hasColumn) {
            await db.execute(
              'ALTER TABLE billing_cycles ADD COLUMN ${col['name']} ${col['def']}',
            );
          }
        } on Exception catch (e) {
          debugPrint('Error adding ${col['name']} to billing_cycles: $e');
        }
      }
    }
  }
}
