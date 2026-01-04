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
import 'package:crm_flutter_app/features/contact/views/contact_detail_screen.dart';
import 'package:crm_flutter_app/features/contact/views/edit_contact.sreen.dart';
import 'package:crm_flutter_app/features/contact/views/list_contact_sreen.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_event.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_state.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/view/edit_customer_screen.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_event.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/opportunity/view/opportunity_detail_screen.dart';
import 'package:crm_flutter_app/features/opportunity/view/opportunity_list_screen.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_event.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:crm_flutter_app/features/order/view/add_order_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_detail_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_list_screen.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:crm_flutter_app/location/view/common_update_location_sheet.dart';
import 'package:crm_flutter_app/permission_helper.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerDetailScreen extends StatefulWidget {
  final Customer customer;

  const CustomerDetailScreen({super.key, required this.customer});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _hasChanges = false;
  bool _isExpanded = false;
  late Customer currentCustomer; // Lưu customer hiện tại
  late Opportunity currentOpportunity;
  final TextEditingController _chatController = TextEditingController();
  final _currencyFormatter = NumberFormat.decimalPattern('vi_VN');
  final _dateFormatter = DateFormat('dd/MM/yyyy');

  final List<String> _contactRoles = const [
    'LH Đại diện',
    'LH Hóa đơn',
    'LH Giao hàng',
    'LH Khác',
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
    processed = processed.replaceAll('{{name}}', currentCustomer.name);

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
    _tabController = TabController(length: 4, vsync: this);
    currentCustomer = widget.customer; // Khởi tạo customer hiện tại
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CustomerBloc>().add(
          FetchCustomerDetail(currentCustomer.id),
        );
        context.read<ActivityBloc>().add(
          FetchActivities(customerId: currentCustomer.id),
        );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _getCurrencyUnit(double amount) {
    if (amount >= 1000000000) return 'Tỷ';
    if (amount >= 1000000) return 'Tr';
    if (amount >= 1000) return 'Nghìn';
    return 'đ';
  }

  bool get _hasPhoneNumber {
    return (currentCustomer.phone != null && currentCustomer.phone!.isNotEmpty);
  }

  void _showPhoneSelectionDialog() {
    final mobile = currentCustomer.phone;

    // Logic:
    // 1. Nếu chỉ có 1 số -> Chuyển thẳng sang bước 2 (Chọn phương thức)
    if (mobile != null && mobile.isNotEmpty) {
      _makePhoneCall(mobile);
      return;
    }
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
    // SỬA: Sử dụng tham số truyền vào, nếu null thì mới dùng mặc định
    final String finalSubject =
        subject ?? 'Trao đổi công việc với ${currentCustomer.name}';
    final String finalBody =
        body ??
        'Xin chào ${currentCustomer.name}},\n\nTôi liên hệ từ công ty...\n\nTrân trọng,';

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
    final email = currentCustomer.email;

    // 1. Nếu chỉ có 1 email -> Chọn mẫu luôn
    if (email != null && email.isNotEmpty) {
      _showTemplateSelectionDialog(email);
      return;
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

  bool get _hasEmail {
    return (currentCustomer.email != null && currentCustomer.email!.isNotEmpty);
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

  // Hàm hiển thị dialog xác nhận xóa
  Future<void> _showConfirmDeleteDialog({
    required String title,
    required String content,
    required VoidCallback onConfirm,
  }) async {
    return showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Text(content),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onConfirm(); // Thực hiện hành động xóa
                },
                child: const Text(
                  'Xóa',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
                      relatedEntityId: widget.customer.id, // ID Cơ hội hiện tại
                      entityType: 'customer',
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
    return BlocListener<CustomerBloc, CustomerState>(
      listener: (context, state) {
        if (state is CustomerDetailLoadSuccess ||
            state is CustomerDetailLoadFailure ||
            state is CustomerUpdateSuccess ||
            state is CustomerUpdateFailure) {
          final modalRoute = ModalRoute.of(context);
          if (modalRoute != null && modalRoute.isCurrent == false) {
            Navigator.of(context).pop();
          }
        }

        // Cập nhật UI khi tải chi tiết thành công
        if (state is CustomerDetailLoadSuccess) {
          setState(() {
            currentCustomer = state.customer;
            _hasChanges = true; // Báo cho list biết là có thể đã thay đổi
          });
        }
        // Cập nhật UI khi Sửa thành công (backend trả về data mới)
        else if (state is CustomerUpdateSuccess) {
          setState(() {
            currentCustomer = state.updatedCustomer;
            _hasChanges = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cập nhật thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        // Pop về list khi Xóa thành công
        else if (state is CustomerDeleteSuccess) {
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop();
          }

          // ✅ 2. Đóng CustomerDetailScreen
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop(true); // Trả về true để list reload
          }
        }
        // Xử lý các lỗi
        else if (state is CustomerDetailLoadFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        } else if (state is CustomerUpdateFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        } else if (state is CustomerDeleteFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: BlocListener<ContactBloc, ContactState>(
        listener: (context, state) {
          if (state is ContactRoleUpdateSuccess ||
              state is ContactRoleUpdateFailure) {
            final modalRoute = ModalRoute.of(context);
            if (modalRoute != null && modalRoute.isCurrent == false) {
              Navigator.of(context).pop();
            }
          }
          if (state is ContactRoleUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Cập nhật vai trò thành công!'),
                backgroundColor: Colors.green,
              ),
            );
            // Tải lại Customer để cập nhật tab Liên quan
            context.read<CustomerBloc>().add(
              FetchCustomerDetail(currentCustomer.id),
            );
          } else if (state is ContactRoleUpdateFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 1,
            leading: IconButton(
              onPressed: () {
                Navigator.of(context).pop(_hasChanges);
              },
              icon: const Icon(Icons.arrow_back, color: Colors.black),
            ),
            title: const Text(
              'Chi tiết Khách hàng',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            actions: [
              WriteAccessOnly(
                child: TextButton(
                  onPressed: () async {
                    // TODO: Điều hướng đến màn hình EditCustomerScreen
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder:
                                (_) => MultiBlocProvider(
                                  providers: [
                                    BlocProvider.value(
                                      value: BlocProvider.of<CustomerBloc>(
                                        context,
                                      ),
                                    ),
                                    BlocProvider.value(
                                      value: BlocProvider.of<LocationBloc>(
                                        context,
                                      ),
                                    ),
                                  ],
                                  child: EditCustomerScreen(
                                    customer: currentCustomer,
                                  ),
                                ),
                          ),
                        )
                        .then((result) {
                          // Nhận customer đã cập nhật từ EditCustomerScreen
                          if (result == true) {
                            // Customer đã bị xóa, pop về ListScreen
                            print(
                              '🗑️ [CustomerDetail] Customer đã bị xóa, quay về List',
                            );
                            Navigator.of(
                              context,
                            ).pop(true); // Trả về true cho ListScreen
                          } else if (result != null && result is Customer) {
                            print(
                              '✅ [CustomerDetail] Nhận customer đã cập nhật',
                            );
                            setState(() {
                              currentCustomer = result;
                              _hasChanges = true; // Đánh dấu có thay đổi
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Thông tin khách hàng đã được cập nhật',
                                ),
                                backgroundColor: Colors.green,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        });
                  },
                  child: const Text(
                    'Sửa',
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: BlocBuilder<CustomerBloc, CustomerState>(
            builder: (context, state) {
              Widget? overlayWidget;
              if (state is CustomerDetailLoading) {
                overlayWidget = const Center(
                  child: CircularProgressIndicator(),
                );
              } else if (state is CustomerDeleteLoading ||
                  state is CustomerUpdateLoading) {
                overlayWidget = Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(child: CircularProgressIndicator()),
                );
              }

              return Stack(
                children: [
                  Column(
                    children: [
                      // 1. Header thông tin Customer
                      _buildCustomerHeader(),
                      const Divider(height: 1, thickness: 1),
                      // 2. TabBar
                      _buildTabBar(),
                      // 3. TabBarView (Nội dung các tab)
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildRelatedTab(), // Tab "Liên quan"
                            _buildDetailsTab(), // Tab "Chi tiết"
                            _buildStatisticTab(),
                            _buildExchangeTab(), // Tab "Trao đổi"
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          bottomNavigationBar: _buildBottomActionBar(),
        ),
      ),
    );
  }

  // Bottom Action Bar
  Widget _buildBottomActionBar() {
    return WriteAccessOnly(
      // ✅ THÊM WRAPPER
      hideCompletely: false, // Hiển thị nhưng disable
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey[300]!)),
        ),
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
                            value: BlocProvider.of<CustomerBloc>(context),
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
                          prefillCustomer: currentCustomer,
                          shouldNavigateToDetail: false,
                        ),
                      ),
                ),
              );
              if (result == true && mounted) {
                print(
                  '🔄 [CustomerDetail] Đơn hàng đã tạo, reload customer...',
                );
                context.read<CustomerBloc>().add(
                  FetchCustomerDetail(currentCustomer.id),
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
              _openMap(currentCustomer.addresses);
            }),

            _buildActionButton(Icons.more_horiz_outlined, () {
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
                'Xóa khách hàng',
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
                    currentCustomer.addresses.isNotEmpty
                        ? currentCustomer.addresses.first.fullAddress
                        : null;

                await showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder:
                      (_) => CommonUpdateLocationSheet(
                        currentAddress: currentAddr,
                        onUpdate: (newData) {
                          print('📍 [CustomerDetail] Data từ Map:');
                          print(newData);
                          // Logic update Lead
                          // Nếu API cần 'addresses' là list
                          final addressObject = {'type': 'billing', ...newData};
                          print('📍 [CustomerDetail] addressObject gửi lên:');
                          print(addressObject);
                          // 2. Đóng gói vào key 'address' (số ít)
                          final updatePayload = {
                            'billingAddress': addressObject,
                          };

                          print('📍 [CustomerDetail] updatePayload cuối cùng:');
                          print(updatePayload);

                          context.read<CustomerBloc>().add(
                            UpdateCustomer(currentCustomer.id, updatePayload),
                          );
                        },
                      ),
                );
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
              'Bạn có chắc chắn muốn xóa khách hàng "${currentCustomer.name}"?',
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
                  context.read<CustomerBloc>().add(
                    DeleteCustomer(currentCustomer.id),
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
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isEnabled ? Colors.blue : Colors.grey, size: 24),
            const SizedBox(height: 4),
          ],
        ),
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
        isScrollable: true,
        tabs: const [
          Tab(text: 'Liên quan'),
          Tab(text: 'Chi tiết'),
          Tab(text: 'Thống kê'),
          Tab(text: 'Trao đổi'),
        ],
      ),
    );
  }

  Widget _buildStatisticTab() {
    // 1. Tính toán số liệu
    final orders = currentCustomer.orders;
    final int totalOrders = orders.length;

    // Tổng giá trị đơn hàng (cộng dồn totalAmount của tất cả đơn)
    final double totalOrderValue = orders.fold(
      0.0,
      (sum, order) => sum + (order.totalAmount ?? 0),
    );

    // 2. Tổng hợp danh sách hàng hóa đã mua (Gộp trùng lặp)
    // Map<ProductId, Product>
    final Map<int, Product> purchasedProductsMap = {};

    for (var order in orders) {
      for (var product in order.products) {
        final pId = product.id;
        final qty = product.quantity ?? 0;
        // Nếu chưa có trong map thì thêm mới
        if (!purchasedProductsMap.containsKey(pId)) {
          // Tạo bản sao để không ảnh hưởng data gốc, reset quantity
          purchasedProductsMap[pId] = product.copyWith(quantity: qty);
        } else {
          // Nếu có rồi thì cộng dồn số lượng
          final existing = purchasedProductsMap[pId]!;
          purchasedProductsMap[pId] = existing.copyWith(
            quantity: (existing.quantity ?? 0) + qty,
          );
        }
      }
    }

    final purchasedProducts = purchasedProductsMap.values.toList();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- BỘ LỌC (Đơn hàng & Icon Filter) ---
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: const [
                      Text(
                        'Đơn hàng',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_drop_down, size: 18),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () {
                    /* TODO: Filter */
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.filter_list,
                      size: 20,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // --- 2 THẺ KPI (Số lượng & Giá trị) ---
            Row(
              children: [
                // Thẻ Số lượng đặt hàng
                Expanded(
                  child: InkWell(
                    onTap: () {
                      // Điều hướng sang danh sách đơn hàng của khách này
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (_) => BlocProvider.value(
                                value: BlocProvider.of<OrderBloc>(context),
                                child: OrderListScreen(
                                  customerId:
                                      currentCustomer
                                          .id, // <-- Lọc theo khách này
                                  isGrouped: false, // Hiển thị list phẳng
                                ),
                              ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0EB), // Màu nền cam nhạt
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text(
                                'Số lượng đặt hàng',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                size: 16,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$totalOrders',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Thẻ Giá trị đơn hàng
                Expanded(
                  child: InkWell(
                    onTap: () {
                      // Điều hướng sang danh sách đơn hàng của khách này
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (_) => BlocProvider.value(
                                value: BlocProvider.of<OrderBloc>(context),
                                child: OrderListScreen(
                                  customerId:
                                      currentCustomer
                                          .id, // <-- Lọc theo khách này
                                  isGrouped: false, // Hiển thị list phẳng
                                ),
                              ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F7FA), // Màu nền xanh nhạt
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text(
                                'Giá trị đơn hàng',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                size: 16,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: _formatCompactCurrency(
                                    totalOrderValue,
                                  ).replaceAll(
                                    RegExp(r'[^\d,]'),
                                    '',
                                  ), // Lấy số (vd: 263)
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const TextSpan(text: ' '),
                                TextSpan(
                                  text: _getCurrencyUnit(
                                    totalOrderValue,
                                  ), // Lấy đơn vị (vd: Nghìn)
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // --- DANH SÁCH HÀNG HÓA ĐÃ MUA ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Hàng hóa đã mua',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Xem chi tiết',
                    style: TextStyle(fontSize: 13, color: Colors.blue),
                  ),
                ),
              ],
            ),

            if (purchasedProducts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'Chưa mua hàng hóa nào',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ListView.separated(
                physics:
                    const NeverScrollableScrollPhysics(), // Để cuộn theo SingleChildScrollView bên ngoài
                shrinkWrap: true,
                itemCount: purchasedProducts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final product = purchasedProducts[index];
                  // Giá hiển thị là đơn giá * số lượng (hoặc đơn giá gốc tùy logic)
                  // Ở đây hiển thị đơn giá bán
                  final price = product.salesPrice ?? 0;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Icon Hàng hóa
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.inventory_2_outlined,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Thông tin tên & mã
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${product.quantity} ${product.unit ?? 'Cái'} • ${product.productCode ?? ''}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Giá tiền
                      Text(
                        '${_currencyFormatter.format(price)} đ',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  // ==================== TAB TRAO ĐỔI ====================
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
                  entityId: currentCustomer.id,
                  entityType: ChatEntityType.customer,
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

  Widget _buildContactCard(Contact contact) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ContactDetailScreen(contact: contact),
          ),
        );
      },
      onLongPress: () {
        _showConfirmDeleteDialog(
          title: 'Xóa liên hệ?',
          content:
              'Bạn có chắc muốn xóa liên hệ "${contact.fullName}" khỏi khách hàng này?',
          onConfirm: () {
            // 1. Gọi BLoC để xóa (hoặc gỡ liên kết)
            // Lưu ý: Nếu bạn muốn "Gỡ liên kết" thay vì "Xóa vĩnh viễn", hãy tạo event UnlinkContact
            context.read<CustomerBloc>().add(
              UnlinkContactFromCustomer(
                contactId: contact.id,
                customerId: currentCustomer.id,
              ),
            );
            // 2. Cập nhật UI ngay lập tức (Optimistic UI)
            setState(() {
              currentCustomer.contacts?.removeWhere((c) => c.id == contact.id);
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Đang xóa liên hệ...')),
            );
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.fullName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // --- HIỂN THỊ TAGS MỚI ---
                  if (contact.roles.isEmpty)
                    const Chip(
                      label: Text(
                        'Chưa phân loại',
                        style: TextStyle(fontSize: 12),
                      ),
                      backgroundColor: Color(0xFFE0E0E0), // Màu xám
                      padding: EdgeInsets.zero,
                      labelPadding: EdgeInsets.symmetric(horizontal: 8.0),
                      side: BorderSide.none,
                      visualDensity: VisualDensity.compact,
                    )
                  else
                    Wrap(
                      spacing: 6.0,
                      runSpacing: 6.0,
                      children:
                          contact.roles.map((role) {
                            return Chip(
                              label: Text(
                                role,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                ),
                              ),
                              backgroundColor: _getRoleColor(role), // Lấy màu
                              padding: EdgeInsets.zero,
                              labelPadding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                              ),
                              side: BorderSide.none,
                              visualDensity: VisualDensity.compact,
                            );
                          }).toList(),
                    ),
                  // --- KẾT THÚC HIỂN THỊ TAGS ---
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.edit_outlined,
                color: Colors.grey[600],
                size: 20,
              ),
              // --- SỬA ONPRESSED ---
              onPressed: () {
                _showRoleSelectionSheet(contact);
              },
              // --- KẾT THÚC SỬA ---
            ),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'LH Đại diện':
        return Colors.red.shade400;
      case 'LH Hóa đơn':
        return Colors.green.shade400;
      case 'LH Giao hàng':
        return Colors.orange.shade400;
      default:
        return Colors.grey.shade500;
    }
  }

  void _showRoleSelectionSheet(Contact contact) async {
    // Mở bottom sheet chọn nhiều
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16.0),
              topRight: Radius.circular(16.0),
            ),
            child: Container(
              color: Colors.white,
              child: _MultiSelectionSheet<String>(
                // Dùng widget chọn nhiều
                title: 'Loại liên hệ',
                items: _contactRoles,
                displayItem: (role) => role,
                initialValues: contact.roles, // Truyền vào các vai trò hiện tại
              ),
            ),
          ),
    );

    // Nếu người dùng nhấn "Xong" (result != null)
    if (result != null && mounted) {
      // Hiển thị loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
      // Gửi event
      context.read<ContactBloc>().add(
        UpdateContactRoles(currentCustomer.id, contact.id, result),
      );
    }
  }

  Widget _buildRelatedTab() {
    double totalAllOrders = 0;
    double totalAllDebt = 0;

    for (var order in currentCustomer.orders) {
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

                // Gọi Event để liên kết Contact vào Customer hiện tại
                context.read<CustomerBloc>().add(
                  LinkContactsToCustomer(
                    customerId: currentCustomer.id,
                    contactIds: contactIds,
                  ),
                );
              }
            }),

            // --- Danh sách LIÊN HỆ (Style mới) ---
            ...currentCustomer.contacts!.map((contact) {
              return _buildContactCard(contact); // Gọi widget mới
            }).toList(),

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
                context.read<CustomerBloc>().add(
                  LinkOpportunitiesToCustomer(
                    customerId: currentCustomer.id,
                    opportunityIds: selectedIds,
                  ),
                );
              }
            }),
            ...?currentCustomer.opportunities?.take(5).map((opp) {
              return ListTile(
                leading: const Icon(Icons.work_outline, color: Colors.yellow),
                title: Text(opp.opportunityName),
                subtitle: Text(opp.stage ?? 'Chưa có giai đoạn'),
                dense: true,
                onLongPress: () {
                  _showConfirmDeleteDialog(
                    title: 'Xóa cơ hội?',
                    content: 'Bạn muốn xóa cơ hội "${opp.opportunityName}"?',
                    onConfirm: () {
                      // 1. Gọi BLoC xóa
                      context.read<CustomerBloc>().add(
                        UnlinkOpportunityFromCustomer(
                          opportunityId: opp.id,
                          customerId: currentCustomer.id,
                        ),
                      );

                      // 2. Cập nhật UI
                      setState(() {
                        currentCustomer.opportunities?.removeWhere(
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
                    context.read<CustomerBloc>().add(
                      FetchCustomerDetail(currentCustomer.id),
                    );
                  }
                },
              );
            }),
            _buildRelatedItem(
              'ĐƠN HÀNG (Tổng: ${_formatCompactCurrency(totalAllOrders)} • Nợ: ${_formatCompactCurrency(totalAllDebt)})',
              () async {
                final selectedOrderIds = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => BlocProvider.value(
                          value: BlocProvider.of<OrderBloc>(context),
                          child: const OrderListScreen(
                            isPickerMode: true, // ✅ Bật chế độ chọn
                            // Nếu bạn đã thêm tham số allowMultipleSelection ở các bước trước thì thêm vào đây:
                            // allowMultipleSelection: true,
                            isGrouped: false, // List phẳng cho dễ nhìn
                          ),
                        ),
                  ),
                );

                // 2. Xử lý kết quả trả về (List<int>)
                if (selectedOrderIds != null &&
                    selectedOrderIds is List<int> &&
                    selectedOrderIds.isNotEmpty) {
                  // Gọi Event để liên kết
                  context.read<CustomerBloc>().add(
                    LinkOrdersToCustomer(
                      customerId: currentCustomer.id,
                      orderIds: selectedOrderIds,
                    ),
                  );
                }
              },
            ),
            ...currentCustomer.orders.map((order) {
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
                    _showConfirmDeleteDialog(
                      title: 'Xóa đơn hàng?',
                      content:
                          'Bạn muốn xóa đơn hàng "${order.orderNumber ?? 'này'}"?',
                      onConfirm: () {
                        // 1. Gọi BLoC xóa
                        context.read<CustomerBloc>().add(
                          UnlinkOrderFromCustomer(
                            orderId: order.id,
                            customerId: currentCustomer.id,
                          ),
                        );
                        // 2. Cập nhật UI
                        setState(() {
                          currentCustomer.orders.removeWhere(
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

                    // Reload nếu có thay đổi (kiểm tra nhiều trường hợp)
                    if ((result == 'edit' ||
                            result == 'reload' ||
                            result == 'back' ||
                            result == true) &&
                        mounted) {
                      print(
                        '🔄 [CustomerDetail] Quay về từ OrderDetail, reload customer...',
                      );
                      context.read<CustomerBloc>().add(
                        FetchCustomerDetail(currentCustomer.id),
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

  void _navigateToAddActivity(String type, {Opportunity? opportunity}) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => BlocProvider.value(
              value: BlocProvider.of<ActivityBloc>(context),
              child: AddActivityScreen(
                activityType: type,
                customer: currentCustomer,
                opportunity: opportunity,
              ),
            ),
      ),
    );

    // BLoC đã tự động tải lại, nhưng nếu cần làm gì khác thì làm ở đây
    if (result == true) {
      context.read<ActivityBloc>().add(
        FetchActivities(customerId: currentCustomer.id),
      );
    }
  }

  // --- HÀM MỚI: Widget để hiển thị 1 hoạt động ---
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
              customerId: currentCustomer.id, // Cung cấp context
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
            FetchActivities(customerId: currentCustomer.id),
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

  // ==================== TAB CHI TIẾT ====================
  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      color: Colors.grey[200],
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

  Widget _buildDetailsTab() {
    final customer = currentCustomer;

    // Tách riêng địa chỉ Hóa đơn và Giao hàng
    Address? billingAddress;
    Address? shippingAddress;

    if (customer.addresses != null && customer.addresses!.isNotEmpty) {
      try {
        billingAddress = customer.addresses!.firstWhere(
          (addr) => addr.type == 'billing',
        );
      } catch (e) {
        billingAddress = null;
      }

      try {
        shippingAddress = customer.addresses!.firstWhere(
          (addr) => addr.type == 'shipping',
        );
      } catch (e) {
        shippingAddress = null;
      }
    }

    String formatCustomerType(dynamic customerType) {
      if (customerType == null) return '---';
      if (customerType is String) return customerType;
      if (customerType is List) return customerType.join(', ');
      return customerType.toString();
    }

    // Helper để format ngày
    String formatDate(DateTime? date) {
      if (date == null) return '---';
      try {
        return DateFormat('dd/MM/yyyy').format(date);
      } catch (e) {
        return '---';
      }
    }

    String formatDateTime(DateTime? date) {
      if (date == null) return '---';
      try {
        return DateFormat('dd/MM/yyyy HH:mm').format(date);
      } catch (e) {
        return '---';
      }
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildSectionHeader('THÔNG TIN CHUNG'),
        _buildDetailItem('Tên khách hàng', customer.name ?? '---'),
        _buildDetailItem('Mã khách hàng', customer.customerCode ?? '---'),
        _buildDetailItem('Tên viết tắt', customer.abbreviation ?? '---'),
        _buildDetailItem('Điện thoại', customer.phone ?? '---'),
        _buildDetailItem('Email', customer.email ?? '---'),
        _buildDetailItem('Mã số thuế', customer.taxCode ?? '---'),
        _buildDetailItem('Website', customer.website ?? '---'),
        _buildDetailItem('Nguồn khách hàng', customer.source ?? '---'),
        _buildDetailItem(
          'Loại khách hàng',
          formatCustomerType(customer.customerType),
        ),

        _buildDetailItem(
          'Loại hình doanh nghiệp',
          customer.businessType ?? '---',
        ),
        _buildDetailItem('Lĩnh vực', customer.sector ?? '---'),
        _buildDetailItem('Ngành hàng', customer.industry ?? '---'),
        _buildDetailItem('Quy mô nhân sự', customer.employeeSize ?? '---'),

        _buildSectionHeader('THÔNG TIN HÓA ĐƠN'),
        _buildDetailItem('Quốc gia (HĐ)', billingAddress?.country ?? '---'),
        _buildDetailItem('Tỉnh/TP (HĐ)', billingAddress?.province ?? '---'),
        _buildDetailItem('Phường/Xã (HĐ)', billingAddress?.ward ?? '---'),
        _buildDetailItem(
          'Số nhà, Đường phố (HĐ)',
          billingAddress?.street ?? '---',
        ),
        _buildDetailItem(
          'Địa chỉ đầy đủ (HĐ)',
          billingAddress?.fullAddress ?? '---',
        ),

        _buildSectionHeader('THÔNG TIN GIAO HÀNG'),
        _buildDetailItem('Quốc gia (GH)', shippingAddress?.country ?? '---'),
        _buildDetailItem('Tỉnh/TP (GH)', shippingAddress?.province ?? '---'),
        _buildDetailItem('Phường/Xã (GH)', shippingAddress?.ward ?? '---'),
        _buildDetailItem(
          'Số nhà, Đường phố (GH)',
          shippingAddress?.street ?? '---',
        ),
        _buildDetailItem(
          'Địa chỉ đầy đủ (GH)',
          shippingAddress?.fullAddress ?? '---',
        ),

        _buildSectionHeader('THÔNG TIN BỔ SUNG'),
        _buildDetailItem(
          'Tài khoản ngân hàng',
          customer.bankAccountNumber ?? '---',
        ),
        _buildDetailItem('Mở tại ngân hàng', customer.bankName ?? '---'),
        _buildDetailItem('Ngày thành lập', formatDate(customer.foundingDate)),
        _buildDetailItem(
          'Ngày tiếp xúc đầu tiên',
          formatDate(customer.firstContactDate),
        ),
        _buildDetailItem('Doanh thu hàng năm', customer.annualRevenue ?? '---'),
        _buildDetailItem(
          'Số ngày được nợ',
          customer.daysInDebt?.toString() ?? '---',
        ),
        _buildDetailItem(
          'Hạn mức nợ',
          customer.debtLimit != null
              ? '${customer.debtLimit!.toStringAsFixed(2)} VNĐ'
              : '---',
        ),
        _buildDetailItem('Mô tả', customer.description ?? '---'),

        _buildSectionHeader('THÔNG TIN HỆ THỐNG'),
        _buildDetailItem('Ngày tạo', formatDateTime(customer.createdAt)),
        _buildDetailItem('Ngày cập nhật', formatDateTime(customer.updatedAt)),
        _buildDetailItem(
          'Người tạo',
          customer.creatorName?.toString() ?? '---',
        ),
        _buildDetailItem('Người thực hiện', customer.assignee?.name ?? '---'),

        // Nút hiển thị thông tin trống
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

  Widget _buildDetailItem(String label, String? value) {
    final displayValue =
        (value == null || value.isEmpty || value == '---') ? '---' : value;

    // Chỉ hiển thị item nếu đang ở chế độ mở rộng HOẶC item có giá trị
    if (!_isExpanded && displayValue == '---') {
      return const SizedBox.shrink(); // Ẩn trường này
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
            displayValue,
            style: const TextStyle(fontSize: 16, color: Colors.black),
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
      ],
    );
  }

  // ==================== HEADER ====================
  Widget _buildCustomerHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentCustomer.name?.isNotEmpty == true
                      ? currentCustomer.name!
                      : '(Chưa có tên)',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
                if (currentCustomer.customerCode?.isNotEmpty == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      'Mã: ${currentCustomer.customerCode}',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: Colors.green[600],
                child: const Icon(
                  Icons.business,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () {
                  // TODO: Thêm ảnh đại diện
                },
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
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
}

class _MultiSelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final List<T> initialValues;
  final String Function(T) displayItem;

  const _MultiSelectionSheet({
    required this.title,
    required this.items,
    required this.initialValues,
    required this.displayItem,
  });

  @override
  State<_MultiSelectionSheet<T>> createState() =>
      _MultiSelectionSheetState<T>();
}

class _MultiSelectionSheetState<T> extends State<_MultiSelectionSheet<T>> {
  late List<T> _selectedValues;
  late List<T> _filteredItems;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedValues = List.from(widget.initialValues);
    _filteredItems = widget.items;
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
                  onPressed: () => Navigator.of(context).pop(_selectedValues),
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
                  final isSelected = _selectedValues.contains(item);
                  return CheckboxListTile(
                    title: Text(widget.displayItem(item)),
                    value: isSelected,
                    onChanged: (bool? checked) {
                      setState(() {
                        if (checked == true) {
                          _selectedValues.add(item);
                        } else {
                          _selectedValues.remove(item);
                        }
                      });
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
