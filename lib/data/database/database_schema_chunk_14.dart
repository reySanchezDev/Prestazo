part of 'database_helper.dart';

mixin _DatabaseSchemaChunk14 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk14(Database db) async {
    // PaymentAllocation table (V25 Schema)
    await db.execute('''
      CREATE TABLE payment_allocations (
        allocation_id TEXT PRIMARY KEY,
        payment_id TEXT NOT NULL,
        amount_loan_minor INTEGER DEFAULT 0,
        allocation_type TEXT DEFAULT 'INTEREST',
        billing_cycle_id TEXT,
        created_at TEXT NOT NULL,
        
        FOREIGN KEY (payment_id) REFERENCES payments(payment_id) ON DELETE CASCADE,
        FOREIGN KEY (billing_cycle_id) REFERENCES billing_cycles(billing_cycle_id) ON DELETE RESTRICT
      )
    ''');
  }
}
