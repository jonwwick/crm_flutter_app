import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

// 1. Formatter cho số tiền (Ví dụ: 1000000 -> 1.000.000)
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Chỉ giữ lại số
    String value = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    // Nếu rỗng sau khi lọc
    if (value.isEmpty) return newValue.copyWith(text: '');

    // Định dạng số
    double number = double.parse(value);
    final formatter = NumberFormat.decimalPattern('vi_VN');
    String newText = formatter.format(number);

    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

// 2. Formatter cho số điện thoại (Ví dụ: 0901234567 -> 090-1234-567)
class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Chỉ giữ lại số
    final text = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    // Logic định dạng: xxx-xxxx-xxx
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      // Thêm dấu gạch ngang sau ký tự thứ 3 và thứ 7 (nếu còn ký tự tiếp theo)
      if (nonZeroIndex == 3 && nonZeroIndex != text.length) {
        buffer.write('-');
      } else if (nonZeroIndex == 7 && nonZeroIndex != text.length) {
        buffer.write('-');
      }
    }

    final string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}
