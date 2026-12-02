part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk22 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk22(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v27 to v28: Add payment_frequency_days to loans
    if (oldVersion < 28) {
      try {
        final result = await db.rawQuery(
          "SELECT COUNT(*) as cnt FROM pragma_table_info('loans') WHERE name='payment_frequency_days'",
        );
        final hasColumn = (result.first['cnt']! as int) > 0;
        if (!hasColumn) {
          await db.execute(
            'ALTER TABLE loans ADD COLUMN payment_frequency_days INTEGER',
          );
        }
      } on Exception catch (e) {
        debugPrint('Error adding payment_frequency_days to loans: $e');
      }
    }
  }
}
