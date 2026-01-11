import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../models/database.dart';
import '../models/transaction_with_category.dart';

class TransactionPage extends StatefulWidget {
  final TransactionWithCategory? transactionWithCategory;
  const TransactionPage({Key? key, this.transactionWithCategory})
      : super(key: key);

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  final AppDb database = AppDb();

  bool isExpense = true;
  int type = 0; // 0 = Expense, 1 = Income

  TextEditingController amountController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController detailController = TextEditingController();

  Category? selectedCategory;

  Future insert(
      int amount, DateTime date, String nameDetail, int categoryId) async {
    final now = DateTime.now();
    await database.into(database.transactions).insert(
      TransactionsCompanion.insert(
        name: nameDetail,
        category_id: categoryId,
        transactionDate: date,
        amount: amount,
        createdAt: now,
        updatedAt: now, categoryId: null,
      ),
    );
  }

  Future update(
    int transactionId,
    int amount,
    int categoryId,
    DateTime transactionDate,
    String nameDetail,
  ) async {
    await database.updateTransactionRepo(
      transactionId,
      amount,
      categoryId,
      transactionDate,
      nameDetail,
    );
  }

  Future<List<Category>> getAllCategory(int type) {
    return database.getAllCategoryRepo(type);
  }

  @override
  void initState() {
    super.initState();
    if (widget.transactionWithCategory != null) {
      final data = widget.transactionWithCategory!;
      amountController.text = data.transaction.amount.toString();
      detailController.text = data.transaction.name;
      dateController.text =
          DateFormat('yyyy-MM-dd').format(data.transaction.transactionDate);
      type = data.category.type;
      isExpense = type == 0;
      selectedCategory = data.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambahkan Transaksi")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Switch(
                    value: isExpense,
                    onChanged: (value) {
                      setState(() {
                        isExpense = value;
                        type = value ? 0 : 1;
                        selectedCategory = null;
                      });
                    },
                    activeColor: Colors.red,
                    inactiveThumbColor: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Text(isExpense ? 'Pengeluaran' : 'Pemasukan'),
                ],
              ),

              TextFormField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Jumlah'),
              ),

              const SizedBox(height: 20),
              Text('Kategori', style: GoogleFonts.montserrat()),

              FutureBuilder<List<Category>>(
                future: getAllCategory(type),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final categories = snapshot.data!;
                  if (categories.isEmpty) {
                    return const Text('Kategori kosong');
                  }

                  selectedCategory ??= categories.first;

                  return DropdownButton<Category>(
                    isExpanded: true,
                    value: selectedCategory,
                    items: categories.map((c) {
                      return DropdownMenuItem(
                        value: c,
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedCategory = value);
                    },
                  );
                },
              ),

              TextFormField(
                controller: dateController,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Tanggal'),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2099),
                  );
                  if (picked != null) {
                    dateController.text =
                        DateFormat('yyyy-MM-dd').format(picked);
                  }
                },
              ),

              TextFormField(
                controller: detailController,
                decoration: const InputDecoration(labelText: 'Detail'),
              ),

              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    if (widget.transactionWithCategory == null) {
                      await insert(
                        int.parse(amountController.text),
                        DateTime.parse(dateController.text),
                        detailController.text,
                        selectedCategory!.id,
                      );
                    } else {
                      await update(
                        widget.transactionWithCategory!.transaction.id,
                        int.parse(amountController.text),
                        selectedCategory!.id,
                        DateTime.parse(dateController.text),
                        detailController.text,
                      );
                    }
                    Navigator.pop(context, true);
                  },
                  child: const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
