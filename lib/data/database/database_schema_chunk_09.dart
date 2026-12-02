part of 'database_helper.dart';

mixin _DatabaseSchemaChunk09 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk09(Database db) async {
    // V32: Business Financial Policies table
    await db.execute('''
      CREATE TABLE business_financial_policies (
        id TEXT PRIMARY KEY,
        day_count_convention TEXT NOT NULL DEFAULT '30/360',
        days_per_month INTEGER NOT NULL DEFAULT 30,
        days_per_year INTEGER NOT NULL DEFAULT 360,
        proration_rule TEXT NOT NULL DEFAULT 'CYCLE_PROPORTION',
        rounding_decimals INTEGER NOT NULL DEFAULT 2,
        rounding_mode TEXT NOT NULL DEFAULT 'HALF_UP',
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }
}
