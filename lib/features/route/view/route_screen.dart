import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/view/list_customer_sceen.dart';
import 'package:crm_flutter_app/features/monitoring/view/monitoring_screen.dart';
import 'package:crm_flutter_app/features/route/bloc/route_stats_bloc.dart';
import 'package:crm_flutter_app/features/route/bloc/route_stats_event.dart';
import 'package:crm_flutter_app/features/route/bloc/route_stats_state.dart';
import 'package:crm_flutter_app/features/route/view/visited_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RouteScreen extends StatefulWidget {
  const RouteScreen({super.key});

  @override
  State<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends State<RouteScreen> {
  @override
  void initState() {
    super.initState();
    // Gọi API ngay khi vào màn hình
    context.read<RouteStatsBloc>().add(FetchRouteStats());
  }

  @override
  Widget build(BuildContext context) {
    // Lấy Role người dùng
    String userRole = 'sale';
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthSuccess) {
      userRole = authState.user?.role ?? 'sale';
    }
    final isAdmin = userRole == 'admin';

    // Mock data số lượng (Bạn có thể gọi API sau)
    int totalCustomers = 4;
    int notVisited = 0;
    int visited = 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Đi tuyến',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: () {
              context.read<RouteStatsBloc>().add(FetchRouteStats());
            },
          ),
        ],
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: Colors.white,
      body: BlocBuilder<RouteStatsBloc, RouteStatsState>(
        builder: (context, state) {
          if (state is RouteStatsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Trạng thái Lỗi
          if (state is RouteStatsFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text("Lỗi: ${state.error}"),
                  ElevatedButton(
                    onPressed:
                        () => context.read<RouteStatsBloc>().add(
                          FetchRouteStats(),
                        ),
                    child: const Text("Thử lại"),
                  ),
                ],
              ),
            );
          }
          if (state is RouteStatsLoaded) {
            final isAdmin = state.userRole == 'admin';
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // 1. DS Khách hàng (Màu Xanh Dương)
                  _buildRouteCard(
                    title: 'DS Khách hàng',
                    count: '${state.totalCustomers}',
                    icon: Icons.business, // Icon tòa nhà
                    color: const Color(0xFF2962FF), // Xanh dương đậm
                    onTap: () {
                      // Mở danh sách khách hàng (Có thể truyền thêm tham số lọc)
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => BlocProvider.value(
                                value: BlocProvider.of<CustomerBloc>(context),
                                child: const CustomerListScreen(
                                  isRouteMode: true,
                                ),
                              ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  // 3. Đã ghé thăm (Màu Xanh Lá)
                  _buildRouteCard(
                    title: 'Đã ghé thăm',
                    count: '${state.visited}',
                    icon: Icons.assignment_turned_in_outlined,
                    color: const Color(0xFF66BB6A), // Xanh lá
                    iconBadge: Icons.check_circle,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          // Nhớ import file VisitedListScreen vừa tạo
                          builder: (_) => const VisitedListScreen(),
                        ),
                      );
                    },
                  ),

                  // 4. Giám sát (Màu Đỏ - CHỈ HIỆN KHI LÀ ADMIN)
                  if (isAdmin) ...[
                    const SizedBox(height: 16),
                    _buildRouteCard(
                      title: 'Giám sát',
                      count: null, // Không hiện số
                      icon: Icons.visibility, // Icon mắt
                      color: const Color(0xFFEF5350), // Đỏ
                      isMonitoring: true, // Chế độ hiển thị icon to giữa
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MonitoringScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildRouteCard({
    required String title,
    String? count,
    required IconData icon,
    required Color color,
    IconData? iconBadge,
    bool isMonitoring = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withOpacity(0.8)],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Nội dung chính
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (count != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        count,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Icon trang trí bên phải
            if (isMonitoring)
              // Icon Giám sát (To, giữa, có bo góc)
              Positioned(
                right: 20,
                bottom: 20,
                child: Icon(
                  icon,
                  size: 60,
                  color: Colors.white.withOpacity(0.4),
                ),
              )
            else
              // Icon thường (Toà nhà, Bảng kẹp...)
              Positioned(
                right: 10,
                bottom: -10,
                child: Icon(
                  icon,
                  size: 90,
                  color: Colors.white.withOpacity(0.2),
                ),
              ),

            // Badge icon nhỏ (Đồng hồ, Check V)
            if (iconBadge != null)
              Positioned(
                top: 12,
                right: 60,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(iconBadge, color: Colors.white, size: 16),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
