part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk16 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk16(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v17 to v18 (Scheduled Backup)
    if (oldVersion < 18) {
      try {
        await db.execute(
          "ALTER TABLE app_settings ADD COLUMN backup_frequency TEXT DEFAULT 'NONE'",
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN backup_retention_days INTEGER DEFAULT 30',
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN backup_on_loan_creation INTEGER DEFAULT 0',
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN backup_on_payment INTEGER DEFAULT 0',
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN backup_schedule_time TEXT',
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN backup_custom_name TEXT',
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN backup_retries INTEGER DEFAULT 3',
        );
      } on Exception catch (_) {}
    }
  }
}
