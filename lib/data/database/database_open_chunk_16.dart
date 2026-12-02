part of 'database_helper.dart';

mixin _DatabaseOpenChunk16 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk16(Database db) async {
    // V25 Schema Repair: Ensure payments table has _minor columns
    try {
      final paymentsInfo = await db.rawQuery(
        "SELECT COUNT(*) as cnt FROM pragma_table_info('payments') WHERE name='amount_payment_minor'",
      );
      final hasMinorColumn = (paymentsInfo.first['cnt']! as int) > 0;

      if (!hasMinorColumn) {
        // We will attempt to run the migration logic manually
        await _performV25Migration(db);
      }
    } on Exception catch (_) {
      // Ignore V25 schema repair error
    }
  }
}
