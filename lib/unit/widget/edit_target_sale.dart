import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EditableTargetCell extends StatefulWidget {
  final double initialValue;
  final ValueChanged<String> onChanged;

  const EditableTargetCell({
    super.key,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<EditableTargetCell> createState() => _EditableTargetCellState();
}

class _EditableTargetCellState extends State<EditableTargetCell> {
  late TextEditingController _controller;
  final _currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    // Khởi tạo giá trị ban đầu, format theo kiểu tiền tệ
    _controller = TextEditingController(
      text: _currencyFormat.format(widget.initialValue),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.right, // Canh phải cho số
      decoration: const InputDecoration(
        border: OutlineInputBorder(), // Viền bao quanh như hình
        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        isDense: true, // Cho ô nhập gọn hơn
      ),
      // Khi người dùng thay đổi, loại bỏ dấu phẩy/chấm để lấy số thô
      onChanged: (value) {
        // Loại bỏ ký tự không phải số (ví dụ: dấu chấm, phẩy)
        String cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');
        widget.onChanged(cleanValue);
      },
      // (Tùy chọn) Tự động format lại khi unfocus
      onEditingComplete: () {
        // Format lại số vừa nhập để hiển thị đẹp
        String cleanValue = _controller.text.replaceAll(RegExp(r'[^0-9]'), '');
        if (cleanValue.isNotEmpty) {
          _controller.text = _currencyFormat.format(
            double.tryParse(cleanValue) ?? 0,
          );
        }
        FocusScope.of(context).unfocus();
      },
    );
  }
}
