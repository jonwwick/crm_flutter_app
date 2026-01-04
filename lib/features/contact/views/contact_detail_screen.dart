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
import 'package:crm_flutter_app/features/contact/bloc/contact_event.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_state.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/features/contact/views/edit_contact.sreen.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_event.dart';
import 'package:crm_flutter_app/features/opportunity/view/opportunity_detail_screen.dart';
import 'package:crm_flutter_app/features/opportunity/view/opportunity_list_screen.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/view/add_order_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_detail_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_list_screen.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:crm_flutter_app/permission_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactDetailScreen extends StatefulWidget {
  final Contact contact;
  const ContactDetailScreen({super.key, required this.contact});

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Contact currentContact; // State nội bộ để lưu Contact đã cập nhật
  bool _isExpanded = false; // State cho việc hiển thị/ẩn trường trống
  bool _hasUpdated = false; // State để báo cho ListScreen biết cần reload

  final String _myName = 'Nguyễn Văn A';
  final String _myCompany = 'Công ty Giải Pháp Số 1';
  final String _myPhone = '0909 123 456';

  final List<Map<String, String>> _emailTemplates = [
    {
      'id': 'intro_cold',
      'name': '1. Giới thiệu giải pháp (Lần đầu)',
      'subject': 'Giải pháp tối ưu doanh thu cho {{company}}',
      'body': '''Kính gửi Anh/Chị {{name}},

Em là {{my_name}}, đại diện kinh doanh tại {{my_company}}.

Em được biết {{company}} đang hoạt động mạnh trong lĩnh vực bán lẻ. Hiện tại bên em đang có giải pháp CRM giúp tối ưu quy trình chăm sóc khách hàng và gia tăng tỷ lệ chốt đơn lên đến 30%.

Em xin phép gửi đính kèm hồ sơ năng lực (Profile) để Anh/Chị tham khảo.

Nếu Anh/Chị quan tâm, em xin phép được hẹn một buổi demo ngắn (khoảng 15 phút) để trình bày rõ hơn về giải pháp này.

Mong nhận được phản hồi từ Anh/Chị.

Trân trọng,
{{my_name}}
SĐT: {{my_phone}}''',
    },
    {
      'id': 'follow_up_call',
      'name': '2. Cảm ơn sau cuộc gọi',
      'subject':
          'Tổng hợp nội dung cuộc trao đổi ngày hôm nay - {{my_company}}',
      'body': '''Chào Anh/Chị {{name}},

Cảm ơn Anh/Chị đã dành thời gian trao đổi qua điện thoại với em sáng nay.

Như đã thảo luận, em xin gửi lại các thông tin chính về gói dịch vụ mà bên mình đang quan tâm:
1. Tính năng quản lý Lead tự động.
2. Báo cáo doanh số theo thời gian thực.
3. Chi phí triển khai dự kiến: ...

Anh/Chị xem qua nếu cần điều chỉnh gì cứ nhắn em nhé. Em sẽ gọi lại để hỗ trợ chi tiết hơn vào ngày mai ạ.

Chúc Anh/Chị một ngày làm việc hiệu quả!

Thân mến,
{{my_name}}''',
    },
    {
      'id': 'send_quote',
      'name': '3. Gửi báo giá chi tiết',
      'subject': 'Báo giá dịch vụ Phần mềm quản lý từ {{my_company}}',
      'body': '''Kính gửi Quý đối tác {{company}},
Kính gửi Anh/Chị {{name}},

Căn cứ vào nhu cầu thực tế của bên mình, em xin trân trọng gửi bảng báo giá chi tiết (file đính kèm).

Trong báo giá này, bên em đã áp dụng chương trình ưu đãi giảm 10% dành cho khách hàng mới trong tháng này.

Anh/Chị vui lòng xem xét, nếu có thắc mắc về hạng mục nào, Anh/Chị cứ phản hồi lại email này giúp em nhé.

Trân trọng,
{{my_name}}
{{my_company}}''',
    },
    {
      'id': 'meeting_confirm',
      'name': '4. Xác nhận lịch hẹn Demo',
      'subject': 'Xác nhận lịch hẹn Demo sản phẩm - {{my_company}}',
      'body': '''Chào Anh/Chị {{name}},

Em xin gửi email này để xác nhận lại lịch hẹn Demo sản phẩm giữa {{my_company}} và {{company}}.

⏰ Thời gian: 14:00, Ngày mai.
📍 Hình thức: Google Meet (Link: ...)

Rất mong được gặp Anh/Chị trong buổi làm việc tới.

Trân trọng,
{{my_name}}''',
    },
    {
      'id': 'nurture',
      'name': '5. Chăm sóc khách hàng cũ',
      'subject': 'Cập nhật tính năng mới từ {{my_company}}',
      'body': '''Chào Anh/Chị {{name}},

Đã lâu không liên lạc, hy vọng công việc tại {{company}} vẫn thuận lợi.

Hôm nay bên em vừa ra mắt bộ tính năng AI mới giúp tự động hóa quy trình Sales. Em nghĩ tính năng này sẽ rất hữu ích cho mô hình kinh doanh hiện tại của bên mình.

Em gửi Anh/Chị tài liệu tham khảo bên dưới nhé.

Chúc Anh/Chị nhiều sức khỏe!

Thân,
{{my_name}}''',
    },
  ];
  final TextEditingController _chatController = TextEditingController();

  String _processTemplateText(String text) {
    String processed = text;

    // 1. Thông tin Khách hàng (Lead)
    processed = processed.replaceAll('{{name}}', currentContact.fullName);

    // Xử lý tên công ty khách hàng: Nếu không có thì dùng "Quý công ty"
    String customerCompany = 'Quý công ty';

    processed = processed.replaceAll('{{company}}', customerCompany);

    // 2. Thông tin Người gửi (Sales - Bạn)
    // Thực tế bạn nên lấy từ AuthBloc -> User Model
    processed = processed.replaceAll('{{my_name}}', _myName);
    processed = processed.replaceAll('{{my_company}}', _myCompany);
    processed = processed.replaceAll('{{my_phone}}', _myPhone);

    return processed;
  }

  @override
  void initState() {
    super.initState();
    currentContact = widget.contact;
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContactBloc>().add(FetchContactDetail(currentContact.id));
      context.read<ActivityBloc>().add(
        FetchActivities(contactId: currentContact.id),
      );
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  double _parseDouble(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value.replaceAll(',', '')) ?? 0;
    return 0;
  }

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

  final _currencyFormatter = NumberFormat.decimalPattern('vi_VN');
  final _dateFormatter = DateFormat('dd/MM/yyyy');

  bool get _hasPhoneNumber {
    return (currentContact.phoneMobile != null &&
            currentContact.phoneMobile!.isNotEmpty) ||
        (currentContact.phoneWork != null &&
            currentContact.phoneWork!.isNotEmpty);
  }

  bool get _hasEmail {
    return (currentContact.emailPersonal != null &&
            currentContact.emailPersonal!.isNotEmpty) ||
        (currentContact.emailWork != null &&
            currentContact.emailWork!.isNotEmpty);
  }

  void _showPhoneSelectionDialog() {
    final mobile = currentContact.phoneMobile;
    final work = currentContact.phoneWork;

    // Logic:
    // 1. Nếu chỉ có 1 số -> Chuyển thẳng sang bước 2 (Chọn phương thức)
    if (mobile != null && mobile.isNotEmpty && (work == null || work.isEmpty)) {
      _makePhoneCall(mobile);
      return;
    }
    if (work != null && work.isNotEmpty && (mobile == null || mobile.isEmpty)) {
      _makePhoneCall(work);
      return;
    }

    // 2. Nếu có nhiều số -> Hiện bảng chọn số (Bước 1 - Hình 1)
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext bottomSheetContext) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Chọn số điện thoại',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1),

              if (mobile != null && mobile.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.phone_android, color: Colors.blue),
                  title: Text(mobile),
                  subtitle: const Text('Di động'),
                  onTap: () {
                    Navigator.pop(bottomSheetContext); // Đóng bảng chọn số
                    _makePhoneCall(mobile);
                  },
                ),

              if (work != null && work.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.phone, color: Colors.green),
                  title: Text(work),
                  subtitle: const Text('Cơ quan'),
                  onTap: () {
                    Navigator.pop(bottomSheetContext); // Đóng bảng chọn số
                    _makePhoneCall(work); // Mở bảng chọn phương thức
                  },
                ),
            ],
          ),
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

  void _showEmailSelectionDialog() {
    final personal = currentContact.emailPersonal;
    final work = currentContact.emailWork;

    // 1. Nếu chỉ có 1 email -> Chọn mẫu luôn
    if (personal != null &&
        personal.isNotEmpty &&
        (work == null || work.isEmpty)) {
      _showTemplateSelectionDialog(personal);
      return;
    }
    if (work != null &&
        work.isNotEmpty &&
        (personal == null || personal.isEmpty)) {
      _showTemplateSelectionDialog(work);
      return;
    }

    // 2. Nếu có nhiều email -> Chọn email trước -> Chọn mẫu sau
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext bottomSheetContext) {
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
              if (personal != null && personal.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.person_outline, color: Colors.blue),
                  title: Text(personal),
                  subtitle: const Text('Cá nhân'),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    _showTemplateSelectionDialog(
                      personal,
                    ); // Chuyển sang chọn mẫu
                  },
                ),
              if (work != null && work.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.work_outline, color: Colors.orange),
                  title: Text(work),
                  subtitle: const Text('Công việc'),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    _showTemplateSelectionDialog(work); // Chuyển sang chọn mẫu
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showTemplateSelectionDialog(String targetEmail) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Để bottom sheet có thể cao hơn
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          // Cho phép kéo lên xuống
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder:
              (_, scrollController) => Column(
                children: [
                  // Thanh nắm kéo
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
                      itemCount:
                          _emailTemplates.length +
                          1, // +1 cho mục "Soạn thảo mới"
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
                          isThreeLine:
                              true, // Cho phép hiển thị subtitle nhiều dòng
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

  String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }

  Future<void> _sendEmail(String email, {String? subject, String? body}) async {
    // SỬA: Sử dụng tham số truyền vào, nếu null thì mới dùng mặc định
    final String finalSubject =
        subject ?? 'Trao đổi công việc với ${currentContact.fullName}';
    final String finalBody =
        body ??
        'Xin chào ${currentContact.fullName},\n\nTôi liên hệ từ công ty...\n\nTrân trọng,';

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
                      relatedEntityId: widget.contact.id, // ID Cơ hội hiện tại
                      entityType: 'contact',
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
    return BlocListener<ContactBloc, ContactState>(
      listener: (context, state) {
        // Lắng nghe khi có thông tin chi tiết mới được tải về
        if (state is ContactDetailLoadSuccess) {
          // if (Navigator.canPop(context)) {
          //   Navigator.of(context).pop(); // Tắt dialog loading (nếu có)
          // }
          setState(() {
            currentContact = state.contact; // Cập nhật state nội bộ
            _hasUpdated = true; // Đánh dấu là đã có cập nhật
          });
          // ScaffoldMessenger.of(context).showSnackBar(
          //   const SnackBar(
          //     content: Text('Đã cập nhật thông tin thành công!'),
          //     backgroundColor: Colors.green,
          //     duration: Duration(seconds: 2),
          //   ),
          // );
        } else if (state is ContactDetailLoadFailure) {
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop(); // Tắt dialog loading (nếu có)
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi tải dữ liệu: ${state.error}'),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state is ContactDeleteSuccess) {
          print('✅ [DetailScreen] Contact deleted, popping to list');
          // Pop về ListScreen với result = true
          Navigator.of(context).pop(true);
        }
        // ✅ THÊM LISTENER XÓA THẤT BẠI
        else if (state is ContactDeleteFailure) {
          print('❌ [DetailScreen] Delete failed: ${state.error}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi xóa: ${state.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: BlocBuilder<ContactBloc, ContactState>(
        builder: (context, state) {
          // Xử lý chung cho các state loading (tải chi tiết, đang xóa,...)
          Widget? overlayWidget;
          if (state is ContactDetailLoading) {
            overlayWidget = const Center(child: CircularProgressIndicator());
          } else if (state is ContactDeleteLoading) {
            overlayWidget = Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Đang xóa...', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 1,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () {
                  // Trả về `true` nếu đã có cập nhật
                  Navigator.of(context).pop(_hasUpdated);
                },
              ),
              title: const Text(
                'Chi tiết Liên hệ',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              centerTitle: true,
              actions: [
                WriteAccessOnly(
                  child: TextButton(
                    child: const Text(
                      'Sửa',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => EditContactScreen(contact: currentContact),
                        ),
                      );

                      if (result == true && mounted) {
                        // Nếu có cập nhật, gọi BLoC để tải lại chi tiết
                        context.read<ContactBloc>().add(
                          FetchContactDetail(currentContact.id),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
            body: Stack(
              // Dùng Stack để hiển thị overlay loading
              children: [
                Column(
                  children: [
                    _buildContactHeader(),
                    _buildTabBar(),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildRelatedTab(),
                          _buildDetailsTab(),
                          _buildExchangeTab(),
                        ],
                      ),
                    ),
                  ],
                ),
                if (overlayWidget != null) overlayWidget,
              ],
            ),
            bottomNavigationBar: SafeArea(child: _buildBottomActionBar()),
          );
        },
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return WriteAccessOnly(
      hideCompletely: false,
      child: Container(
        height: 60,
        decoration: const BoxDecoration(color: Colors.white),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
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
                            value: BlocProvider.of<ContactBloc>(context),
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
                          prefillContact: currentContact,
                          shouldNavigateToDetail: false,
                        ),
                      ),
                ),
              );
              if (result == true && mounted) {
                print('🔄 [CustomerDetail] Đơn hàng đã tạo, reload contact...');
                context.read<ContactBloc>().add(
                  FetchContactDetail(currentContact.id),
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
            _buildActionButton(
              Icons.call_outlined,
              _hasPhoneNumber ? _showPhoneSelectionDialog : () {},
              isEnabled: _hasPhoneNumber,
            ),
            _buildActionButton(
              Icons.email_outlined,
              _hasEmail ? _showEmailSelectionDialog : () {},
              isEnabled: _hasEmail,
            ),
            _buildActionButton(Icons.map_outlined, () {
              _openMap(widget.contact.addresses);
            }),
            _buildActionButton(Icons.more_horiz, () {
              // TODO: Mở bottom sheet cho các hành động khác (Xóa,...)
              _showMoreActionsSheet();
            }),
          ],
        ),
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
                'Xóa liên hệ',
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
            content: Text(
              'Bạn có chắc chắn muốn xóa liên hệ "${currentContact.fullName}"?',
            ),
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
                  context.read<ContactBloc>().add(
                    DeleteContact(currentContact.id),
                  );
                },
                child: const Text('Xóa'),
              ),
            ],
          ),
    );
  }

  Widget _buildActionButton(
    IconData icon,
    VoidCallback onTap, {
    bool isEnabled = true,
  }) {
    return InkWell(
      onTap: isEnabled ? onTap : null,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isEnabled ? Colors.blue : Colors.grey),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildContactHeader() {
    // Logic format SĐT có thể copy từ LeadDetailScreen
    String? displayPhone =
        currentContact.phoneMobile?.isNotEmpty == true
            ? currentContact.phoneMobile
            : currentContact.phoneWork;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentContact.fullName.isNotEmpty
                      ? currentContact.fullName
                      : '(Chưa có tên)',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (displayPhone != null && displayPhone.isNotEmpty)
                  Text(
                    displayPhone,
                    style: const TextStyle(color: Colors.blue),
                  ),
              ],
            ),
          ),
          Column(
            children: [
              const CircleAvatar(
                radius: 25,
                backgroundColor: Colors.green, // Đổi màu cho Contact
                child: Icon(Icons.person, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 0,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Thêm', style: TextStyle(color: Colors.blue)),
              ),
            ],
          ),
        ],
      ),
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
        tabs: const [
          Tab(text: 'Liên quan'),
          Tab(text: 'Chi tiết'),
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
                  entityId: currentContact.id,
                  entityType: ChatEntityType.contact,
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

  Widget _getStageIcon(String? stage) {
    switch (stage) {
      case 'Kết thúc thành công':
        return const Icon(
          Icons.check_circle_outline,
          color: Colors.blue,
        ); // Solid
      case 'Kết thúc thất bại':
        return const Icon(Icons.thumb_down_outlined, color: Colors.red);
      case 'Mở đầu':
        return const Icon(Icons.brightness_1_outlined);
      case 'Khách hàng quan tâm':
        return const Icon(Icons.pie_chart_outline);
      case 'Demo/Giới thiệu':
        return const Icon(Icons.pie_chart);
      case 'Đàm phán thương lượng':
        return const Icon(Icons.brightness_high); // Outline
      default:
        return const Icon(Icons.brightness_1_outlined, color: Colors.grey);
    }
  }

  Widget _buildRelatedTab() {
    final currencyFormatter = NumberFormat.compactCurrency(
      locale: 'vi_VN',
      symbol: 'đ',
    );
    double totalAllOrders = 0;
    double totalAllDebt = 0;

    String formatDate(DateTime? date) {
      if (date == null) return '---';
      return DateFormat('dd/MM/yyyy').format(date);
    }

    for (var order in currentContact.orders) {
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
            _buildRelatedItem('Cơ hội bán hàng', () async {
              final selectedIds = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => BlocProvider.value(
                        value: BlocProvider.of<OpportunityBloc>(context),
                        child: const OpportunityListScreen(
                          isPickerMode: true, // ✅ Bật chế độ chọn
                        ),
                      ),
                ),
              );

              // 2. Xử lý kết quả trả về (List<int> ids)
              if (selectedIds != null &&
                  selectedIds is List<int> &&
                  selectedIds.isNotEmpty) {
                // Gọi Event để liên kết
                context.read<ContactBloc>().add(
                  LinkOpportunitiesToContact(
                    // Chúng ta sẽ tạo event này ở bước 3
                    contactId: currentContact.id,
                    opportunityIds: selectedIds,
                  ),
                );
              }
            }), // Contact có thể liên quan đến nhiều Cơ hội bán hàng
            ...currentContact.opportunities.map((opp) {
              return Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: _getStageIcon(opp.stage),
                  title: Row(
                    children: [
                      Text(
                        opp.expectedCloseDate != null
                            ? formatDate(opp.expectedCloseDate!)
                            : 'Không có ngày',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        ' • ',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        currencyFormatter.format(opp.amount ?? 0),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    opp.stage ?? 'Chưa có giai đoạn',
                    style: const TextStyle(fontSize: 14),
                  ),
                  onLongPress: () {
                    _showConfirmUnlinkDialog(
                      title: 'Gỡ cơ hội?',
                      content:
                          'Bạn muốn gỡ cơ hội "${opp.opportunityName}" khỏi liên hệ này?',
                      onConfirm: () {
                        // Gửi event BLoC
                        context.read<ContactBloc>().add(
                          UnlinkOpportunityFromContact(
                            contactId: currentContact.id,
                            opportunityId: opp.id,
                          ),
                        );
                        // Cập nhật UI tạm thời
                        setState(() {
                          currentContact.opportunities.removeWhere(
                            (o) => o.id == opp.id,
                          );
                        });
                      },
                    );
                  },
                  onTap: () async {
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (_) => MultiBlocProvider(
                              providers: [
                                BlocProvider.value(
                                  value: BlocProvider.of<OpportunityBloc>(
                                    context,
                                  ),
                                ),
                                BlocProvider.value(
                                  value: BlocProvider.of<CustomerBloc>(context),
                                ),
                                BlocProvider.value(
                                  value: BlocProvider.of<LocationBloc>(context),
                                ),
                              ],
                              child: OpportunityDetailScreen(opportunity: opp),
                            ),
                      ),
                    );
                    if (result == true && mounted) {
                      print(
                        '🔄 [ContactDetail] Nhận được tín hiệu cập nhật từ Opportunity. Tải lại...',
                      );
                      context.read<ContactBloc>().add(
                        FetchContactDetail(currentContact.id),
                      );
                    }
                  },
                ),
              );
            }).toList(),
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
                            isGrouped: false, // Tùy chọn hiển thị
                          ),
                        ),
                  ),
                );

                // 2. Xử lý kết quả trả về (List<int> orderIds)
                if (selectedIds != null &&
                    selectedIds is List<int> &&
                    selectedIds.isNotEmpty) {
                  // Gọi API cập nhật contactId cho các đơn hàng này
                  // Bạn cần thêm event vào ContactBloc hoặc OrderBloc

                  context.read<ContactBloc>().add(
                    LinkOrdersToContact(
                      contactId: currentContact.id,
                      orderIds: selectedIds,
                    ),
                  );
                }
              },
            ),
            ...currentContact.orders.map((order) {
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
                          'Bạn muốn gỡ đơn hàng "${order.orderNumber ?? 'này'}" khỏi liên hệ này?',
                      onConfirm: () {
                        // Gửi event BLoC
                        context.read<ContactBloc>().add(
                          UnlinkOrderFromContact(
                            contactId: currentContact.id,
                            orderId: order.id,
                          ),
                        );
                        // Cập nhật UI tạm thời
                        setState(() {
                          currentContact.orders.removeWhere(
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
                                  value: BlocProvider.of<CustomerBloc>(context),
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
                    if (mounted) {
                      print(
                        '🔄 [ContactDetail] Quay về từ OrderDetail, reload contact...',
                      );
                      context.read<ContactBloc>().add(
                        FetchContactDetail(currentContact.id),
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

  void _navigateToAddActivity(String type) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => BlocProvider.value(
              value: BlocProvider.of<ActivityBloc>(context),
              child: AddActivityScreen(
                activityType: type,
                contact: currentContact,
              ),
            ),
      ),
    );

    // BLoC đã tự động tải lại, nhưng nếu cần làm gì khác thì làm ở đây
    if (result == true) {
      context.read<ActivityBloc>().add(
        FetchActivities(contactId: currentContact.id),
      );
    }
  }

  Widget _buildActivityTile(Activity activity) {
    bool isCompleted = (activity.status == 'Hoàn thành');
    IconData icon;
    Color iconColor = Colors.grey;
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
              contactId: currentContact.id, // Cung cấp context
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
            FetchActivities(contactId: currentContact.id),
          );
        }
      },
    );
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

  Widget _buildDetailsTab() {
    final contact = currentContact;
    Address? billingAddress;
    Address? shippingAddress;

    if (contact.addresses.isNotEmpty) {
      try {
        billingAddress = contact.addresses.firstWhere(
          (addr) => addr.type == 'billing',
        );
      } catch (e) {
        billingAddress = null;
      }

      try {
        shippingAddress = contact.addresses.firstWhere(
          (addr) => addr.type == 'shipping',
        );
      } catch (e) {
        shippingAddress = null;
      }
    }

    String formatDate(dynamic date) {
      if (date == null || date.toString().isEmpty) return '---';
      try {
        if (date is DateTime) {
          return DateFormat('dd/MM/yyyy').format(date);
        }
        if (date is String) {
          final dt = DateTime.tryParse(date);
          if (dt != null) {
            return DateFormat('dd/MM/yyyy').format(dt);
          }
        }
        return 'Ngày không hợp lệ';
      } catch (e) {
        return 'Ngày không hợp lệ';
      }
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildSectionHeader('THÔNG TIN CÁ NHÂN'),
        _buildDetailItem('Xưng hô', contact.salutation ?? '---'),
        _buildDetailItem('Họ và đệm', contact.firstName ?? '---'),
        _buildDetailItem('Tên', contact.lastName ?? '---'),
        _buildDetailItem('Họ và tên', contact.fullName),
        _buildDetailItem('Chức danh', contact.position ?? '---'),
        _buildDetailItem('Phòng ban', contact.department ?? '---'),
        _buildDetailItem(
          'Phân loại khách hàng',
          contact.classification ?? '---',
        ),
        _buildDetailItem('ĐT di động', contact.phoneMobile ?? '---'),
        _buildDetailItem('ĐT cơ quan', contact.phoneWork ?? '---'),
        _buildDetailItem('Email cơ quan', contact.emailWork ?? '---'),
        _buildDetailItem('Email cá nhân', contact.emailPersonal ?? '---'),
        _buildDetailItem('Zalo', contact.zalo ?? '---'),

        // Liên hệ thường liên kết với 1 Khách hàng (Tổ chức)
        _buildSectionHeader('THÔNG TIN TỔ CHỨC'),
        _buildDetailItem(
          'Tên khách hàng',
          contact.customerName ?? '---',
        ), // TODO: Cần load Customer name từ customerId

        _buildSectionHeader('THÔNG TIN ĐỊA CHỈ'),
        _buildDetailItem('Quốc gia', billingAddress?.country ?? '---'),
        _buildDetailItem('Tỉnh/Thành phố', billingAddress?.province ?? '---'),
        _buildDetailItem('Phường/Xã', billingAddress?.ward ?? '---'),
        _buildDetailItem('Số nhà, Đường phố', billingAddress?.street ?? '---'),
        _buildDetailItem(
          'Địa chỉ đầy đủ',
          billingAddress?.fullAddress ?? '---',
        ),
        _buildSectionHeader('THÔNG TIN ĐỊA CHỈ GIAO HÀNG'),
        _buildDetailItem(
          'Quốc gia (Giao hàng)',
          shippingAddress?.country ?? '---',
        ),
        _buildDetailItem(
          'Tỉnh/Thành phố (Giao hàng)',
          shippingAddress?.province ?? '---',
        ),
        _buildDetailItem(
          'Phường/Xã (Giao hàng)',
          shippingAddress?.ward ?? '---',
        ),
        _buildDetailItem(
          'Số nhà, Đường phố (Giao hàng)',
          shippingAddress?.street ?? '---',
        ),
        _buildDetailItem(
          'Địa chỉ đầy đủ (Giao hàng)',
          shippingAddress?.fullAddress ?? '---',
        ),
        _buildSectionHeader('THÔNG TIN KHÁC'),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailItem(
              'Số tài khoản ngân hàng',
              contact.bankAccountNumber ?? '---',
            ),
            _buildDetailItem('Tên ngân hàng', contact.bankName ?? '---'),
            _buildDetailItem(
              'Ngày sinh',
              contact.dateOfBirth != null
                  ? DateFormat('dd/MM/yyyy').format(contact.dateOfBirth!)
                  : '---',
            ),
            _buildDetailItem('Giới tính', contact.gender ?? '---'),
            _buildDetailItem(
              'Tình trạng hôn nhân',
              contact.maritalStatus != null
                  ? contact.maritalStatus.toString()
                  : '---',
            ),
            _buildDetailItem('Facebook', contact.facebook ?? '---'),
          ],
        ),

        _buildSectionHeader('THÔNG TIN MÔ TẢ'),
        _buildDetailItem('Mô tả', contact.description ?? '---'),

        _buildSectionHeader('THÔNG TIN HỆ THỐNG'),
        _buildDetailItem(
          'Người tạo',
          contact.owner ?? '---',
        ), // Hiển thị tên owner
        _buildDetailItem('Người thực hiện', contact.assignee?.name ?? '---'),

        _buildDetailItem('Mã liên hệ', contact.id.toString()),
        _buildDetailItem(
          'Ngày tạo',
          DateFormat('dd/MM/yyyy HH:mm').format(contact.createdAt),
        ),

        // Nút Hiển thị/ẩn
        Container(
          color: Colors.grey[100],
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Center(
            child: TextButton(
              style: TextButton.styleFrom(
                splashFactory: NoSplash.splashFactory,
              ),
              onPressed: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Text(
                _isExpanded
                    ? 'Hiển thị thông tin rút gọn'
                    : 'Hiển thị đầy đủ thông tin trống',
                style: const TextStyle(color: Colors.blue),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailItem(String label, String value) {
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
            style: const TextStyle(fontSize: 16, color: Colors.black),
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
