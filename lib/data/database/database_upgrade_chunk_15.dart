part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk15 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk15(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v16 to v17 (DNI Format Validation)
    if (oldVersion < 17) {
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN validate_dni_format INTEGER DEFAULT 0',
        );
      } on Exception catch (_) {}
      try {
        await db.execute('ALTER TABLE app_settings ADD COLUMN dni_mask TEXT');
      } on Exception catch (_) {}
    }
  }
}
