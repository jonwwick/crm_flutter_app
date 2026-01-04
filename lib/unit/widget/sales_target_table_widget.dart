import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/sales_target_table_model.dart';

class SalesTargetTableWidget extends StatelessWidget {
  final SalesTargetTableModel data;

  const SalesTargetTableWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'vi', symbol: '');
    final percentFormat = NumberFormat.decimalPercentPattern(
      locale: 'vi',
      decimalDigits: 2,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Tình hình thực hiện mục tiêu doanh số",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
              columnSpacing: 20,
              columns: const [
                DataColumn(
                  label: Text(
                    "Nhân viên",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    "Mục tiêu",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    "Đã thực hiện",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    "% Đã TH",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    "Còn thực hiện",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    "% Còn TH",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              rows: [
                // 1. Danh sách nhân viên
                ...data.list.map((item) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.blue[50],
                              backgroundImage:
                                  item.avatar != null
                                      ? NetworkImage(item.avatar!)
                                      : null,
                              child:
                                  item.avatar == null
                                      ? const Icon(Icons.person, size: 12)
                                      : null,
                            ),
                            const SizedBox(width: 8),
                            Text(item.name),
                          ],
                        ),
                      ),
                      DataCell(
                        Text(
                          item.target == 0
                              ? '-'
                              : currencyFormat.format(item.target),
                        ),
                      ),
                      DataCell(Text(currencyFormat.format(item.actual))),
                      DataCell(
                        Text(
                          item.percentDone == 0
                              ? '-'
                              : "${item.percentDone.toStringAsFixed(2)}%",
                        ),
                      ),
                      DataCell(
                        Text(
                          item.remaining == 0
                              ? '-'
                              : currencyFormat.format(item.remaining),
                        ),
                      ),
                      DataCell(
                        Text(
                          item.percentRemaining == 0
                              ? '-'
                              : "${item.percentRemaining.toStringAsFixed(2)}%",
                        ),
                      ),
                    ],
                  );
                }).toList(),

                // 2. Hàng Tổng (Footer)
                DataRow(
                  color: MaterialStateProperty.all(Colors.grey[50]),
                  cells: [
                    const DataCell(
                      Text(
                        "Tổng",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataCell(
                      Text(
                        currencyFormat.format(data.total.target),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataCell(
                      Text(
                        currencyFormat.format(data.total.actual),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataCell(
                      Text(
                        "${data.total.percentDone.toStringAsFixed(2)}%",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataCell(
                      Text(
                        currencyFormat.format(data.total.remaining),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataCell(
                      Text(
                        "${data.total.percentRemaining.toStringAsFixed(2)}%",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
