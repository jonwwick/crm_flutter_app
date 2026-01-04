import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderDiscountScreen extends StatefulWidget {
  final double currentDiscount;
  final double currentDiscountRate;
  final String currentTaxRate;
  final double curruntTaxAmount;
  final double orderAmount;

  const OrderDiscountScreen({
    super.key,
    required this.currentDiscount,
    required this.currentDiscountRate,
    required this.currentTaxRate,
    required this.orderAmount,
    required this.curruntTaxAmount,
  });

  @override
  State<OrderDiscountScreen> createState() => _OrderDiscountScreenState();
}

class _OrderDiscountScreenState extends State<OrderDiscountScreen> {
  late TextEditingController _discountRateController;
  late TextEditingController _discountAmountController;

  final List<String> _taxRates = ['0%', '5%', '8%', '10%', 'KCT', 'KKKNT'];
  String _discountMethod = 'amount';
  late String _selectedTaxRate;
  final _formatter = NumberFormat.decimalPattern('vi_VN');

  @override
  void initState() {
    super.initState();
    _selectedTaxRate = widget.currentTaxRate;
    // Xác định phương thức ban đầu dựa trên dữ liệu truyền vào
    if (widget.currentDiscountRate > 0) {
      _discountMethod = 'order';
    } else {
      _discountMethod = 'amount';
    }

    _discountRateController = TextEditingController(
      text:
          widget.currentDiscountRate > 0
              ? _formatRate(widget.currentDiscountRate)
              : '',
    );

    _discountAmountController = TextEditingController(
      text:
          widget.currentDiscount > 0
              ? _formatter.format(widget.currentDiscount)
              : '',
    );
  }

  @override
  void dispose() {
    _discountRateController.dispose();
    _discountAmountController.dispose();
    super.dispose();
  }

  // Helper: Format tỷ lệ % (ví dụ: 10.0 -> "10", 10.5 -> "10.5")
  String _formatRate(double rate) {
    if (rate == rate.roundToDouble()) {
      return rate.toInt().toString();
    }
    return rate.toStringAsFixed(2);
  }

  // Helper: Parse số tiền từ string "100.000" -> 100000.0
  double _parseCurrency(String text) {
    if (text.isEmpty) return 0;
    return double.tryParse(text.replaceAll('.', '').replaceAll(',', '.')) ?? 0;
  }

  // Logic: Nhập số tiền -> Tính %
  void _onAmountChanged(String value) {
    if (widget.orderAmount == 0) return;

    // Xử lý format hiển thị
    String cleanValue = value.replaceAll('.', '');
    if (cleanValue.isNotEmpty) {
      double val = double.tryParse(cleanValue) ?? 0;

      // Không cho nhập quá tổng tiền đơn hàng
      if (val > widget.orderAmount) val = widget.orderAmount;

      String formatted = _formatter.format(val);
      if (value != formatted) {
        _discountAmountController.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
      }

      // Tính toán %
      double calculatedRate = (val / widget.orderAmount) * 100;
      // Cập nhật ô % (không kích hoạt listener của nó)
      _discountRateController.text = _formatRate(calculatedRate);
    } else {
      _discountRateController.text = '';
    }
  }

  // Logic: Nhập % -> Tính số tiền
  void _onRateChanged(String value) {
    double inputRate = double.tryParse(value.replaceAll(',', '.')) ?? 0;

    // Giới hạn 100%
    if (inputRate > 100) {
      inputRate = 100;
      _discountRateController.text = "100";
      _discountRateController.selection = const TextSelection.collapsed(
        offset: 3,
      );
    }

    // Tính tiền
    double calculatedAmount = (widget.orderAmount * inputRate) / 100;
    _discountAmountController.text = _formatter.format(calculatedAmount);
  }

  @override
  Widget build(BuildContext context) {
    bool isOrderMethod = _discountMethod == 'order'; // True nếu chọn theo %

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Chiết khấu đơn hàng',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Trả về kết quả
              double finalAmount = _parseCurrency(
                _discountAmountController.text,
              );
              double finalRate =
                  double.tryParse(
                    _discountRateController.text.replaceAll(',', '.'),
                  ) ??
                  0;
              double taxPercent = 0;
              if (_selectedTaxRate.contains('%')) {
                taxPercent =
                    double.tryParse(_selectedTaxRate.replaceAll('%', '')) ?? 0;
              }

              // Thuế được giảm nhờ chiết khấu đơn hàng
              double taxAmount = finalAmount * (taxPercent / 100);

              Navigator.pop(context, {
                'discount': finalAmount,
                'discountRate': finalRate,
                'taxRate': _selectedTaxRate,
                'taxAmount': taxAmount,
              });
            },
            child: const Text(
              'Áp dụng',
              style: TextStyle(
                color: Colors.blue,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Phương pháp chiết khấu',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),

            RadioListTile<String>(
              value: 'amount',
              groupValue: _discountMethod,
              onChanged: (v) => setState(() => _discountMethod = v!),
              title: const Text('Chiết khấu số tiền'),
              contentPadding: EdgeInsets.zero,
            ),
            RadioListTile<String>(
              value: 'order',
              groupValue: _discountMethod,
              onChanged: (v) => setState(() => _discountMethod = v!),
              title: const Text('Chiết khấu đơn hàng (%)'),
              contentPadding: EdgeInsets.zero,
            ),

            const Divider(height: 32),

            Text(
              isOrderMethod ? '% chiết khấu' : 'Tiền chiết khấu',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),

            TextField(
              controller:
                  isOrderMethod
                      ? _discountRateController
                      : _discountAmountController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              onChanged: (val) {
                if (isOrderMethod) {
                  _onRateChanged(val);
                } else {
                  _onAmountChanged(val);
                }
              },
              decoration: InputDecoration(
                hintText: '0',
                suffixText: isOrderMethod ? '%' : 'đ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
            ),
            const Text(
              'Thuế suất',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildSingleSelectionField(
              value: _selectedTaxRate,
              options: _taxRates,
              displayItem: (item) => item,
              onTap: () async {
                final result = await showModalBottomSheet<String>(
                  context: context,
                  builder:
                      (ctx) => _SelectionSheet(
                        title: 'Thuế suất',
                        items: _taxRates,
                        displayItem: (i) => i,
                        selectedValue: _selectedTaxRate,
                      ),
                );
                if (result != null) {
                  setState(() => _selectedTaxRate = result);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleSelectionField({
    required String? value,
    required List<String> options,
    required String Function(String) displayItem,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value ?? '- Không chọn -',
              style: const TextStyle(fontSize: 16),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _SelectionSheet extends StatelessWidget {
  final String title;
  final List<String> items;
  final String Function(String) displayItem;
  final String? selectedValue;

  const _SelectionSheet({
    required this.title,
    required this.items,
    required this.displayItem,
    this.selectedValue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(displayItem(item)),
                trailing:
                    item == selectedValue
                        ? const Icon(Icons.check, color: Colors.blue)
                        : null,
                onTap: () => Navigator.pop(context, item),
              );
            },
          ),
        ),
      ],
    );
  }
}
