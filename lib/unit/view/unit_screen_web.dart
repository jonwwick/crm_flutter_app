import 'package:crm_flutter_app/unit/bloc/unit_event.dart';
import 'package:crm_flutter_app/unit/bloc/unit_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/unit_bloc.dart';
import '../model/unit_model.dart';
import '../repository/unit_repository.dart';
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';

class UnitScreenWeb extends StatelessWidget {
  const UnitScreenWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => UnitBloc(
            repository: UnitRepository(
              authRepository: RepositoryProvider.of<AuthRepository>(context),
            ),
          )..add(LoadUnits()),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: BlocConsumer<UnitBloc, UnitState>(
          listener: (context, state) {
            if (state is UnitError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is UnitLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            // Mặc định danh sách rỗng nếu chưa có dữ liệu
            List<UnitModel> units = [];
            UnitModel? selectedUnit;

            if (state is UnitListLoaded) {
              units = state.units;
              selectedUnit = state.selectedUnit;
            }

            return Row(
              children: [
                // --- CỘT TRÁI: DANH SÁCH ĐƠN VỊ ---
                Expanded(
                  flex: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      border: const Border(
                        right: BorderSide(color: Colors.grey, width: 0.5),
                      ),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.add),
                            label: const Text("Tạo Đơn Vị Mới"), // Đã đổi tên
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 45),
                              backgroundColor: Colors.blue[700],
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => _showCreateDialog(context),
                          ),
                        ),
                        Expanded(
                          child:
                              units.isEmpty
                                  ? const Center(
                                    child: Text("Chưa có đơn vị nào"),
                                  )
                                  : ListView.builder(
                                    itemCount: units.length,
                                    itemBuilder: (context, index) {
                                      final unit = units[index];
                                      final isSelected =
                                          selectedUnit?.id == unit.id;

                                      return Card(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        elevation: isSelected ? 2 : 0,
                                        color:
                                            isSelected
                                                ? Colors.blue[50]
                                                : Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          side:
                                              isSelected
                                                  ? const BorderSide(
                                                    color: Colors.blue,
                                                  )
                                                  : BorderSide.none,
                                        ),
                                        child: ListTile(
                                          title: Text(
                                            unit.name,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color:
                                                  isSelected
                                                      ? Colors.blue[800]
                                                      : Colors.black87,
                                            ),
                                          ),
                                          subtitle: Text("Mã: ${unit.code}"),
                                          trailing: const Icon(
                                            Icons.arrow_forward_ios,
                                            size: 14,
                                            color: Colors.grey,
                                          ),
                                          onTap: () {
                                            // Gửi sự kiện chọn đơn vị
                                            context.read<UnitBloc>().add(
                                              SelectUnit(unit.id),
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),

                // --- CỘT PHẢI: CHI TIẾT ---
                Expanded(
                  flex: 3,
                  child:
                      selectedUnit == null
                          ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.business,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  "Chọn một Đơn vị để xem chi tiết",
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          )
                          : _buildUnitDetail(context, selectedUnit),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildUnitDetail(BuildContext context, UnitModel unit) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Đơn vị: ${unit.name}", // Đã đổi tên
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Mã đơn vị: ${unit.code}",
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),

              ElevatedButton.icon(
                icon: const Icon(Icons.person_add),
                label: const Text("Thêm thành viên"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
                onPressed: () => _showAddMemberDialog(context, unit.id),
              ),
            ],
          ),
          const SizedBox(height: 32),

          const Text(
            "Danh sách nhân sự",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
                  columns: const [
                    DataColumn(
                      label: Text(
                        "ID",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        "Họ và Tên",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        "Email",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        "Trạng thái",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                  rows:
                      unit.members.map((member) {
                        return DataRow(
                          cells: [
                            DataCell(Text("#${member.id}")),
                            DataCell(
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor:
                                        member.isLeader
                                            ? Colors.orange
                                            : Colors.blueAccent,
                                    child: Icon(
                                      member.isLeader
                                          ? Icons.star
                                          : Icons.person,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    member.name,
                                    style: TextStyle(
                                      fontWeight:
                                          member.isLeader
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(Text(member.email)),
                            // Hiển thị Badge trạng thái đẹp mắt
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      member.status == 'active'
                                          ? Colors.green[100]
                                          : Colors.red[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  member.status == 'active'
                                      ? 'Hoạt động'
                                      : 'Đã khóa',
                                  style: TextStyle(
                                    color:
                                        member.status == 'active'
                                            ? Colors.green[800]
                                            : Colors.red[800],
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Dialog Tạo Unit (Đã đổi tên)
  void _showCreateDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Tạo Đơn Vị Mới"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: "Tên đơn vị (VD: Chi nhánh HN)",
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(
                    labelText: "Mã đơn vị (VD: CN_HN)",
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Hủy"),
              ),
              ElevatedButton(
                onPressed: () {
                  context.read<UnitBloc>().add(
                    CreateUnitEvent(nameCtrl.text, codeCtrl.text),
                  );
                  Navigator.pop(context);
                },
                child: const Text("Tạo"),
              ),
            ],
          ),
    );
  }

  // Dialog Thêm Thành Viên
  void _showAddMemberDialog(BuildContext context, int unitId) {
    final userIdCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text("Thêm nhân sự"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Nhập ID của nhân viên muốn thêm vào đơn vị này:"),
              const SizedBox(height: 10),
              TextField(
                controller: userIdCtrl,
                decoration: const InputDecoration(
                  labelText: "ID Nhân viên",
                  hintText: "Ví dụ: 5",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Hủy"),
            ),
            ElevatedButton(
              onPressed: () {
                if (userIdCtrl.text.isEmpty) return;

                // Gửi event đơn giản
                context.read<UnitBloc>().add(
                  AddMemberEvent(unitId, int.parse(userIdCtrl.text)),
                );
                Navigator.pop(context);
              },
              child: const Text("Thêm ngay"),
            ),
          ],
        );
      },
    );
  }
}
