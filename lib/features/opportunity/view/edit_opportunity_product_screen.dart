import 'dart:async';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_event.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_state.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/bloc/product_event.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class EditOpportunityProductScreen extends StatefulWidget {
  final int opportunityId;
  final Product product;

  const EditOpportunityProductScreen({
    super.key,
    required this.opportunityId,
    required this.product,
  });

  @override
  State<EditOpportunityProductScreen> createState() =>
      _EditOpportunityProductScreenState();
}

class _EditOpportunityProductScreenState
    extends State<EditOpportunityProductScreen> {
  final _unitPriceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _discountRateController = TextEditingController();
  final _discountAmountController = TextEditingController();

  // Biến state
  double _unitPrice = 0;
  int _quantity = 1;
  double _discountRate = 0; // Tỷ lệ %
  double _discountAmount = 0;
  String? _selectedTaxRate;
  double _taxAmount = 0;
  double _subtotal = 0; // Thành tiền
  double _totalAmount = 0; // Tổng tiền

  final _formatter = NumberFormat.decimalPattern('vi_VN');

  final List<String> _taxRates = const [
    '- Không chọn -',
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
    print(widget.product.taxRate);
    _unitPrice = widget.product.unitPrice ?? widget.product.salesPrice ?? 0;
    _quantity = widget.product.quantity ?? 1;

    // Giả sử model Product của bạn đã có 'discountRate' và 'taxRate'
    // (Bạn cần cập nhật model Product.fromJson để parse các trường này từ bảng nối)
    _discountRate = widget.product.discountRate ?? 0;
    _discountAmount = widget.product.discount ?? 0;
    _selectedTaxRate = widget.product.taxRate.toString(); // <-- SỬA LẠI

    _unitPriceController.text = _formatter.format(_unitPrice);
    _quantityController.text = _quantity.toString();
    _discountRateController.text = _discountRate.toString();
    _discountAmountController.text = _formatter.format(_discountAmount);

    _calculateTotals();
  }

  double _getTaxRateValue() {
    if (_selectedTaxRate == null) return 0;
    switch (_selectedTaxRate) {
      case '5%':
        return 5.0;
      case '8%':
        return 8.0;
      case '10%':
        return 10.0;
      // KCT (Không chịu thuế), KKKNT (Không kê khai nộp thuế) = 0%
      case '0%':
      case 'KCT':
      case 'KKKNT':
      case '- Không chọn -':
      default:
        return 0.0;
    }
  }

  // --- HÀM TÍNH TOÁN ---
  void _calculateTotals() {
    setState(() {
      _subtotal = _unitPrice * _quantity;

      // Tính toán lại chiết khấu (ưu tiên tỷ lệ)
      if (_discountRate > 0) {
        _discountAmount = _subtotal * (_discountRate / 100);
        _discountAmountController.text = _formatter.format(_discountAmount);
      } else {
        _discountRate = (_discountAmount / _subtotal) * 100;
        _discountRateController.text = _discountRate.toStringAsFixed(1);
      }

      // Tính thuế
      final taxRateValue = _getTaxRateValue(); // Lấy giá trị số (vd: 5.0)
      _taxAmount = (_subtotal - _discountAmount) * (taxRateValue / 100);

      // Tính tổng
      _totalAmount = _subtotal - _discountAmount + _taxAmount;
    });
  }

  // --- HÀM LƯU ---
  void _onSave() {
    final data = {
      "quantity": _quantity,
      "unitPrice": _unitPrice,
      "discount": _discountAmount,
      "discountRate": _discountRate,
      "taxRate": _selectedTaxRate,
      "taxAmount": _taxAmount,
      "totalAmount": _totalAmount,
    };

    context.read<OpportunityBloc>().add(
      UpdateProductInOpportunity(widget.opportunityId, widget.product.id, data),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OpportunityBloc, OpportunityState>(
      listener: (context, state) {
        if (state is OpportunityUpdateLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is OpportunityUpdateSuccess) {
          Navigator.of(context).pop(); // Tắt dialog
          Navigator.of(context).pop(true); // Quay về, báo thành công
        } else if (state is OpportunityUpdateFailure) {
          Navigator.of(context).pop(); // Tắt dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text(
            widget.product.productCode ?? 'Sửa Hàng hóa',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: _confirmAndDeleteProduct,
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

  // Header (Bánh, HH000001...)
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
                widget.product.name.isNotEmpty ? widget.product.name[0] : 'H',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            widget.product.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAndDeleteProduct() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Xác nhận xóa'),
            content: const Text(
              'Bạn có chắc chắn muốn xóa sản phẩm này khỏi Cơ hội bán hàng?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Xóa', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
    if (confirm == true) {
      context.read<OpportunityBloc>().add(
        RemoveProductFromOpportunity(
          widget.opportunityId,
          widget.product.junctionId!,
        ),
      );
    }
  }

  // Các trường (Đơn vị tính, Đơn giá...)
  Widget _buildDetailFields() {
    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          _buildDetailItem(
            label: 'Đơn vị tính',
            value: widget.product.unit ?? 'Cái',
            onTap: () {
              /* TODO: Mở chọn ĐVT */
            },
          ),
          _buildEditableItem(
            label: 'Đơn giá',
            controller: _unitPriceController,
            onChanged: (value) {
              _unitPrice = double.tryParse(value.replaceAll('.', '')) ?? 0;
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
              _discountRate = double.tryParse(value.replaceAll('%', '')) ?? 0;
              _discountAmount = _subtotal * (_discountRate / 100);
              _calculateTotals();
            },
          ),
          _buildEditableItem(
            label: 'Tiền chiết khấu',
            controller: _discountAmountController,
            onChanged: (value) {
              _discountAmount = double.tryParse(value.replaceAll('.', '')) ?? 0;
              _discountRate = 0; // Tắt tỷ lệ %
              _calculateTotals();
            },
          ),
          _buildSingleSelectionField<String>(
            label: 'Thuế suất',
            value: _selectedTaxRate,
            options: _taxRates,
            displayItem: (rate) => rate, // Hiển thị chuỗi
            onChange: (newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedTaxRate = newValue;
                  _calculateTotals(); // Tính toán lại
                });
              }
            },
          ),
          _buildDetailItem(
            label: 'Tiền thuế',
            value: _formatter.format(_taxAmount),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleSelectionField<T>({
    required String label,
    required T? value,
    required List<T> options,
    required String Function(T) displayItem,
    required ValueChanged<T?> onChange,
  }) {
    return InkWell(
      onTap: () async {
        final result = await showModalBottomSheet<T>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          builder:
              (ctx) => ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16.0),
                  topRight: Radius.circular(16.0),
                ),
                child: Container(
                  color: Colors.white,
                  child: _SelectionSheet<T>(
                    title: label,
                    items: options,
                    initialValue: value,
                    displayItem: displayItem,
                  ),
                ),
              ),
        );
        onChange(result); // GỌI ONCHANGE NGAY CẢ KHI NULL
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: Colors.grey[600]),
            floatingLabelBehavior:
                FloatingLabelBehavior.always, // Luôn hiển thị label
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFFE0E0E0)),
            ),
            contentPadding: const EdgeInsets.only(top: 10, bottom: 10),
          ),
          child: Row(
            children: [
              Expanded(child: Container()), // Đẩy value sang phải
              Text(
                value != null ? displayItem(value) : '- Không chọn -',
                style: const TextStyle(fontSize: 16, color: Colors.black),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  // Thanh Bottom (Số lượng, Tổng tiền, Nút Xong)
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Số lượng', style: TextStyle(fontSize: 16)),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle, color: Colors.blue),
                    onPressed: () {
                      if (_quantity > 1) {
                        _quantity--;
                        _quantityController.text = _quantity.toString();
                        _calculateTotals();
                      }
                    },
                  ),
                  SizedBox(
                    width: 50,
                    child: TextFormField(
                      controller: _quantityController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        _quantity = int.tryParse(value) ?? 1;
                        _calculateTotals();
                      },
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.blue),
                    onPressed: () {
                      _quantity++;
                      _quantityController.text = _quantity.toString();
                      _calculateTotals();
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng tiền',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                _formatter.format(_totalAmount),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Xong', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }

  // Widget cho một dòng chi tiết (chỉ xem)
  Widget _buildDetailItem({
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return ListTile(
      title: Text(label, style: TextStyle(color: Colors.grey[600])),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: const TextStyle(fontSize: 16)),
          if (onTap != null) ...[
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ],
      ),
      onTap: onTap,
    );
  }

  // Widget cho một dòng có thể sửa (có bút)
  Widget _buildEditableItem({
    required String label,
    required TextEditingController controller,
    Function(String)? onChanged,
    String? suffixText,
  }) {
    return ListTile(
      title: Text(label, style: TextStyle(color: Colors.grey[600])),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 100, // Giới hạn chiều rộng
            child: TextFormField(
              controller: controller,
              textAlign: TextAlign.end,
              keyboardType: TextInputType.number,
              onChanged: onChanged,
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                suffixText: suffixText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.edit_outlined, size: 16, color: Colors.grey[400]),
        ],
      ),
    );
  }
}

class _SelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final String Function(T) displayItem;
  final T? initialValue; // Đổi tên từ selectedValue

  const _SelectionSheet({
    super.key,
    required this.title,
    required this.items,
    required this.displayItem,
    this.initialValue,
  });

  @override
  State<_SelectionSheet<T>> createState() => _SelectionSheetState<T>();
}

class _SelectionSheetState<T> extends State<_SelectionSheet<T>> {
  late List<T> _filteredItems;
  final TextEditingController _searchController = TextEditingController();
  T? _selectedValue; // State nội bộ

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _selectedValue = widget.initialValue;
    _searchController.addListener(_filterItems);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredItems =
          widget.items.where((item) {
            return widget.displayItem(item).toLowerCase().contains(query);
          }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, scrollController) {
        return Column(
          children: [
            AppBar(
              title: Text(widget.title),
              automaticallyImplyLeading: false,
              leading: TextButton(
                onPressed: () => Navigator.of(context).pop(), // Nút Hủy
                child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(_selectedValue),
                  child: const Text(
                    'Xong',
                    style: TextStyle(color: Colors.blue, fontSize: 16),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Tìm kiếm',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _filteredItems.length,
                itemBuilder: (context, index) {
                  final item = _filteredItems[index];
                  final isSelected = item == _selectedValue;
                  return ListTile(
                    title: Text(widget.displayItem(item)),
                    trailing:
                        isSelected
                            ? const Icon(Icons.check, color: Colors.blue)
                            : null,
                    onTap: () {
                      setState(() => _selectedValue = item);
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
