part of 'database_helper.dart';

mixin _DatabaseSchemaChunk04 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk04(Database db) async {
    // V28: Add payment_frequency_days to loans table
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
      // Ignore payment_frequency_days add error
    }
  }
}
