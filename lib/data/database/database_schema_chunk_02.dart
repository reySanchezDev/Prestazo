part of 'database_helper.dart';

mixin _DatabaseSchemaChunk02 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk02(Database db) async {
    // Customer Categories table
    await db.execute('''
      CREATE TABLE customer_categories (
        category_id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        color_hex TEXT,
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }
}
