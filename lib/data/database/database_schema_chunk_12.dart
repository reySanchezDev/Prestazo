part of 'database_helper.dart';

mixin _DatabaseSchemaChunk12 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk12(Database db) async {
    // BillingCycle table
    await db.execute('''
      CREATE TABLE billing_cycles (
        billing_cycle_id TEXT PRIMARY KEY,
        loan_id TEXT NOT NULL,
        cycle_number INTEGER NOT NULL,
        frequency TEXT NOT NULL,
        period_start_date TEXT NOT NULL,
        period_end_date TEXT NOT NULL,
        due_date TEXT NOT NULL,
        interest_expected REAL NOT NULL DEFAULT 0,
        interest_paid REAL NOT NULL DEFAULT 0,
        interest_pending REAL NOT NULL DEFAULT 0,
        installment_expected REAL,
        installment_paid REAL DEFAULT 0,
        installment_pending REAL,
        principal_portion REAL,
        status TEXT NOT NULL DEFAULT 'PENDING',
        closed_at TEXT,
        is_capitalized INTEGER NOT NULL DEFAULT 0,
        capitalized_amount REAL NOT NULL DEFAULT 0,
        capitalized_at TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE RESTRICT
      )
    ''');
  }
}
