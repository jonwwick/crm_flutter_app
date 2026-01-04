import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_bloc.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_event.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_state.dart';
import 'package:crm_flutter_app/features/route/model/visit_model.dart';
import 'package:crm_flutter_app/features/route/repository/visit_repository.dart';
import 'package:crm_flutter_app/features/route/view/visit_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class VisitedListScreen extends StatelessWidget {
  const VisitedListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject Bloc và gọi API ngay khi vào màn hình
    return BlocProvider(
      create:
          (context) =>
              VisitBloc(visitRepository: context.read<VisitRepository>())
                ..add(FetchVisitedList(date: DateTime.now())),
      child: const _VisitedListView(),
    );
  }
}

class _VisitedListView extends StatefulWidget {
  const _VisitedListView();

  @override
  State<_VisitedListView> createState() => _VisitedListViewState();
}

class _VisitedListViewState extends State<_VisitedListView> {
  DateTime _selectedDate = DateTime.now();
  final TextEditingController _searchController = TextEditingController();

  void _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      // Gọi API tải lại dữ liệu theo ngày mới
      context.read<VisitBloc>().add(FetchVisitedList(date: picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        // Sử dụng BlocBuilder để hiển thị số lượng
        title: BlocBuilder<VisitBloc, VisitState>(
          builder: (context, state) {
            int count = 0;
            if (state is VisitedListLoaded) count = state.visits.length;
            return Text(
              'Đã ghé thăm ($count)',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            );
          },
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          // 1. Header Filter
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Tìm kiếm',
                        prefixIcon: Icon(Icons.search),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.only(top: 4),
                      ),
                      onChanged: (value) {
                        // TODO: Xử lý search local hoặc gọi API search
                        setState(() {}); // Rebuild để filter local tạm thời
                      },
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
          const Divider(height: 1),

          // 2. Body List
          Expanded(
            child: BlocBuilder<VisitBloc, VisitState>(
              builder: (context, state) {
                if (state is VisitedListLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is VisitedListFailure) {
                  return Center(
                    child: Text(
                      "Lỗi: ${state.error}",
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                } else if (state is VisitedListLoaded) {
                  final visits = state.visits;

                  // Logic tìm kiếm local (nếu muốn)
                  final keyword = _searchController.text.toLowerCase();
                  final filteredVisits =
                      visits
                          .where(
                            (v) => (v.customerName ?? '')
                                .toLowerCase()
                                .contains(keyword),
                          )
                          .toList();

                  if (filteredVisits.isEmpty) {
                    return const Center(
                      child: Text("Không có dữ liệu ghé thăm"),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredVisits.length,
                    separatorBuilder: (_, __) => const Divider(height: 24),
                    itemBuilder: (context, index) {
                      final item = filteredVisits[index];
                      return _buildVisitItem(context, index, item);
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

  Widget _buildVisitItem(BuildContext context, int index, Visit item) {
    // Format thời gian
    final timeFormat = DateFormat('HH:mm');
    final checkIn =
        item.checkInTime != null
            ? timeFormat.format(item.checkInTime!)
            : '--:--';
    final checkOut =
        item.checkOutTime != null
            ? timeFormat.format(item.checkOutTime!)
            : '--:--';

    // Màu trạng thái (Mặc định là đỏ nếu backend ko trả về biến check đúng tuyến)
    final bool rightRoute = item.isRightRoute ?? false;
    final Color statusColor = rightRoute ? Colors.green : Colors.red;

    // Khoảng cách (Nếu null thì ẩn hoặc hiện --)
    final String distText =
        item.distance != null
            ? (item.distance! < 1000
                ? "${item.distance!.toInt()}m"
                : "${(item.distance! / 1000).toStringAsFixed(1)}km")
            : "-- m";

    return InkWell(
      onTap: () {
        // Tạo Dummy Customer để truyền sang màn hình chi tiết
        // Màn hình chi tiết sẽ dùng visitId để fetch lại full data
        final dummyCustomer = Customer(
          id: item.customerId ?? 0,
          name: item.customerName ?? 'KH',
          phone: '',
          email: '',
          addresses: [],
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => VisitScreen(
                  customer: dummyCustomer,
                  visitId: item.id, // ID quan trọng nhất
                  isRightRoute: rightRoute,
                ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${index + 1}. ${item.customerName}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 6),
              Text(
                "$checkIn - $checkOut (${item.durationString})",
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.swap_horiz, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(distText, style: const TextStyle(color: Colors.grey)),

              const SizedBox(width: 16),
              Icon(
                rightRoute ? Icons.check_circle_outline : Icons.alt_route,
                size: 16,
                color: statusColor,
              ),
              const SizedBox(width: 4),
              Text(
                rightRoute ? "Đúng tuyến" : "Trái tuyến",
                style: TextStyle(color: statusColor, fontSize: 14),
              ),

              const Spacer(),
              if (item.batteryLevel != null) ...[
                const Icon(Icons.battery_std, size: 16, color: Colors.grey),
                Text(
                  "${item.batteryLevel}%",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
