import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/dashboard/bloc/dashboard_bloc.dart';
import 'package:crm_flutter_app/dashboard/bloc/dashboard_event.dart';
import 'package:crm_flutter_app/dashboard/bloc/dashboard_state.dart';
import 'package:crm_flutter_app/dashboard/cubit/ui_mode_cubit.dart';
import 'package:crm_flutter_app/dashboard/view/mobile/other_screen.dart';
import 'package:crm_flutter_app/dashboard/view/mobile/shipper_order_list_screen.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/permission_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ShipperDashboard extends StatefulWidget {
  const ShipperDashboard({super.key});
  @override
  State<ShipperDashboard> createState() => _ShipperDashboardState();
}

class _ShipperDashboardState extends State<ShipperDashboard> {
  @override
  void initState() {
    super.initState();
    // Gọi API lấy số liệu Shipper
    context.read<DashboardBloc>().add(FetchShipperStats());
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
                  title: 'Nhân viên vận chuyển',
                  subtitle: 'Giao diện tối giản cho shipper',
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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        String waiting = '0';
        String packing = '0';
        String handover = '0';
        String shipping = '0';
        String success = '0';
        String returned = '0';

        if (state is DashboardStatsLoadSuccess && state.shipperStats != null) {
          final stats = state.shipperStats!;
          waiting = stats['waiting']?.toString() ?? '0';
          packing = stats['packing']?.toString() ?? '0';
          handover = stats['handover']?.toString() ?? '0';
          shipping = stats['shipping']?.toString() ?? '0';
          success = stats['success']?.toString() ?? '0';
          returned = stats['returned']?.toString() ?? '0';
        }
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 1,
            leading: IconButton(
              icon: Icon(Icons.grid_view_rounded, color: Colors.blue),
              onPressed: _showUiModeSwitcher,
            ),

            title: const Text(
              'Đơn hàng giao',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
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
          backgroundColor: Colors.blue, // Nền xanh gradient giả lập
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF448AFF), Color(0xFFE3F2FD)],
                stops: [0.3, 0.3], // Tạo hiệu ứng nửa xanh nửa trắng
              ),
            ),
            child: Column(
              children: [
                // Header (Xin chào)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Xin chào',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '"Đừng để những điều bạn không thể làm gây trở ngại cho những điều bạn có thể."',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),

                // Grid các thẻ trạng thái
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.4,
                      children: [
                        _buildShipperCard(
                          'Chờ xử lý',
                          waiting,
                          Icons.history,
                          Colors.grey,
                        ),
                        _buildShipperCard(
                          'Đã đóng gói',
                          packing,
                          Icons.inventory_2_outlined,
                          Colors.orange,
                        ),
                        _buildShipperCard(
                          'Đã bàn giao VC',
                          handover,
                          Icons.local_shipping_outlined,
                          Colors.purple,
                        ),
                        _buildShipperCard(
                          'Đang giao hàng',
                          shipping,
                          Icons.local_shipping,
                          Colors.blue,
                        ),
                        _buildShipperCard(
                          'Giao thành công',
                          success,
                          Icons.check_circle_outline,
                          Colors.green,
                        ),
                        _buildShipperCard(
                          'Chuyển hoàn/Giao TB',
                          returned,
                          Icons.assignment_return_outlined,
                          Colors.red,
                        ),
                      ],
                    ),
                  ),
                ),

                // Nút Quét tìm đơn
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Quét tìm đơn'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildShipperCard(
    String title,
    String count,
    IconData icon,
    Color iconColor,
  ) {
    return InkWell(
      onTap: () {
        // Điều hướng sang danh sách
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder:
                    (_) => BlocProvider.value(
                      value: BlocProvider.of<OrderBloc>(
                        context,
                      ), // Dùng lại OrderBloc hiện tại
                      child: ShipperOrderListScreen(
                        initialStatus:
                            title, // Truyền trạng thái tương ứng (vd: "Chờ xử lý")
                      ),
                    ),
              ),
            )
            .then((_) {
              // Reload lại số liệu khi quay về (đề phòng có thay đổi trạng thái)
              context.read<DashboardBloc>().add(FetchShipperStats());
            });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  count,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Icon(icon, color: iconColor, size: 28),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
