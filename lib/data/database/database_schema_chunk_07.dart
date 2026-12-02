part of 'database_helper.dart';

mixin _DatabaseSchemaChunk07 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk07(Database db) async {
    // Customer table
    await db.execute('''
      CREATE TABLE customers (
        customer_id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        alias TEXT,
        phone TEXT,
        address TEXT,
        notes TEXT,
        status TEXT NOT NULL DEFAULT 'ACTIVE',
        billing_frequency TEXT NOT NULL,
        preferred_pay_day INTEGER,
        dni TEXT,
        coords TEXT,
        is_restricted INTEGER DEFAULT 0,
        restriction_reason TEXT,
        category_id TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES customer_categories(category_id) ON DELETE SET NULL
      )
    ''');
  }
}
