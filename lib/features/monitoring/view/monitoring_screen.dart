import 'package:crm_flutter_app/features/monitoring/bloc/monitoring_event.dart';
import 'package:crm_flutter_app/features/monitoring/bloc/monitoring_state.dart';
import 'package:crm_flutter_app/features/monitoring/model/monitoring_user.dart';
import 'package:crm_flutter_app/features/monitoring/view/employee_visit_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timeago/timeago.dart'
    as timeago; // Thêm package timeago vào pubspec.yaml
import '../bloc/monitoring_bloc.dart';
import '../repository/monitoring_repository.dart';
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';

class MonitoringScreen extends StatelessWidget {
  const MonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Cài đặt tiếng Việt cho timeago (Ví dụ: 1 phút trước)
    timeago.setLocaleMessages('vi', timeago.ViMessages());

    return BlocProvider(
      create:
          (context) => MonitoringBloc(
            repository: MonitoringRepository(
              authRepository: RepositoryProvider.of<AuthRepository>(context),
            ),
          )..add(FetchMonitoringList()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            "Giám sát nhân viên",
            style: TextStyle(color: Colors.black),
          ),
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: BlocBuilder<MonitoringBloc, MonitoringState>(
          builder: (context, state) {
            if (state is MonitoringLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is MonitoringError) {
              return Center(child: Text("Lỗi: ${state.message}"));
            } else if (state is MonitoringLoaded) {
              if (state.users.isEmpty) {
                return const Center(
                  child: Text("Không có nhân viên nào đang hoạt động."),
                );
              }
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<MonitoringBloc>().add(FetchMonitoringList());
                },
                child: ListView.separated(
                  itemCount: state.users.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final user = state.users[index];
                    return _buildUserItem(context, user);
                  },
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildUserItem(BuildContext context, MonitoringUser user) {
    // Xử lý hiển thị thời gian "x phút trước"
    String timeAgo = '';
    bool isOnline = false;
    if (user.lastActiveTime != null) {
      timeAgo = timeago.format(user.lastActiveTime!, locale: 'vi');
      // Nếu mới cập nhật trong vòng 5 phút thì coi như Online (chấm xanh)
      final diff = DateTime.now().difference(user.lastActiveTime!).inMinutes;
      isOnline = diff < 15;
    } else {
      timeAgo = 'Chưa hoạt động';
    }

    // Lấy 2 chữ cái đầu của tên làm Avatar
    String initials =
        user.name.isNotEmpty ? user.name.substring(0, 1).toUpperCase() : "NV";
    if (user.name.split(" ").length > 1) {
      initials =
          "${user.name.split(" ").first[0]}${user.name.split(" ").last[0]}"
              .toUpperCase();
    }

    return InkWell(
      onTap: () {
        // Chuyển sang màn hình lịch sử của nhân viên này
        Navigator.push(
          context, // context này cần lấy từ build method chính
          MaterialPageRoute(
            builder: (_) => EmployeeVisitHistoryScreen(employee: user),
          ),
        );
      },
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // 1. Avatar
            Stack(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.grey[200],
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),

            // 2. Tên & Thời gian
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timeAgo,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            // 3. Pin (Chỉ hiển thị nếu có dữ liệu)
            if (user.batteryLevel != null) ...[
              Icon(
                _getBatteryIcon(user.batteryLevel!),
                size: 16,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 4),
              Text(
                "${user.batteryLevel}%",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getBatteryIcon(int level) {
    if (level >= 90) return Icons.battery_full;
    if (level >= 60) return Icons.battery_6_bar;
    if (level >= 50) return Icons.battery_5_bar;
    if (level >= 30) return Icons.battery_3_bar;
    if (level >= 10) return Icons.battery_1_bar;
    return Icons.battery_alert;
  }
}
