part of 'database_helper.dart';

mixin _DatabaseSchemaChunk19 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk19(Database db) async {
    // Client Credit Ledger
    await db.execute('''
      CREATE TABLE IF NOT EXISTS client_credits_ledger (
        entry_id TEXT PRIMARY KEY,
        customer_id TEXT NOT NULL,
        reference_payment_id TEXT,
        transaction_type TEXT,
        amount_minor INTEGER,
        created_at TEXT
      )
    ''');
  }
}
