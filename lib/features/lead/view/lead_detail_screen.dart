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
import 'package:crm_flutter_app/features/contact/views/add_contact_screen.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/view/add_customer_screen.dart';
import 'package:crm_flutter_app/features/lead/bloc/ead_event.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_state.dart';
import 'package:crm_flutter_app/features/lead/model/lead_model.dart';
import 'package:crm_flutter_app/features/lead/view/add_lead_screen.dart';
import 'package:crm_flutter_app/features/lead/view/edit_lead_screen.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/view/add_opportunity_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:crm_flutter_app/location/view/common_update_location_sheet.dart';
import 'package:crm_flutter_app/permission_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class LeadDetailScreen extends StatefulWidget {
  final Lead lead;

  const LeadDetailScreen({super.key, required this.lead});

  @override
  State<LeadDetailScreen> createState() => _LeadDetailScreenState();
}

class _LeadDetailScreenState extends State<LeadDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Lead currentLead;
  bool _isExpanded = false;
  final TextEditingController _chatController = TextEditingController();

  // Giả định thông tin người dùng hiện tại (Lấy từ AuthBloc hoặc Profile)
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

  // Hàm thay thế các biến (Placeholder) trong mẫu
  String _processTemplateText(String text) {
    String processed = text;

    // 1. Thông tin Khách hàng (Lead)
    processed = processed.replaceAll('{{name}}', currentLead.fullName);

    // Xử lý tên công ty khách hàng: Nếu không có thì dùng "Quý công ty"
    String customerCompany = 'Quý công ty';
    if (currentLead.organization != null &&
        currentLead.organization!.isNotEmpty) {
      customerCompany = currentLead.organization!;
    }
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
    currentLead = widget.lead;
    // Khởi tạo controller với 3 tab
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LeadBloc>().add(FetchLeadDetail(currentLead.id));
      context.read<ActivityBloc>().add(FetchActivities(leadId: currentLead.id));
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool get _hasPhoneNumber {
    return (currentLead.phoneMobile != null &&
            currentLead.phoneMobile!.isNotEmpty) ||
        (currentLead.phoneWork != null && currentLead.phoneWork!.isNotEmpty);
  }

  void _showPhoneSelectionDialog() {
    final mobile = currentLead.phoneMobile;
    final work = currentLead.phoneWork;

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

  bool get _hasEmail {
    return (currentLead.emailPersonal != null &&
            currentLead.emailPersonal!.isNotEmpty) ||
        (currentLead.emailWork != null && currentLead.emailWork!.isNotEmpty);
  }

  // 2. Hàm thực hiện mở ứng dụng Email
  Future<void> _sendEmail(String email, {String? subject, String? body}) async {
    // SỬA: Sử dụng tham số truyền vào, nếu null thì mới dùng mặc định
    final String finalSubject =
        subject ?? 'Trao đổi công việc với ${currentLead.fullName}';
    final String finalBody =
        body ??
        'Xin chào ${currentLead.fullName},\n\nTôi liên hệ từ công ty...\n\nTrân trọng,';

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

  // 3. Hiển thị bảng chọn Email (nếu có cả email cá nhân và công việc)
  void _showEmailSelectionDialog() {
    final personal = currentLead.emailPersonal;
    final work = currentLead.emailWork;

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

  String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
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
                      relatedEntityId: widget.lead.id, // ID Cơ hội hiện tại
                      entityType: 'lead',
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
    return BlocListener<LeadBloc, LeadState>(
      listener: (context, state) {
        print('--- LeadDetailScreen Listener State: ${state.runtimeType}');

        if (state is LeadDetailLoadSuccess) {
          print('✅ Nhận được lead mới: ${state.lead.fullName}');

          setState(() {
            currentLead = state.lead;
          });
        } else if (state is LeadDetailLoadFailure) {
          print('❌ Lỗi tải lead detail: ${state.error}');

          if (Navigator.canPop(context)) {
            Navigator.of(context).pop();
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi tải dữ liệu: ${state.error}'),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state is LeadDeleteSuccess) {
          Navigator.of(context).pop(true);
        }
        if (state is LeadUpdateSuccess) {
          print('✅ Cập nhật thành công, đang fetch lại detail...');

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cập nhật vị trí thành công!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          // Fetch lại dữ liệu mới
          context.read<LeadBloc>().add(FetchLeadDetail(currentLead.id));
        }
      },
      child: BlocBuilder<LeadBloc, LeadState>(
        builder: (context, state) {
          print('--- LeadDetailScreen Builder State: ${state.runtimeType}');

          if (state is LeadDetailLoading) {
            print('🔄 Đang loading lead detail...');

            return Scaffold(
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 1,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () {
                    final hasUpdated = currentLead != widget.lead;
                    print('🔙 Back button - hasUpdated: $hasUpdated');
                    Navigator.of(context).pop(hasUpdated);
                  },
                ),
                title: const Text(
                  'Chi tiết KH tiềm năng',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                centerTitle: true,
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          }
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 1, // Đường viền mỏng
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () {
                  final hasUpdated = currentLead != widget.lead;
                  print('🔙 Back button - hasUpdated: $hasUpdated');
                  Navigator.of(context).pop(hasUpdated);
                },
              ),
              title: const Text(
                'Chi tiết KH tiềm năng',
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
                      print(
                        '🔵 Mở màn hình Edit Lead với ID: ${currentLead.id}',
                      );

                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditLeadScreen(lead: currentLead),
                        ),
                      );
                      print('🔙 Quay về từ Edit Lead với result: $result');
                      if (result == true && mounted) {
                        print(
                          '✅ Kết quả = true, gọi FetchLeadDetail(${currentLead.id})',
                        );

                        context.read<LeadBloc>().add(
                          FetchLeadDetail(currentLead.id),
                        );
                      } else {
                        print(
                          '⚠️ Không gọi FetchLeadDetail vì result=$result hoặc !mounted',
                        );
                      }

                      // Navigator.of(context).push(
                      //   MaterialPageRoute(
                      //     builder:
                      //         (_) => MultiBlocProvider(
                      //           // Cung cấp các BLoC cần thiết
                      //           providers: [
                      //             BlocProvider.value(
                      //               value: BlocProvider.of<LeadBloc>(context),
                      //             ),
                      //             BlocProvider.value(
                      //               value: BlocProvider.of<CustomerBloc>(context),
                      //             ),
                      //             BlocProvider.value(
                      //               value: BlocProvider.of<LocationBloc>(context),
                      //             ),
                      //           ],
                      //           // Truyền Lead hiện tại vào EditLeadScreen
                      //           child: EditLeadScreen(lead: currentLead),
                      //         ),
                      //   ),
                      // );
                    },
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                _buildLeadHeader(),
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
            bottomNavigationBar: SafeArea(child: _buildBottomActionBar()),
          );
        },
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Container(
      height: 60,
      decoration: BoxDecoration(color: Colors.white),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildActionButton(
            Icons.call_outlined,
            _hasPhoneNumber ? _showPhoneSelectionDialog : () {},
            isEnabled: _hasPhoneNumber,
          ),
          _buildActionButton(Icons.ads_click_outlined, () {
            _showConvertLeadSheet();
          }),
          _buildActionButton(Icons.add_home_work_outlined, () {
            Navigator.of(context).push(
              MaterialPageRoute(
                settings: const RouteSettings(name: '/add_customer'),
                builder:
                    (_) => MultiBlocProvider(
                      providers: [
                        BlocProvider.value(
                          value: BlocProvider.of<CustomerBloc>(context),
                        ),
                        BlocProvider.value(
                          value: BlocProvider.of<LocationBloc>(context),
                        ),
                        BlocProvider.value(
                          value: BlocProvider.of<LeadBloc>(context),
                        ),
                      ],
                      child: AddCustomerScreen(
                        prefillLead: currentLead,
                      ), // ✅ Truyền lead
                    ),
              ),
            );
          }),
          if (currentLead.organization == null ||
              currentLead.organization!.isEmpty) ...[
            _buildActionButton(Icons.contact_emergency_outlined, () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  settings: const RouteSettings(name: '/add_contact'),
                  builder:
                      (_) => MultiBlocProvider(
                        providers: [
                          BlocProvider.value(
                            value: BlocProvider.of<ContactBloc>(context),
                          ),
                          // ✅ QUAN TRỌNG: Truyền LeadBloc để màn hình sau có thể gọi lệnh xóa
                          BlocProvider.value(
                            value: BlocProvider.of<LeadBloc>(context),
                          ),
                          // Truyền các Bloc khác nếu AddContactScreen cần (Location, Customer...)
                          BlocProvider.value(
                            value: BlocProvider.of<LocationBloc>(context),
                          ),
                        ],
                        child: AddContactScreen(prefillLead: currentLead),
                      ),
                ),
              );
            }),
          ],
          _buildActionButton(
            Icons.email_outlined,
            _hasEmail ? _showEmailSelectionDialog : () {},
            isEnabled: _hasEmail,
          ),
          _buildActionButton(Icons.more_horiz, () {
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
                'Xóa KH tiềm năng',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.of(sheetContext).pop(); // Đóng bottom sheet
                _showDeleteConfirmDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.pin_drop_outlined, color: Colors.blue),
              title: const Text('Cập nhật vị trí'),
              onTap: () async {
                Navigator.pop(context);

                // Lấy địa chỉ hiện tại để hiển thị
                final currentAddr =
                    currentLead.addresses.isNotEmpty
                        ? currentLead.addresses.first.fullAddress
                        : null;

                await showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  enableDrag: false, // Tắt tính năng kéo sheet
                  isDismissible: false,
                  builder:
                      (_) => CommonUpdateLocationSheet(
                        currentAddress: currentAddr,
                        onUpdate: (newData) {
                          // Logic update Lead
                          // Nếu API cần 'addresses' là list
                          final addressObject = {'type': 'primary', ...newData};
                          // 2. Đóng gói vào key 'address' (số ít)
                          final updatePayload = {'address': addressObject};

                          context.read<LeadBloc>().add(
                            UpdateLead(currentLead.id, updatePayload),
                          );

                          // context.read<LeadBloc>().add(
                          //   FetchLeadDetail(currentLead.id),
                          // );
                        },
                      ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.map_outlined),
              title: const Text('Đường đi'),
              onTap: () => _openMap(currentLead.addresses),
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
              'Bạn có chắc chắn muốn xóa KH tiềm năng "${currentLead.fullName}"?',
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
                  context.read<LeadBloc>().add(DeleteLead(currentLead.id));
                },
                child: const Text('Xóa'),
              ),
            ],
          ),
    );
  }

  void _showConvertLeadSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16.0),
          topRight: Radius.circular(16.0),
        ),
      ),
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                  const Text(
                    'Chuyển đổi KH tiềm năng thành',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const Divider(),
              const SizedBox(height: 16),

              ListTile(
                leading: const Icon(
                  Icons.people_outline,
                  size: 30,
                  color: Colors.blue,
                ),
                title: const Text('Liên hệ', style: TextStyle(fontSize: 16)),
                onTap: () async {
                  await Navigator.of(context).push(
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
                                value: BlocProvider.of<LocationBloc>(context),
                              ),
                            ],
                            child: AddOpportunityScreen(
                              lead: currentLead,
                              sourceType: OpportunitySourceType.contact,
                            ),
                          ),
                    ),
                  );
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.account_box_outlined,
                  size: 30,
                  color: Colors.green,
                ),
                title: const Text('Khách hàng cá nhân'),
                onTap: () async {
                  await Navigator.of(context).push(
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
                                value: BlocProvider.of<LocationBloc>(context),
                              ),
                            ],
                            child: AddOpportunityScreen(
                              lead: currentLead,
                              sourceType: OpportunitySourceType.customer,
                            ),
                          ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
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

  Widget _buildLeadHeader() {
    String? formattedPhonel;
    if (currentLead.phoneMobile != null &&
        currentLead.phoneMobile!.isNotEmpty) {
      final phone = currentLead.phoneMobile!.replaceAll(RegExp(r'\D'), '');

      if (phone.length == 10) {
        formattedPhonel =
            '${phone.substring(0, 3)}-${phone.substring(3, 7)}-${phone.substring(7, 10)}';
      } else if (phone.length == 11) {
        formattedPhonel =
            '${phone.substring(0, 4)}-${phone.substring(4, 8)}-${phone.substring(8, 11)}';
      } else {
        formattedPhonel = currentLead.phoneMobile;
      }
    }
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                currentLead.fullName.isNotEmpty
                    ? currentLead.fullName
                    : '(Chưa có tên)',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
              if (formattedPhonel != null)
                Text(formattedPhonel, style: TextStyle(color: Colors.blue)),
            ],
          ),

          Column(
            children: [
              const CircleAvatar(
                radius: 25,
                backgroundColor: Colors.grey,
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
        tabs: [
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
                  entityId: currentLead.id,
                  entityType: ChatEntityType.lead,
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

  void _navigateToAddActivity(String type) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => BlocProvider.value(
              value: BlocProvider.of<ActivityBloc>(context),
              child: AddActivityScreen(activityType: type, lead: currentLead),
            ),
      ),
    );

    // BLoC đã tự động tải lại, nhưng nếu cần làm gì khác thì làm ở đây
    if (result == true) {
      context.read<ActivityBloc>().add(FetchActivities(leadId: currentLead.id));
    }
  }

  Widget _buildRelatedTab() {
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
              leadId: currentLead.id, // Cung cấp context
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
            FetchActivities(leadId: currentLead.id),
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
    final lead = currentLead;
    final primaryAddress =
        lead.addresses.isNotEmpty ? lead.addresses.first : null;
    String formatDate(dynamic date) {
      if (date == null || date.toString().isEmpty) return '---';
      try {
        // Nếu là DateTime thì format luôn
        if (date is DateTime) {
          return DateFormat('dd/MM/yyyy').format(date);
        }
        // Nếu là String thì parse sang DateTime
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

    // Sử dụng ListView để có thể cuộn nếu nội dung dài
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildSectionHeader('THÔNG TIN CÁ NHÂN'),
        _buildDetailItem('Xưng hô', lead.salutation ?? '---'),
        _buildDetailItem('Họ và đệm', lead.firstName ?? '---'),
        _buildDetailItem('Tên', lead.lastName ?? '---'),
        _buildDetailItem('Họ và tên', lead.fullName), // fullName luôn có
        _buildDetailItem('Chức danh', lead.position ?? '---'),
        _buildDetailItem('Phòng ban', lead.department ?? '---'),
        _buildDetailItem('ĐT di động', lead.phoneMobile ?? '---'),
        _buildDetailItem('ĐT cơ quan', lead.phoneWork ?? '---'),
        _buildDetailItem('Email cơ quan', lead.emailWork ?? '---'),
        _buildDetailItem('Email cá nhân', lead.emailPersonal ?? '---'),
        _buildDetailItem('Zalo', lead.zalo ?? '---'),
        _buildDetailItem('Nguồn gốc', lead.source ?? '---'),
        _buildDetailItem('Loại KH tiềm năng', lead.leadType ?? '---'),

        _buildSectionHeader('THÔNG TIN TỔ CHỨC'),
        _buildDetailItem('Tổ chức', lead.organization ?? '---'),
        _buildDetailItem('Mã số thuế', lead.taxCode ?? '---'),
        _buildDetailItem(
          'Tài khoản ngân hàng',
          lead.bankAccountNumber ?? '---',
        ),
        _buildDetailItem('Mở tại ngân hàng', lead.bankName ?? '---'),
        _buildDetailItem('Ngày thành lập', formatDate(lead.foundingDate)),
        _buildDetailItem('Loại hình', lead.businessType ?? '---'),
        _buildDetailItem('Lĩnh vực', lead.sector ?? '---'),
        _buildDetailItem('Ngành nghề', lead.industry ?? '---'),
        _buildDetailItem('Doanh thu', lead.annualRevenue ?? '---'),

        // === THÊM PHẦN ĐỊA CHỈ ===
        _buildSectionHeader('THÔNG TIN ĐỊA CHỈ'),
        if (primaryAddress == null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Không có thông tin địa chỉ (address = ${lead.addresses.length})',
            ),
          ),
        _buildDetailItem('Quốc gia', primaryAddress?.country ?? '---'),
        _buildDetailItem('Tỉnh/Thành phố', primaryAddress?.province ?? '---'),
        _buildDetailItem(
          'Quận/Huyện',
          '---',
        ), // Cần thêm district vào model Address nếu có
        _buildDetailItem('Phường/Xã', primaryAddress?.ward ?? '---'),
        _buildDetailItem('Số nhà, Đường phố', primaryAddress?.street ?? '---'),
        _buildDetailItem('Mã bưu chính', primaryAddress?.postalCode ?? '---'),
        // Hiển thị địa chỉ đầy đủ đã ghép sẵn
        _buildDetailItem(
          'Địa chỉ đầy đủ',
          primaryAddress?.formattedAddress ?? '---',
        ),

        // ========================
        _buildSectionHeader('THÔNG TIN HỆ THỐNG'),
        _buildDetailItem('Người tạo', lead.ownerName ?? '---'),
        _buildDetailItem('Chủ sở hữu', lead.assignee?.name ?? '---'),
        _buildDetailItem('Mã KH tiềm năng', lead.id.toString()),
        _buildDetailItem(
          'Ngày tạo',
          DateFormat('dd/MM/yyyy HH:mm').format(lead.createdAt),
        ),
        _buildDetailItem('Trạng thái', lead.status ?? '---'),
        Container(
          color: Colors.grey[100],
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Center(
            child: TextButton(
              style: ButtonStyle(
                splashFactory: NoSplash.splashFactory,
                // Tất hiệu ứng phủ mờ khi nhấn xuống
                overlayColor: MaterialStateProperty.all(Colors.transparent),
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
                style: TextStyle(color: Colors.blue),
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
      return const SizedBox.shrink(); // Trả về widget trống nếu không mở rộng và giá trị trống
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
