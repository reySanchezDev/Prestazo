part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk03 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk03(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v3 to v4: Add daily_accrual_enabled column
    if (oldVersion < 4) {
      await db.execute(
        'ALTER TABLE app_settings ADD COLUMN daily_accrual_enabled INTEGER NOT NULL DEFAULT 0',
      );
    }
  }
}
