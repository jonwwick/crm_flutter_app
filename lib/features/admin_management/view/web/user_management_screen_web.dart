import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/user_management_bloc.dart';
import '../../model/user_model.dart';
import '../../repository/user_management_repository.dart';

class UserManagementScreenWeb extends StatelessWidget {
  const UserManagementScreenWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => UserManagementBloc(
            repository: RepositoryProvider.of<UserManagementRepository>(
              context,
            ),
          )..add(LoadUsersEvent()), // Tự động load khi mở màn hình
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Quản lý nhân viên & Phân quyền",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: BlocBuilder<UserManagementBloc, UserState>(
                  builder: (context, state) {
                    if (state is UserLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is UserError) {
                      return Center(child: Text("Lỗi: ${state.message}"));
                    } else if (state is UserLoaded) {
                      return _buildUserTable(context, state.users);
                    }
                    return Container();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserTable(BuildContext context, List<UserModel> users) {
    return Card(
      elevation: 2,
      child: SizedBox(
        width: double.infinity,
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(Colors.grey[200]),
          columns: const [
            DataColumn(
              label: Text("ID", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text(
                "Tên nhân viên",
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
                "Vai trò (Role)",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                "Trạng thái",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                "Hành động",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
          rows:
              users.map((user) {
                return DataRow(
                  cells: [
                    DataCell(Text("#${user.id}")),
                    DataCell(
                      Row(
                        children: [
                          const Icon(Icons.account_circle, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                            user.name,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    DataCell(Text(user.email)),
                    // Hiển thị Role có màu sắc
                    DataCell(
                      Chip(
                        label: Text(user.role.toUpperCase()),
                        backgroundColor:
                            user.role == 'admin'
                                ? Colors.blue[100]
                                : Colors.green[100],
                      ),
                    ),
                    // Hiển thị Status
                    DataCell(
                      Text(
                        user.status == 'active' ? 'Đang hoạt động' : 'Đã khóa',
                        style: TextStyle(
                          color:
                              user.status == 'active'
                                  ? Colors.green
                                  : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataCell(
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        tooltip: "Chỉnh sửa quyền",
                        onPressed: () {
                          _showEditDialog(context, user);
                        },
                      ),
                    ),
                  ],
                );
              }).toList(),
        ),
      ),
    );
  }

  // Dialog để sửa quyền
  void _showEditDialog(BuildContext context, UserModel user) {
    String selectedRole = user.role;
    String selectedStatus = user.status;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text("Chỉnh sửa: ${user.name}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Chọn Role
              DropdownButtonFormField<String>(
                value: selectedRole,
                decoration: const InputDecoration(labelText: "Vai trò"),
                items:
                    ['admin', 'manager', 'sale', 'shipper'].map((role) {
                      return DropdownMenuItem(
                        value: role,
                        child: Text(role.toUpperCase()),
                      );
                    }).toList(),
                onChanged: (val) => selectedRole = val!,
              ),
              const SizedBox(height: 16),
              // Chọn Status
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: const InputDecoration(labelText: "Trạng thái"),
                items: const [
                  DropdownMenuItem(value: 'active', child: Text("Hoạt động")),
                  DropdownMenuItem(
                    value: 'inactive',
                    child: Text("Khóa tài khoản"),
                  ),
                ],
                onChanged: (val) => selectedStatus = val!,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Hủy"),
            ),
            ElevatedButton(
              onPressed: () {
                // Gửi event update user
                context.read<UserManagementBloc>().add(
                  UpdateUserEvent(user.id, selectedRole, selectedStatus),
                );
                Navigator.pop(dialogContext);
              },
              child: const Text("Lưu thay đổi"),
            ),
          ],
        );
      },
    );
  }
}
