part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk27 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk27(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration V32: Add business_financial_policies table and loan policy snapshot columns
    if (oldVersion < 32) {
      debugPrint('Running V32 migration: Financial Policy Configuration');
      final now = DateTime.now().toIso8601String();

      // 1. Create business_financial_policies table
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS business_financial_policies (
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

        // Insert default policy
        await db.execute('''
          INSERT OR IGNORE INTO business_financial_policies
          (id, day_count_convention, days_per_month, days_per_year, proration_rule,
           rounding_decimals, rounding_mode, is_active, created_at, updated_at)
          VALUES ('default', '30/360', 30, 360, 'CYCLE_PROPORTION', 2, 'HALF_UP', 1, '$now', '$now')
        ''');
        debugPrint(
          'V32: business_financial_policies table created with default policy',
        );
      } on Exception catch (e) {
        debugPrint('Error creating business_financial_policies: $e');
      }

      // 2. Add policy snapshot columns to loans table
      final loanColumns = [
        'loan_day_count_convention TEXT',
        'loan_days_per_month INTEGER',
        'loan_days_per_year INTEGER',
        'loan_proration_rule TEXT',
        'loan_rounding_decimals INTEGER',
        'loan_rounding_mode TEXT',
      ];

      for (final col in loanColumns) {
        try {
          await db.execute('ALTER TABLE loans ADD COLUMN $col');
        } on Exception catch (_) {
          debugPrint('V32: Column may already exist - $col');
        }
      }
      debugPrint('V32: Loan policy snapshot columns added');
    }
  }
}
