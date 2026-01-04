import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OpportunityFullDetailScreen extends StatefulWidget {
  final Opportunity opportunity;
  const OpportunityFullDetailScreen({super.key, required this.opportunity});

  @override
  State<OpportunityFullDetailScreen> createState() =>
      _OpportunityFullDetailScreenState();
}

class _OpportunityFullDetailScreenState
    extends State<OpportunityFullDetailScreen> {
  late Opportunity opp;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    opp = widget.opportunity;
  }

  String formatDate(dynamic date) {
    if (date == null || date.toString().isEmpty) return '---';
    try {
      if (date is DateTime) return DateFormat('dd/MM/yyyy').format(date);
      if (date is String) {
        final dt = DateTime.tryParse(date);
        if (dt != null) return DateFormat('dd/MM/yyyy').format(dt);
      }
      return 'Ngày không hợp lệ';
    } catch (e) {
      return 'Ngày không hợp lệ';
    }
  }

  @override
  Widget build(BuildContext context) {
    final double productsTotal = opp.products.fold<double>(0.0, (sum, p) {
      if (p.totalAmount != null) return sum + p.totalAmount!;
      return sum;
    });
    final moneyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông tin Cơ hội bán hàng'),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          TextButton(
            onPressed: () {
              //Todo: Chuyển đến trang sửa thông tin
            },
            child: Text(
              'Sửa',
              style: TextStyle(color: Colors.blue, fontSize: 16),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildSectionHeader('THÔNG TIN CHUNG'),
          _buildDetailItem('Khách hàng', opp.customer?.name ?? '---'),
          _buildDetailItem('Tên Cơ hội bán hàng', opp.opportunityName),
          _buildDetailItem(
            'Liên hệ chính',
            opp.contacts.isNotEmpty ? opp.contacts.first.fullName : '---',
          ),
          _buildDetailItem(
            'Loại Cơ hội bán hàng',
            opp.opportunityType ?? '---',
          ),
          _buildDetailItem('Loại hàng hóa', opp.productType ?? '---'),
          _buildDetailItem(
            'Số tiền',
            (productsTotal > 0) ? moneyFormatter.format(productsTotal) : '---',
          ),
          _buildDetailItem('Giai đoạn', opp.stage ?? '---'),

          // --- Các trường mở rộng ---
          _buildDetailItem('Tỷ lệ thành công', '${opp.successRate ?? 0}%'),
          _buildDetailItem(
            'Lý do thắng/thua',
            opp.winLostAnalysis != null
                ? (opp.winLostAnalysis ?? '---')
                : '---',
          ),
          _buildDetailItem(
            'Doanh số kỳ vọng',
            opp.expectedRevenue != null
                ? NumberFormat.currency(
                  locale: 'vi_VN',
                  symbol: 'đ',
                ).format(opp.expectedRevenue)
                : '---',
          ),
          _buildDetailItem(
            'Ngày kỳ vọng/Kết thúc',
            formatDate(opp.expectedCloseDate),
          ),
          _buildDetailItem('Nguồn gốc', opp.source ?? '---'),
          _buildDetailItem('Chiến dịch', opp.salesCampaign ?? '---'),
          _buildDetailItem('Dự án bán hàng', opp.salesProject ?? '---'),

          _buildSectionHeader('THÔNG TIN MÔ TẢ'),
          _buildDetailItem('Mô tả', opp.description ?? '---'),

          // --- Địa chỉ (Giả định lấy địa chỉ đầu tiên) ---
          _buildSectionHeader('THÔNG TIN ĐỊA CHỈ'),
          _buildDetailItem(
            'Quốc gia',
            opp.addresses.isNotEmpty
                ? (opp.addresses.first.country ?? '---')
                : '---',
          ),
          _buildDetailItem(
            'Tỉnh/Thành phố',
            opp.addresses.isNotEmpty
                ? (opp.addresses.first.province ?? '---')
                : '---',
          ),
          _buildDetailItem(
            'Phường/Xã',
            opp.addresses.isNotEmpty
                ? (opp.addresses.first.ward ?? '---')
                : '---',
          ),
          _buildDetailItem(
            'Số nhà, Đường phố',
            opp.addresses.isNotEmpty
                ? (opp.addresses.first.street ?? '---')
                : '---',
          ),
          _buildDetailItem(
            'Địa chỉ đầy đủ',
            opp.addresses.isNotEmpty
                ? (opp.addresses.first.fullAddress ?? '---')
                : '---',
          ),

          _buildSectionHeader('THÔNG TIN HỆ THỐNG'),
          _buildDetailItem(
            'Người tạo',
            opp.ownerName ?? '---',
            valueColor: Colors.blue,
          ),
          _buildDetailItem('Người thực hiện', opp.assignee?.name ?? '---'),
          _buildDetailItem('Ngày tạo', formatDate(opp.createdAt)),
          _buildDetailItem(
            'Mã Cơ hội bán hàng',
            opp.opportunityCode ?? '---',
            valueColor: Colors.blue,
          ),
          TextButton(
            style: TextButton.styleFrom(splashFactory: NoSplash.splashFactory),
            onPressed: () => setState(() => _isExpanded = !_isExpanded),
            child: Text(
              _isExpanded
                  ? 'Hiển thị thông tin rút gọn'
                  : 'Hiển thị thông tin đầy đủ',
              style: const TextStyle(color: Colors.blueAccent),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, {Color? valueColor}) {
    final displayValue = (value.isEmpty || value == '---') ? '---' : value;
    if (!_isExpanded && displayValue == '---') {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
          child: Text(
            value,
            style: TextStyle(fontSize: 16, color: valueColor ?? Colors.black),
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      color: Colors.grey[300],
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[700],
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}
