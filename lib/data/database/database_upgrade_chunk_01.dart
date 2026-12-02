part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk01 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk01(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v1 to v2: Add available_capital column
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE app_settings ADD COLUMN available_capital REAL NOT NULL DEFAULT 0',
      );
      // Update moratorium_days default to 1 for existing users
      await db.execute(
        'UPDATE app_settings SET moratorium_days = 1 WHERE moratorium_days = 7',
      );
    }
  }
}
