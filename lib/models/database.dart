import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'category.dart';
import 'transaction.dart';
import 'transaction_with_category.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Categories, Transactions])
class AppDb extends _$AppDb {
  AppDb() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // ================= CATEGORY =================
  Future<List<Category>> getAllCategoryRepo(int type) {
    return (select(categories)..where((c) => c.type.equals(type))).get();
  }

  Future updateCategoryRepo(int id, String name) {
    return (update(categories)..where((c) => c.id.equals(id)))
        .write(CategoriesCompanion(name: Value(name)));
  }

  Future deleteCategoryRepo(int id) {
    return (delete(categories)..where((c) => c.id.equals(id))).go();
  }

  // ================= TRANSACTION =================
  Stream<List<TransactionWithCategory>> getTransactionByDateRepo(DateTime date) {
    final query = select(transactions).join([
      innerJoin(
        categories,
        categories.id.equalsExp(transactions.category_id),
      ),
    ])
      ..where(transactions.transactionDate.equals(date));

    return query.watch().map((rows) {
      return rows.map((row) {
        return TransactionWithCategory(
          row.readTable(transactions),
          row.readTable(categories),
        );
      }).toList();
    });
  }

  Future updateTransactionRepo(
    int id,
    int amount,
    int categoryId,
    DateTime transactionDate,
    String nameDetail,
  ) {
    return (update(transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        name: Value(nameDetail),
        amount: Value(amount),
        category_id: Value(categoryId),
        transactionDate: Value(transactionDate),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future deleteTransactionRepo(int id) {
    return (delete(transactions)..where((t) => t.id.equals(id))).go();
  }
}

// ================= DB CONNECTION =================
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'db.sqlite'));
    return NativeDatabase(file);
  });
}
