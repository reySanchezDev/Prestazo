part of 'database_helper.dart';

mixin _DatabaseSchemaChunk03 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk03(Database db) async {
    // Payment Frequencies table (V27)
    await db.execute('''
      CREATE TABLE payment_frequencies (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        days_interval INTEGER NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');
  }
}
