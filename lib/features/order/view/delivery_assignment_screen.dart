import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_event.dart';
import 'package:crm_flutter_app/features/order/bloc/order_state.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class DeliveryAssignmentScreen extends StatefulWidget {
  final Order order;

  const DeliveryAssignmentScreen({super.key, required this.order});

  @override
  State<DeliveryAssignmentScreen> createState() =>
      _DeliveryAssignmentScreenState();
}

class _DeliveryAssignmentScreenState extends State<DeliveryAssignmentScreen> {
  final _codAmountController = TextEditingController();
  final _noteController = TextEditingController();
  String _deliveryStatus = 'Chờ xử lý'; // Mặc định khi tạo phiếu giao
  UserModel? _selectedShipper;

  @override
  void initState() {
    super.initState();
    // Mặc định thu hộ bằng tổng tiền đơn hàng
    final total = widget.order.totalAmount ?? 0;
    final paid = double.tryParse(widget.order.netRevenue ?? '0') ?? 0;
    _codAmountController.text = NumberFormat.decimalPattern(
      'vi_VN',
    ).format(total);
  }

  void _onSave() {
    if (_selectedShipper == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn nhân viên kho/giao hàng'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    // Cập nhật trạng thái đơn hàng thành "Chờ xử lý" để hiện bên Dashboard Shipper
    final updateData = {
      'deliveryStatus': 'Chờ xử lý',
      'shipperId': _selectedShipper!.id,
      'description':
          '${widget.order.description ?? ""} \n[Giao hàng] Thu hộ: ${_codAmountController.text}',
    };

    context.read<OrderBloc>().add(UpdateOrder(widget.order.id, updateData));
  }

  void _showShipperPicker() {
    // Gọi BLoC load user
    context.read<UserManagementBloc>().add(LoadUsersEvent());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            maxChildSize: 0.9,
            minChildSize: 0.5,
            builder:
                (_, scrollController) => Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Chọn nhân viên kho/giao hàng',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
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
                        child: BlocBuilder<UserManagementBloc, UserState>(
                          builder: (context, state) {
                            if (state is UserLoading) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }
                            if (state is UserLoaded) {
                              // Lọc ra các user có vai trò shipper (nếu cần)
                              final shippers =
                                  state.users
                                      .where((u) => u.role == 'shipper')
                                      .toList();
                              //final shippers = state.users;

                              return ListView.builder(
                                controller: scrollController,
                                itemCount: shippers.length,
                                itemBuilder: (context, index) {
                                  final user = shippers[index];
                                  final isSelected =
                                      _selectedShipper?.id == user.id;
                                  return ListTile(
                                    leading: CircleAvatar(
                                      child: Text(user.name[0].toUpperCase()),
                                    ),
                                    title: Text(user.name),
                                    subtitle: Text(user.email),
                                    trailing:
                                        isSelected
                                            ? const Icon(
                                              Icons.check,
                                              color: Colors.blue,
                                            )
                                            : null,
                                    onTap: () {
                                      setState(() => _selectedShipper = user);
                                      Navigator.pop(context);
                                    },
                                  );
                                },
                              );
                            }
                            return const SizedBox();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderUpdateSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã tạo phiếu giao hàng'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true); // Trả về true để reload
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Tạo phiếu giao hàng',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            TextButton(
              onPressed: _onSave,
              child: const Text(
                'Lưu',
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('THÔNG TIN VẬN CHUYỂN'),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Nhân viên kho/giao hàng'),
                subtitle:
                    _selectedShipper != null
                        ? Text(
                          _selectedShipper!.name,
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                        : const Text(
                          'Chưa chọn',
                          style: TextStyle(color: Colors.red),
                        ),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: _showShipperPicker, // Gọi hàm mở picker
              ),
              const Divider(),

              _buildTextField(
                label: 'Tiền thu hộ (COD)',
                controller: _codAmountController,
                isRed: true,
              ),
              const SizedBox(height: 12),

              _buildSectionHeader('THÔNG TIN NGƯỜI NHẬN'),
              const SizedBox(height: 8),
              Text(
                widget.order.shippingReceiver ?? 'Khách lẻ',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.order.shippingPhone ?? '',
                style: const TextStyle(color: Colors.blue),
              ),
              const SizedBox(height: 4),
              Text(
                widget.order.addresses.isNotEmpty
                    ? widget.order.addresses.first.fullAddress ?? ''
                    : '',
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 24),
              _buildTextField(
                label: 'Ghi chú giao hàng',
                controller: _noteController,
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[700],
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool isRed = false,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style:
          isRed
              ? const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)
              : null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    );
  }
}
