import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_event.dart';
import 'package:crm_flutter_app/features/order/bloc/order_state.dart';
import 'package:crm_flutter_app/features/order/view/add_order_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class EditOrderProductScreen extends StatefulWidget {
  final OrderItem orderItem;
  final int index;
  final int? orderId; // Nếu khác null => Đang sửa từ Order Detail (Gọi API)
  const EditOrderProductScreen({
    super.key,
    required this.orderItem,
    required this.index,
    this.orderId,
  });

  @override
  State<EditOrderProductScreen> createState() => _EditOrderProductScreenState();
}

class _EditOrderProductScreenState extends State<EditOrderProductScreen> {
  // Controllers
  final _unitPriceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _discountRateController = TextEditingController();
  final _discountAmountController = TextEditingController();

  // Biến state
  late double _unitPrice;
  late int _quantity;
  late double _discountRate;
  late double _discountAmount;

  // Thuế
  String _selectedTaxRate = '0%';
  double _taxAmount = 0;

  // Tổng
  double _subtotal = 0; // Thành tiền (trước thuế/CK)
  double _totalAmount = 0; // Tổng tiền thanh toán

  // Formatter
  final _formatter = NumberFormat.decimalPattern('vi_VN');

  // Danh sách thuế suất
  final List<String> _taxRates = const [
    '0%',
    '5%',
    '8%',
    '10%',
    'KCT',
    'KKKNT',
  ];

  @override
  void initState() {
    super.initState();
    _prefillForm();
  }

  @override
  void dispose() {
    _unitPriceController.dispose();
    _quantityController.dispose();
    _discountRateController.dispose();
    _discountAmountController.dispose();
    super.dispose();
  }

  void _prefillForm() {
    final item = widget.orderItem;

    _unitPrice = item.unitPrice;
    _quantity = item.quantity;
    _discountAmount = item.discount;

    // Logic tính ngược tỷ lệ % chiết khấu nếu chưa có
    _discountRate = 0;
    if (item.unitPrice * item.quantity > 0 && item.discount > 0) {
      _discountRate = (item.discount / (item.unitPrice * item.quantity)) * 100;
    }

    // Thuế (Giả định OrderItem có trường taxRate, nếu chưa thì mặc định 0% hoặc 10% tùy logic)
    _selectedTaxRate = item.taxRate ?? '0%';

    // Update Controllers
    _unitPriceController.text = _formatter.format(_unitPrice);
    _quantityController.text = _quantity.toString();
    _discountAmountController.text = _formatter.format(_discountAmount);
    _discountRateController.text =
        _discountRate == 0 ? '0' : _discountRate.toStringAsFixed(2);

    _calculateTotals();
  }

  // Helper: Lấy giá trị số của thuế
  double _getTaxRateValue() {
    switch (_selectedTaxRate) {
      case '5%':
        return 5.0;
      case '8%':
        return 8.0;
      case '10%':
        return 10.0;
      default:
        return 0.0;
    }
  }

  void _calculateTotals() {
    setState(() {
      _subtotal = _unitPrice * _quantity;

      // Tính lại chiết khấu (ưu tiên theo số tiền đã nhập nếu đang edit số tiền)
      // Ở đây ta dùng logic: Nếu thay đổi rate -> tính amount. Nếu thay đổi amount -> tính rate.
      // Để đơn giản cho hàm này, ta sẽ tính thuế dựa trên amount hiện tại.

      // Tính thuế
      final taxPercent = _getTaxRateValue();
      _taxAmount = (_subtotal - _discountAmount) * (taxPercent / 100);
      if (_taxAmount < 0) _taxAmount = 0;

      // Tính tổng cuối cùng
      _totalAmount = _subtotal - _discountAmount + _taxAmount;
    });
  }

  void _onSave() {
    if (widget.orderId == null) {
      final updatedItem = OrderItem(
        product: widget.orderItem.product, // Giữ nguyên thông tin Product gốc
        quantity: _quantity,
        unitPrice: _unitPrice,
        discount: _discountAmount,
        discountRate: _discountRate, // Thêm dòng này
        taxRate: _selectedTaxRate,
        taxAmount: _taxAmount,
        totalAmount: _totalAmount,
        // taxRate: _selectedTaxRate, // (Nếu model OrderItem có trường này)
      );
      // Trả về cho AddOrderScreen
      Navigator.of(context).pop(updatedItem);
    } else {
      final data = {
        'quantity': _quantity,
        'unitPrice': _unitPrice,
        'discount': _discountAmount,
        'discountRate': _discountRate,
        'taxRate': _selectedTaxRate,
        'taxAmount': _taxAmount,
        'totalAmount': _totalAmount,
      };

      // Gọi BLoC để update API
      context.read<OrderBloc>().add(
        UpdateOrderProduct(widget.orderId!, widget.orderItem.product.id, data),
      );
    }
  }

  void _onDelete() {
    // Trả về tín hiệu xóa
    Navigator.of(context).pop('delete');
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderUpdateLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is OrderUpdateSuccess) {
          Navigator.of(context).pop(); // Tắt dialog loading
          Navigator.of(context).pop(true); // Đóng màn hình sửa, báo thành công
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Cập nhật thành công"),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is OrderFailure) {
          Navigator.of(context).pop(); // Tắt dialog loading
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            widget.orderItem.product.productCode ?? 'HH000...',
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: _onDelete,
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [_buildProductHeader(), _buildDetailFields()],
          ),
        ),
        bottomNavigationBar: _buildBottomBar(),
      ),
    );
  }

  // Header hiển thị tên sản phẩm
  Widget _buildProductHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                widget.orderItem.product.name.isNotEmpty
                    ? widget.orderItem.product.name[0].toUpperCase()
                    : 'H',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              widget.orderItem.product.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Các trường nhập liệu
  Widget _buildDetailFields() {
    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          _buildDetailItem(
            label: 'Đơn vị tính',
            value: widget.orderItem.product.unit ?? 'Cái',
            hasArrow: true,
            onTap: () {
              /* TODO: Chọn ĐVT */
            },
          ),
          _buildEditableItem(
            label: 'Đơn giá',
            controller: _unitPriceController,
            isCurrency: true,
            onChanged: (value) {
              final val = double.tryParse(value.replaceAll('.', '')) ?? 0;
              _unitPrice = val;
              _calculateTotals();
            },
          ),
          _buildDetailItem(
            label: 'Thành tiền',
            value: _formatter.format(_subtotal),
          ),
          _buildEditableItem(
            label: 'Tỷ lệ chiết khấu',
            controller: _discountRateController,
            suffixText: '%',
            onChanged: (value) {
              final val = double.tryParse(value.replaceAll(',', '.')) ?? 0;
              _discountRate = val;
              // Tính lại tiền CK
              _discountAmount = _subtotal * (_discountRate / 100);
              _discountAmountController.text = _formatter.format(
                _discountAmount,
              );
              _calculateTotals();
            },
          ),
          _buildEditableItem(
            label: 'Tiền chiết khấu',
            controller: _discountAmountController,
            onChanged: (value) {
              final val = double.tryParse(value.replaceAll('.', '')) ?? 0;
              _discountAmount = val;
              // Tính lại % CK
              if (_subtotal > 0) {
                _discountRate = (_discountAmount / _subtotal) * 100;
                _discountRateController.text = _discountRate.toStringAsFixed(2);
              }
              _calculateTotals();
            },
          ),
          // Chọn Thuế suất
          ListTile(
            title: const Text(
              'Thuế suất',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _selectedTaxRate,
                  style: const TextStyle(fontSize: 16, color: Colors.black),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
              ],
            ),
            onTap: () async {
              final result = await showModalBottomSheet<String>(
                context: context,
                builder:
                    (ctx) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children:
                          _taxRates
                              .map(
                                (rate) => ListTile(
                                  title: Text(rate),
                                  onTap: () => Navigator.pop(ctx, rate),
                                ),
                              )
                              .toList(),
                    ),
              );
              if (result != null) {
                setState(() {
                  _selectedTaxRate = result;
                  _calculateTotals();
                });
              }
            },
          ),
          _buildDetailItem(
            label: 'Tiền thuế',
            value: _formatter.format(_taxAmount),
          ),

          // Các trường khác (Số lô, Hạn sử dụng, ...)
          _buildDetailItem(
            label: 'Số lô',
            value: '',
            hasIcon: true,
            icon: Icons.search,
          ),
          _buildDetailItem(
            label: 'Hạn sử dụng',
            value: '',
            hasIcon: true,
            icon: Icons.calendar_today,
          ),
          _buildDetailItem(
            label: 'Đơn hàng cha',
            value: '-Không chọn-',
            hasArrow: true,
          ),
          _buildDetailItem(label: 'CTKM', value: ''),

          // Checkbox Hàng KM
          CheckboxListTile(
            title: const Text(
              'Hàng KM',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            value: false,
            onChanged: (val) {
              setState(() {});
            },
            controlAffinity: ListTileControlAffinity.trailing,
          ),
        ],
      ),
    );
  }

  // Thanh Bottom (Số lượng & Tổng tiền & Nút Xong)
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16.0).copyWith(bottom: 32.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Hàng chỉnh số lượng
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Số lượng', style: TextStyle(fontSize: 16)),
                  Text(
                    'Quy cách hàng hóa',
                    style: TextStyle(fontSize: 12, color: Colors.blue),
                  ),
                ],
              ),
              Row(
                children: [
                  _buildQtyButton(
                    icon: Icons.remove,
                    onTap: () {
                      if (_quantity > 1) {
                        setState(() {
                          _quantity--;
                          _quantityController.text = _quantity.toString();
                          _calculateTotals();
                        });
                      }
                    },
                  ),
                  Container(
                    width: 60,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: TextField(
                      controller: _quantityController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                      onChanged: (value) {
                        final val = int.tryParse(value) ?? 1;
                        setState(() {
                          _quantity = val;
                          _calculateTotals();
                        });
                      },
                    ),
                  ),
                  _buildQtyButton(
                    icon: Icons.add,
                    onTap: () {
                      setState(() {
                        _quantity++;
                        _quantityController.text = _quantity.toString();
                        _calculateTotals();
                      });
                    },
                    isBlue: true,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Hàng Tổng tiền & Nút Xong
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tổng tiền',
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      _formatter.format(_totalAmount),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ElevatedButton(
                  onPressed: _onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text(
                    'Xong',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQtyButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isBlue = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isBlue ? Colors.blue : Colors.grey[200],
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(
          icon,
          color: isBlue ? Colors.white : Colors.black54,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildDetailItem({
    required String label,
    required String value,
    bool hasArrow = false,
    bool hasIcon = false,
    IconData? icon,
    VoidCallback? onTap,
  }) {
    return ListTile(
      title: Text(
        label,
        style: TextStyle(color: Colors.grey[600], fontSize: 16),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 16, color: Colors.black),
          ),
          if (hasArrow) ...[
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
          if (hasIcon && icon != null) ...[
            const SizedBox(width: 8),
            Icon(icon, size: 20, color: Colors.blue),
          ],
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _buildEditableItem({
    required String label,
    required TextEditingController controller,
    Function(String)? onChanged,
    bool isCurrency = false,
    String? suffixText,
  }) {
    return ListTile(
      title: Text(
        label,
        style: TextStyle(color: Colors.grey[600], fontSize: 16),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 120,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.end,
              keyboardType: TextInputType.number,
              onChanged: onChanged,
              style: const TextStyle(fontSize: 16, color: Colors.blue),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                suffixText: suffixText,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (isCurrency) ...[
            const SizedBox(width: 4),
            const Icon(Icons.edit, size: 16, color: Colors.blue),
          ],
        ],
      ),
    );
  }
}
