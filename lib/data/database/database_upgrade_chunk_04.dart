part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk04 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk04(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v5 to v6: Add allow_multiple_loans column
    if (oldVersion < 6) {
      await db.execute(
        'ALTER TABLE app_settings ADD COLUMN allow_multiple_loans INTEGER NOT NULL DEFAULT 0',
      );
    }
  }
}
