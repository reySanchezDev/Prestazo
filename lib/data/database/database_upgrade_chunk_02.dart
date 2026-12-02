part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk02 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk02(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v2 to v3: Add validate_capital column
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE app_settings ADD COLUMN validate_capital INTEGER NOT NULL DEFAULT 0',
      );
    }
  }
}
