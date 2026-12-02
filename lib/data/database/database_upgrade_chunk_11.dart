part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk11 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk11(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v12 to v13 (Backup path)
    if (oldVersion < 13) {
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN backup_path TEXT',
        );
      } on Exception catch (_) {}
    }
  }
}
