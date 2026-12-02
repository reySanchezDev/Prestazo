part of 'database_helper.dart';

mixin _DatabaseSchemaChunk11 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk11(Database db) async {
    // Payment Plans table (V29)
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
  }
}
