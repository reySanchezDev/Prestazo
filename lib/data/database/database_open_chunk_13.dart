part of 'database_helper.dart';

mixin _DatabaseOpenChunk13 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk13(Database db) async {
    // Auto-add loans columns if missing (v21)
    final loanColumns = [
      {'name': 'currency_code', 'def': "TEXT DEFAULT 'NIO'"},
      {'name': 'applied_exchange_rate', 'def': 'REAL'},
    ];

    for (final col in loanColumns) {
      try {
        final result = await db.rawQuery(
          "SELECT COUNT(*) as cnt FROM pragma_table_info('loans') WHERE name='${col['name']}'",
        );
        final hasColumn = (result.first['cnt']! as int) > 0;
        if (!hasColumn) {
          await db.execute(
            'ALTER TABLE loans ADD COLUMN ${col['name']} ${col['def']}',
          );
        }
      } on Exception catch (_) {
        // Ignore loans column check error
      }
    }
  }
}
