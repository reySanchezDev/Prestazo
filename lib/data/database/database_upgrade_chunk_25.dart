part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk25 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk25(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration V30: Fix missing payment_plans columns AND billing_cycles columns
    if (oldVersion < 30) {
      debugPrint('Running V30 migration: Fix missing columns');

      // 1. Fix Payment Plans table
      final missingColumns = [
        {'name': 'term_value', 'def': 'INTEGER NOT NULL DEFAULT 0'},
        {'name': 'term_unit', 'def': "TEXT NOT NULL DEFAULT 'Months'"},
        {
          'name': 'distribute_capital_and_interest',
          'def': 'INTEGER NOT NULL DEFAULT 0',
        },
        {'name': 'allow_currency_change', 'def': 'INTEGER NOT NULL DEFAULT 0'},
      ];

      for (final col in missingColumns) {
        try {
          final result = await db.rawQuery(
            "SELECT COUNT(*) as cnt FROM pragma_table_info('payment_plans') WHERE name='${col['name']}'",
          );
          final hasColumn = (result.first['cnt']! as int) > 0;
          if (!hasColumn) {
            await db.execute(
              'ALTER TABLE payment_plans ADD COLUMN ${col['name']} ${col['def']}',
            );
          }
        } on Exception catch (e) {
          debugPrint('Error adding ${col['name']} to payment_plans: $e');
        }
      }

      // 2. Fix Billing Cycles table (Safety check for missed V29 logic)
      final cycleInstallmentColumns = [
        {'name': 'installment_expected', 'def': 'REAL'},
        {'name': 'installment_paid', 'def': 'REAL DEFAULT 0'},
        {'name': 'installment_pending', 'def': 'REAL'},
        {'name': 'principal_portion', 'def': 'REAL'},
      ];

      for (final col in cycleInstallmentColumns) {
        try {
          final result = await db.rawQuery(
            "SELECT COUNT(*) as cnt FROM pragma_table_info('billing_cycles') WHERE name='${col['name']}'",
          );
          final hasColumn = (result.first['cnt']! as int) > 0;
          if (!hasColumn) {
            debugPrint(
              'V30: Adding missing column ${col['name']} to billing_cycles',
            );
            await db.execute(
              'ALTER TABLE billing_cycles ADD COLUMN ${col['name']} ${col['def']}',
            );
          }
        } on Exception catch (e) {
          debugPrint('Error adding ${col['name']} to billing_cycles: $e');
        }
      }
    }
  }
}
