part of 'database_helper.dart';

mixin _DatabaseSchemaChunk06 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk06(Database db) async {
    // but for fresh installs we should insert them here too.
    final now = DateTime.now().toIso8601String();
    final defaults = [
      {'id': 'DAILY', 'name': 'Diario', 'days_interval': 1, 'is_default': 1},
      {'id': 'WEEKLY', 'name': 'Semanal', 'days_interval': 7, 'is_default': 1},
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
      {'id': 'ANNUAL', 'name': 'Anual', 'days_interval': 365, 'is_default': 1},
    ];

    for (final freq in defaults) {
      await db.insert('payment_frequencies', {
        ...freq,
        'is_active': 1,
        'created_at': now,
      });
    }
  }
}
