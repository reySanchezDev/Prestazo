part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk20 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk20(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration v26: Customer Categories
    if (oldVersion < 26) {
      // Create customer_categories table
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS customer_categories (
            category_id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            color_hex TEXT,
            sort_order INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
      } on Exception catch (_) {}

      // Add category_id column to customers
      try {
        await db.execute('ALTER TABLE customers ADD COLUMN category_id TEXT');
      } on Exception catch (_) {}
    }
  }
}
