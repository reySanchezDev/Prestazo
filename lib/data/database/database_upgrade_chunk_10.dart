part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk10 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk10(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v11 to v12 (DNI validation setting)
    if (oldVersion < 12) {
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN validate_dni INTEGER DEFAULT 0',
        );
      } on Exception catch (_) {}
    }
  }
}
