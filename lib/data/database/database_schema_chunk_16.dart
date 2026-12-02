part of 'database_helper.dart';

mixin _DatabaseSchemaChunk16 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk16(Database db) async {
    // Currencies
    await db.execute('''
      CREATE TABLE IF NOT EXISTS currencies (
        currency_code TEXT PRIMARY KEY,
        fraction_digits INTEGER NOT NULL DEFAULT 2,
        symbol TEXT,
        name_key TEXT DEFAULT '',
        is_active INTEGER DEFAULT 1,
        created_at TEXT,
        updated_at TEXT
      )
    ''');
  }
}
