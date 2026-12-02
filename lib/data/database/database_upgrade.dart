part of 'database_helper.dart';

mixin _DatabaseUpgrade on DatabaseHelperBase {
  @override
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await _databaseUpgradeChunk01(db, oldVersion, newVersion);
    await _databaseUpgradeChunk02(db, oldVersion, newVersion);
    await _databaseUpgradeChunk03(db, oldVersion, newVersion);
    await _databaseUpgradeChunk04(db, oldVersion, newVersion);
    await _databaseUpgradeChunk05(db, oldVersion, newVersion);
    await _databaseUpgradeChunk06(db, oldVersion, newVersion);
    await _databaseUpgradeChunk07(db, oldVersion, newVersion);
    await _databaseUpgradeChunk08(db, oldVersion, newVersion);
    await _databaseUpgradeChunk09(db, oldVersion, newVersion);
    await _databaseUpgradeChunk10(db, oldVersion, newVersion);
    await _databaseUpgradeChunk11(db, oldVersion, newVersion);
    await _databaseUpgradeChunk12(db, oldVersion, newVersion);
    await _databaseUpgradeChunk13(db, oldVersion, newVersion);
    await _databaseUpgradeChunk14(db, oldVersion, newVersion);
    await _databaseUpgradeChunk15(db, oldVersion, newVersion);
    await _databaseUpgradeChunk16(db, oldVersion, newVersion);
    await _databaseUpgradeChunk17(db, oldVersion, newVersion);
    await _databaseUpgradeChunk18(db, oldVersion, newVersion);
    await _databaseUpgradeChunk19(db, oldVersion, newVersion);
    await _databaseUpgradeChunk20(db, oldVersion, newVersion);
    await _databaseUpgradeChunk21(db, oldVersion, newVersion);
    await _databaseUpgradeChunk22(db, oldVersion, newVersion);
    await _databaseUpgradeChunk23(db, oldVersion, newVersion);
    await _databaseUpgradeChunk24(db, oldVersion, newVersion);
    await _databaseUpgradeChunk25(db, oldVersion, newVersion);
    await _databaseUpgradeChunk26(db, oldVersion, newVersion);
    await _databaseUpgradeChunk27(db, oldVersion, newVersion);
    await _databaseUpgradeChunk28(db, oldVersion, newVersion);
  }
}
