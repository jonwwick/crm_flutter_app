import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EditOpportunityProductLocalScreen extends StatefulWidget {
  final Map<String, dynamic> productData;

  const EditOpportunityProductLocalScreen({
    super.key,
    required this.productData,
  });

  @override
  State<EditOpportunityProductLocalScreen> createState() =>
      _EditOpportunityProductLocalScreenState();
}

class _EditOpportunityProductLocalScreenState
    extends State<EditOpportunityProductLocalScreen> {
  final _unitPriceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _discountRateController = TextEditingController();
  final _discountAmountController = TextEditingController();

  // Biến state
  late double _unitPrice;
  late int _quantity;
  late double _discountRate;
  late double _discountAmount;
  late double _taxAmount;
  late double _subtotal;
  late double _totalAmount;
  String _selectedTaxRate = '- Không chọn -';
  String _selectedUnit = 'Cái';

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

  final List<String> _units = const [
    'Cái',
    'Chiếc',
    'Hộp',
    'Thùng',
    'Kg',
    'Lít',
    'Mét',
  ];

  @override
  void initState() {
    super.initState();
    _prefillData();
  }

  @override
  void dispose() {
    _unitPriceController.dispose();
    _quantityController.dispose();
    _discountRateController.dispose();
    _discountAmountController.dispose();
    super.dispose();
  }

  void _prefillData() {
    final p = widget.productData;
    _unitPrice = (p['unitPrice'] as num?)?.toDouble() ?? 0;
    _quantity = (p['quantity'] as num?)?.toInt() ?? 1;
    _discountAmount = (p['discount'] as num?)?.toDouble() ?? 0;
    _taxAmount = (p['taxAmount'] as num?)?.toDouble() ?? 0;
    _discountRate = (p['discountRate'] as num?)?.toDouble() ?? 0;
    _selectedTaxRate = p['taxRate']?.toString() ?? '- Không chọn -';
    _selectedUnit = p['unit']?.toString() ?? 'Cái';

    // Tính ngược lại % chiết khấu nếu chưa có
    if (_discountRate == 0 &&
        _discountAmount > 0 &&
        _unitPrice * _quantity > 0) {
      _discountRate = (_discountAmount / (_unitPrice * _quantity)) * 100;
    }

    // Cập nhật UI
    _unitPriceController.text = _formatter.format(_unitPrice);
    _quantityController.text = _quantity.toString();
    _discountAmountController.text = _formatter.format(_discountAmount);
    _discountRateController.text =
        _discountRate > 0 ? _discountRate.toStringAsFixed(1) : '';

    _calculateTotals();
  }

  double _getTaxRateValue() {
    switch (_selectedTaxRate) {
      case '5%':
        return 5.0;
      case '8%':
        return 8.0;
      case '10%':
        return 10.0;
      case '0%':
      case 'KCT':
      case 'KKKNT':
      case '- Không chọn -':
      default:
        return 0.0;
    }
  }

  void _calculateTotals() {
    setState(() {
      _subtotal = _unitPrice * _quantity;

      // Tính toán chiết khấu (ưu tiên tỷ lệ)
      if (_discountRate > 0) {
        _discountAmount = _subtotal * (_discountRate / 100);
        _discountAmountController.text = _formatter.format(_discountAmount);
      } else if (_discountAmount > 0) {
        _discountRate = (_discountAmount / _subtotal) * 100;
        _discountRateController.text = _discountRate.toStringAsFixed(1);
      }

      // Tính thuế
      final taxRateValue = _getTaxRateValue();
      _taxAmount = (_subtotal - _discountAmount) * (taxRateValue / 100);

      // Tính tổng
      _totalAmount = _subtotal - _discountAmount + _taxAmount;
    });
  }

  void _onSave() {
    final updatedData = {
      ...widget.productData,
      'quantity': _quantity,
      'unitPrice': _unitPrice,
      'discount': _discountAmount,
      'discountRate': _discountRate,
      'taxRate': _selectedTaxRate,
      'taxAmount': _taxAmount,
      'totalAmount': _totalAmount,
      'unit': _selectedUnit,
    };
    Navigator.pop(context, updatedData);
  }

  void _onDelete() {
    Navigator.pop(context, 'delete');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          widget.productData['name'] ?? 'Hàng hóa',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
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
          children: [
            _buildProductHeader(),
            const SizedBox(height: 8),
            _buildDetailFields(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Future<void> _confirmAndDeleteProduct() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Xác nhận xóa'),
            content: const Text(
              'Bạn có chắc chắn muốn xóa sản phẩm này khỏi danh sách?',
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
      _onDelete();
    }
  }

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
                widget.productData['name']?.toString().isNotEmpty == true
                    ? widget.productData['name'][0].toUpperCase()
                    : 'H',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.productData['name'] ?? 'Sản phẩm',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.productData['productCode'] != null)
                  Text(
                    widget.productData['productCode'],
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailFields() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          _buildSingleSelectionField<String>(
            label: 'Đơn vị tính',
            value: _selectedUnit,
            options: _units,
            displayItem: (unit) => unit,
            onChange: (newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedUnit = newValue;
                });
              }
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
              _calculateTotals();
            },
          ),
          _buildEditableItem(
            label: 'Tiền chiết khấu',
            controller: _discountAmountController,
            onChanged: (value) {
              _discountAmount = double.tryParse(value.replaceAll('.', '')) ?? 0;
              _discountRate = 0;
              _calculateTotals();
            },
          ),
          _buildSingleSelectionField<String>(
            label: 'Thuế suất',
            value: _selectedTaxRate,
            options: _taxRates,
            displayItem: (rate) => rate,
            onChange: (newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedTaxRate = newValue;
                  _calculateTotals();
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
        onChange(result);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: Colors.grey[600]),
            floatingLabelBehavior: FloatingLabelBehavior.always,
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFFE0E0E0)),
            ),
            contentPadding: const EdgeInsets.only(top: 10, bottom: 10),
          ),
          child: Row(
            children: [
              Expanded(child: Container()),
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

  Widget _buildDetailItem({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildEditableItem({
    required String label,
    required TextEditingController controller,
    Function(String)? onChanged,
    String? suffixText,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 120,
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
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.edit_outlined, size: 16, color: Colors.grey[400]),
            ],
          ),
        ],
      ),
    );
  }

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
                        setState(() {
                          _quantity--;
                          _quantityController.text = _quantity.toString();
                          _calculateTotals();
                        });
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
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.blue),
                    onPressed: () {
                      setState(() {
                        _quantity++;
                        _quantityController.text = _quantity.toString();
                        _calculateTotals();
                      });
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
                  fontSize: 20,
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
}

// Selection Sheet Widget
class _SelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final String Function(T) displayItem;
  final T? initialValue;

  const _SelectionSheet({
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
  T? _selectedValue;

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
              backgroundColor: Colors.white,
              leading: TextButton(
                onPressed: () => Navigator.of(context).pop(),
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
