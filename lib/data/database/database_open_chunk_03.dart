part of 'database_helper.dart';

mixin _DatabaseOpenChunk03 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk03(Database db) async {
    // Check and add new report settings columns (v15)
    final v15Columns = [
      {'name': 'show_disbursement_signatures', 'def': 'INTEGER DEFAULT 1'},
      {'name': 'show_payment_signatures', 'def': 'INTEGER DEFAULT 1'},
      {'name': 'disbursement_legend', 'def': 'TEXT'},
      {'name': 'show_disbursement_legend', 'def': 'INTEGER DEFAULT 0'},
      {'name': 'payment_legend', 'def': 'TEXT'},
      {'name': 'show_payment_legend', 'def': 'INTEGER DEFAULT 0'},
    ];

    for (final col in v15Columns) {
      try {
        final result = await db.rawQuery(
          "SELECT COUNT(*) as cnt FROM pragma_table_info('app_settings') WHERE name='${col['name']}'",
        );
        final hasColumn = (result.first['cnt']! as int) > 0;
        if (!hasColumn) {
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
