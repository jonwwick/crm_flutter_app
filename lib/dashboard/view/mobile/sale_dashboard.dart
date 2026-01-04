import 'package:crm_flutter_app/dashboard/bloc/dashboard_bloc.dart';
import 'package:crm_flutter_app/dashboard/bloc/dashboard_event.dart';
import 'package:crm_flutter_app/dashboard/bloc/dashboard_state.dart';
import 'package:crm_flutter_app/dashboard/cubit/ui_mode_cubit.dart';
import 'package:crm_flutter_app/dashboard/view/mobile/other_screen.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_state.dart';
import 'package:crm_flutter_app/features/customer/view/add_customer_screen.dart';
import 'package:crm_flutter_app/features/customer/view/list_customer_sceen.dart';
import 'package:crm_flutter_app/features/monitoring/view/monitoring_screen.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_state.dart';
import 'package:crm_flutter_app/features/order/view/add_order_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_list_screen.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/view/stock_lookup_screen.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_bloc.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_state.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SaleDashboard extends StatefulWidget {
  const SaleDashboard({super.key});

  @override
  State<SaleDashboard> createState() => _SaleDashboard();
}

class _SaleDashboard extends State<SaleDashboard> {
  @override
  void initState() {
    super.initState();
    // ✅ Load dữ liệu lần đầu khi màn hình được khởi tạo
    _loadDashboardData();
  }

  /// Load lại toàn bộ dữ liệu dashboard
  void _loadDashboardData() {
    context.read<DashboardBloc>().add(FetchDashboardStats());
  }

  void _showUiModeSwitcher() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildUiModeOption(
                  context,
                  title: 'Nhân viên Sale',
                  subtitle: 'Giao diện tối giản cho sale',
                  icon: Icons.local_shipping_outlined,
                  mode: UiMode.shipper,
                ),
                const SizedBox(height: 16),
                _buildUiModeOption(
                  context,
                  title: 'Đầy đủ tính năng',
                  subtitle: 'Giao diện quản lý đầy đủ',
                  icon: Icons.dashboard_customize_outlined,
                  mode: UiMode.full,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
    );
  }

  Widget _buildUiModeOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required UiMode mode,
  }) {
    final currentMode = context.read<UiModeCubit>().state;
    final isSelected = currentMode == mode;

    return InkWell(
      onTap: () {
        if (mode == UiMode.full) {
          context.read<UiModeCubit>().switchToFull();
        } else {
          context.read<UiModeCubit>().switchToSale();
        }
        Navigator.pop(context);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border:
              isSelected
                  ? Border.all(color: Colors.blue, width: 2)
                  : Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? Colors.blue.withOpacity(0.05) : Colors.white,
        ),
        child: Row(
          children: [
            Icon(icon, size: 32, color: isSelected ? Colors.blue : Colors.grey),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: Colors.blue),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<OrderBloc, OrderState>(
          listener: (context, state) {
            // Kiểm tra tên state chính xác trong file order_state.dart của bạn
            if (state is OrderSuccess || state is OrderUpdateSuccess) {
              print("📦 Có đơn hàng mới -> Refresh Dashboard");
              _loadDashboardData();
            }
          },
        ),

        // 2. Lắng nghe CustomerBloc (Khi thêm khách hàng mới)
        BlocListener<CustomerBloc, CustomerState>(
          listener: (context, state) {
            if (state is CustomerCreationSuccess) {
              print("👤 Có khách hàng mới -> Refresh Dashboard");
              _loadDashboardData();
            }
          },
        ),

        // 3. Lắng nghe VisitBloc (Khi Check-in/Check-out thay đổi số liệu đi tuyến)
        BlocListener<VisitBloc, VisitState>(
          listener: (context, state) {
            // Giả sử bạn có state CheckOutSuccess hoặc UpdateSuccess
            if (state is VisitCheckOutSuccess || state is VisitCheckInSuccess) {
              print("📍 Có lượt ghé thăm mới -> Refresh Dashboard");
              _loadDashboardData();
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: Icon(Icons.grid_view_rounded, color: Colors.blue),
            onPressed: _showUiModeSwitcher,
          ),
          actions: [
            // ✅ Nút chuyển đổi UI mode
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => OtherScreen()),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            String orderCount = "0";
            String newCustomerCount = "0";
            String totalCustomerCount = "0";
            String visitCount = "0";
            String notVisitedCount = "0";

            // Lấy dữ liệu từ State nếu Load Thành công
            if (state is DashboardStatsLoadSuccess) {
              // 1. Lấy từ Overview
              if (state.overviewStats != null) {
                orderCount =
                    (state.overviewStats!['orderCountOverView'] ?? 0)
                        .toString();
                newCustomerCount =
                    (state.overviewStats!['newCustomerCount'] ?? 0).toString();
              }

              // 2. Lấy từ Activity (Sau khi sửa Backend)
              if (state.activityStats != null) {
                visitCount =
                    (state.activityStats!['visitCount'] ?? 0).toString();
                notVisitedCount =
                    (state.activityStats!['notVisitedCount'] ?? 0).toString();
                // Nếu backend trả về totalAssignedCustomers thì dùng, ko thì dùng activeCustomerCount từ overview
                totalCustomerCount =
                    (state.activityStats!['totalAssignedCustomers'] ??
                            state.overviewStats?['activeCustomerCount'] ??
                            0)
                        .toString();
              }
            }
            return Stack(
              children: [
                // 1. NỀN XANH DƯƠNG + ẢNH THÀNH PHỐ
                _buildBackgroundHeader(),

                // 2. NỘI DUNG CHÍNH (Scroll với Pull-to-Refresh)
                SafeArea(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      // ✅ Kéo xuống để refresh
                      _loadDashboardData();
                      // Đợi 1 chút để animation mượt
                      await Future.delayed(const Duration(milliseconds: 500));
                    },
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            // Text Xin chào
                            _buildWelcomeText(),

                            const SizedBox(height: 25),

                            // CARD 1: 3 Tác vụ nhanh (Thêm đơn, Thêm KH, Tồn kho)
                            _buildQuickActionCard(),

                            const SizedBox(height: 16),

                            // CARD 2: Menu chính 2x2 (Khách hàng, Giám sát...)
                            _buildMainMenuGrid(
                              customerCount: totalCustomerCount,
                              visitCount: visitCount,
                              notVisitedCount: notVisitedCount,
                              visitedCount: visitCount,
                              context: context,
                            ),

                            const SizedBox(height: 16),

                            // CARD 3: Mục tiêu doanh số
                            _buildTargetCard(
                              currentOrders: orderCount,
                              newCustomers: newCustomerCount,
                              routeVisits: visitCount, // Đi tuyến = Đã ghé thăm
                              context: context,
                            ),

                            const SizedBox(height: 30), // Padding bottom
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // --- WIDGETS CON ---

  Widget _buildBackgroundHeader() {
    return Container(
      height: double.infinity, // Chiều cao phần nền xanh
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2E7BFF), // Xanh dương đậm hơn ở trên
            Color(0xFF6FAEFD), // Xanh nhạt hơn ở dưới
            Color(0xFFF5F6FA), // Hòa vào nền
          ],
          stops: [0.0, 0.7, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Nếu bạn có ảnh nền thành phố mờ, uncomment dòng dưới:
          // Positioned.fill(child: Image.asset('assets/images/bg_city.png', fit: BoxFit.cover, color: Colors.white.withOpacity(0.1), colorBlendMode: BlendMode.modulate)),
        ],
      ),
    );
  }

  Widget _buildWelcomeText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          "Xin chào, Tứn Tứn 👋",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 8),
        Text(
          "\"Khách hàng không hài lòng nhất của bạn là nguồn học hỏi lớn nhất.\"",
          style: TextStyle(
            fontSize: 14,
            color: Colors.white70,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  // Card 1: 3 icon hàng ngang
  Widget _buildQuickActionCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildQuickActionItem(Icons.add_shopping_cart, "Thêm\nđơn hàng", () {
            _navigateAndRefresh(const AddOrderScreen());
          }),
          _buildVerticalDivider(),
          _buildQuickActionItem(Icons.person_add_alt, "Thêm\nkhách hàng", () {
            _navigateAndRefresh(const AddCustomerScreen());
          }),
          _buildVerticalDivider(),
          _buildQuickActionItem(
            Icons.inventory_2_outlined,
            "Tra cứu\ntồn kho",
            () {
              _navigateAndRefresh(const StockLookupScreen());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(height: 40, width: 1, color: Colors.grey[200]);
  }

  Widget _buildQuickActionItem(
    IconData icon,
    String label,
    VoidCallback? onTap,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Icon(
              icon,
              color: const Color(0xFF5C6B96),
              size: 30,
            ), // Màu icon xám xanh
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF4A4A4A),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Navigation với auto-refresh khi quay về
  Future<void> _navigateAndRefresh(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    // ✅ Tự động refresh khi quay về
    _loadDashboardData();
  }

  void _navigateToCustomerList(
    BuildContext context, {
    required bool isRouteMode,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => MultiBlocProvider(
              providers: [
                // Cung cấp các Bloc mà CustomerListScreen cần
                BlocProvider.value(
                  value: BlocProvider.of<CustomerBloc>(context),
                ),
                BlocProvider.value(
                  value: BlocProvider.of<LocationBloc>(context),
                ),
                // Nếu có các bloc khác như ActivityBloc, VisitBloc thì thêm vào đây
                BlocProvider.value(value: BlocProvider.of<VisitBloc>(context)),
                BlocProvider.value(
                  value: BlocProvider.of<ProductBloc>(context),
                ),
                //...
              ],
              child: CustomerListScreen(
                isRouteMode:
                    isRouteMode, // <--- QUAN TRỌNG: True là đi tuyến, False là list thường
              ),
            ),
      ),
    );
    // ✅ Tự động refresh khi quay về
    _loadDashboardData();
  }

  // Card 2: Grid 2x2
  Widget _buildMainMenuGrid({
    required String customerCount,
    required String visitCount,
    required String notVisitedCount,
    required String visitedCount,
    required BuildContext context,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Hàng 1
          Row(
            children: [
              Expanded(
                child: _buildGridItem(
                  Icons.apartment,
                  "Khách hàng",
                  badge: customerCount,
                  iconBg: const Color(0xFFEDF4FF),
                  iconColor: const Color(0xFF3B82F6),
                  onTap:
                      () =>
                          _navigateToCustomerList(context, isRouteMode: false),
                ),
              ),
              Container(
                width: 1,
                height: 100,
                color: Colors.grey[200],
              ), // Divider dọc
              Expanded(
                child: _buildGridItem(
                  Icons.center_focus_weak,
                  "Giám sát",
                  iconBg: const Color(0xFFFFEFEF),
                  iconColor: const Color(0xFFFF5252),
                  onTap: () {
                    _navigateAndRefresh(MonitoringScreen());
                  },
                ),
              ),
            ],
          ),
          Container(
            height: 1,
            width: double.infinity,
            color: Colors.grey[200],
          ), // Divider ngang
          // Hàng 2
          Row(
            children: [
              Expanded(
                child: _buildGridItem(
                  Icons.calendar_today_outlined,
                  "Chưa ghé thăm",
                  badge: notVisitedCount,
                  iconBg: const Color(0xFFFFF4E5),
                  iconColor: const Color(0xFFFF9800),
                  onTap:
                      () => _navigateToCustomerList(
                        context,
                        isRouteMode: true,
                      ), // <--- BẤM VÀO ĐÂY
                ),
              ),
              Container(
                width: 1,
                height: 100,
                color: Colors.grey[200],
              ), // Divider dọc
              Expanded(
                child: _buildGridItem(
                  Icons.event_available,
                  "Đã ghé thăm",
                  badge: visitedCount,
                  iconBg: const Color(0xFFE8F5E9),
                  iconColor: const Color(0xFF4CAF50),
                  onTap:
                      () => _navigateToCustomerList(
                        context,
                        isRouteMode: true,
                      ), // <--- BẤM VÀO ĐÂY
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGridItem(
    IconData icon,
    String label, {
    String? badge,
    required Color iconBg,
    required Color iconColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 120, // Chiều cao cố định cho mỗi ô
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                if (badge != null)
                  Positioned(
                    right: -5,
                    top: -5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Card 3: Mục tiêu
  Widget _buildTargetCard({
    required String currentOrders,
    required String newCustomers,
    required String routeVisits,
    required BuildContext context,
  }) {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Mục tiêu doanh số",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                "Xem thêm",
                style: TextStyle(
                  color: Colors.blue[600],
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Subtitle
          Row(
            children: const [
              Text(
                "Đơn hàng",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Text(
                " • Tháng này",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Số liệu
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                "100 Nghìn / 500 Nghìn",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Text(
                "20%",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: 0.2, // 20%
              backgroundColor: const Color(0xFFE0E0E0),
              color: const Color(0xFF2E7BFF),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 25),

          // Footer Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 1. Bấm vào ĐƠN HÀNG -> Mở danh sách đơn hàng lọc theo tháng này
              _buildFooterStat(currentOrders, "Đơn hàng", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => MultiBlocProvider(
                          providers: [
                            BlocProvider.value(
                              value: BlocProvider.of<OrderBloc>(context),
                            ),
                            // Thêm CustomerBloc nếu OrderList cần hiện tên khách
                            BlocProvider.value(
                              value: BlocProvider.of<CustomerBloc>(context),
                            ),
                          ],
                          // Giả sử bạn có màn hình OrderListScreen
                          // Bạn cần truyền tham số filter ngày vào màn hình này
                          child: OrderListScreen(
                            fromDate: startOfMonth,
                            toDate: endOfMonth,
                          ),
                        ),
                  ),
                );
              }),

              // 2. Bấm vào KHÁCH HÀNG MỚI -> Mở danh sách KH, lọc ngày tạo trong tháng này
              _buildFooterStat(newCustomers, "Khách hàng mới", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => MultiBlocProvider(
                          providers: [
                            BlocProvider.value(
                              value: BlocProvider.of<CustomerBloc>(context),
                            ),
                            BlocProvider.value(
                              value: BlocProvider.of<LocationBloc>(context),
                            ),
                          ],
                          child: CustomerListScreen(
                            isRouteMode: false, // Xem danh sách thường
                            fromDate: startOfMonth, // Lọc từ đầu tháng
                            toDate: endOfMonth, // Đến cuối tháng
                          ),
                        ),
                  ),
                );
              }),

              // 3. Bấm vào ĐI TUYẾN -> Mở màn hình đi tuyến (Giống nút Giám sát)
              _buildFooterStat(routeVisits, "Đi tuyến", () {
                // Tái sử dụng hàm điều hướng đi tuyến bạn đã viết
                _navigateToCustomerList(context, isRouteMode: true);
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterStat(String value, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
        ],
      ),
    );
  }
}
