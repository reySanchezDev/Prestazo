import 'package:prestamos_app/core/utils/string_utils.dart';
import 'package:prestamos_app/data/database/database_helper.dart';
import 'package:prestamos_app/data/models/client_credit_ledger.dart';
import 'package:prestamos_app/data/models/payment.dart';
import 'package:prestamos_app/data/models/payment_allocation.dart';
import 'package:prestamos_app/services/backup_service.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

part 'payment_repository_queries.dart';
part 'payment_repository_allocations.dart';
part 'payment_repository_mutations.dart';
part 'payment_repository_statistics.dart';
part 'payment_repository_recovery.dart';

/// Repository for Payment CRUD operations
class PaymentRepository
    with
        PaymentRepositoryQueries,
        PaymentRepositoryAllocations,
        PaymentRepositoryMutations,
        PaymentRepositoryStatistics,
        PaymentRepositoryRecovery {
  /// Crea un [PaymentRepository] con el [DatabaseHelper] proporcionado.
  PaymentRepository({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper();
  @override
  final DatabaseHelper _databaseHelper;

  /// Expose database for complex report queries
  Future<Database> get database => _databaseHelper.database;
}
