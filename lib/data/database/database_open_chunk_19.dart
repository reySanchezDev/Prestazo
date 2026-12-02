part of 'database_helper.dart';

mixin _DatabaseOpenChunk19 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk19(Database db) async {
    // This recreates the table with correct schema if it has the old schema
    try {
      // Check if payment_plans table exists
      final tableCheck = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='payment_plans'",
      );
      if (tableCheck.isNotEmpty) {
        // Check if min_amount has NOT NULL constraint by trying to insert NULL
        // If it fails, we need to recreate the table
        try {
          // Create a temporary record to test NULL insertion
          await db.rawInsert('''
            INSERT INTO payment_plans (
              plan_id, name, payment_frequency_id, payment_frequency_days,
              term_value, term_unit, installments_total, monthly_interest_rate,
              currency_code, allow_currency_change, min_amount, max_amount,
              distribute_capital_and_interest, period_starts_on_disbursement,
              applicable_category_ids, is_active, created_at, updated_at
            ) VALUES (
              '__test_null__', 'test', 'test', 30, 1, 'Months', 1, 10,
              'NIO', 0, NULL, NULL, 0, 1, NULL, 0, '2020-01-01', '2020-01-01'
            )
          ''');
          // If we got here, NULL is allowed - delete test record
          await db.rawDelete(
            "DELETE FROM payment_plans WHERE plan_id = '__test_null__'",
          );
        } on Exception catch (_) {
          // NULL insertion failed, need to recreate table with correct schema
          // NULL insertion failed, need to recreate table with correct schema

          // Backup existing data
          await db.execute('''
            CREATE TABLE payment_plans_backup AS SELECT * FROM payment_plans
          ''');

          // Drop old table
          await db.execute('DROP TABLE payment_plans');

          // Create new table with correct schema
          await db.execute('''
            CREATE TABLE payment_plans (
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

          // Restore data from backup
          await db.execute('''
            INSERT INTO payment_plans SELECT * FROM payment_plans_backup
          ''');

          // Drop backup table
          await db.execute('DROP TABLE payment_plans_backup');
        }
      }
    } on Exception catch (_) {
      // Ignore payment_plans schema fix error
    }
  }
}
