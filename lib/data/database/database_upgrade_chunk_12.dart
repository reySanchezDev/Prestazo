part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk12 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk12(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v13 to v14 (WhatsApp receipts sharing)
    if (oldVersion < 14) {
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN share_receipts_whatsapp INTEGER DEFAULT 0',
        );
      } on Exception catch (_) {}
    }
  }
}
