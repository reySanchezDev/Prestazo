part of 'database_helper.dart';

mixin _DatabaseOpenChunk15 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk15(Database db) async {
    // Safety Check: Ensure Plan columns exist in loans table (Critical for Level Installment)
    try {
      final loanPlanColumns = [
        {'name': 'plan_id', 'def': 'TEXT'},
        {'name': 'plan_installments_total', 'def': 'INTEGER'},
        {'name': 'distribute_capital_and_interest', 'def': 'INTEGER DEFAULT 0'},
        {'name': 'end_date_calculated', 'def': 'TEXT'},
      ];

      for (final col in loanPlanColumns) {
        final result = await db.rawQuery(
          "SELECT COUNT(*) as cnt FROM pragma_table_info('loans') WHERE name='${col['name']}'",
        );
        final hasColumn = (result.first['cnt']! as int) > 0;
        if (!hasColumn) {
          await db.execute(
            'ALTER TABLE loans ADD COLUMN ${col['name']} ${col['def']}',
          );
        }
      }
    } on Exception catch (_) {
      // Ignore Plan columns check error
    }
  }
}
