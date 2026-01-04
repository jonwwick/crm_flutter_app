import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_event.dart';
import 'package:crm_flutter_app/features/order/bloc/order_state.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:crm_flutter_app/features/order/view/add_order_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_detail_screen.dart';
import 'package:crm_flutter_app/permission_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart'; // Cần gói này để groupBy

import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';

enum OrderListFilterType { all, paid, delivered }

class OrderListScreen extends StatefulWidget {
  final OrderListFilterType filterType;
  final bool isGrouped;
  final DateTime? fromDate;
  final DateTime? toDate;
  final int? customerId;
  final bool isPickerMode;
  const OrderListScreen({
    super.key,
    this.filterType = OrderListFilterType.all,
    this.isGrouped = true,
    this.fromDate,
    this.toDate,
    this.customerId,
    this.isPickerMode = false,
  });

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  String? _searchTerm;
  final _currencyFormatter = NumberFormat.decimalPattern('vi_VN');
  final _dateFormatter = DateFormat('dd/MM/yyyy');
  final Set<int> _selectedOrderIds = {};
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _onRefresh();
  }

  @override
  void dispose() {
    // 3. Dispose controller để tránh memory leak
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      final state = context.read<OrderBloc>().state;
      if (state is OrderListSuccess && !state.hasReachedMax) {
        print("📜 Đang tải thêm trang tiếp theo...");
        // Gọi load more (giữ nguyên các filter hiện tại)
        context.read<OrderBloc>().add(
          FetchOrders(
            searchTerm: _searchTerm,
            isRefreshing: false, // false = load more
            paymentStatus:
                _getPaymentStatusFilter(), // Tách logic lấy filter ra hàm riêng để tái sử dụng
            deliveryStatus: _getDeliveryStatusFilter(),
            fromDate: widget.fromDate,
            toDate: widget.toDate,
            customerId: widget.customerId,
          ),
        );
      }
    }
  }

  // Hàm kiểm tra đã cuộn tới đáy chưa (cách đáy 200px là load)
  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll - 200);
  }

  // Tách logic filter status ra để dùng lại ở _onScroll
  String? _getPaymentStatusFilter() {
    if (widget.filterType == OrderListFilterType.paid) return 'Đã thanh toán';
    return null;
  }

  String? _getDeliveryStatusFilter() {
    if (widget.filterType == OrderListFilterType.delivered) {
      return 'Giao thành công';
    }
    return null;
  }

  Future<void> _onRefresh() async {
    print('🔄 _onRefresh called');

    String? paymentStatusFilter;
    String? deliveryStatusFilter;

    if (widget.filterType == OrderListFilterType.paid) {
      // Chuỗi này PHẢI GIỐNG HỆT trong Database
      paymentStatusFilter = 'Đã thanh toán';
    }
    // 2. Nếu đang lọc "Đã giao hàng"
    else if (widget.filterType == OrderListFilterType.delivered) {
      // Kiểm tra lại DB xem bạn lưu là 'Đã giao' hay 'Đã giao hàng'
      // Trong AddOrderScreen bạn dùng: 'Đã giao'
      deliveryStatusFilter = 'Giao thành công';
    }

    context.read<OrderBloc>().add(
      FetchOrders(
        searchTerm: _searchTerm,
        isRefreshing: true,
        paymentStatus: paymentStatusFilter,
        deliveryStatus: deliveryStatusFilter,
        fromDate: widget.fromDate,
        toDate: widget.toDate,
        customerId: widget.customerId,
      ),
    );
  }

  String _getScreenTitle() {
    if (widget.customerId != null) return 'Lịch sử mua hàng';
    switch (widget.filterType) {
      case OrderListFilterType.paid:
        return 'Đã thanh toán';
      case OrderListFilterType.delivered:
        return 'Giao thành công';
      default:
        return 'Tất cả Đơn hàng';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Row(
          children: [
            Text(
              _getScreenTitle(),
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Icon(Icons.arrow_drop_down, color: Colors.black),
          ],
        ),
        actions: [
          if (widget.isPickerMode)
            TextButton(
              onPressed: () {
                // Trả về danh sách ID đã chọn
                Navigator.pop(context, _selectedOrderIds.toList());
              },
              child: const Text(
                'Xong',
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Thanh tìm kiếm
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm ',
                hintStyle: const TextStyle(color: Colors.deepPurple),
                prefixIcon: const Icon(
                  Icons.auto_awesome,
                  color: Colors.deepPurple,
                ), // Icon AI
                suffixIcon: const Icon(
                  Icons.filter_center_focus,
                  color: Colors.grey,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.deepPurple),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: Colors.deepPurple.withOpacity(0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.deepPurple),
                ),
              ),
              onSubmitted: (val) {
                setState(() => _searchTerm = val);
                _onRefresh();
              },
            ),
          ),

          Expanded(
            child: BlocBuilder<OrderBloc, OrderState>(
              builder: (context, state) {
                if (state is OrderListLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is OrderFailure) {
                  return Center(child: Text('Lỗi: ${state.error}'));
                }

                if (state is OrderListSuccess) {
                  // 1. Thông tin tổng quan
                  final totalCount = state.totalCount;
                  final totalAmount = state.totalAmount;

                  if (!widget.isGrouped) {
                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: ListView.separated(
                        controller:
                            _scrollController, // 5. GẮN CONTROLLER VÀO ĐÂY
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(8),
                        itemCount: state.orders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          return _buildCompactOrderTile(state.orders[index]);
                        },
                      ),
                    );
                  }

                  // 2. Gom nhóm theo trạng thái
                  final groupedOrders = groupBy<Order, String>(
                    state.orders,
                    (order) => (order.status ?? 'CHƯA XÁC ĐỊNH').toUpperCase(),
                  );

                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView(
                      children: [
                        // Dòng tổng kết
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Tổng số: $totalCount',
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                'Giá trị đơn hàng: ${_currencyFormatter.format(totalAmount)}',
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              const Icon(Icons.more_horiz, color: Colors.grey),
                            ],
                          ),
                        ),

                        // Danh sách gom nhóm
                        if (state.orders.isEmpty)
                          const SizedBox(
                            height: 100,
                            child: Center(child: Text("Không có đơn hàng nào")),
                          ),

                        ...groupedOrders.entries.map((entry) {
                          final status = entry.key;
                          final orders = entry.value;

                          return Container(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ExpansionTile(
                              initiallyExpanded: true,
                              shape: const Border(), // Bỏ border mặc định
                              title: Text(
                                '$status (${orders.length})',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              children:
                                  orders
                                      .map((order) => _buildOrderTile(order))
                                      .toList(),
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
      floatingActionButton:
          widget.isPickerMode
              ? null
              : WriteAccessOnly(
                child: FloatingActionButton(
                  onPressed: () async {
                    // Mở màn hình thêm đơn hàng
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (_) => MultiBlocProvider(
                              providers: [
                                // Cung cấp các BLoC cần thiết cho AddOrderScreen
                                BlocProvider.value(
                                  value: BlocProvider.of<OrderBloc>(context),
                                ),
                                BlocProvider.value(
                                  value: BlocProvider.of<CustomerBloc>(context),
                                ),
                                BlocProvider.value(
                                  value: BlocProvider.of<ContactBloc>(context),
                                ),
                                BlocProvider.value(
                                  value: BlocProvider.of<LocationBloc>(context),
                                ),
                                BlocProvider.value(
                                  value: BlocProvider.of<AuthBloc>(context),
                                ),
                              ],
                              child: const AddOrderScreen(),
                            ),
                      ),
                    );

                    if (result == 'reload' && mounted) {
                      print(
                        '🔄 Reloading order list after create & detail view',
                      );
                      _onRefresh();
                    }
                  },
                  backgroundColor: Colors.blue,
                  child: const Icon(Icons.add),
                ),
              ),
    );
  }

  Widget _buildCompactOrderTile(Order order) {
    final isSelected = _selectedOrderIds.contains(order.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            if (widget.isPickerMode) {
              // ✅ NẾU PICKER -> TOGGLE CHECKBOX
              setState(() {
                if (isSelected) {
                  _selectedOrderIds.remove(order.id);
                } else {
                  _selectedOrderIds.add(order.id);
                }
              });
            } else {
              // ✅ NẾU KHÔNG PICKER -> MỞ CHI TIẾT
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (_) => BlocProvider.value(
                        value: BlocProvider.of<OrderBloc>(context),
                        child: OrderDetailScreen(
                          order: order,
                          initialTabIndex: 2,
                        ),
                      ),
                ),
              );

              if ((result == 'reload' ||
                      result == 'back' ||
                      result == 'edit' ||
                      result == true) &&
                  mounted) {
                print(
                  '🔄 Reloading order list after detail view (result: $result)',
                );
                _onRefresh();
              }
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // ✅ CHECKBOX KHI Ở CHẾ ĐỘ PICKER
                if (widget.isPickerMode)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Checkbox(
                      value: isSelected,
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _selectedOrderIds.add(order.id);
                          } else {
                            _selectedOrderIds.remove(order.id);
                          }
                        });
                      },
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tên khách hàng
                      Text(
                        order.customer?.name ?? 'Khách lẻ',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Số đơn hàng
                      Text(
                        order.orderNumber ?? 'N/A',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),

                      // Trạng thái
                      Text(
                        order.status ?? 'Chưa xác định',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),

                      // Ngày đặt hàng
                      Text(
                        order.orderDate != null
                            ? _dateFormatter.format(order.orderDate!)
                            : 'N/A',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),

                      // Tổng tiền
                      Text(
                        _currencyFormatter.format(order.totalAmount ?? 0),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderTile(Order order) {
    final isSelected = _selectedOrderIds.contains(order.id);
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey[100]!)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading:
            widget.isPickerMode
                ? Checkbox(
                  value: isSelected,
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        _selectedOrderIds.add(order.id);
                      } else {
                        _selectedOrderIds.remove(order.id);
                      }
                    });
                  },
                )
                : null,
        title: Text(
          order.customer?.name ?? 'Khách lẻ',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              order.orderNumber ?? 'N/A',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Text(
              order.status ?? 'Chưa xác định', // Ví dụ: "Bản nháp"
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Text(
              order.orderDate != null
                  ? _dateFormatter.format(order.orderDate!)
                  : 'N/A',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Text(
              _currencyFormatter.format(order.totalAmount ?? 0),
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
            ),
          ],
        ),
        isThreeLine: true,
        onTap: () async {
          if (widget.isPickerMode) {
            // ✅ NẾU PICKER -> TOGGLE CHECKBOX
            setState(() {
              if (isSelected) {
                _selectedOrderIds.remove(order.id);
              } else {
                _selectedOrderIds.add(order.id);
              }
            });
          } else {
            final result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => BlocProvider.value(
                      value: BlocProvider.of<OrderBloc>(context),
                      child: OrderDetailScreen(
                        order: order,
                        initialTabIndex: 2,
                      ),
                    ),
              ),
            );

            if ((result == 'reload' ||
                    result == 'back' ||
                    result == 'edit' ||
                    result == true) &&
                mounted) {
              print(
                '🔄 Reloading order list after detail view (result: $result)',
              );
              _onRefresh();
            }
          }
        },
      ),
    );
  }
}
