part of 'database_helper.dart';

mixin _DatabaseSchemaChunk20 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk20(Database db) async {
    // Payment FX Legs
    await db.execute('''
      CREATE TABLE IF NOT EXISTS payment_fx_legs (
        leg_id TEXT PRIMARY KEY,
        payment_id TEXT NOT NULL,
        step_order INTEGER DEFAULT 1,
        base_currency TEXT DEFAULT 'NIO',
        from_currency TEXT DEFAULT 'NIO',
        to_currency TEXT DEFAULT 'NIO',
        rate_type_used TEXT DEFAULT 'MANUAL',
        rate_value_used REAL DEFAULT 1.0,
        reference_rate_type TEXT,
        reference_rate_value REAL,
        amount_from_minor INTEGER DEFAULT 0,
        amount_to_customer_minor INTEGER DEFAULT 0,
        amount_to_reference_minor INTEGER,
        fx_profit_base_minor INTEGER,
        created_at TEXT
      )
    ''');
  }
}
