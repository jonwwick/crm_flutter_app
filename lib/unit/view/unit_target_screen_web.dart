import 'package:crm_flutter_app/unit/bloc/unit_event.dart';
import 'package:crm_flutter_app/unit/bloc/unit_state.dart';
import 'package:crm_flutter_app/unit/view/member_target_screen.dart';
import 'package:crm_flutter_app/unit/widget/edit_target_sale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/unit_bloc.dart';
import '../model/unit_target_model.dart';
import '../repository/unit_repository.dart';
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';

class UnitTargetScreenWeb extends StatefulWidget {
  const UnitTargetScreenWeb({super.key});

  @override
  State<UnitTargetScreenWeb> createState() => _UnitTargetScreenWebState();
}

class _UnitTargetScreenWebState extends State<UnitTargetScreenWeb> {
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    // Khởi tạo Bloc và load dữ liệu ngay khi vào màn hình
    return BlocProvider(
      create:
          (context) => UnitBloc(
            repository: UnitRepository(
              authRepository: RepositoryProvider.of<AuthRepository>(context),
            ),
          )..add(LoadUnitTargetsEvent(_selectedMonth, _selectedYear)),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Builder(
          builder: (ctx) {
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- 1. HEADER BỘ LỌC ---
                  _buildFilterHeader(ctx),
                  const SizedBox(height: 20),

                  // --- 2. BẢNG DỮ LIỆU ---
                  Expanded(
                    child: BlocBuilder<UnitBloc, UnitState>(
                      builder: (context, state) {
                        if (state is UnitTargetsLoaded) {
                          return _buildDataTable(context, state.targets);
                        }
                        return const Center(child: CircularProgressIndicator());
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Widget Bộ lọc (Năm, Tháng)
  Widget _buildFilterHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          const Text(
            "Thời gian: ",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(width: 10),

          // Dropdown Năm
          DropdownButton<int>(
            value: _selectedYear,
            items:
                [2024, 2025, 2026]
                    .map((y) => DropdownMenuItem(value: y, child: Text("$y")))
                    .toList(),
            onChanged: (val) {
              setState(() => _selectedYear = val!);
              // 🔥 KHI CHỌN NĂM -> GỌI BLOC LOAD LẠI NGAY
              context.read<UnitBloc>().add(
                LoadUnitTargetsEvent(_selectedMonth, val!),
              );
            },
          ),
          const SizedBox(width: 20),

          // Dropdown Tháng
          DropdownButton<int>(
            value: _selectedMonth,
            items:
                List.generate(12, (i) => i + 1)
                    .map(
                      (m) =>
                          DropdownMenuItem(value: m, child: Text("Tháng $m")),
                    )
                    .toList(),
            onChanged: (val) {
              setState(() => _selectedMonth = val!);
              // 🔥 KHI CHỌN THÁNG -> GỌI BLOC LOAD LẠI NGAY
              // Đây chính là tính năng bạn yêu cầu: Chọn T2 -> Load T2
              context.read<UnitBloc>().add(
                LoadUnitTargetsEvent(val!, _selectedYear),
              );
            },
          ),

          const Spacer(),

          // Nút Lọc / Refresh
          Builder(
            // Dùng Builder để lấy context chứa UnitBloc
            builder:
                (ctx) => ElevatedButton.icon(
                  icon: const Icon(Icons.filter_list),
                  label: const Text("Xem dữ liệu"),
                  onPressed: () {
                    ctx.read<UnitBloc>().add(
                      LoadUnitTargetsEvent(_selectedMonth, _selectedYear),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }

  // Widget Bảng Dữ liệu
  Widget _buildDataTable(BuildContext context, List<UnitTargetModel> targets) {
    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '',
      decimalDigits: 0,
    );

    // Tính tổng cho hàng cuối cùng (Footer)
    double totalMonth = 0;
    double totalQuarter = 0;
    double totalYear = 0;
    for (var t in targets) {
      totalMonth += t.monthTarget;
      totalQuarter += t.quarterTarget;
      totalYear += t.yearTarget;
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
              columnSpacing: 20,
              dataRowHeight: 60, // Tăng chiều cao dòng để chứa ô nhập liệu
              columns: [
                const DataColumn(
                  label: Text(
                    "Mã đơn vị",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const DataColumn(
                  label: Text(
                    "Tên đơn vị",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    "Tháng $_selectedMonth",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  numeric: true,
                ),
                const DataColumn(
                  label: Text(
                    "Quý này",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  numeric: true,
                ),
                const DataColumn(
                  label: Text(
                    "Cả năm",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  numeric: true,
                ),
                const DataColumn(
                  label: Text(
                    "Hành động",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
                const DataColumn(
                  label: Text(
                    "Chi tiết",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
              rows: [
                // 1. Các dòng dữ liệu (Có thể chỉnh sửa)
                ...targets.map((item) {
                  // Biến tạm để lưu giá trị mới khi người dùng nhập
                  double newMonthTarget = item.monthTarget;
                  double newQuarterTarget = item.quarterTarget;
                  double newYearTarget = item.yearTarget;

                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          item.code,
                          style: const TextStyle(color: Colors.blue),
                        ),
                      ),
                      DataCell(
                        Text(
                          item.name,
                          style: const TextStyle(color: Colors.blue),
                        ),
                      ),

                      // --- Ô nhập liệu Tháng ---
                      DataCell(
                        SizedBox(
                          width: 120, // Đặt chiều rộng cố định
                          child: EditableTargetCell(
                            initialValue: item.monthTarget,
                            onChanged:
                                (val) =>
                                    newMonthTarget = double.tryParse(val) ?? 0,
                          ),
                        ),
                      ),

                      // --- Ô nhập liệu Quý ---
                      DataCell(
                        SizedBox(
                          width: 120,
                          child: EditableTargetCell(
                            initialValue: item.quarterTarget,
                            onChanged:
                                (val) =>
                                    newQuarterTarget =
                                        double.tryParse(val) ?? 0,
                          ),
                        ),
                      ),

                      // --- Ô nhập liệu Năm ---
                      DataCell(
                        SizedBox(
                          width: 120,
                          child: EditableTargetCell(
                            initialValue: item.yearTarget,
                            onChanged:
                                (val) =>
                                    newYearTarget = double.tryParse(val) ?? 0,
                          ),
                        ),
                      ),

                      // --- Nút Lưu ---
                      DataCell(
                        IconButton(
                          icon: const Icon(
                            Icons.save,
                            color: Colors.green,
                            size: 24,
                          ),
                          tooltip: "Lưu thay đổi",
                          onPressed: () {
                            // Gọi API lưu batch (cả 3 giá trị)
                            context.read<UnitBloc>().add(
                              SaveBatchTargetsEvent(
                                unitId: item.id,
                                month: _selectedMonth,
                                year: _selectedYear,
                                monthAmount: newMonthTarget,
                                quarterAmount: newQuarterTarget,
                                yearAmount: newYearTarget,
                              ),
                            );

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Đang lưu chỉ tiêu cho ${item.name}...",
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      DataCell(
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => MemberTargetScreen(
                                      unitId: item.id,
                                      unitName: item.name,
                                    ),
                              ),
                            );
                          },
                          icon: Icon(Icons.visibility_outlined),
                        ),
                      ),
                    ],
                  );
                }),

                // 2. Dòng TỔNG SỐ (Footer - Không sửa được)
                DataRow(
                  color: MaterialStateProperty.all(Colors.grey[50]),
                  cells: [
                    const DataCell(
                      Text(
                        "Tổng số",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const DataCell(Text("")),
                    DataCell(
                      Text(
                        currencyFormat.format(totalMonth),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataCell(
                      Text(
                        currencyFormat.format(totalQuarter),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataCell(
                      Text(
                        currencyFormat.format(totalYear),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const DataCell(Text("")),
                    const DataCell(Text("")),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Dialog Sửa Chỉ Tiêu
  void _showEditTargetDialog(BuildContext context, UnitTargetModel item) {
    final amountCtrl = TextEditingController(
      text: item.monthTarget.toInt().toString(),
    );

    // Lưu ý: Cần lấy Bloc trước khi showDialog vì Dialog dùng context khác
    final unitBloc = context.read<UnitBloc>();

    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text("Sửa chỉ tiêu: ${item.name}"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Tháng $_selectedMonth / $_selectedYear",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: amountCtrl,
                  decoration: const InputDecoration(
                    labelText: "Chỉ tiêu mới (VNĐ)",
                    border: OutlineInputBorder(),
                    suffixText: "VNĐ",
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Hủy"),
              ),
              ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(amountCtrl.text) ?? 0;

                  // Gọi API đặt chỉ tiêu (Hàm SetTargetEvent bạn đã làm ở bước trước)
                  unitBloc.add(
                    SetTargetEvent(
                      item.id,
                      _selectedMonth,
                      _selectedYear,
                      amount,
                    ),
                  );

                  Navigator.pop(ctx);

                  // Đợi xíu rồi reload lại bảng để thấy số mới
                  Future.delayed(const Duration(milliseconds: 500), () {
                    unitBloc.add(
                      LoadUnitTargetsEvent(_selectedMonth, _selectedYear),
                    );
                  });
                },
                child: const Text("Lưu thay đổi"),
              ),
            ],
          ),
    );
  }
}
