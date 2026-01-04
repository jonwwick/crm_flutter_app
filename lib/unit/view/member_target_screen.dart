// ... imports

import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/dashboard/repository/member_target.dart';
import 'package:crm_flutter_app/unit/bloc/unit_bloc.dart';
import 'package:crm_flutter_app/unit/bloc/unit_event.dart';
import 'package:crm_flutter_app/unit/bloc/unit_state.dart';
import 'package:crm_flutter_app/unit/repository/unit_repository.dart';
import 'package:crm_flutter_app/unit/widget/edit_target_sale.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MemberTargetScreen extends StatefulWidget {
  final int unitId;
  final String unitName; // Truyền tên phòng ban sang để hiển thị tiêu đề

  const MemberTargetScreen({
    super.key,
    required this.unitId,
    required this.unitName,
  });

  @override
  State<MemberTargetScreen> createState() => _MemberTargetScreenState();
}

class _MemberTargetScreenState extends State<MemberTargetScreen> {
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => UnitBloc(
            repository: UnitRepository(
              authRepository: RepositoryProvider.of<AuthRepository>(context),
            ),
          )..add(
            LoadMemberTargetsEvent(
              widget.unitId,
              _selectedMonth,
              _selectedYear,
            ),
          ), // Event load nhân viên
      child: Scaffold(
        appBar: AppBar(title: Text("KPI Nhân viên - ${widget.unitName}")),
        body: Builder(
          builder: (ctx) {
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // --- BỘ LỌC THỜI GIAN (Giống màn hình trước) ---
                  _buildFilterHeader(ctx),
                  const SizedBox(height: 20),

                  // --- BẢNG DỮ LIỆU NHÂN VIÊN ---
                  Expanded(
                    child: BlocBuilder<UnitBloc, UnitState>(
                      builder: (context, state) {
                        if (state is UnitLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        // 2. Có lỗi -> Hiện thông báo đỏ
                        if (state is UnitError) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 40,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  state.message,
                                  style: const TextStyle(color: Colors.red),
                                ),
                                const SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: () {
                                    // Nút thử lại
                                    context.read<UnitBloc>().add(
                                      LoadMemberTargetsEvent(
                                        widget.unitId,
                                        _selectedMonth,
                                        _selectedYear,
                                      ),
                                    );
                                  },
                                  child: const Text("Thử lại"),
                                ),
                              ],
                            ),
                          );
                        }

                        // 3. Thành công -> Hiện bảng
                        if (state is MemberTargetsLoaded) {
                          if (state.members.isEmpty) {
                            return const Center(
                              child: Text("Đơn vị này chưa có nhân viên nào."),
                            );
                          }
                          return _buildMemberTable(context, state.members);
                        }

                        // 4. Trạng thái mặc định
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

  Widget _buildMemberTable(
    BuildContext context,
    List<MemberTargetModel> members,
  ) {
    return SingleChildScrollView(
      child: DataTable(
        columns: const [
          DataColumn(label: Text("Tên nhân viên")),
          DataColumn(label: Text("Tháng")),
          DataColumn(label: Text("Quý")),
          DataColumn(label: Text("Năm")),
          DataColumn(label: Text("Lưu")),
        ],
        rows:
            members.map((member) {
              double newM = member.monthTarget;
              double newQ = member.quarterTarget;
              double newY = member.yearTarget;

              return DataRow(
                cells: [
                  DataCell(
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          member.email,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // --- Các ô nhập liệu (Tái sử dụng EditableTargetCell) ---
                  DataCell(
                    SizedBox(
                      width: 100,
                      child: EditableTargetCell(
                        initialValue: member.monthTarget,
                        onChanged: (val) => newM = double.tryParse(val) ?? 0,
                      ),
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: 100,
                      child: EditableTargetCell(
                        initialValue: member.quarterTarget,
                        onChanged: (val) => newQ = double.tryParse(val) ?? 0,
                      ),
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: 100,
                      child: EditableTargetCell(
                        initialValue: member.yearTarget,
                        onChanged: (val) => newY = double.tryParse(val) ?? 0,
                      ),
                    ),
                  ),

                  // --- Nút Lưu ---
                  DataCell(
                    IconButton(
                      icon: const Icon(Icons.save, color: Colors.green),
                      onPressed: () {
                        context.read<UnitBloc>().add(
                          SaveMemberTargetEvent(
                            unitId: widget.unitId,
                            userId: member.userId,
                            month: _selectedMonth,
                            year: _selectedYear,
                            monthAmount: newM,
                            quarterAmount: newQ,
                            yearAmount: newY,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            }).toList(),
      ),
    );
  }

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
                LoadMemberTargetsEvent(widget.unitId, _selectedMonth, val!),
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
                LoadMemberTargetsEvent(widget.unitId, val!, _selectedYear),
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
                      LoadMemberTargetsEvent(
                        widget.unitId,
                        _selectedMonth,
                        _selectedYear,
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}
