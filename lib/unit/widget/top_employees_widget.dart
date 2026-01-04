import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/top_employee_model.dart';

class TopEmployeesWidget extends StatelessWidget {
  final List<TopEmployeeModel> employees;

  const TopEmployeesWidget({super.key, required this.employees});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '',
      decimalDigits: 0,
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
            "Nhân viên xuất sắc",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),

          if (employees.isEmpty)
            const Center(
              child: Text(
                "Chưa có dữ liệu",
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(), // Để scroll theo trang chính
              itemCount: employees.length,
              separatorBuilder: (ctx, index) => const SizedBox(height: 15),
              itemBuilder: (ctx, index) {
                final emp = employees[index];
                return Row(
                  children: [
                    // 1. Avatar
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.grey[100],
                      backgroundImage:
                          emp.avatar != null ? NetworkImage(emp.avatar!) : null,
                      child:
                          emp.avatar == null
                              ? const Icon(Icons.person, color: Colors.grey)
                              : null,
                    ),
                    const SizedBox(width: 15),

                    // 2. Tên & Phòng ban
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${emp.rank}. ${emp.name}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            emp.unitName,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // 3. Doanh số (Màu xanh lá)
                    Text(
                      currencyFormat.format(emp.totalSales),
                      style: const TextStyle(
                        color: Color(0xFF2ECC71), // Màu xanh lá giống hình
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
