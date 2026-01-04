import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_event.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thiết lập'),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_outlined),
        ),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          // ✅ Lắng nghe khi logout thành công
          if (state is AuthInitial) {
            // Đóng tất cả màn hình và quay về login
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
        child: ListView(
          children: [
            // ✅ Đăng xuất
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Đăng xuất',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () => _showLogoutDialog(context),
            ),

            const Divider(),

            // ✅ Các mục khác (optional)
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Thông tin cá nhân'),
              onTap: () {},
            ),

            ListTile(
              leading: const Icon(Icons.language_outlined),
              title: const Text('Ngôn ngữ'),
              trailing: const Text('Tiếng Việt'),
              onTap: () {},
            ),

            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Thông báo'),
              trailing: Switch(value: true, onChanged: (val) {}),
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Về ứng dụng'),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Hiển thị dialog xác nhận đăng xuất
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Xác nhận đăng xuất'),
            content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Hủy'),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () {
                  Navigator.of(dialogContext).pop(); // Đóng dialog
                  context.read<AuthBloc>().add(
                    LogoutButtonPressed(),
                  ); // ✅ Đăng xuất
                },
                child: const Text('Đăng xuất'),
              ),
            ],
          ),
    );
  }
}
