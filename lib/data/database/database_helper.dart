// Composition root for database mixins keeps internal contracts centralized.

import 'dart:io' as io;

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:prestamos_app/core/constants/app_constants.dart';
import 'package:prestamos_app/core/constants/app_status.dart';
import 'package:prestamos_app/data/models/models.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Database helper for SQLite operations

part 'database_contracts.dart';
part 'database_open.dart';
part 'database_configure_create.dart';
part 'database_schema.dart';
part 'database_indexes.dart';
part 'database_upgrade.dart';
part 'database_v25_tables.dart';
part 'database_v25_migration.dart';
part 'database_interest_repair.dart';
part 'database_restore.dart';
part 'database_lifecycle.dart';
part 'database_open_chunk_01.dart';
part 'database_open_chunk_02.dart';
part 'database_open_chunk_03.dart';
part 'database_open_chunk_04.dart';
part 'database_open_chunk_05.dart';
part 'database_open_chunk_06.dart';
part 'database_open_chunk_07.dart';
part 'database_open_chunk_08.dart';
part 'database_open_chunk_09.dart';
part 'database_open_chunk_10.dart';
part 'database_open_chunk_11.dart';
part 'database_open_chunk_12.dart';
part 'database_open_chunk_13.dart';
part 'database_open_chunk_14.dart';
part 'database_open_chunk_15.dart';
part 'database_open_chunk_16.dart';
part 'database_open_chunk_17.dart';
part 'database_open_chunk_18.dart';
part 'database_open_chunk_19.dart';
part 'database_open_chunk_20.dart';
part 'database_schema_chunk_01.dart';
part 'database_schema_chunk_02.dart';
part 'database_schema_chunk_03.dart';
part 'database_schema_chunk_04.dart';
part 'database_schema_chunk_05.dart';
part 'database_schema_chunk_06.dart';
part 'database_schema_chunk_07.dart';
part 'database_schema_chunk_08.dart';
part 'database_schema_chunk_09.dart';
part 'database_schema_chunk_10.dart';
part 'database_schema_chunk_11.dart';
part 'database_schema_chunk_12.dart';
part 'database_schema_chunk_13.dart';
part 'database_schema_chunk_14.dart';
part 'database_schema_chunk_15.dart';
part 'database_schema_chunk_16.dart';
part 'database_schema_chunk_17.dart';
part 'database_schema_chunk_18.dart';
part 'database_schema_chunk_19.dart';
part 'database_schema_chunk_20.dart';
part 'database_schema_chunk_21.dart';
part 'database_schema_chunk_22.dart';
part 'database_schema_chunk_23.dart';
part 'database_schema_chunk_24.dart';
part 'database_schema_chunk_25.dart';
part 'database_upgrade_chunk_01.dart';
part 'database_upgrade_chunk_02.dart';
part 'database_upgrade_chunk_03.dart';
part 'database_upgrade_chunk_04.dart';
part 'database_upgrade_chunk_05.dart';
part 'database_upgrade_chunk_06.dart';
part 'database_upgrade_chunk_07.dart';
part 'database_upgrade_chunk_08.dart';
part 'database_upgrade_chunk_09.dart';
part 'database_upgrade_chunk_10.dart';
part 'database_upgrade_chunk_11.dart';
part 'database_upgrade_chunk_12.dart';
part 'database_upgrade_chunk_13.dart';
part 'database_upgrade_chunk_14.dart';
part 'database_upgrade_chunk_15.dart';
part 'database_upgrade_chunk_16.dart';
part 'database_upgrade_chunk_17.dart';
part 'database_upgrade_chunk_18.dart';
part 'database_upgrade_chunk_19.dart';
part 'database_upgrade_chunk_20.dart';
part 'database_upgrade_chunk_21.dart';
part 'database_upgrade_chunk_22.dart';
part 'database_upgrade_chunk_23.dart';
part 'database_upgrade_chunk_24.dart';
part 'database_upgrade_chunk_25.dart';
part 'database_upgrade_chunk_26.dart';
part 'database_upgrade_chunk_27.dart';
part 'database_upgrade_chunk_28.dart';

/// Singleton entry point for the application's SQLite database.
class DatabaseHelper extends DatabaseHelperBase
    with
        _DatabaseConfigureCreate,
        _DatabaseIndexes,
        _DatabaseInterestRepair,
        _DatabaseLifecycle,
        _DatabaseOpen,
        _DatabaseOpenChunk01,
        _DatabaseOpenChunk02,
        _DatabaseOpenChunk03,
        _DatabaseOpenChunk04,
        _DatabaseOpenChunk05,
        _DatabaseOpenChunk06,
        _DatabaseOpenChunk07,
        _DatabaseOpenChunk08,
        _DatabaseOpenChunk09,
        _DatabaseOpenChunk10,
        _DatabaseOpenChunk11,
        _DatabaseOpenChunk12,
        _DatabaseOpenChunk13,
        _DatabaseOpenChunk14,
        _DatabaseOpenChunk15,
        _DatabaseOpenChunk16,
        _DatabaseOpenChunk17,
        _DatabaseOpenChunk18,
        _DatabaseOpenChunk19,
        _DatabaseOpenChunk20,
        _DatabaseRestore,
        _DatabaseSchema,
        _DatabaseSchemaChunk01,
        _DatabaseSchemaChunk02,
        _DatabaseSchemaChunk03,
        _DatabaseSchemaChunk04,
        _DatabaseSchemaChunk05,
        _DatabaseSchemaChunk06,
        _DatabaseSchemaChunk07,
        _DatabaseSchemaChunk08,
        _DatabaseSchemaChunk09,
        _DatabaseSchemaChunk10,
        _DatabaseSchemaChunk11,
        _DatabaseSchemaChunk12,
        _DatabaseSchemaChunk13,
        _DatabaseSchemaChunk14,
        _DatabaseSchemaChunk15,
        _DatabaseSchemaChunk16,
        _DatabaseSchemaChunk17,
        _DatabaseSchemaChunk18,
        _DatabaseSchemaChunk19,
        _DatabaseSchemaChunk20,
        _DatabaseSchemaChunk21,
        _DatabaseSchemaChunk22,
        _DatabaseSchemaChunk23,
        _DatabaseSchemaChunk24,
        _DatabaseSchemaChunk25,
        _DatabaseUpgrade,
        _DatabaseUpgradeChunk01,
        _DatabaseUpgradeChunk02,
        _DatabaseUpgradeChunk03,
        _DatabaseUpgradeChunk04,
        _DatabaseUpgradeChunk05,
        _DatabaseUpgradeChunk06,
        _DatabaseUpgradeChunk07,
        _DatabaseUpgradeChunk08,
        _DatabaseUpgradeChunk09,
        _DatabaseUpgradeChunk10,
        _DatabaseUpgradeChunk11,
        _DatabaseUpgradeChunk12,
        _DatabaseUpgradeChunk13,
        _DatabaseUpgradeChunk14,
        _DatabaseUpgradeChunk15,
        _DatabaseUpgradeChunk16,
        _DatabaseUpgradeChunk17,
        _DatabaseUpgradeChunk18,
        _DatabaseUpgradeChunk19,
        _DatabaseUpgradeChunk20,
        _DatabaseUpgradeChunk21,
        _DatabaseUpgradeChunk22,
        _DatabaseUpgradeChunk23,
        _DatabaseUpgradeChunk24,
        _DatabaseUpgradeChunk25,
        _DatabaseUpgradeChunk26,
        _DatabaseUpgradeChunk27,
        _DatabaseUpgradeChunk28,
        _DatabaseV25Migration,
        _DatabaseV25Tables {
  /// Returns the shared database helper instance.
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal() : super._internal();
  static final DatabaseHelper _instance = DatabaseHelper._internal();
}

/// Defines the internal database contract shared by all implementation mixins.
abstract class DatabaseHelperBase with _DatabaseContracts {
  DatabaseHelperBase._internal();

  /// Constructor de factorÃƒÂ­a para el patrÃƒÂ³n Singleton.

  static Database? _database;

  /// Maintenance mode (true to block DB access, false to resume)
  bool maintenanceMode = false;

  /// Get database instance
  Future<Database> get database async {
    if (maintenanceMode) {
      throw Exception('Database is in maintenance mode');
    }
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize database
  Future<Database> _initDatabase() async {
    if (kIsWeb) {
      if (databaseFactory.runtimeType.toString() != 'databaseFactoryFfiWeb') {
        databaseFactory = databaseFactoryFfiWeb;
      }
      return openDatabase(
        AppConstants.databaseName,
        version: AppConstants.databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
        onConfigure: _onConfigure,
      );
    }

    if (io.Platform.isWindows || io.Platform.isLinux || io.Platform.isMacOS) {
      if (databaseFactory.runtimeType.toString() != 'databaseFactoryFfi') {
        databaseFactory = databaseFactoryFfi;
      }
    }

    final path = await getDatabasePath();
    final file = io.File(path);
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }

    return openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
      onOpen: _onOpen,
    );
  }

  /// Called every time the database is opened - ensures all columns exist
  Future<String> getDatabasePath();
  Future<void> _performV25Migration(Database db);
  Future<void> _performV25UpgradeTables(Database db);
  Future<void> _createIndexes(Database db);
  Future<void> _insertDefaultSettings(Database db);

  /// Repairs interest totals for records affected by an earlier calculation.
  Future<int> fixInterestCalculations({Database? db});
}
