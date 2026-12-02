part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk14 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk14(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v15 to v16 (Capital Payment Restriction)
    if (oldVersion < 16) {
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN enable_capital_restriction INTEGER DEFAULT 1',
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN capital_restriction_days INTEGER DEFAULT 10',
        );
      } on Exception catch (_) {}
    }
  }
}
