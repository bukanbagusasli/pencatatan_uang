import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/database.dart';
import '../models/transaction_with_category.dart';
import 'transaction_page.dart';

class HomePage extends StatefulWidget {
  final DateTime selectedDate;
  const HomePage({super.key, required this.selectedDate});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AppDb database = AppDb();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<TransactionWithCategory>>(
      stream: database.getTransactionByDateRepo(widget.selectedDate),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.data!.isEmpty) {
          return const Center(child: Text("Data transaksi masih kosong"));
        }

        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final data = snapshot.data![index];

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Card(
                elevation: 10,
                child: ListTile(
                  leading: Icon(
                    data.category.type == 2
                        ? Icons.upload
                        : Icons.download,
                    color: data.category.type == 2
                        ? Colors.red
                        : Colors.green,
                  ),
                  title: Text(
                    "Rp ${data.transaction.amount}",
                    style: GoogleFonts.montserrat(),
                  ),
                  subtitle: Text(
                    "${data.category.name} (${data.transaction.name})",
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TransactionPage(
                                transactionWithCategory: data,
                              ),
                            ),
                          ).then((_) => setState(() {}));
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          await database.deleteTransactionRepo(
                            data.transaction.id,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
