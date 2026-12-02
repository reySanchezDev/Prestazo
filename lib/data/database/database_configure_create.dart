part of 'database_helper.dart';

mixin _DatabaseConfigureCreate on DatabaseHelperBase {
  @override
  Future<void> _onConfigure(Database db) async {
    try {
      await db.execute('PRAGMA foreign_keys = ON');
    } on Exception catch (_) {
      // Ignore foreign_keys error
    }
    try {
      await db.rawQuery('PRAGMA journal_mode = WAL');
    } on Exception catch (_) {
      // Ignore journal_mode error
    }
    try {
      await db.execute('PRAGMA busy_timeout = 5000');
    } on Exception catch (_) {
      // Ignore busy_timeout error
    }
  }

  /// Create database tables
}
