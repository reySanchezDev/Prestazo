part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk21 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk21(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v26 to v27: Add payment_frequencies table
    if (oldVersion < 27) {
      // Create payment_frequencies table
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS payment_frequencies (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            days_interval INTEGER NOT NULL,
            is_default INTEGER NOT NULL DEFAULT 0,
            is_active INTEGER NOT NULL DEFAULT 1,
            created_at TEXT NOT NULL
          )
        ''');
      } on Exception catch (e) {
        debugPrint('Error creating payment_frequencies table: $e');
      }

      // Seed default frequencies
      final now = DateTime.now().toIso8601String();
      final defaults = [
        {'id': 'DAILY', 'name': 'Diario', 'days_interval': 1, 'is_default': 1},
        {
          'id': 'WEEKLY',
          'name': 'Semanal',
          'days_interval': 7,
          'is_default': 1,
        },
        {
          'id': 'BIWEEKLY',
          'name': 'Quincenal',
          'days_interval': 15,
          'is_default': 1,
        },
        {
          'id': 'MONTHLY',
          'name': 'Mensual',
          'days_interval': 30,
          'is_default': 1,
        },
        {
          'id': 'ANNUAL',
          'name': 'Anual',
          'days_interval': 365,
          'is_default': 1,
        },
      ];

      for (final freq in defaults) {
        try {
          await db.insert('payment_frequencies', {
            ...freq,
            'is_active': 1,
            'created_at': now,
          });
        } on Exception catch (e) {
          debugPrint('Error seeding default frequency ${freq['id']}: $e');
        }
      }
    }
  }
}
