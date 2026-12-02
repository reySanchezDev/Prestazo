part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk17 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk17(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v18 to v19 (Ensure all new columns exist - Safety Check)
    if (oldVersion < 19) {
      // Report Currency Columns
      try {
        await db.execute(
          "ALTER TABLE app_settings ADD COLUMN report_currency TEXT DEFAULT 'NIO'",
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN exchange_rate REAL DEFAULT 1.0',
        );
      } on Exception catch (_) {}

      // Backup Columns (if missed in v18 or just ensuring)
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
