import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_event.dart';
import 'package:crm_flutter_app/features/order/bloc/order_state.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:crm_flutter_app/features/order/view/order_detail_screen.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ShipperOrderDetailScreen extends StatefulWidget {
  final Order order;

  const ShipperOrderDetailScreen({super.key, required this.order});

  @override
  State<ShipperOrderDetailScreen> createState() =>
      _ShipperOrderDetailScreenState();
}

class _ShipperOrderDetailScreenState extends State<ShipperOrderDetailScreen> {
  late Order currentOrder;
  final _currencyFormatter = NumberFormat.decimalPattern('vi_VN');

  // Danh sách trạng thái giao hàng (Theo hình 2)
  final List<String> _shippingStatuses = [
    'Chờ xử lý',
    'Đã đóng gói',
    'Đã bàn giao VC',
    'Đang giao hàng',
    'Giao thành công',
    'Chuyển hoàn/Giao TB',
    'Đã hủy',
  ];

  @override
  void initState() {
    super.initState();
    currentOrder = widget.order;

    if (currentOrder.orderNumber == null || currentOrder.orderNumber!.isEmpty) {
      print('🔄 [ShipperOrderDetail] Fetching order ${currentOrder.id}');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<OrderBloc>().add(FetchOrderDetail(currentOrder.id!));
      });
    }
  }

  // --- HÀM GỌI ĐIỆN ---
  // Future<void> _makePhoneCall(String phoneNumber) async {
  //   final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
  //   if (await canLaunchUrl(launchUri)) {
  //     await launchUrl(launchUri);
  //   }
  // }

  // --- HÀM HIỂN THỊ BOTTOM SHEET CẬP NHẬT TRẠNG THÁI ---
  void _showStatusUpdateSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder:
          (ctx) => DraggableScrollableSheet(
            initialChildSize: 0.6,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            expand: false,
            builder:
                (_, scrollController) => Column(
                  children: [
                    // Header Sheet
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                          const Text(
                            'Cập nhật tình trạng giao',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              // TODO: Logic lưu note nếu có
                              Navigator.pop(ctx);
                            },
                            child: const Text(
                              'Lưu',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),

                    // Nội dung Sheet
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        children: [
                          // Phần chọn trạng thái (Giống hình 2)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Text(
                              'Tình trạng vận chuyển',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                          ..._shippingStatuses.map((status) {
                            final isSelected =
                                status == currentOrder.deliveryStatus;
                            return ListTile(
                              title: Text(status),
                              trailing:
                                  isSelected
                                      ? const Icon(
                                        Icons.check,
                                        color: Colors.blue,
                                      )
                                      : null,
                              onTap: () {
                                Navigator.pop(ctx); // Đóng sheet
                                if (!isSelected) {
                                  _updateStatus(status);
                                }
                              },
                            );
                          }).toList(),

                          // Phần Ghi chú (Optional - giống hình)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Text(
                              'Ghi chú',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: TextField(
                              maxLines: 3,
                              decoration: InputDecoration(
                                hintText: 'Nhập nội dung',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                fillColor: Colors.grey[100],
                                filled: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
          ),
    );
  }

  void _updateStatus(String newStatus) {
    // Gọi BLoC update
    context.read<OrderBloc>().add(
      UpdateOrder(currentOrder.id!, {'deliveryStatus': newStatus}),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderUpdateSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cập nhật thành công'),
              backgroundColor: Colors.green,
            ),
          );
          // Reload lại để lấy data mới nhất
          context.read<OrderBloc>().add(FetchOrderDetail(currentOrder.id!));
        } else if (state is OrderDetailSuccess) {
          setState(() {
            currentOrder = state.order;
          });
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: Text(
            currentOrder.orderNumber ?? '---',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed:
                () => Navigator.pop(
                  context,
                  true,
                ), // Trả về true để reload list bên ngoài
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => OrderDetailScreen(order: currentOrder),
                  ),
                );
              },
              child: const Text(
                'Chi tiết ĐH',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        ),
        body: BlocBuilder<OrderBloc, OrderState>(
          builder: (context, state) {
            if (currentOrder.orderNumber == null ||
                currentOrder.orderNumber!.isEmpty) {
              if (state is OrderDetailLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is OrderFailure) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text('Lỗi: ${state.error}'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context.read<OrderBloc>().add(
                            FetchOrderDetail(currentOrder.id!),
                          );
                        },
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                );
              }

              // Mặc định hiện loading
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // 1. Header Trạng thái & Thông tin khách (Giống hình 1)
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Chip trạng thái
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(
                                    currentOrder.deliveryStatus,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  currentOrder.deliveryStatus ?? 'Chờ xử lý',
                                  style: TextStyle(
                                    color: _getStatusColor(
                                      currentOrder.deliveryStatus,
                                    ),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Thông tin khách hàng
                              _buildInfoRow(
                                Icons.business,
                                currentOrder.customer?.name ?? 'Khách lẻ',
                                isBold: true,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.person_outline,
                                    size: 20,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    currentOrder.shippingReceiver ??
                                        'Người nhận',
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                  const Spacer(),
                                  // Nút gọi điện
                                  InkWell(
                                    // onTap:
                                    //     () => _makePhoneCall(
                                    //       currentOrder.shippingPhone ?? '',
                                    //     ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.phone,
                                          size: 18,
                                          color: Colors.blue,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          currentOrder.shippingPhone ?? '',
                                          style: const TextStyle(
                                            color: Colors.blue,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              _buildInfoRow(
                                Icons.location_on_outlined,
                                currentOrder.addresses.isNotEmpty
                                    ? currentOrder
                                            .addresses
                                            .first
                                            .fullAddress ??
                                        ''
                                    : '---',
                              ),
                              const SizedBox(height: 8),

                              // Tiền thu hộ (Còn phải thu)
                              Row(
                                children: [
                                  const Icon(
                                    Icons.monetization_on_outlined,
                                    size: 20,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Còn phải thu: ',
                                    style: TextStyle(fontSize: 15),
                                  ),
                                  Text(
                                    _currencyFormatter.format(
                                      _calculateRemaining(currentOrder),
                                    ),
                                    style: const TextStyle(
                                      color: Colors.teal,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              _buildInfoRow(
                                Icons.person_outline,
                                'Người thực hiện: ${currentOrder.assignee?.name ?? "Admin"}',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),

                        // 2. Tab Hàng hóa (Giống hình 1)
                        Container(
                          color: Colors.white,
                          child: Column(
                            children: [
                              // Tab Bar giả
                              Row(
                                children: [
                                  _buildTabItem('Hàng hóa', true),
                                  _buildTabItem('Ghi chú', false),
                                  _buildTabItem('Chi tiết', false),
                                ],
                              ),
                              const Divider(height: 1),

                              // List Hàng hóa
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'THÔNG TIN HÀNG HÓA',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ...currentOrder.products.map(
                                      (p) => _buildProductItem(p),
                                    ),

                                    // Nút thêm hàng (Nếu cần)
                                    const SizedBox(height: 12),
                                    Row(
                                      children: const [
                                        Icon(
                                          Icons.add_circle_outline,
                                          color: Colors.blue,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Chọn hàng hóa',
                                          style: TextStyle(color: Colors.blue),
                                        ),
                                        Spacer(),
                                        Icon(
                                          Icons.qr_code_scanner,
                                          color: Colors.blue,
                                        ),
                                      ],
                                    ),

                                    const Divider(height: 24),

                                    // Tổng kết
                                    _buildSummaryRow(
                                      'Chiết khấu đơn hàng',
                                      '0',
                                    ),
                                    const SizedBox(height: 8),
                                    // ... (Thêm Áp dụng KM nếu muốn)
                                    const Divider(height: 24),

                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'TỔNG',
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const Icon(
                                          Icons.keyboard_arrow_up,
                                          color: Colors.blue,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    _buildSummaryRow(
                                      'Số lượng',
                                      '${currentOrder.products.length}',
                                    ), // Hoặc sum quantity
                                    _buildSummaryRow('Số lượng giao', '0'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 3. Nút Cập nhật tình trạng (Bottom)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              _showStatusUpdateSheet, // <-- Mở Bottom Sheet
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Cập nhật tình trạng giao',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.map_outlined,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // --- CÁC WIDGET HELPER ---

  Widget _buildInfoRow(IconData icon, String text, {bool isBold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabItem(String title, bool isSelected) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border:
              isSelected
                  ? const Border(
                    bottom: BorderSide(color: Colors.blue, width: 2),
                  )
                  : null,
          color: isSelected ? Colors.blue.withOpacity(0.05) : null,
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.blue : Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductItem(Product p) {
    final total = (p.unitPrice ?? 0) * (p.quantity ?? 1);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.remove_circle_outline, color: Colors.grey),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${p.quantity ?? 1} x ${_currencyFormatter.format(p.unitPrice ?? 0)}',
                ),
              ],
            ),
          ),
          Text(
            _currencyFormatter.format(total),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    if (status == 'Giao thành công') return Colors.green;
    if (status == 'Chờ xử lý') return Colors.orange;
    if (status == 'Đang giao hàng') return Colors.blue;
    return Colors.grey;
  }

  double _calculateRemaining(Order order) {
    // Logic tính tiền còn lại (Tổng - Đã trả)
    return (order.totalAmount ?? 0) -
        (double.tryParse(order.netRevenue ?? '0') ?? 0);
  }
}
