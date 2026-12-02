part of 'database_helper.dart';

mixin _DatabaseOpenChunk06 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk06(Database db) async {
    // Check and add report currency settings columns if missing
    final reportCurrencyColumns = [
      {'name': 'report_currency', 'def': "TEXT DEFAULT 'NIO'"},
      {'name': 'exchange_rate', 'def': 'REAL DEFAULT 1.0'},
    ];

    for (final col in reportCurrencyColumns) {
      try {
        final result = await db.rawQuery(
          "SELECT COUNT(*) as cnt FROM pragma_table_info('app_settings') WHERE name='${col['name']}'",
        );
        final hasColumn = (result.first['cnt']! as int) > 0;
        if (!hasColumn) {
          debugPrint('Adding missing column: ${col['name']}');
          await db.execute(
            'ALTER TABLE app_settings ADD COLUMN ${col['name']} ${col['def']}',
          );
        }
      } on Exception catch (e) {
        debugPrint('Error checking/adding ${col['name']}: $e');
      }
    }
  }
}
