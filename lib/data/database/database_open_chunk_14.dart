part of 'database_helper.dart';

mixin _DatabaseOpenChunk14 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk14(Database db) async {
    // Safety Check: Ensure payment_frequency_days exists (Critical fix for v28)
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
    } on Exception catch (_) {
      // Ignore payment_frequency_days check error
    }
  }
}
