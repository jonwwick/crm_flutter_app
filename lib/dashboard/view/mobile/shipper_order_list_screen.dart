import 'package:crm_flutter_app/dashboard/view/mobile/shipper_order_detail_screen.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_event.dart';
import 'package:crm_flutter_app/features/order/bloc/order_state.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:crm_flutter_app/features/order/view/order_detail_screen.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ShipperOrderListScreen extends StatefulWidget {
  final String initialStatus; // Trạng thái ban đầu (vd: 'Chờ xử lý')

  const ShipperOrderListScreen({super.key, required this.initialStatus});

  @override
  State<ShipperOrderListScreen> createState() => _ShipperOrderListScreenState();
}

class _ShipperOrderListScreenState extends State<ShipperOrderListScreen> {
  late String _currentStatus;
  String? _searchTerm;
  final _currencyFormatter = NumberFormat.decimalPattern('vi_VN');
  final _dateFormatter = DateFormat('dd/MM/yyyy');

  // Danh sách các trạng thái của Shipper
  final List<String> _shipperStatuses = [
    'Chờ xử lý',
    'Đã đóng gói',
    'Đã bàn giao VC',
    'Đang giao hàng',
    'Giao thành công',
    'Chuyển hoàn/Giao TB',
  ];

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.initialStatus;
    _onRefresh();
  }

  Future<void> _onRefresh() async {
    // Gọi BLoC để lọc theo deliveryStatus
    context.read<OrderBloc>().add(
      FetchOrders(
        isRefreshing: true,
        searchTerm: _searchTerm,
        deliveryStatus: _currentStatus, // Lọc theo trạng thái hiện tại
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          _currentStatus,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.swap_vert, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // --- THANH TÌM KIẾM ---
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                onSubmitted: (val) {
                  setState(() => _searchTerm = val);
                  _onRefresh();
                },
                decoration: const InputDecoration(
                  hintText: 'Tìm kiếm',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          // --- THANH CHUYỂN TRẠNG THÁI (Tabs) ---
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: _shipperStatuses.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final status = _shipperStatuses[index];
                final isSelected = status == _currentStatus;
                return ChoiceChip(
                  label: Text(status),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _currentStatus = status);
                      _onRefresh(); // Tải lại dữ liệu khi đổi tab
                    }
                  },
                  selectedColor: Colors.blue.withOpacity(0.1),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.blue : Colors.black87,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected ? Colors.blue : Colors.grey.shade300,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // --- DANH SÁCH ĐƠN HÀNG ---
          Expanded(
            child: BlocBuilder<OrderBloc, OrderState>(
              builder: (context, state) {
                if (state is OrderLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is OrderListSuccess) {
                  if (state.orders.isEmpty) {
                    return const Center(child: Text("Không có đơn hàng nào"));
                  }
                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: state.orders.length,
                      itemBuilder: (context, index) {
                        final order = state.orders[index];
                        return _buildOrderCard(order);
                      },
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    final shippingAddress = order.addresses.firstWhere(
      (addr) => addr.addressableType == 'shipping',
      orElse:
          () => order.addresses.isNotEmpty ? order.addresses.first : Address(),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () async {
          // Mở chi tiết đơn hàng
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => BlocProvider.value(
                    value: BlocProvider.of<OrderBloc>(context),
                    child: ShipperOrderDetailScreen(
                      order: order,
                    ), // <-- Màn hình mới
                  ),
            ),
          ).then((_) {
            // Reload list khi quay lại (để cập nhật trạng thái vừa đổi)
            _onRefresh();
          });
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mã đơn
            Text(
              order.orderNumber!,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            // Tên khách hàng
            Text(
              order.customer?.name ?? 'Khách lẻ',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 4),

            if (order.contact != null) ...[
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      order.contact!.fullName ?? 'Chưa có tên',
                      style: TextStyle(fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // ✅ Thêm SĐT bên phải (nếu có)
                  if (order.shippingPhone != null) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        // ✅ Mở ứng dụng gọi điện
                        // launch('tel:${order.contact!.phoneMobile}');
                      },
                      child: Row(
                        children: [
                          const Icon(Icons.phone, size: 14, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text(
                            order.contact!.phoneMobile!,
                            style: const TextStyle(
                              color: Colors.blue,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
            ],
            if (shippingAddress.fullAddress != null &&
                shippingAddress.fullAddress!.isNotEmpty) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      shippingAddress.fullAddress!,
                      style: TextStyle(fontSize: 15),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],

            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),

            // Tổng tiền
            Text(
              _currencyFormatter.format(order.totalAmount),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
