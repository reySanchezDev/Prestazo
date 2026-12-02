part of 'database_helper.dart';

mixin _DatabaseSchemaChunk13 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk13(Database db) async {
    // Payments table (V25 Schema)
    await db.execute('''
      CREATE TABLE payments (
        payment_id TEXT PRIMARY KEY,
        loan_id TEXT NOT NULL,
        customer_id TEXT NOT NULL,
        
        amount_payment_minor INTEGER DEFAULT 0,
        amount_base_minor INTEGER DEFAULT 0,
        amount_loan_minor INTEGER DEFAULT 0,
        
        payment_currency TEXT DEFAULT 'NIO',
        loan_currency TEXT DEFAULT 'NIO',
        base_currency TEXT DEFAULT 'NIO',
        
        rate_id TEXT,
        rate_type_used TEXT,
        rate_value_used REAL,
        rate_date_used TEXT,
        reference_rate_value REAL,
        
        fx_profit_base_minor INTEGER DEFAULT 0,
        fx_status TEXT DEFAULT 'NONE',
        
        status TEXT DEFAULT 'VALID',
        void_reason_key TEXT,
        voided_at TEXT,
        
        idempotency_key TEXT DEFAULT '',
        payload_hash TEXT DEFAULT '',
        
        declared_type TEXT DEFAULT 'MIXED',
        receipt_number INTEGER NOT NULL,
        notes TEXT,
        
        legacy_migrated_at TEXT,
        legacy_ambiguous INTEGER DEFAULT 0,
        unapplied_minor INTEGER DEFAULT 0,
        
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        
        FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE RESTRICT,
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT
      )
    ''');
  }
}
