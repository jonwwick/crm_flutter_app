import 'package:crm_flutter_app/features/monitoring/model/monitoring_user.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_bloc.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_event.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_state.dart';
import 'package:crm_flutter_app/features/route/model/visit_model.dart';
import 'package:crm_flutter_app/features/route/repository/visit_repository.dart';
import 'package:crm_flutter_app/features/route/view/employee_route_map_screen.dart';
import 'package:crm_flutter_app/features/route/view/visit_screen.dart'; // Màn hình chi tiết
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class EmployeeVisitHistoryScreen extends StatelessWidget {
  final MonitoringUser employee;

  const EmployeeVisitHistoryScreen({super.key, required this.employee});

  @override
  Widget build(BuildContext context) {
    // Khởi tạo Bloc với ID của nhân viên được chọn
    return BlocProvider(
      create:
          (context) => VisitBloc(
            visitRepository: context.read<VisitRepository>(),
          )..add(FetchVisitedList(date: DateTime.now(), userId: employee.id)),
      child: _EmployeeVisitView(employee: employee),
    );
  }
}

class _EmployeeVisitView extends StatefulWidget {
  final MonitoringUser employee;
  const _EmployeeVisitView({required this.employee});

  @override
  State<_EmployeeVisitView> createState() => _EmployeeVisitViewState();
}

class _EmployeeVisitViewState extends State<_EmployeeVisitView> {
  DateTime _selectedDate = DateTime.now();

  void _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      // Gọi API load lại theo ngày mới và ID nhân viên
      context.read<VisitBloc>().add(
        FetchVisitedList(date: picked, userId: widget.employee.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            const Text(
              "Lịch sử đi tuyến",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              widget.employee.name, // Tên nhân viên
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          // Sử dụng BlocBuilder hoặc context.read để lấy dữ liệu state hiện tại
          BlocBuilder<VisitBloc, VisitState>(
            builder: (context, state) {
              return IconButton(
                icon: const Icon(Icons.map_outlined, color: Colors.black54),
                onPressed: () {
                  if (state is VisitedListLoaded && state.visits.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => BlocProvider.value(
                              // <--- QUAN TRỌNG: Dùng .value để truyền Bloc hiện tại
                              value: context.read<VisitBloc>(),
                              child: EmployeeRouteMapScreen(
                                employee: widget.employee,
                                visits:
                                    state.visits, // Dữ liệu khởi tạo ban đầu
                                date: state.date,
                              ),
                            ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Không có dữ liệu lộ trình để hiển thị"),
                      ),
                    );
                  }
                },
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Thanh tìm kiếm và chọn ngày
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey),
                        SizedBox(width: 8),
                        Text("Tìm kiếm", style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: _pickDate,
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Text(
                          DateFormat('dd/MM/yyyy').format(_selectedDate),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Tab header giả (Chưa ghé thăm / Đã ghé thăm)
          Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    alignment: Alignment.center,
                    child: const Text(
                      "Chưa ghé thăm (0)",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
                Expanded(
                  child: BlocBuilder<VisitBloc, VisitState>(
                    builder: (context, state) {
                      int count = 0;
                      if (state is VisitedListLoaded)
                        count = state.visits.length;
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.blue, width: 2),
                          ),
                        ),
                        child: Text(
                          "Đã ghé thăm ($count)",
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // 3. Danh sách
          Expanded(
            child: BlocBuilder<VisitBloc, VisitState>(
              builder: (context, state) {
                if (state is VisitedListLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is VisitedListLoaded) {
                  if (state.visits.isEmpty) {
                    return const Center(child: Text("Không có dữ liệu"));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.visits.length,
                    separatorBuilder: (_, __) => const Divider(height: 24),
                    itemBuilder: (context, index) {
                      final item = state.visits[index];
                      return _buildVisitItem(item, index);
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitItem(Visit item, int index) {
    final timeFormat = DateFormat('HH:mm');
    final checkIn =
        item.checkInTime != null ? timeFormat.format(item.checkInTime!) : '--';
    final checkOut =
        item.checkOutTime != null
            ? timeFormat.format(item.checkOutTime!)
            : '--';
    final duration = item.durationString; // Lấy từ Model Visit ở bài trước

    // Giả định backend trả về isRightRoute, nếu null thì mặc định false (Trái tuyến)
    final bool isRightRoute = item.isRightRoute ?? false;
    final Color routeColor = isRightRoute ? Colors.green : Colors.red;
    final String routeText = isRightRoute ? "Đúng tuyến" : "Trái tuyến";
    final IconData routeIcon =
        isRightRoute
            ? Icons.check_circle_outline
            : Icons.alt_route; // Icon giống hình

    return InkWell(
      onTap: () {
        // Mở màn hình chi tiết (Review mode)
        final dummyCustomer = Customer(
          id: item.customerId ?? 0,
          name: item.customerName ?? 'KH',
          phone: '',
          email: '',
          addresses: [], // Dummy data
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => VisitScreen(
                  customer: dummyCustomer,
                  visitId: item.id,
                  isRightRoute: isRightRoute,
                ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tên khách hàng
          Text(
            "${index + 1}. ${item.customerName}",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          // Địa chỉ (Nếu backend trả về, ko thì để placeholder)
          // Bạn cần sửa Visit model để hứng thêm field 'address' nếu API trả về
          const Text(
            "Hiệp Sơn, Hòn Đất, Kiên Giang, Việt Nam",
            style: TextStyle(color: Colors.black54, fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // Thời gian
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 6),
              Text(
                "$checkIn - $checkOut ($duration)",
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Footer info: Khoảng cách | Trái tuyến | Pin
          Row(
            children: [
              const Icon(Icons.swap_horiz, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                item.distance != null ? "${item.distance!.toInt()}m" : "0m",
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(width: 16),
              Icon(routeIcon, size: 16, color: routeColor), // Icon tuyến
              const SizedBox(width: 4),
              Text(
                routeText,
                style: TextStyle(color: routeColor, fontSize: 14),
              ),

              const Spacer(),
              const Icon(Icons.battery_std, size: 16, color: Colors.black54),
              Text(
                "${item.batteryLevel ?? 0}%",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
