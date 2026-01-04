import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/dashboard/bloc/dashboard_bloc.dart';
import 'package:crm_flutter_app/dashboard/bloc/dashboard_event.dart';
import 'package:crm_flutter_app/dashboard/bloc/dashboard_state.dart';
import 'package:crm_flutter_app/dashboard/cubit/ui_mode_cubit.dart';
import 'package:crm_flutter_app/dashboard/view/mobile/other_screen.dart';
import 'package:crm_flutter_app/dashboard/view/mobile/sale_dashboard.dart';
import 'package:crm_flutter_app/dashboard/view/mobile/shipper_dashboard.dart';
import 'package:crm_flutter_app/features/activity/model/activity_model.dart';
import 'package:crm_flutter_app/features/activity/view/activity_list_screen.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_state.dart';
import 'package:crm_flutter_app/features/customer/view/add_customer_screen.dart';
import 'package:crm_flutter_app/features/customer/view/list_customer_sceen.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_state.dart';
import 'package:crm_flutter_app/features/order/view/order_list_screen.dart';
import 'package:crm_flutter_app/features/order/view/add_order_screen.dart';
import 'package:crm_flutter_app/features/product/view/product_list_screen.dart';
import 'package:crm_flutter_app/features/product/view/stock_lookup_screen.dart';
import 'package:crm_flutter_app/features/route/view/route_screen.dart';
import 'package:crm_flutter_app/features/route/view/visited_list_screen.dart';
import 'package:crm_flutter_app/permission_helper.dart';
import 'package:crm_flutter_app/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainState();
}

class _MainState extends State<MainScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    // Khởi tạo hệ thống thông báo
    NotificationService.initialize(context);
  }

  static const List<Widget> _pages = <Widget>[
    DashboardHomePage(),
    CustomerListScreen(),
    OrderListScreen(),
    ProductListScreen(),
    OtherScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UiModeCubit, UiMode>(
      builder: (context, uiMode) {
        if (uiMode == UiMode.shipper) {
          return const ShipperDashboard();
        } else if (uiMode == UiMode.sale) {
          return const SaleDashboard();
        }
        return Scaffold(
          body: _pages[_selectedIndex],
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.grey[200]!, width: 1),
              ),
            ),
            child: NavigationBar(
              backgroundColor: Colors.white,
              height: 70,
              indicatorColor: Colors.blue.withOpacity(0.1),
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onItemTapped,
              destinations: [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Bàn làm việc',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline),
                  selectedIcon: Icon(Icons.people),
                  label: 'Khách hàng',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: 'Đơn hàng',
                ),
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2),
                  label: 'Hàng hóa',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_outlined),
                  selectedIcon: Icon(Icons.menu),
                  label: 'Khác',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class DashboardHomePage extends StatefulWidget {
  const DashboardHomePage({super.key});

  @override
  State<DashboardHomePage> createState() => _DashboardHomePageState();
}

class _DashboardHomePageState extends State<DashboardHomePage> {
  String _selectedTimeLabel = 'Tháng này';

  // Thêm vào trong class _DashboardHomePageState
  bool get _canAccessShipperMode {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthSuccess && authState.user != null) {
      final role = authState.user!.role?.toLowerCase() ?? '';
      return role == 'admin' || role == 'shipper';
    }
    return false;
  }

  DateTime? _fromDate;
  DateTime? _toDate;
  DateTime? _fromDateOverView;
  DateTime? _toDateOverView;
  DateTime? _fromDateOverViewActivity;
  DateTime? _toDateOverViewActivity;
  DateTime? _fromDateActivity;
  DateTime? _toDateActivity;
  DateTime? _fromCustomerOrderOverView;
  DateTime? _toCustomerOrderOverView;
  String _overviewTimeLabel = 'Tháng này';
  String _activityTimeLabel = 'Tháng này';
  String _salesTargetTimeLabel = 'Tháng này';
  String _orderReportTimeLabel = 'Tháng này';

  void _showTimeFilter(String section, String currentLabel) {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => _TimeFilterSheet(
            onSelected: (label, from, to) {
              setState(() {
                if (section == 'overview') {
                  _overviewTimeLabel = label;
                  _fromDateOverView = from;
                  _toDateOverView = to;
                  _fromDateOverViewActivity = from;
                  _toDateOverViewActivity = to;
                  _fromCustomerOrderOverView = from;
                  _toCustomerOrderOverView = to;
                  context.read<DashboardBloc>().add(
                    FetchOverviewStats(fromDate: from, toDate: to),
                  );
                } else if (section == 'activity') {
                  _activityTimeLabel = label;
                  _fromDateActivity = from;
                  _toDateActivity = to;
                  context.read<DashboardBloc>().add(
                    FetchActivityStats(fromDate: from, toDate: to),
                  );
                } else if (section == 'salesTarget') {
                  _salesTargetTimeLabel = label;
                  context.read<DashboardBloc>().add(
                    FetchSalesTargetStats(fromDate: from, toDate: to),
                  );
                } else if (section == 'orderReport') {
                  _orderReportTimeLabel = label;
                  _fromDate = from;
                  _toDate = to;
                  context.read<DashboardBloc>().add(
                    FetchOrderReportStats(fromDate: from, toDate: to),
                  );
                }
              });
            },
            currentLabel: currentLabel,
          ),
    );
  }

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1, 0, 0, 0);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    // ✅ Set date cho tất cả sections
    _fromDateOverView = startOfMonth;
    _toDateOverView = endOfMonth;
    _fromDateOverViewActivity = startOfMonth;
    _toDateOverViewActivity = endOfMonth;
    _fromDateActivity = startOfMonth;
    _toDateActivity = endOfMonth;
    _fromCustomerOrderOverView = startOfMonth;
    _toCustomerOrderOverView = endOfMonth;
    _fromDate = startOfMonth;
    _toDate = endOfMonth;

    // ✅ Gọi API với date filter
    context.read<DashboardBloc>().add(
      FetchOverviewStats(fromDate: startOfMonth, toDate: endOfMonth),
    );
    context.read<DashboardBloc>().add(
      FetchSalesTargetStats(fromDate: startOfMonth, toDate: endOfMonth),
    );
    context.read<DashboardBloc>().add(
      FetchActivityStats(fromDate: startOfMonth, toDate: endOfMonth),
    );
    context.read<DashboardBloc>().add(
      FetchOrderReportStats(fromDate: startOfMonth, toDate: endOfMonth),
    );
  }

  void _showUiModeSwitcher() {
    // Lấy role của user hiện tại
    final authState = context.read<AuthBloc>().state;
    String userRole = '';
    if (authState is AuthSuccess && authState.user != null) {
      userRole = authState.user!.role?.toLowerCase() ?? '';
    }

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
                // Sale mode: Hiển thị cho Sale và Admin
                if (userRole == 'sale' || userRole == 'admin') ...[
                  _buildUiModeOption(
                    context,
                    title: 'Kinh doanh thị trường',
                    subtitle: 'Giao diện tối giản cho Sale',
                    icon: Icons.dashboard_customize_outlined,
                    mode: UiMode.sale,
                  ),
                  const SizedBox(height: 16),
                ],

                // Shipper mode: Hiển thị cho Shipper và Admin
                if (userRole == 'shipper' || userRole == 'admin') ...[
                  _buildUiModeOption(
                    context,
                    title: 'Nhân viên vận chuyển',
                    subtitle: 'Giao diện tối giản cho shipper',
                    icon: Icons.local_shipping_outlined,
                    mode: UiMode.shipper,
                  ),
                  const SizedBox(height: 16),
                ],

                // Tùy chọn Full luôn hiển thị cho tất cả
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
        } else if (mode == UiMode.sale) {
          context.read<UiModeCubit>().switchToSale();
        } else {
          context.read<UiModeCubit>().switchToShipper();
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

  void _navigateToOrderList(OrderListFilterType type) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => BlocProvider.value(
              value: BlocProvider.of<OrderBloc>(context), // Reuse BLoC
              child: OrderListScreen(
                filterType: type,
                isGrouped: false,
                fromDate: _fromDate,
                toDate: _toDate,
              ), // Truyền loại lọc
            ),
      ),
    );
  }

  void _refreshAllStats() {
    print('🔄 [Dashboard] Refreshing all stats...');

    final bloc = context.read<DashboardBloc>();

    // 1. Overview Stats
    bloc.add(
      FetchOverviewStats(fromDate: _fromDateOverView, toDate: _toDateOverView),
    );

    // 2. Sales Target Stats
    bloc.add(
      FetchSalesTargetStats(
        fromDate: _fromDateOverView, // hoặc _fromDateSalesTarget nếu có
        toDate: _toDateOverView,
      ),
    );

    // 3. Order Report Stats (QUAN TRỌNG - Chứa giá trị đơn hàng)
    bloc.add(FetchOrderReportStats(fromDate: _fromDate, toDate: _toDate));

    // 4. Activity Stats
    bloc.add(
      FetchActivityStats(fromDate: _fromDateActivity, toDate: _toDateActivity),
    );

    print('✅ [Dashboard] All refresh events dispatched');
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CustomerBloc, CustomerState>(
          listener: (context, state) {
            if (state is CustomerCreationSuccess) {
              print("✅ Customer created, refreshing Dashboard...");
              _refreshAllStats();
            }
          },
        ),
        BlocListener<OrderBloc, OrderState>(
          listener: (context, state) {
            if (state is OrderUpdateSuccess ||
                state is OrderProductUpdateSuccess) {
              print("✅ Order updated, refreshing Dashboard stats...");
              _refreshAllStats();
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.grid_view_rounded, color: Colors.blue),
            onPressed: _showUiModeSwitcher,
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('My Company', style: TextStyle(fontSize: 17)),
              IconButton(
                icon: const Icon(Icons.arrow_drop_down),
                onPressed: () {},
              ),
            ],
          ),
          centerTitle: true,
          actions: [
            IconButton(icon: const Icon(Icons.history), onPressed: () {}),
            IconButton(icon: Icon(Icons.notifications_none), onPressed: () {}),
          ],
        ),
        body: _buildFullDashboard(),
      ),
    );
  }

  Widget _buildFullDashboard() {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, dashboardState) {
        Map<String, dynamic> stats = {
          'newCustomerCount': '...',
          'orders': '...',
          'orderCountOverView': '...',
          'activeCustomer': '...',
          'acctivitiCount': '...',
          'taskCount': 0,
          'callCount': 0,
          'meetingCount': 0,
          'visitCount': 0,
          'paidOrders': 0,
          'deliveredOrders': 0,
          'totalSales': 0.0,
          'totalSalesTarget': 0.0,
          'totalBeforeDiscount': 0.0,
          'totalBeforeTax': 0.0,
          'totalNetRevenue': 0.0,
          'totalReceivable': 0.0,
        };

        if (dashboardState is DashboardStatsLoadSuccess) {
          // ✅ Merge theo thứ tự: overview → sales → order → activity
          if (dashboardState.overviewStats != null &&
              dashboardState.overviewStats!.isNotEmpty) {
            stats.addAll(dashboardState.overviewStats!);
          }

          if (dashboardState.salesTargetStats != null &&
              dashboardState.salesTargetStats!.isNotEmpty) {
            stats.addAll(dashboardState.salesTargetStats!);
          }

          if (dashboardState.orderReportStats != null &&
              dashboardState.orderReportStats!.isNotEmpty) {
            stats.addAll(dashboardState.orderReportStats!);
          }

          if (dashboardState.activityStats != null &&
              dashboardState.activityStats!.isNotEmpty) {
            stats.addAll(dashboardState.activityStats!);
          }
        } else if (dashboardState is DashboardLoading) {
          stats = {
            'newCustomerCount': '...',
            'orderCount': '...',
            'orderCountOverView': '...',
            'activeCustomer': '...',
            'acctivitiCount': '...',
            'meetingCount': 0,
            'taskCount': 0,
            'callCount': 0,
            'visitCount': 0,
            'paidOrders': 0,
            'deliveredOrders': 0,
            'totalSales': 0.0,
            'totalSalesTarget': 0.0,
            'totalBeforeDiscount': 0.0,
            'totalBeforeTax': 0.0,
            'totalNetRevenue': 0.0,
            'totalReceivable': 0.0,
          };
        }
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _builShordcut(context),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildSectionHeader('Tổng quan'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    TextButton(
                      onPressed:
                          () => _showTimeFilter('overview', _overviewTimeLabel),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 0),
                      ),
                      child: Text(
                        _overviewTimeLabel,
                        style: const TextStyle(
                          color: Colors.blue,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 0),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildKpiGrid(
                  orders: stats['orderCountOverView'].toString(),
                  newCustomers: stats['newCustomerCount'].toString(),
                  activeCustomers: stats['activeCustomerCount'].toString(),
                  activities: stats['acctivitiCount'].toString(),
                ),
              ),
              const SizedBox(height: 16),
              _spaceGrey(),
              _buildSalesTargetSection(stats),
              const SizedBox(
                height: 8,
              ), // Thêm một chút khoảng trắng để đẹp hơn
              _spaceGrey(),
              const SizedBox(height: 8),
              _buildActivitySection(stats),
              _spaceGrey(),
              _buildReportSection(stats),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _spaceGrey() {
    return Container(
      height: 8.0,
      color: Colors.grey[200], // Dùng màu xám nhạt
    );
  }

  Widget _buildReportSection(Map<String, dynamic> stats) {
    final currencyFormatter = NumberFormat.decimalPattern('vi_VN');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          child: _buildSectionHeader(
            'Thống kê đơn hàng',
            section: 'orderReport',
            timeLabel: _orderReportTimeLabel,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton(
                onPressed:
                    () => _showTimeFilter('orderReport', _orderReportTimeLabel),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                ),
                child: Text(
                  _orderReportTimeLabel,
                  style: TextStyle(color: Colors.blue),
                ),
              ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                ),
                child: Text(
                  'Đơn hàng, trả lạ hàng bán',
                  style: TextStyle(color: Colors.blue),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 1),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildActivityItem(
              'Đơn hàng',
              '${stats['orders']}',
              Colors.black,
              onTap: () => _navigateToOrderList(OrderListFilterType.all),
            ),
            _buildActivityItem(
              'Đã thanh toán',
              '${stats['paidOrders']}',
              Colors.black,
              onTap: () => _navigateToOrderList(OrderListFilterType.paid),
            ),
            _buildActivityItem(
              'Đã giao hàng',
              '${stats['deliveredOrders']}',
              Colors.black,
              onTap: () => _navigateToOrderList(OrderListFilterType.delivered),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
              child: _buildReportItem(
                'Giá trị đơn hàng',
                currencyFormatter.format(stats['totalSales']),
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
              child: _buildReportItem(
                'Giá trị ĐH trước CK',
                currencyFormatter.format(stats['totalBeforeDiscount']),
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
              child: _buildReportItem(
                'Giá trị ĐH trước thuế',
                currencyFormatter.format(stats['totalBeforeTax']),
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
              child: _buildReportItem('Giá trị ĐH đề nghị ghi', '0'),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
              child: _buildReportItem('Giá trị ĐH đã ghi', '0'),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
              child: _buildReportItem(
                'Thực thu',
                currencyFormatter.format(stats['totalNetRevenue']),
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
              child: _buildReportItem(
                'Còn phải thu',
                currencyFormatter.format(stats['totalReceivable']),
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
          ],
        ),
      ],
    );
  }

  Widget _buildReportItem(String label, String value) {
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 18)),
          Text(
            value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySection(Map<String, dynamic> stats) {
    // ✅ Log chi tiết

    return Container(
      key: ValueKey(
        'activity_${stats['taskCount']}_${stats['callCount']}_${stats['meetingCount']}_${stats['visitCount']}_${DateTime.now().millisecondsSinceEpoch}',
      ), // ✅ Unique key
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Hoạt động'),
          Row(
            children: [
              TextButton(
                onPressed:
                    () => _showTimeFilter('activity', _activityTimeLabel),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                ),
                child: Text(
                  _activityTimeLabel,
                  style: TextStyle(color: Colors.blue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildActivityItem(
                'Nhiệm vụ',
                '${stats['taskCount'] ?? 0}', // ✅ Thêm log ở đây
                Colors.orange,
                onTap: () {
                  print('📱 Task tapped with count: ${stats['taskCount']}');
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (_) => ActivityListScreen(
                            filterType: ActivityType.task,
                            isGrouped: false,
                            fromDate: _fromDateActivity,
                            toDate: _toDateActivity,
                          ),
                    ),
                  );
                },
              ),
              _buildActivityItem(
                'Cuộc gọi',
                '${stats['callCount'] ?? 0}',
                Colors.green,
                onTap: () {
                  print('📞 Call tapped with count: ${stats['callCount']}');
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (_) => ActivityListScreen(
                            filterType: ActivityType.call,
                            isGrouped: false,
                            fromDate: _fromDateActivity,
                            toDate: _toDateActivity,
                          ),
                    ),
                  );
                },
              ),
              _buildActivityItem(
                'Lịch hẹn',
                '${stats['meetingCount'] ?? 0}',
                Colors.purple,
                onTap: () {
                  print(
                    '🤝 Meeting tapped with count: ${stats['meetingCount']}',
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (_) => ActivityListScreen(
                            filterType: ActivityType.meeting,
                            isGrouped: false,
                            fromDate: _fromDateActivity,
                            toDate: _toDateActivity,
                          ),
                    ),
                  );
                },
              ),
              _buildActivityItem(
                'Đi tuyến',
                '${stats['visitCount'] ?? 0}',
                Colors.blue,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => VisitedListScreen()),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(
    String label,
    String value,
    Color corlor, {
    VoidCallback? onTap,
  }) {
    return Flexible(
      fit: FlexFit.tight,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Sử dụng FittedBox để tự động co chữ khi không đủ không gian
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    color: corlor,
                    fontSize: 26, // kích thước tối đa; sẽ co xuống nếu cần
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCompactCurrency(double amount) {
    if (amount >= 1000000000) {
      return '${(amount / 1000000000).toStringAsFixed(1).replaceAll('.', ',')} Tỷ';
    } else if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1).replaceAll('.', ',')} Triệu';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1).replaceAll('.', ',')} Nghìn';
    } else {
      return NumberFormat.decimalPattern('vi_VN').format(amount);
    }
  }

  Widget _buildSalesTargetSection(Map<String, dynamic> stats) {
    // 1. Lấy dữ liệu
    final double currentSales =
        double.tryParse(stats['currentSales'].toString()) ?? 0.0;
    final double targetSales =
        double.tryParse(stats['targetSales'].toString()) ?? 0.0;

    // Kiểm tra có mục tiêu hay không
    bool hasTarget = targetSales > 0;

    // Tính toán phần trăm (chỉ dùng khi có mục tiêu)
    double percent = 0.0;
    if (hasTarget) {
      percent = (currentSales / targetSales);
      // Giới hạn max là 1.0 để thanh bar không bị tràn khung
      if (percent > 1.0) percent = 1.0;
    }

    return Container(
      // Thêm key để flutter biết vẽ lại khi data thay đổi
      key: ValueKey('sales_${currentSales}_$targetSales'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- HEADER GIỮ NGUYÊN ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Mục tiêu doanh số',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              InkWell(
                onTap: () {
                  // _showTimeFilter(...)
                },
                child: const Icon(Icons.filter_list, color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // Subtitle
          Row(
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed:
                    () => _showTimeFilter('salesTarget', _salesTargetTimeLabel),
                child: Text(
                  _salesTargetTimeLabel,
                  style: const TextStyle(color: Colors.blue),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.fiber_manual_record,
                size: 6,
                color: Colors.grey,
              ),
              const SizedBox(width: 4),
              const Text(
                'Giá trị đơn hàng',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // --- LOGIC HIỂN THỊ DỰA VÀO TARGET ---
          if (hasTarget)
            _buildHasTargetView(currentSales, targetSales, percent) // Hình 2
          else
            _buildNoTargetView(currentSales), // Hình 1
        ],
      ),
    );
  }

  // =======================================================
  // TRƯỜNG HỢP 1: CHƯA CÓ MỤC TIÊU (Giống hình 1 - image_6472e2)
  // =======================================================
  Widget _buildNoTargetView(double currentSales) {
    return Column(
      children: [
        // Thanh màu xanh full (giả lập 100%) chứa số tiền
        Container(
          height: 40,
          width: double.infinity,
          alignment: Alignment.centerRight, // Căn chữ sang phải
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.blue[600],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _formatCompactCurrency(currentSales),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Dòng thông báo màu cam
        Center(
          child: Text(
            'Không có mục tiêu doanh số',
            style: TextStyle(
              color: Colors.orange[800],
              fontWeight: FontWeight.w500,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }

  // =======================================================
  // TRƯỜNG HỢP 2: CÓ MỤC TIÊU (Giống hình 2 - image_64ebb7)
  // =======================================================
  Widget _buildHasTargetView(
    double currentSales,
    double targetSales,
    double percent,
  ) {
    // Format phần trăm
    String percentText =
        '${(currentSales / targetSales * 100).toStringAsFixed(0)}%';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bỏ Text % ở đây đi, đưa nó vào trong Stack bên dưới

        // Thanh Progress Bar
        Stack(
          children: [
            // 1. Nền xám (Background)
            Container(
              height: 40, // Chiều cao thanh (đủ lớn để chứa chữ)
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200], // Màu nền khi chưa đạt
                borderRadius: BorderRadius.circular(8), // Bo tròn mềm mại hơn
              ),
            ),

            // 2. Thanh chạy màu xanh (Progress)
            LayoutBuilder(
              builder: (context, constraints) {
                return Container(
                  height: 40,
                  width: constraints.maxWidth * percent,
                  decoration: BoxDecoration(
                    color:
                        Colors
                            .blue[600], // Dùng màu xanh đậm để chữ trắng nổi bật
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              },
            ),

            // 3. Chữ % nằm chính giữa thanh (Text)
            Positioned.fill(
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  percentText,
                  style: TextStyle(
                    // Logic đổi màu chữ:
                    // Nếu thanh chạy được ít (< 50%) thì nền là xám -> chữ đen cho dễ đọc
                    // Nếu thanh chạy nhiều (> 50%) thì nền là xanh -> chữ trắng cho nổi
                    color: percent > 0.5 ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Text: Hoàn thành: X / Y
        RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.black, fontSize: 15),
            children: [
              const TextSpan(text: 'Hoàn thành: '),
              TextSpan(
                text: _formatCompactCurrency(currentSales),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const TextSpan(text: ' / '),
              TextSpan(
                text: _formatCompactCurrency(targetSales),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _builShordcut(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 22,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.9),
            blurRadius: 0,
            offset: const Offset(-1, -1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          WriteAccessOnly(
            hideCompletely: false,
            child: Expanded(
              child: _buidShortcutitemImage(
                'assets/images/order.png',
                'Thêm\nĐơn hàng',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddOrderScreen()),
                  );
                },
              ),
            ),
          ),
          WriteAccessOnly(
            hideCompletely: false,
            child: Expanded(
              child: _buidShortcutitemImage(
                'assets/images/customer.png',
                'Thêm\nKhách hàng',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AddCustomerScreen(),
                    ),
                  );
                },
              ),
            ),
          ),
          WriteAccessOnly(
            hideCompletely: false,
            child: Expanded(
              child: _buidShortcutitemImage(
                'assets/images/stock.png',
                'Tra cứu\ntồn kho',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const StockLookupScreen(),
                    ),
                  );
                },
              ),
            ),
          ),
          WriteAccessOnly(
            hideCompletely: false,
            child: Expanded(
              child: _buidShortcutitemImage(
                'assets/images/route.png',
                'Đi tuyến\n',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RouteScreen()),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buidShortcutitemImage(
    String assetPath,
    String label, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 88, // tăng kích thước
            height: 88, // tăng kích thước
            padding: const EdgeInsets.all(12),
            child: ClipOval(
              child: Image.asset(
                assetPath,
                width: 64, // kích thước nội bộ nếu cần
                height: 64,
                fit: BoxFit.contain,
                errorBuilder:
                    (context, error, stackTrace) =>
                        Icon(Icons.image_not_supported, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Transform.translate(
            offset: const Offset(0, -20), // kéo label lên gần hình hơn
            child: SizedBox(
              width: 80,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    String title, {
    String? section,
    String? timeLabel,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        if (section != null && timeLabel != null)
          InkWell(
            onTap: () => _showTimeFilter(section, timeLabel),
            child: Icon(Icons.filter_list, color: Colors.grey),
          ),
      ],
    );
  }

  Widget _buildKpiGrid({
    required String orders,
    required String newCustomers,
    required String activeCustomers,
    required String activities,
  }) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap:
          true, // Quan trọng để GridView nằm trong SingleChildScrollView
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.8, // Tỉ lệ chiều rộng / chiều cao của mỗi thẻ
      children: [
        _buildKpiCard(
          'Đơn hàng',
          orders,
          Colors.purple,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => OrderListScreen(
                      isGrouped: false,
                      fromDate: _fromDateOverView,
                      toDate: _toDateOverView,
                    ),
              ),
            );
          },
        ),
        _buildKpiCard(
          'KH mới',
          newCustomers,
          Colors.blue,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => CustomerListScreen(
                      fromDate: _fromDateOverView,
                      toDate: _toDateOverView,
                    ),
              ),
            );
          },
        ),
        _buildKpiCard(
          'KH mua hàng',
          activeCustomers,
          Colors.teal,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => CustomerListScreen(
                      filterHasOrders: true,
                      fromDate: _fromCustomerOrderOverView,
                      toDate: _toCustomerOrderOverView,
                    ),
              ),
            );
          },
        ),
        _buildKpiCard(
          'Hoạt động',
          activities,
          Colors.orange,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => ActivityListScreen(
                      fromDate: _fromDateOverViewActivity,
                      toDate: _toDateOverViewActivity,
                    ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildKpiCard(
    String title,
    String value,
    Color color, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 16,
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_upward, color: Colors.white, size: 14),
                      SizedBox(height: 4),
                      Text('0%', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeFilterSheet extends StatelessWidget {
  final Function(String label, DateTime from, DateTime to) onSelected;
  final String currentLabel;

  const _TimeFilterSheet({
    required this.onSelected,
    required this.currentLabel,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    // ✅ Định nghĩa các khoảng thời gian
    final options = [
      _TimeOption(
        'Hôm nay',
        DateTime(now.year, now.month, now.day, 0, 0, 0),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      ),
      _TimeOption(
        'Hôm qua',
        DateTime(now.year, now.month, now.day - 1, 0, 0, 0),
        DateTime(now.year, now.month, now.day - 1, 23, 59, 59),
      ),
      _TimeOption(
        'Tuần này',
        DateTime(now.year, now.month, now.day - (now.weekday - 1), 0, 0, 0),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      ),
      _TimeOption(
        'Tháng này',
        DateTime(now.year, now.month, 1, 0, 0, 0),
        DateTime(now.year, now.month + 1, 0, 23, 59, 59), // ✅ Ngày cuối tháng
      ),
      _TimeOption(
        'Tháng trước',
        DateTime(now.year, now.month - 1, 1, 0, 0, 0),
        DateTime(now.year, now.month, 0, 23, 59, 59),
      ),
      _TimeOption('Quý này', _getQuarterStart(now), _getQuarterEnd(now)),
      _TimeOption(
        'Năm nay',
        DateTime(now.year, 1, 1, 0, 0, 0),
        DateTime(now.year, 12, 31, 23, 59, 59),
      ),
      _TimeOption(
        '30 ngày qua',
        DateTime(now.year, now.month, now.day - 30, 0, 0, 0),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 24),
              const Text(
                'Thời gian',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            children:
                options
                    .map(
                      (opt) => ListTile(
                        title: Text(opt.label),
                        trailing:
                            opt.label == currentLabel
                                ? const Icon(Icons.check, color: Colors.blue)
                                : null,
                        onTap: () {
                          Navigator.pop(context);
                          onSelected(opt.label, opt.from, opt.to);
                        },
                      ),
                    )
                    .toList(),
          ),
        ),
      ],
    );
  }

  // ✅ Helpers tính quý - FIXED
  DateTime _getQuarterStart(DateTime date) {
    int quarter = (date.month - 1) ~/ 3 + 1;
    return DateTime(date.year, (quarter - 1) * 3 + 1, 1, 0, 0, 0);
  }

  DateTime _getQuarterEnd(DateTime date) {
    int quarter = (date.month - 1) ~/ 3 + 1;
    int endMonth = quarter * 3;

    // ✅ Xử lý trường hợp tháng 12 (quý 4)
    if (endMonth > 12) {
      return DateTime(date.year + 1, 1, 0, 23, 59, 59); // Ngày cuối năm
    }

    return DateTime(date.year, endMonth + 1, 0, 23, 59, 59); // Ngày cuối tháng
  }
}

class _TimeOption {
  final String label;
  final DateTime from;
  final DateTime to;
  _TimeOption(this.label, this.from, this.to);
}
