import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/auth/view/login_screen.dart';
import 'package:crm_flutter_app/dashboard/view/mobile/settings_screen.dart';
import 'package:crm_flutter_app/features/activity/model/activity_model.dart';
import 'package:crm_flutter_app/features/activity/view/activity_list_screen.dart';
import 'package:crm_flutter_app/features/contact/views/list_contact_sreen.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/lead/view/lead_list_screen.dart';
import 'package:crm_flutter_app/features/opportunity/view/opportunity_list_screen.dart';
import 'package:crm_flutter_app/features/order/view/Invite_user_screen.dart';
import 'package:crm_flutter_app/features/route/view/route_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OtherScreen extends StatelessWidget {
  const OtherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthInitial) {
          // Đăng xuất thành công, quay về LoginScreen
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false, // Xóa toàn bộ stack
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Text(
            'Khác',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          actions: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.help_outline),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_none),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                ),
              ],
            ),
          ],
          centerTitle: true,
        ),
        backgroundColor: const Color.fromARGB(255, 226, 223, 223),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 16),
                _buildUserProfile(),
                const SizedBox(height: 16),
                _buildFeatureGrid(context),
                const SizedBox(height: 16),
                _buildCustomizeButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Trong class OtherScreen (Không cần sửa build method)

  // Cập nhật hàm _buildUserProfile
  Widget _buildUserProfile() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        String name = 'Đang tải...';
        String code = 'NVxxxxxx';
        String initials = 'NN';

        // 1. Lấy dữ liệu từ AuthSuccess State
        if (state is AuthSuccess && state.user != null) {
          final user = state.user!;
          name = user.name ?? 'Chưa đặt tên';
          code = user.email ?? 'NV-';

          // Tạo chữ cái viết tắt (Initials)
          if (user.name != null && user.name!.isNotEmpty) {
            final parts = user.name!.split(' ');
            if (parts.length > 1) {
              // Lấy chữ cái đầu của từ đầu và từ cuối
              initials = "${parts.first[0]}${parts.last[0]}".toUpperCase();
            } else {
              // Chỉ có 1 từ
              initials = user.name![0].toUpperCase();
            }
          }
        }

        // 2. Trả về giao diện với dữ liệu đã được load
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16.0),
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: ListTile(
            leading: CircleAvatar(
              radius: 30,
              backgroundColor:
                  Colors.blueAccent, // Đổi màu để khác màu cố định cũ
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              // Hiển thị tên và mã nhân viên
              '$name ($code)',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text('My Company'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Chuyển sang màn hình Hồ sơ cá nhân
            },
          ),
        );
      },
    );
  }

  Widget _buildFeatureGrid(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 8,
          children: [
            _buildGridItem(
              Icons.route_outlined,
              'Đi tuyến',
              Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => MultiBlocProvider(
                          providers: [
                            // Cung cấp các BLoC cần thiết
                            BlocProvider.value(value: context.read<AuthBloc>()),
                            BlocProvider.value(
                              value: context.read<CustomerBloc>(),
                            ),
                            // ...
                          ],
                          child: const RouteScreen(),
                        ),
                  ),
                );
              },
            ),

            _buildGridItem(
              Icons.check_box_outlined,
              'Nhiệm vụ',
              Colors.yellow,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (_) => const ActivityListScreen(
                          filterType: ActivityType.task, // <-- Truyền loại
                        ),
                  ),
                );
              },
            ),
            _buildGridItem(
              Icons.calendar_today_outlined,
              'Lịch hẹn',
              Colors.deepPurple,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (_) => const ActivityListScreen(
                          filterType: ActivityType.meeting, // <-- Truyền loại
                        ),
                  ),
                );
              },
            ),
            _buildGridItem(
              Icons.call_outlined,
              'Cuộc gọi',
              Colors.green,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (_) => const ActivityListScreen(
                          filterType: ActivityType.call, // <-- Truyền loại
                        ),
                  ),
                );
              },
            ),
            _buildGridItem(
              Icons.contacts_outlined,
              'Liên hệ',
              Colors.green,
              onTap: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => ContactListScreen()));
              },
            ),
            _buildGridItem(
              Icons.lightbulb_outline,
              'KH tiềm năng',
              Colors.blue,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    settings: const RouteSettings(name: '/lead_list'),
                    builder: (_) => const LeadListScreen(),
                  ),
                );
              },
            ),
            _buildGridItem(
              Icons.work_outline,
              'Cơ hội bán hàng',
              Colors.yellow,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => OpportunityListScreen()),
                );
              },
            ),
            if (context.read<AuthBloc>().state is AuthSuccess &&
                (context.read<AuthBloc>().state as AuthSuccess).user?.role ==
                    'admin')
              _buildGridItem(
                Icons.person_add_alt_1,
                'Thêm NV',
                Colors.pink,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const InviteUserScreen()),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(
    IconData icon,
    String label,
    Color color, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(fontSize: 12),
            maxLines: 2,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCustomizeButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 206, 206, 210),
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Tùy chỉnh', style: TextStyle(color: Colors.black)),
        ),
      ),
    );
  }
}
