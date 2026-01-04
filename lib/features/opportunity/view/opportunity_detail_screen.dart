import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_event.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_state.dart';
import 'package:crm_flutter_app/features/activity/model/activity_model.dart';
import 'package:crm_flutter_app/features/activity/view/activity_detail_screen.dart';
import 'package:crm_flutter_app/features/activity/view/add_activity_screen.dart';
import 'package:crm_flutter_app/features/chat/bloc/chat_bloc.dart';
import 'package:crm_flutter_app/features/chat/bloc/chat_event.dart';
import 'package:crm_flutter_app/features/chat/bloc/chat_state.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/features/contact/views/contact_detail_screen.dart';
import 'package:crm_flutter_app/features/contact/views/list_contact_sreen.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/view/customer_detail_screen.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_event.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_state.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/opportunity/view/edit_opportunity_product_screen.dart';
import 'package:crm_flutter_app/features/opportunity/view/edit_opportunity_screen.dart';
import 'package:crm_flutter_app/features/opportunity/view/opportunity_full_detail_screen.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/view/add_order_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_detail_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_list_screen.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:crm_flutter_app/features/product/view/product_list_screen.dart';
import 'package:crm_flutter_app/features/product/view/stock_lookup_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class OpportunityStage {
  final String name;
  final int successRate;
  final IconData icon;

  const OpportunityStage({
    required this.name,
    required this.successRate,
    required this.icon,
  });
}

class OpportunityDetailScreen extends StatefulWidget {
  final Opportunity opportunity;
  final bool returnToList;
  const OpportunityDetailScreen({
    super.key,
    required this.opportunity,
    this.returnToList = false,
  });

  @override
  State<OpportunityDetailScreen> createState() =>
      _OpportunityDetailScreenState();
}

class _OpportunityDetailScreenState extends State<OpportunityDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Opportunity currentOpportunity;
  bool _hasUpdated = false; // Báo cho list screen biết cần reload
  bool _isFirstLoad = true;

  final _currencyFormatter = NumberFormat.decimalPattern('vi_VN');
  final _dateFormatter = DateFormat('dd/MM/yyyy');

  final List<OpportunityStage> _stages = const [
    OpportunityStage(
      name: 'Mở đầu',
      successRate: 10,
      icon: Icons.brightness_1_outlined,
    ),
    OpportunityStage(
      name: 'Khách hàng quan tâm',
      successRate: 30,
      icon: Icons.pie_chart_outline,
    ),
    OpportunityStage(
      name: 'Demo/Giới thiệu',
      successRate: 50,
      icon: Icons.pie_chart,
    ), // Giả định icon
    OpportunityStage(
      name: 'Đàm phán thương lượng',
      successRate: 70,
      icon: Icons.brightness_high,
    ),
    OpportunityStage(
      name: 'Kết thúc thành công',
      successRate: 100,
      icon: Icons.check_circle_outline,
    ),
    OpportunityStage(
      name: 'Kết thúc thất bại',
      successRate: 0,
      icon: Icons.thumb_down_outlined,
    ),
  ];

  final List<String> _winAnalysis = [
    'Giá cả và chính sách bán hàng tốt',
    'Dịch vụ chăm sóc khách hàng của công ty tốt',
    'Tin tưởng thương hiệu công ty',
    'Khả năng thuyết phục khách hàng của NVKD tốt',
    'Sản phẩm đáp ứng yêu cầu của KH',
  ];

  final List<String> _lostAnalysis = [
    'Giá cả và chính sách bán hàng chưa tốt',
    'Dịch vụ chăm sóc khách hàng của công ty chưa tốt',
    'Thương hiệu công ty không có uy tín',
    'Khả năng thuyết phục khách hàng của NVKD chưa tốt',
    'Sản phẩm không đáp ứng yêu cầu của KH',
    'Khách hàng sử dụng gói miễn phí',
  ];

  String _formatCompactCurrency(double amount) {
    if (amount >= 1000000000) {
      return '${(amount / 1000000000).toStringAsFixed(1).replaceAll('.', ',')} Tỷ';
    } else if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1).replaceAll('.', ',')} Tr';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1).replaceAll('.', ',')} N'; // Nghìn
    } else {
      return NumberFormat.decimalPattern('vi_VN').format(amount);
    }
  }

  double _parseDouble(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value.replaceAll(',', '')) ?? 0;
    return 0;
  }

  // Giả định thông tin người dùng hiện tại (Lấy từ AuthBloc hoặc Profile)
  final String _myName = 'Nguyễn Văn A';
  final String _myCompany = 'Công ty Giải Pháp Số 1';
  final String _myPhone = '0909 123 456';

  final List<Map<String, String>> _emailTemplates = [
    {
      'id': 'intro_opp',
      'name': '1. Giới thiệu giải pháp cho Cơ hội',
      'subject': 'Đề xuất giải pháp cho {{company}}',
      'body': '''Kính gửi Anh/Chị {{name}},

Em là {{my_name}}, đại diện kinh doanh tại {{my_company}}.

Qua trao đổi trước đây, em hiểu rằng {{company}} đang quan tâm đến giải pháp quản lý bán hàng hiệu quả.

Hiện tại bên em đang có gói dịch vụ phù hợp với nhu cầu của Anh/Chị, với các tính năng:
1. Quản lý Cơ hội bán hàng tự động
2. Theo dõi đơn hàng theo thời gian thực
3. Báo cáo doanh số chi tiết

Em xin phép gửi đính kèm báo giá sơ bộ. Nếu Anh/Chị quan tâm, em xin được hẹn một buổi demo ngắn.

Trân trọng,
{{my_name}}
SĐT: {{my_phone}}''',
    },
    {
      'id': 'follow_up_meeting',
      'name': '2. Cảm ơn sau buổi họp',
      'subject': 'Cảm ơn Anh/Chị đã tham gia buổi họp',
      'body': '''Chào Anh/Chị {{name}},

Cảm ơn Anh/Chị đã dành thời gian tham gia buổi họp với bên em hôm nay.

Như đã thảo luận, em xin tóm tắt lại các điểm chính:
1. Nhu cầu của {{company}}: ...
2. Giải pháp đề xuất: ...
3. Bước tiếp theo: ...

Em sẽ gửi báo giá chi tiết trong vòng 2 ngày tới.

Nếu có thắc mắc gì, Anh/Chị cứ liên hệ em nhé.

Thân mến,
{{my_name}}''',
    },
    {
      'id': 'send_quote_opp',
      'name': '3. Gửi báo giá',
      'subject': 'Báo giá dịch vụ cho {{company}}',
      'body': '''Kính gửi Anh/Chị {{name}},

Theo trao đổi trước đây, em xin gửi Anh/Chị bảng báo giá chi tiết (xem file đính kèm).

Trong báo giá này, bên em đã áp dụng ưu đãi đặc biệt dành cho khách hàng mới:
- Giảm 15% phí triển khai
- Tặng 3 tháng hỗ trợ kỹ thuật

Báo giá có hiệu lực đến hết tháng này.

Anh/Chị vui lòng xem xét và phản hồi lại em nhé.

Trân trọng,
{{my_name}}
{{my_company}}''',
    },
    {
      'id': 'confirm_demo',
      'name': '4. Xác nhận lịch Demo',
      'subject': 'Xác nhận lịch Demo sản phẩm',
      'body': '''Chào Anh/Chị {{name}},

Em xin xác nhận lại lịch Demo sản phẩm với {{company}}.

⏰ Thời gian: 14:00, Thứ Hai tuần sau
📍 Hình thức: Google Meet (Link sẽ gửi trước 30 phút)

Rất mong được gặp Anh/Chị trong buổi làm việc tới.

Trân trọng,
{{my_name}}''',
    },
    {
      'id': 'close_deal',
      'name': '5. Chúc mừng khi chốt thành công',
      'subject': 'Chúc mừng hợp tác cùng {{my_company}}',
      'body': '''Chào Anh/Chị {{name}},

Thay mặt {{my_company}}, em xin chúc mừng {{company}} đã trở thành đối tác của chúng tôi!

Đội ngũ kỹ thuật sẽ liên hệ trong 24h tới để bắt đầu triển khai.

Cảm ơn Anh/Chị đã tin tưởng sản phẩm của bên em.

Chúc {{company}} ngày càng phát triển!

Thân ái,
{{my_name}}''',
    },
  ];

  final TextEditingController _chatController = TextEditingController();

  // Hàm thay thế các biến (Placeholder) trong mẫu
  String _processTemplateText(String text) {
    String processed = text;

    // 1. Thông tin Khách hàng
    String customerName = 'Quý khách';
    String customerCompany = 'Quý công ty';

    // ✅ Ưu tiên Contact đầu tiên (nếu có)
    if (currentOpportunity.contacts.isNotEmpty) {
      customerName = currentOpportunity.contacts.first.fullName;
    }

    // ✅ Nếu không có contact, dùng customer
    if (customerName == 'Quý khách' && currentOpportunity.customer != null) {
      customerName = currentOpportunity.customer!.name;
    }

    // ✅ Tên công ty
    if (currentOpportunity.customer != null) {
      customerCompany = currentOpportunity.customer!.name;
    }

    processed = processed.replaceAll('{{name}}', customerName);
    processed = processed.replaceAll('{{company}}', customerCompany);

    // 2. Thông tin Người gửi (Sales)
    processed = processed.replaceAll('{{my_name}}', _myName);
    processed = processed.replaceAll('{{my_company}}', _myCompany);
    processed = processed.replaceAll('{{my_phone}}', _myPhone);

    return processed;
  }

  @override
  void initState() {
    super.initState();
    currentOpportunity = widget.opportunity;
    // Khởi tạo controller với 3 tab
    _tabController = TabController(length: 3, vsync: this);

    // Tải dữ liệu chi tiết mới nhất ngay khi mở màn hình
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OpportunityBloc>().add(
        FetchOpportunityDetail(currentOpportunity.id),
      );
      context.read<ActivityBloc>().add(
        FetchActivities(opportunityId: currentOpportunity.id),
      );
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<String?> _showReasonPicker(String title, List<String> reasons) async {
    return showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: reasons.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(reasons[index]),
                      onTap: () {
                        Navigator.of(
                          context,
                        ).pop(reasons[index]); // Trả về lý do đã chọn
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool get _hasPhoneNumber {
    // ✅ 1. Kiểm tra số điện thoại của Customer
    if (currentOpportunity.customer?.phone != null &&
        currentOpportunity.customer!.phone!.isNotEmpty) {
      return true;
    }

    // ✅ 2. Kiểm tra số điện thoại của tất cả Contacts
    for (var contact in currentOpportunity.contacts) {
      if ((contact.phoneMobile != null && contact.phoneMobile!.isNotEmpty) ||
          (contact.phoneWork != null && contact.phoneWork!.isNotEmpty) ||
          (contact.phoneOther != null && contact.phoneOther!.isNotEmpty)) {
        return true;
      }
    }

    // ✅ 3. Không có số điện thoại nào
    return false;
  }

  bool get _hasEmail {
    // ✅ 1. Kiểm tra email của Customer
    if (currentOpportunity.customer?.email != null &&
        currentOpportunity.customer!.email!.isNotEmpty) {
      return true;
    }

    // ✅ 2. Kiểm tra email của tất cả Contacts
    for (var contact in currentOpportunity.contacts) {
      if ((contact.emailWork != null && contact.emailWork!.isNotEmpty) ||
          (contact.emailPersonal != null &&
              contact.emailPersonal!.isNotEmpty)) {
        return true;
      }
    }

    // ✅ 3. Không có email nào
    return false;
  }

  void _showPhoneSelectionDialog() {
    List<Map<String, String>> phoneOptions = [];

    // ✅ 1. Thêm số điện thoại của Customer
    if (currentOpportunity.customer?.phone != null &&
        currentOpportunity.customer!.phone!.isNotEmpty) {
      phoneOptions.add({
        'label': 'Khách hàng: ${currentOpportunity.customer!.name}',
        'phone': currentOpportunity.customer!.phone!,
      });
    }

    // ✅ 2. Thêm số điện thoại của tất cả Contacts
    for (var contact in currentOpportunity.contacts) {
      if (contact.phoneMobile != null && contact.phoneMobile!.isNotEmpty) {
        phoneOptions.add({
          'label': '${contact.fullName} (Di động)',
          'phone': contact.phoneMobile!,
        });
      }
      if (contact.phoneWork != null && contact.phoneWork!.isNotEmpty) {
        phoneOptions.add({
          'label': '${contact.fullName} (Công việc)',
          'phone': contact.phoneWork!,
        });
      }
      if (contact.phoneOther != null && contact.phoneOther!.isNotEmpty) {
        phoneOptions.add({
          'label': '${contact.fullName} (Khác)',
          'phone': contact.phoneOther!,
        });
      }
    }

    // ✅ 3. Nếu chỉ có 1 số, gọi luôn
    if (phoneOptions.length == 1) {
      _makePhoneCall(phoneOptions.first['phone']!);
      return;
    }

    // ✅ 4. Nếu có nhiều số, hiện dialog chọn
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Chọn số điện thoại',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 1),
            ListView.builder(
              shrinkWrap: true,
              itemCount: phoneOptions.length,
              itemBuilder: (context, index) {
                final option = phoneOptions[index];
                return ListTile(
                  leading: const Icon(Icons.phone, color: Colors.blue),
                  title: Text(option['label']!),
                  subtitle: Text(option['phone']!),
                  onTap: () {
                    Navigator.pop(context);
                    _makePhoneCall(option['phone']!);
                  },
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    // ✅ Loại bỏ ký tự không phải số
    final cleanedPhone = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    final Uri phoneUri = Uri(scheme: 'tel', path: cleanedPhone);

    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Không thể thực hiện cuộc gọi'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _sendEmail(String email, {String? subject, String? body}) async {
    final String finalSubject =
        subject ??
        'Trao đổi về Cơ hội bán hàng ${currentOpportunity.opportunityName}';
    final String finalBody =
        body ?? 'Xin chào,\n\nTôi liên hệ về Cơ hội bán hàng...\n\nTrân trọng,';

    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: email,
      query: _encodeQueryParameters(<String, String>{
        'subject': finalSubject,
        'body': finalBody,
      }),
    );

    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Không thể mở ứng dụng Email'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }

  void _showEmailSelectionDialog() {
    List<Map<String, String>> emailOptions = [];

    // ✅ 1. Thêm email của Customer
    if (currentOpportunity.customer?.email != null &&
        currentOpportunity.customer!.email!.isNotEmpty) {
      emailOptions.add({
        'label': 'Khách hàng: ${currentOpportunity.customer!.name}',
        'email': currentOpportunity.customer!.email!,
        'type': 'Công ty',
      });
    }

    // ✅ 2. Thêm email của tất cả Contacts
    for (var contact in currentOpportunity.contacts) {
      if (contact.emailWork != null && contact.emailWork!.isNotEmpty) {
        emailOptions.add({
          'label': contact.fullName,
          'email': contact.emailWork!,
          'type': 'Công việc',
        });
      }
      if (contact.emailPersonal != null && contact.emailPersonal!.isNotEmpty) {
        emailOptions.add({
          'label': contact.fullName,
          'email': contact.emailPersonal!,
          'type': 'Cá nhân',
        });
      }
    }

    // ✅ 3. Nếu chỉ có 1 email, mở dialog chọn template luôn
    if (emailOptions.length == 1) {
      _showTemplateSelectionDialog(emailOptions.first['email']!);
      return;
    }

    // ✅ 4. Nếu có nhiều email, hiện dialog chọn email trước
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (bottomSheetContext) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Chọn Email nhận',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              ListView.builder(
                shrinkWrap: true,
                itemCount: emailOptions.length,
                itemBuilder: (context, index) {
                  final option = emailOptions[index];
                  return ListTile(
                    leading: Icon(
                      option['type'] == 'Công ty'
                          ? Icons.business
                          : option['type'] == 'Công việc'
                          ? Icons.work_outline
                          : Icons.person_outline,
                      color: Colors.blue,
                    ),
                    title: Text(option['label']!),
                    subtitle: Text('${option['email']} (${option['type']})'),
                    onTap: () {
                      Navigator.pop(bottomSheetContext);
                      _showTemplateSelectionDialog(option['email']!);
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showTemplateSelectionDialog(String targetEmail) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder:
              (_, scrollController) => Column(
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 8, bottom: 8),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12.0),
                    child: Text(
                      'Chọn mẫu Email',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: _emailTemplates.length + 1,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        // Mục đầu tiên: Soạn thảo mới
                        if (index == 0) {
                          return ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.green,
                                size: 20,
                              ),
                            ),
                            title: const Text(
                              'Soạn thảo mới (Trống)',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: const Text(
                              'Mở trình soạn thảo email mặc định',
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              _sendEmail(targetEmail, subject: '', body: '');
                            },
                          );
                        }

                        // Các mẫu template
                        final template = _emailTemplates[index - 1];
                        return ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.article_outlined,
                              color: Colors.blue,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            template['name']!,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                'Tiêu đề: ${template['subject']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                template['body']!.replaceAll('\n', ' '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          onTap: () {
                            Navigator.pop(context);

                            // Xử lý nội dung mẫu
                            final subject = _processTemplateText(
                              template['subject']!,
                            );
                            final body = _processTemplateText(
                              template['body']!,
                            );

                            _sendEmail(
                              targetEmail,
                              subject: subject,
                              body: body,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
        );
      },
    );
  }

  Future<void> _openMap(List<Address>? addresses) async {
    // 1. Kiểm tra danh sách địa chỉ
    if (addresses == null || addresses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chưa có thông tin địa chỉ để chỉ đường'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // 2. Lấy địa chỉ ưu tiên
    // (Với Order thì ưu tiên Shipping, với cái khác thì lấy cái đầu tiên)
    Address targetAddress;

    // Logic tìm địa chỉ Shipping (nếu có), nếu không lấy cái đầu tiên
    try {
      targetAddress = addresses.firstWhere(
        (a) => a.type == 'shipping',
        orElse: () => addresses.first,
      );
    } catch (e) {
      targetAddress = addresses.first;
    }

    // 3. Tạo Query tìm kiếm
    // Ưu tiên dùng fullAddress nếu có, nếu không thì ghép chuỗi
    String queryText = targetAddress.fullAddress ?? '';

    if (queryText.isEmpty) {
      final parts = [
        targetAddress.street,
        targetAddress.ward,
        targetAddress.province,
        targetAddress.country,
      ].where((s) => s != null && s.isNotEmpty).join(', ');
      queryText = parts;
    }

    if (queryText.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Địa chỉ không hợp lệ')));
      return;
    }

    // 4. Mở Google Map
    final googleMapUrl = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(queryText)}",
    );

    try {
      if (await canLaunchUrl(googleMapUrl)) {
        await launchUrl(googleMapUrl, mode: LaunchMode.externalApplication);
      } else {
        // Fallback: Nếu không mở được app, thử mở trình duyệt
        await launchUrl(googleMapUrl, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Không thể mở bản đồ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showConfirmUnlinkDialog({
    required String title,
    required String content,
    required VoidCallback onConfirm,
  }) async {
    return showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(title),
            content: Text(content),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  onConfirm();
                },
                child: const Text('Gỡ bỏ', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
  }

  Future<void> _showDeleteActivityDialog(Activity activity) async {
    return showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Xóa hoạt động?'),
            content: Text('Bạn có chắc muốn xóa "${activity.title}" không?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  // Gửi event xóa
                  context.read<ActivityBloc>().add(
                    DeleteActivity(
                      activityId: activity.id,
                      relatedEntityId:
                          widget.opportunity.id, // ID Cơ hội hiện tại
                      entityType: 'opportunity',
                    ),
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đang xóa hoạt động...')),
                  );
                },
                child: const Text('Xóa', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OpportunityBloc, OpportunityState>(
      listener: (context, state) {
        // Lắng nghe khi có thông tin chi tiết mới được tải về (sau khi Sửa)
        if (state is OpportunityProductAddSuccess) {
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop(); // Tắt loading dialog
          }

          setState(() {
            currentOpportunity = state.opportunity; // Cập nhật với data đầy đủ
            _hasUpdated = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Thêm hàng hóa thành công!'),
              backgroundColor: Colors.green,
            ),
          );
          return;
        }
        // ✅ Xử lý khi cập nhật giai đoạn thành công
        else if (state is OpportunityUpdateSuccess) {
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop();
          }
          // ❌ KHÔNG setState ở đây, vì data không đầy đủ
          // ✅ Gọi FetchOpportunityDetail để lấy data đầy đủ
          context.read<OpportunityBloc>().add(
            FetchOpportunityDetail(currentOpportunity.id),
          );
        }
        // ✅ Xử lý khi fetch detail thành công (sau khi update)
        else if (state is OpportunityDetailLoadSuccess) {
          _isFirstLoad = false;
          setState(() {
            currentOpportunity = state.opportunity; // Cập nhật với data đầy đủ
            _hasUpdated = true;
          });
        }
        // ✅ Xử lý lỗi
        else if (state is OpportunityUpdateFailure) {
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop(); // Tắt loading dialog
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: BlocBuilder<OpportunityBloc, OpportunityState>(
        builder: (context, state) {
          // Xử lý chung cho các state loading
          Widget? overlayWidget;
          if (state is OpportunityDetailLoading && _isFirstLoad) {
            return Scaffold(
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 1,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.of(context).pop(_hasUpdated),
                ),
                title: const Text(
                  'Chi tiết Cơ hội bán hàng',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                centerTitle: true,
              ),
              body: Center(child: CircularProgressIndicator()),
            );
          }
          // if (state is OpportunityDeleteLoading) { ... }

          return WillPopScope(
            onWillPop: () async {
              // ✅ Xử lý khi nhấn nút back
              if (widget.returnToList) {
                // Về OpportunityListScreen và load lại
                Navigator.of(
                  context,
                ).pop(true); // Trả về true để báo có thay đổi
              } else {
                // Hành vi mặc định
                Navigator.of(context).pop(_hasUpdated);
              }
              return false; // Ngăn không cho pop tự động
            },
            child: Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 1,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () {
                    print('🔙 [OpportunityDetail] Back pressed');
                    print('   returnToList: ${widget.returnToList}');
                    print('   _hasUpdated: $_hasUpdated');

                    if (widget.returnToList) {
                      print('   → Pop với result = true (reload list)');
                      Navigator.of(context).pop(true);
                    } else {
                      print('   → Pop với result = $_hasUpdated');
                      Navigator.of(context).pop(_hasUpdated);
                    }
                  },
                ),
                title: const Text(
                  'Chi tiết Cơ hội bán hàng',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                centerTitle: true,
                actions: [
                  TextButton(
                    child: const Text(
                      'Sửa',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          // TODO: Cần cung cấp các BLoC cần thiết cho EditOpportunityScreen
                          builder:
                              (_) => EditOpportunityScreen(
                                opportunity: currentOpportunity,
                              ),
                        ),
                      );

                      if (result == 'deleted' && mounted) {
                        Navigator.of(
                          context,
                        ).pop(true); // Quay về list và reload
                      } else if (result == true && mounted) {
                        setState(() {
                          _hasUpdated = true;
                        });
                        // Gọi BLoC để tải lại chi tiết
                        context.read<OpportunityBloc>().add(
                          FetchOpportunityDetail(currentOpportunity.id),
                        );
                      }
                    },
                  ),
                ],
              ),
              body: Stack(
                children: [
                  Column(
                    children: [
                      _buildOpportunityHeader(),
                      _buildTabBar(),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildRelatedTab(),
                            _buildGoodsTab(), // Tab Hàng hóa
                            _buildExchangeTab(), // Tab Trao đổi
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (overlayWidget != null) overlayWidget,
                ],
              ),
              bottomNavigationBar: SafeArea(child: _buildBottomActionBar()),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildActionButton(
            Icons.call_outlined,
            _hasPhoneNumber ? _showPhoneSelectionDialog : null,
            isDisabled: !_hasPhoneNumber,
          ),
          _buildActionButton(
            Icons.email_outlined,
            _hasEmail ? _showEmailSelectionDialog : null,
            isDisabled: !_hasEmail,
          ),
          _buildActionButton(Icons.map_outlined, () {
            if (currentOpportunity.customer != null &&
                currentOpportunity.customer!.addresses.isNotEmpty) {
              _openMap(currentOpportunity.customer!.addresses);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Cơ hội này chưa có thông tin địa chỉ khách hàng',
                  ),
                ),
              );
            }
          }),
          _buildActionButton(Icons.receipt_long_outlined, () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => MultiBlocProvider(
                      providers: [
                        // Cung cấp các BLoC cần thiết (Order, Customer, Product, Location...)
                        BlocProvider.value(
                          value: BlocProvider.of<OrderBloc>(context),
                        ),
                        BlocProvider.value(
                          value: BlocProvider.of<OpportunityBloc>(context),
                        ),
                        BlocProvider.value(
                          value: BlocProvider.of<ProductBloc>(context),
                        ),
                        BlocProvider.value(
                          value: BlocProvider.of<LocationBloc>(context),
                        ),
                        BlocProvider.value(
                          value: BlocProvider.of<AuthBloc>(context),
                        ),
                        // Nếu ở màn Opportunity thì thêm OpportunityBloc
                      ],
                      child: AddOrderScreen(
                        customTitle: 'Thêm đơn hàng', // <-- Đổi title
                        prefillOpp: currentOpportunity,
                        shouldNavigateToDetail: false,
                      ),
                    ),
              ),
            );
            if (result == true && mounted) {
              print(
                '🔄 [CustomerDetail] Đơn hàng đã tạo, reload opportunity...',
              );
              context.read<OpportunityBloc>().add(
                FetchOpportunityDetail(currentOpportunity.id),
              );

              // ✅ Hiển thị thông báo
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đơn hàng đã được tạo thành công!'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          }),
          _buildActionButton(Icons.more_horiz_outlined, () {
            _showMoreActionsSheet();
          }),
        ],
      ),
    );
  }

  void _showMoreActionsSheet() {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text(
                'Xóa Cơ hội bán hàng',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.of(sheetContext).pop(); // Đóng bottom sheet
                _showDeleteConfirmDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: const Text('Chia sẻ'),
              onTap: () {
                // TODO: Logic chia sẻ
                Navigator.of(sheetContext).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel_outlined),
              title: const Text('Hủy'),
              onTap: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmDialog() {
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Xác nhận xóa'),
            content: Text('Bạn có chắc chắn muốn xóa Cơ hộ bán hàng này?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Hủy'),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  // Gửi event xóa đến BLoC
                  context.read<OpportunityBloc>().add(
                    DeleteOpportunity(currentOpportunity.id),
                  );
                  Navigator.of(context).pop(true);
                },
                child: const Text('Xóa'),
              ),
            ],
          ),
    );
  }

  Widget _buildActionButton(
    IconData icon,
    VoidCallback? onTap, {
    bool isDisabled = false, // ✅ Thêm parameter
  }) {
    return InkWell(
      onTap: isDisabled ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isDisabled ? Colors.grey : Colors.blue, size: 24),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildOpportunityHeader() {
    final opp = currentOpportunity;
    final formatter = DateFormat('dd/MM/yyyy');
    final closeDate = opp.expectedCloseDate;
    final daysLeft = closeDate?.difference(DateTime.now()).inDays;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tên Cơ hội bán hàng
          ListTile(
            contentPadding: EdgeInsets.zero,
            trailing: Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: Colors.grey,
            ),
            title: Text(
              opp.opportunityName,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              closeDate != null
                  ? '${formatter.format(closeDate)} • Còn ${daysLeft ?? 0} ngày'
                  : 'Chưa có ngày kết thúc',
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (_) => OpportunityFullDetailScreen(
                        opportunity: currentOpportunity,
                      ),
                ),
              );
            },
          ),

          const SizedBox(height: 16),
          InkWell(
            onTap: _showStageSelectionSheet,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  opp.stage?.toUpperCase() ?? 'CHƯA XÁC ĐỊNH',
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                // Vòng tròn tỷ lệ
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade300, width: 2),
                  ),
                  child: Text(
                    '${opp.successRate}',
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),
          const SizedBox(height: 16),
          // Khách hàng
          ListTile(
            contentPadding: EdgeInsets.zero, // Bỏ padding mặc định của ListTile
            title: Text('Khách hàng', style: TextStyle(fontSize: 14)),
            subtitle: Text(
              opp.customer?.name ?? 'Chưa có khách hàng',
              style: const TextStyle(fontSize: 16, color: Colors.blue),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: Colors.grey,
            ),
            onTap:
                opp.customer != null
                    ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (_) => CustomerDetailScreen(
                                customer: currentOpportunity.customer!,
                              ),
                        ),
                      );
                    }
                    : null,
          ),
        ],
      ),
    );
  }

  void _showStageSelectionSheet() {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Chọn Giai đoạn',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 1),
            ListView.builder(
              shrinkWrap: true,
              itemCount: _stages.length,
              itemBuilder: (context, index) {
                final stage = _stages[index];
                final isSelected = stage.name == currentOpportunity.stage;

                return ListTile(
                  leading: Icon(stage.icon, color: Colors.blue),
                  title: Text(stage.name),
                  trailing:
                      isSelected
                          ? const Icon(Icons.check, color: Colors.blue)
                          : null,
                  onTap: () async {
                    if (!isSelected) {
                      String? reason;

                      // ✅ 1. Chọn lý do TRƯỚC (nếu cần)
                      if (stage.name == 'Kết thúc thành công') {
                        reason = await _showReasonPicker(
                          'Lý do thắng',
                          _winAnalysis,
                        );
                        if (reason == null) {
                          return; // User hủy → Không làm gì cả
                        }
                      } else if (stage.name == 'Kết thúc thất bại') {
                        reason = await _showReasonPicker(
                          'Lý do thất bại',
                          _lostAnalysis,
                        );
                        if (reason == null) return;
                      }

                      // ✅ 2. Đóng modal stage selection SAU KHI đã có reason
                      Navigator.of(sheetContext).pop();

                      // ✅ 3. Chuẩn bị data
                      final data = {
                        'stage': stage.name,
                        'success_rate': stage.successRate,
                        'contactIds':
                            currentOpportunity.contacts
                                .map((contact) => contact.id)
                                .toList(),
                      };

                      // ✅ 4. Thêm reason vào data (nếu có)
                      if (reason != null) {
                        data['win_loss_analysis'] = reason;
                      }

                      // ✅ 5. Kiểm tra mounted
                      if (!mounted) return;

                      // ✅ 6. Hiển thị loading
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder:
                            (context) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                      );

                      // ✅ 7. Gọi API update
                      context.read<OpportunityBloc>().add(
                        UpdateOpportunity(currentOpportunity.id, data),
                      );
                    } else {
                      // ✅ Nếu stage đã được chọn, chỉ đóng modal
                      Navigator.of(sheetContext).pop();
                    }
                  },
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        );
      },
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.blue,
        unselectedLabelColor: Colors.black54,
        indicatorColor: Colors.blue,
        indicatorWeight: 3,
        tabs: [
          Tab(text: 'Liên quan'),
          Tab(text: 'Hàng hóa'),
          Tab(text: 'Trao đổi'),
        ],
      ),
    );
  }

  Widget _buildExchangeTab() {
    // Lấy thông tin user hiện tại từ AuthBloc
    final authState = context.read<AuthBloc>().state;
    int currentUserId = 0;
    String currentUserName = 'Tôi';

    if (authState is AuthSuccess && authState.user != null) {
      currentUserId = authState.user!.id!;
      currentUserName = authState.user!.name ?? 'NV';
    }

    final authRepo = RepositoryProvider.of<AuthRepository>(context);

    return FutureBuilder<String?>(
      future: authRepo.getToken(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final token = snapshot.data!;

        return BlocProvider(
          create:
              (context) => ChatBloc(
                baseUrl: 'http://192.168.1.17:8000',
                token: token,
              ) // Thay IP của bạn
              ..add(
                ConnectChat(
                  entityId: currentOpportunity.id,
                  entityType: ChatEntityType.opportunity,
                  currentUserId: currentUserId,
                  currentUserName: currentUserName,
                ),
              ),
          child: Column(
            children: [
              Expanded(
                child: BlocBuilder<ChatBloc, ChatState>(
                  builder: (context, state) {
                    if (state is ChatLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state is ChatLoaded) {
                      // Tự động cuộn xuống cuối khi có tin mới
                      // (Bạn có thể thêm ScrollController để tối ưu hơn)
                      if (state.messages.isEmpty) {
                        return const Center(
                          child: Text("Chưa có trao đổi nào."),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: state.messages.length,
                        itemBuilder: (ctx, index) {
                          final msg = state.messages[index];
                          final isMe = msg.userId == state.currentUserId;
                          return _buildChatMessage(
                            msg.senderName,
                            msg.content,
                            DateFormat('HH:mm dd/MM').format(msg.createdAt),
                            isMe,
                          );
                        },
                      );
                    }
                    return const Center(child: Text("Lỗi kết nối chat."));
                  },
                ),
              ),
              // Input chat cần truy cập ChatBloc
              Builder(
                builder: (context) {
                  return _buildChatInput(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChatInput(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {}, // Tính năng file (chưa làm)
            icon: const Icon(Icons.add_circle_outline),
          ),
          Expanded(
            child: TextField(
              controller: _chatController,
              decoration: const InputDecoration(
                hintText: 'Nhập nội dung...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
              ),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(context),
            ),
          ),
          IconButton(
            onPressed: () => _sendMessage(context),
            icon: const Icon(Icons.send, color: Colors.blue),
          ),
        ],
      ),
    );
  }

  void _sendMessage(BuildContext context) {
    final text = _chatController.text.trim();
    if (text.isNotEmpty) {
      context.read<ChatBloc>().add(SendMessage(text));
      _chatController.clear();
    }
  }

  // Widget hiển thị bong bóng chat (Giữ nguyên style của bạn)
  Widget _buildChatMessage(
    String sender,
    String message,
    String time,
    bool isMe,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe)
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.grey[300],
              child: Text(
                sender[0].toUpperCase(),
                style: const TextStyle(fontSize: 12),
              ),
            ),
          if (!isMe) const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 8.0,
              ),
              decoration: BoxDecoration(
                color: isMe ? Colors.blue[100] : Colors.grey[200],
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isMe)
                    Text(
                      sender,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(message),
                  const SizedBox(height: 2),
                  Text(
                    time,
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoodsTab() {
    // Lấy danh sách hàng hóa từ state
    final products = currentOpportunity.products;

    // Tính toán tổng
    double subtotal = 0;
    double totalDiscount = 0;
    double totalTax = 0; // (Bạn cần thêm logic/trường thuế)
    int totalQuantity = 0;

    // Chỉ tính toán nếu có hàng hóa
    if (products.isNotEmpty) {
      for (var product in products) {
        final price = product.unitPrice ?? 0;
        final qty = product.quantity ?? 0;
        final discount = product.discount ?? 0;
        final tax = product.taxAmount ?? 0;
        subtotal += (price * qty);
        totalDiscount += discount;
        totalQuantity += qty;
        totalTax += tax;
      }
    }

    double totalAmount = subtotal - totalDiscount + totalTax;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildSectionHeader('THÔNG TIN HÀNG HÓA'),

        // --- Lặp qua danh sách hàng hóa ---
        ...products.map((product) {
          final itemSubtotal =
              (product.unitPrice ?? 0) * (product.quantity ?? 0);
          final itemDiscount = product.discount ?? 0;
          final itemTax = product.taxAmount ?? 0;
          final itemTotal = itemSubtotal - itemDiscount + itemTax;
          return ListTile(
            leading: IconButton(
              icon: Icon(Icons.remove_circle_outline, color: Colors.red),
              onPressed: () {
                // TODO: Gọi API xóa hàng hóa khỏi Cơ hội bán hàng
              },
            ),
            title: Text(
              product.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dòng 1: 1 x 100.000 = 100.000
                Text(
                  '${product.quantity ?? 0} x ${_currencyFormatter.format(product.unitPrice ?? 0)} = ${_currencyFormatter.format(itemSubtotal)}',
                  style: const TextStyle(fontSize: 13),
                ),
                // Dòng 2: Tiền chiết khấu
                if (itemDiscount > 0)
                  Text(
                    'Tiền chiết khấu: ${_currencyFormatter.format(itemDiscount)} (${product.discountRate?.toStringAsFixed(0) ?? ''}%)',
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                // Dòng 3: Tiền thuế
                if (itemTax > 0)
                  Text(
                    'Tiền thuế: ${_currencyFormatter.format(itemTax)} (${product.taxRate ?? ''})',
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
              ],
            ),
            trailing: Text(
              _currencyFormatter.format(itemTotal),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            onTap: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (_) => BlocProvider.value(
                        value: BlocProvider.of<OpportunityBloc>(context),
                        child: EditOpportunityProductScreen(
                          opportunityId: currentOpportunity.id,
                          product: product,
                        ),
                      ),
                ),
              );

              if (result == true && mounted) {
                // Đã cập nhật thành công, BLoC đã tự động emit state mới
                // (Không cần gọi Fetch, vì UpdateSuccess đã trả về data mới)
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cập nhật hàng hóa thành công!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
          );
        }),

        // --- Nút "Chọn hàng hóa" ---
        ListTile(
          leading: Icon(Icons.add_circle_outline, color: Colors.blue),
          title: const Text(
            'Chọn hàng hóa',
            style: TextStyle(color: Colors.blue),
          ),
          trailing: Icon(Icons.qr_code_scanner, color: Colors.blue),
          onTap: () async {
            // ✅ MỚI: Nhận List<Map<String, dynamic>>
            final selectedProducts = await Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => BlocProvider.value(
                      value: BlocProvider.of<ProductBloc>(context),
                      child: const StockLookupScreen(isPickerMode: true),
                    ),
              ),
            );

            if (!mounted) return;

            if (selectedProducts != null && selectedProducts is List) {
              // ✅ Hiển thị loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder:
                    (context) =>
                        const Center(child: CircularProgressIndicator()),
              );
              List<Map<String, dynamic>> productsListToSend = [];
              // ✅ Xử lý từng sản phẩm
              for (var productData in selectedProducts) {
                productsListToSend.add({
                  "productId": productData['productId'],
                  "quantity": productData['quantity'],
                  "unitPrice": productData['unitPrice'],
                  "discount": productData['discount'],
                  "discountRate": productData['discountRate'],
                  "taxRate": productData['taxRate'],
                  "taxAmount": productData['taxAmount'],
                  "totalAmount": productData['totalAmount'],
                });
              }

              if (productsListToSend.isNotEmpty) {
                context.read<OpportunityBloc>().add(
                  AddListProductsToOpportunity(
                    currentOpportunity.id,
                    productsListToSend,
                  ),
                );
              } else {
                Navigator.of(context).pop();
              }
            }
          },
        ),
        // --- Bảng tổng kết ---
        if (products.isNotEmpty) ...[
          _buildSectionHeader('TỔNG'),
          _buildDetailItem('Số lượng', totalQuantity.toString()),
          _buildDetailItem('Thành tiền', _currencyFormatter.format(subtotal)),
          _buildDetailItem(
            'Tiền chiết khấu',
            _currencyFormatter.format(totalDiscount),
          ),
          _buildDetailItem('Tiền thuế', _currencyFormatter.format(totalTax)),
          _buildDetailItem(
            'Tổng tiền',
            _currencyFormatter.format(totalAmount),
            valueColor: Colors.blue,
            isBold: true,
          ),
        ],

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildRelatedTab() {
    double totalAllOrders = 0;
    double totalAllDebt = 0;

    for (var order in currentOpportunity.orders) {
      double total = order.totalAmount ?? 0;
      double paid = _parseDouble(order.netRevenue); // Lấy thực thu
      double debt = total - paid;
      if (debt < 0) debt = 0;

      totalAllOrders += total;
      totalAllDebt += debt;
    }

    return BlocBuilder<ActivityBloc, ActivityState>(
      builder: (context, state) {
        List<Activity> tasks = [];
        List<Activity> calls = [];
        List<Activity> meetings = [];

        if (state is ActivityLoadSuccess) {
          tasks =
              state.activities
                  .where((a) => a.type == ActivityType.task)
                  .toList();
          calls =
              state.activities
                  .where((a) => a.type == ActivityType.call)
                  .toList();
          meetings =
              state.activities
                  .where((a) => a.type == ActivityType.meeting)
                  .toList();
        }
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            _buildRelatedItem('LIÊN HỆ', () async {
              final selectedContacts = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => BlocProvider.value(
                        value: BlocProvider.of<ContactBloc>(context),
                        child: const ContactListScreen(
                          isPickerMode: true, // ✅ Chế độ chọn
                          allowMultipleSelection: true, // ✅ Cho phép chọn nhiều
                        ),
                      ),
                ),
              );

              // 2. Xử lý kết quả trả về (List<Contact>)
              if (selectedContacts != null &&
                  selectedContacts is List<Contact> &&
                  selectedContacts.isNotEmpty) {
                // Lấy danh sách ID
                final List<int> contactIds =
                    selectedContacts.map((c) => c.id).toList();

                // Gọi Event để liên kết
                context.read<OpportunityBloc>().add(
                  LinkContactsToOpportunity(
                    opportunityId: currentOpportunity.id,
                    contactIds: contactIds,
                  ),
                );
              }
            }),
            ...currentOpportunity.contacts.map((contact) {
              return Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: ListTile(
                  title: Text(contact.fullName),
                  subtitle: Text(contact.position ?? 'Chưa có chức danh'),
                  leading: const Icon(Icons.person, color: Colors.green),
                  onLongPress: () {
                    _showConfirmUnlinkDialog(
                      title: 'Gỡ liên hệ?',
                      content:
                          'Bạn muốn gỡ liên hệ "${contact.fullName}" khỏi cơ hội này?',
                      onConfirm: () {
                        // Gửi event BLoC
                        context.read<OpportunityBloc>().add(
                          UnlinkContactFromOpportunity(
                            opportunityId: currentOpportunity.id,
                            contactId: contact.id,
                          ),
                        );
                        // Cập nhật UI tạm thời
                        setState(() {
                          currentOpportunity.contacts.removeWhere(
                            (c) => c.id == contact.id,
                          );
                        });
                      },
                    );
                  },
                  onTap: () {
                    // TODO: Điều hướng sang Chi tiết Liên hệ
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ContactDetailScreen(contact: contact),
                      ),
                    );
                  },
                ),
              );
            }).toList(),

            // (Đây là nơi bạn sẽ lặp qua danh sách các liên hệ phụ nếu có)
            // ...
            _buildRelatedItem(
              'ĐƠN HÀNG (Tổng: ${_formatCompactCurrency(totalAllOrders)} • Nợ: ${_formatCompactCurrency(totalAllDebt)})',
              () async {
                final selectedIds = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => BlocProvider.value(
                          value: BlocProvider.of<OrderBloc>(context),
                          child: const OrderListScreen(
                            isPickerMode: true, // ✅ Bật chế độ chọn
                            isGrouped: false,
                          ),
                        ),
                  ),
                );

                // 2. Xử lý kết quả trả về
                if (selectedIds != null &&
                    selectedIds is List<int> &&
                    selectedIds.isNotEmpty) {
                  // Gọi Event để liên kết
                  context.read<OpportunityBloc>().add(
                    LinkOrdersToOpportunity(
                      opportunityId: currentOpportunity.id,
                      orderIds: selectedIds,
                    ),
                  );
                }
              },
            ),
            ...currentOpportunity.orders.map((order) {
              final double total = order.totalAmount ?? 0;
              final double paid = _parseDouble(order.netRevenue); // Thực thu
              double debt = total - paid;
              if (debt < 0) debt = 0;
              bool showDebt = (paid > 0 && debt > 0);

              return Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.orderNumber ?? '---',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        _currencyFormatter.format(order.totalAmount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${order.createdAt != null ? _dateFormatter.format(order.createdAt!) : ''} • ${order.status ?? 'Chưa thực hiện'}',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          if (showDebt)
                            Text(
                              'Nợ ${_currencyFormatter.format(debt)}',
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  onLongPress: () {
                    _showConfirmUnlinkDialog(
                      title: 'Gỡ đơn hàng?',
                      content:
                          'Bạn muốn gỡ đơn hàng "${order.orderNumber ?? 'này'}" khỏi cơ hội này?',
                      onConfirm: () {
                        // Gửi event BLoC
                        context.read<OpportunityBloc>().add(
                          UnlinkOrderFromOpportunity(
                            opportunityId: currentOpportunity.id,
                            orderId: order.id,
                          ),
                        );
                        // Cập nhật UI tạm thời
                        setState(() {
                          currentOpportunity.orders.removeWhere(
                            (o) => o.id == order.id,
                          );
                        });
                      },
                    );
                  },
                  onTap: () async {
                    // Mở chi tiết đơn hàng
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (_) => MultiBlocProvider(
                              providers: [
                                BlocProvider.value(
                                  value: BlocProvider.of<OrderBloc>(context),
                                ),
                                // Truyền các BLoC khác nếu OrderDetail cần (Customer, Location...)
                                BlocProvider.value(
                                  value: BlocProvider.of<OpportunityBloc>(
                                    context,
                                  ),
                                ),
                                BlocProvider.value(
                                  value: BlocProvider.of<LocationBloc>(context),
                                ),
                              ],
                              child: OrderDetailScreen(order: order),
                            ),
                      ),
                    );

                    // Reload nếu có thay đổi
                    if (result == 'edit' && mounted) {
                      context.read<OpportunityBloc>().add(
                        FetchOpportunityDetail(currentOpportunity.id),
                      );
                    }
                  },
                ),
              );
            }),
            _buildRelatedItem('NHIỆM VỤ', () {
              _navigateToAddActivity('task');
            }),
            ...tasks.map((task) => _buildActivityTile(task)),
            _buildRelatedItem('CUỘC GỌI', () {
              _navigateToAddActivity('call');
            }),
            ...calls.map((call) => _buildActivityTile(call)),
            _buildRelatedItem('LỊCH HẸN', () {
              _navigateToAddActivity('meeting');
            }),
            ...meetings.map((meeting) => _buildActivityTile(meeting)),
          ],
        );
      },
    );
  }

  // ✅ HÀM MỚI: Dialog nhập số lượng
  Future<int?> _showQuantityDialog(Product product) async {
    final controller = TextEditingController(text: '1');
    return showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Thêm ${product.name}'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Số lượng',
              hintText: 'Nhập số lượng',
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                final qty = int.tryParse(controller.text) ?? 0;
                Navigator.of(context).pop(qty);
              },
              child: const Text('Thêm'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailItem(
    String label,
    String? value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    final displayValue =
        (value == null || value.isEmpty || value == '---') ? '---' : value;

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
            displayValue,
            style: TextStyle(
              fontSize: 16,
              color: valueColor ?? Colors.black,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      color: Colors.grey[200],
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[700],
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildActivityTile(Activity activity) {
    bool isCompleted = (activity.status == 'Hoàn thành');
    Color iconColor = Colors.grey;
    IconData icon;
    icon =
        isCompleted ? Icons.check_box_outlined : Icons.check_box_outline_blank;
    iconColor = isCompleted ? Colors.green : Colors.blue;

    return ListTile(
      leading: IconButton(
        icon: Icon(icon, color: iconColor),
        onPressed: () {
          final newStatus = isCompleted ? 'Chưa bắt đầu' : 'Hoàn thành';
          context.read<ActivityBloc>().add(
            UpdateActivity(
              activityId: activity.id,
              data: {'status': newStatus},
              opportunityId: currentOpportunity.id, // Cung cấp context
            ),
          );
        },
      ),
      title: Text(
        activity.title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(activity.status ?? 'Chưa có trạng thái'),
      dense: true,
      onLongPress: () {
        _showDeleteActivityDialog(activity);
      },
      onTap: () async {
        final result = await Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (_) => BlocProvider.value(
                  value: BlocProvider.of<ActivityBloc>(context),
                  child: ActivityDetailScreen(activity: activity),
                ),
          ),
        );
        if (result == true && mounted) {
          context.read<ActivityBloc>().add(
            FetchActivities(opportunityId: currentOpportunity.id),
          );
        }
      },
    );
  }

  void _navigateToAddActivity(String type) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => BlocProvider.value(
              value: BlocProvider.of<ActivityBloc>(context),
              child: AddActivityScreen(
                activityType: type,
                opportunity: currentOpportunity,
              ),
            ),
      ),
    );

    // BLoC đã tự động tải lại, nhưng nếu cần làm gì khác thì làm ở đây
    if (result == true) {
      context.read<ActivityBloc>().add(
        FetchActivities(opportunityId: currentOpportunity.id),
      );
    }
  }

  Widget _buildRelatedItem(String title, VoidCallback onTap) {
    return Container(
      color: Colors.grey[200],
      child: ListTile(
        title: Text(title, style: const TextStyle(fontSize: 16)),
        trailing: IconButton(
          icon: const Icon(Icons.add, color: Colors.blue),
          onPressed: onTap,
        ),
        dense: true,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
