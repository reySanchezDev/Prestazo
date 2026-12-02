part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk28 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk28(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration V34: Remove lacero field from customers table
    if (oldVersion < 34) {
      debugPrint('Running V34 migration: Remove lacero field from customers');
      try {
        // Check if lacero exists
        final columns = await db.rawQuery('PRAGMA table_info(customers)');
        final hasLacero = columns.any(
          (c) => c['name']?.toString().toLowerCase() == 'lacero',
        );

        if (hasLacero) {
          // Attempt DROP COLUMN (SQLite 3.35.0+)
          try {
            await db.execute('ALTER TABLE customers DROP COLUMN lacero');
            debugPrint('V34: lacero column dropped using ALTER TABLE');
          } on Exception catch (e) {
            debugPrint(
              'V34: ALTER TABLE DROP COLUMN failed, using recreation: $e',
            );
            // Fallback: Recreate table
            await db.transaction((txn) async {
              // 1. Create backup
              await txn.execute(
                'CREATE TEMPORARY TABLE customers_backup AS SELECT * FROM customers',
              );
              // 2. Drop old table
              await txn.execute('DROP TABLE customers');
              // 3. Create new table (without lacero)
              await txn.execute('''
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
              // 4. Copy data
              await txn.execute('''
                INSERT INTO customers (
                  customer_id, full_name, alias, phone, address, notes, status,
                  billing_frequency, preferred_pay_day, dni, coords,
                  is_restricted, restriction_reason, category_id,
                  created_at, updated_at
                ) SELECT 
                  customer_id, full_name, alias, phone, address, notes, status,
                  billing_frequency, preferred_pay_day, dni, coords,
                  is_restricted, restriction_reason, category_id,
                  created_at, updated_at
                FROM customers_backup
              ''');
              // 5. Recreate indexes
              await txn.execute(
                'CREATE INDEX idx_customer_frequency_status ON customers(billing_frequency, status)',
              );
              await txn.execute(
                'CREATE INDEX idx_customer_name ON customers(full_name)',
              );
              // 6. Drop backup
              await txn.execute('DROP TABLE customers_backup');
            });
            debugPrint('V34: lacero column removed using table recreation');
          }
        }
      } on Exception catch (e) {
        debugPrint('V34 migration error: $e');
      }
    }
  }
}
