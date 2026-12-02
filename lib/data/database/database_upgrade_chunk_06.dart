part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk06 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk06(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v7 to v8: Add loan_number and loan_next_number
    if (oldVersion < 8) {
      // Add loan_next_number to app_settings
      await db.execute(
        'ALTER TABLE app_settings ADD COLUMN loan_next_number INTEGER NOT NULL DEFAULT 1',
      );

      // Add loan_number to loans
      await db.execute('ALTER TABLE loans ADD COLUMN loan_number INTEGER');

      // Populate existing loan numbers sequentially by creation date
      final loans = await db.query('loans', orderBy: 'created_at ASC');
      var currentNumber = 1;

      for (final loan in loans) {
        await db.update(
          'loans',
          {'loan_number': currentNumber},
          where: 'loan_id = ?',
          whereArgs: [loan['loan_id']],
        );
        currentNumber++;
      }

      // Update next number setting
      await db.update('app_settings', {
        'loan_next_number': currentNumber,
      }, where: "settings_id = 'global'");
    }
  }
}
