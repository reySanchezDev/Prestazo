part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk13 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk13(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v14 to v15 (Report settings)
    if (oldVersion < 15) {
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN show_disbursement_signatures INTEGER DEFAULT 1',
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN show_payment_signatures INTEGER DEFAULT 1',
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN disbursement_legend TEXT',
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN show_disbursement_legend INTEGER DEFAULT 0',
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN payment_legend TEXT',
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN show_payment_legend INTEGER DEFAULT 0',
        );
      } on Exception catch (_) {}
    }
  }
}
