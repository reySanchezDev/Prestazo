part of 'database_helper.dart';

mixin _DatabaseSchemaChunk21 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk21(Database db) async {
    // LoanEvent table
    await db.execute('''
      CREATE TABLE loan_events (
        loan_event_id TEXT PRIMARY KEY,
        loan_id TEXT NOT NULL,
        event_type TEXT NOT NULL,
        related_billing_cycle_id TEXT,
        related_payment_id TEXT,
        amount REAL,
        old_value TEXT,
        new_value TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE RESTRICT
      )
    ''');
  }
}
