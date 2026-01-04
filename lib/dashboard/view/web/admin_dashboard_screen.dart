import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/features/admin_management/view/web/dashboard_overview_screen.dart';
import 'package:crm_flutter_app/features/admin_management/view/web/user_management_screen_web.dart';
import 'package:crm_flutter_app/unit/view/unit_screen_web.dart';
import 'package:crm_flutter_app/unit/view/unit_target_screen_web.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_event.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0; // Tab đang chọn

  // Danh sách các màn hình con bên phải
  final List<Widget> _pages = [
    const DashboardOverviewScreen(),
    const UserManagementScreenWeb(),
    const Center(
      child: Text("Quản lý Đơn hàng", style: TextStyle(fontSize: 24)),
    ),
    const UnitTargetScreenWeb(),
    const UnitScreenWeb(),
  ];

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthInitial) {
            // Đóng tất cả màn hình và quay về login
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
        child: Row(
          children: [
            // --- PHẦN 1: SIDEBAR (MENU TRÁI) ---
            NavigationRail(
              backgroundColor: Colors.blueGrey[50],
              extended: true, // Hiển thị menu rộng (có chữ)
              selectedIndex: _selectedIndex,
              onDestinationSelected: (int index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              leading: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Icon(
                  Icons.admin_panel_settings,
                  size: 40,
                  color: Colors.blue,
                ),
              ),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20.0),
                    child: TextButton.icon(
                      onPressed: () {
                        _showLogoutDialog(context);
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text("Đăng xuất"),
                    ),
                  ),
                ),
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard),
                  label: Text('Dashboard'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.people),
                  label: Text('Nhân viên'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.shopping_cart),
                  label: Text('Đơn hàng'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.groups), // Icon đội nhóm
                  label: Text('Mục tiêu doanh số'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.groups), // Icon đội nhóm
                  label: Text('Quản lí đơn vị'),
                ),
              ],
            ),

            // --- PHẦN 2: CONTENT (NỘI DUNG PHẢI) ---
            Expanded(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(20),
                child:
                    _pages[_selectedIndex], // Hiển thị nội dung tương ứng tab
              ),
            ),
          ],
        ),
      ),
    );
  }
}
