part of 'database_helper.dart';

mixin _DatabaseOpenChunk17 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk17(Database db) async {
    // Check and add term fields to payment_plans if missing (Dev migration)
    try {
      final termsInfo = await db.rawQuery(
        "SELECT COUNT(*) as cnt FROM pragma_table_info('payment_plans') WHERE name='term_value'",
      );
      final hasTermColumns = (termsInfo.first['cnt']! as int) > 0;

      if (!hasTermColumns) {
        await db.execute(
          'ALTER TABLE payment_plans ADD COLUMN term_value INTEGER NOT NULL DEFAULT 0',
        );
        await db.execute(
          "ALTER TABLE payment_plans ADD COLUMN term_unit TEXT NOT NULL DEFAULT 'Months'",
        );
      }
    } on Exception catch (_) {
      // Ignore term fields add error
    }
  }
}
