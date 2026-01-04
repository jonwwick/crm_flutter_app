import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_event.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_state.dart';
import 'package:crm_flutter_app/features/activity/model/activity_model.dart';
import 'package:crm_flutter_app/features/activity/view/activity_detail_screen.dart';
import 'package:crm_flutter_app/features/activity/view/add_activity_screen.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/chat/bloc/chat_bloc.dart';
import 'package:crm_flutter_app/features/chat/bloc/chat_event.dart';
import 'package:crm_flutter_app/features/chat/bloc/chat_state.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_event.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/features/contact/views/contact_detail_screen.dart';
import 'package:crm_flutter_app/features/contact/views/list_contact_sreen.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_event.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/view/customer_detail_screen.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/opportunity/view/edit_opportunity_product_screen.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_event.dart';
import 'package:crm_flutter_app/features/order/bloc/order_state.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:crm_flutter_app/features/order/view/add_order_screen.dart';
import 'package:crm_flutter_app/features/order/view/approval_history_screen.dart';
import 'package:crm_flutter_app/features/order/view/delivery_assignment_screen.dart';
import 'package:crm_flutter_app/features/order/view/edit_order_product_screen.dart';
import 'package:crm_flutter_app/features/order/view/edit_order_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_discount_screen.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:crm_flutter_app/features/product/view/stock_lookup_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:crm_flutter_app/location/view/common_update_location_sheet.dart';
import 'package:crm_flutter_app/permission_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class OrderDetailScreen extends StatefulWidget {
  final Order order;
  final int initialTabIndex;
  final bool shouldPopWithReload;
  const OrderDetailScreen({
    super.key,
    required this.order,
    this.initialTabIndex = 2,
    this.shouldPopWithReload = false,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Order currentOrder;
  bool _isExpanded = false;
  bool _hasChanges = false;

  double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  double _orderDiscount = 0;
  double _orderDiscountRate = 0;
  String _orderTaxRate = '0%';
  double _orderTaxAmount = 0;

  final List<String> _paymentStatuses = [
    'Chưa thanh toán',
    'Thanh toán một phần',
    'Đã thanh toán',
  ];

  final _currencyFormatter = NumberFormat.decimalPattern('vi_VN');
  final _dateFormatter = DateFormat('dd/MM/yyyy');

  // Thông tin người gửi
  final String _myName = 'Nguyễn Văn A';
  final String _myCompany = 'Công ty Giải Pháp Số 1';
  final String _myPhone = '0909 123 456';

  final List<Map<String, String>> _emailTemplates = [
    {
      'id': 'order_confirmation',
      'name': '1. Xác nhận đơn hàng',
      'subject': 'Xác nhận đơn hàng {{orderNumber}}',
      'body': '''Kính gửi Anh/Chị {{name}},

Cảm ơn Anh/Chị đã đặt hàng tại {{my_company}}.

Chúng tôi xin xác nhận đơn hàng của Anh/Chị như sau:
- Mã đơn hàng: {{orderNumber}}
- Ngày đặt: {{orderDate}}
- Giá trị: {{totalAmount}}
- Dự kiến giao: {{deliveryDate}}

Đơn hàng của Anh/Chị đang được xử lý. Chúng tôi sẽ liên hệ lại khi hàng sẵn sàng giao.

Nếu có thắc mắc, vui lòng liên hệ:
{{my_name}} - {{my_phone}}

Trân trọng,
{{my_company}}''',
    },
    {
      'id': 'order_shipping',
      'name': '2. Thông báo giao hàng',
      'subject': 'Đơn hàng {{orderNumber}} đang được giao',
      'body': '''Chào Anh/Chị {{name}},

Đơn hàng {{orderNumber}} của Anh/Chị đang trên đường giao đến.

📦 Thông tin giao hàng:
- Người nhận: {{receiver}}
- Điện thoại: {{phone}}
- Địa chỉ: {{address}}

Shipper sẽ liên hệ trước khi giao hàng.

Cảm ơn Anh/Chị đã tin tưởng {{my_company}}!

Thân mến,
{{my_name}}''',
    },
    {
      'id': 'payment_reminder',
      'name': '3. Nhắc nhở thanh toán',
      'subject': 'Nhắc nhở thanh toán đơn hàng {{orderNumber}}',
      'body': '''Kính gửi Anh/Chị {{name}},

Đây là thông báo nhắc nhở thanh toán cho đơn hàng {{orderNumber}}.

💰 Thông tin thanh toán:
- Giá trị đơn hàng: {{totalAmount}}
- Đã thanh toán: {{paidAmount}}
- Còn lại: {{remainingAmount}}
- Hạn thanh toán: {{dueDate}}

Anh/Chị vui lòng thanh toán theo thông tin tài khoản đã cung cấp.

Nếu đã thanh toán, vui lòng bỏ qua email này.

Trân trọng,
{{my_name}} - {{my_company}}''',
    },
    {
      'id': 'order_completed',
      'name': '4. Hoàn tất đơn hàng',
      'subject': 'Cảm ơn Anh/Chị đã mua hàng',
      'body': '''Chào Anh/Chị {{name}},

Đơn hàng {{orderNumber}} đã được hoàn tất thành công! 🎉

Cảm ơn Anh/Chị đã tin tưởng và ủng hộ {{my_company}}.

Nếu có bất kỳ thắc mắc nào về sản phẩm, vui lòng liên hệ:
- Hotline: {{my_phone}}
- Email: support@company.com

Chúng tôi rất mong được phục vụ Anh/Chị trong tương lai!

Trân trọng,
{{my_company}}''',
    },
    {
      'id': 'order_issue',
      'name': '5. Thông báo vấn đề đơn hàng',
      'subject': 'Thông báo về đơn hàng {{orderNumber}}',
      'body': '''Kính gửi Anh/Chị {{name}},

Chúng tôi xin thông báo có một số vấn đề với đơn hàng {{orderNumber}} của Anh/Chị.

Chi tiết: [Mô tả vấn đề]

Chúng tôi đang khẩn trương xử lý và sẽ cập nhật trong thời gian sớm nhất.

Xin lỗi vì sự bất tiện này.

Mọi thắc mắc vui lòng liên hệ:
{{my_name}} - {{my_phone}}

Trân trọng,
{{my_company}}''',
    },
  ];
  final TextEditingController _chatController = TextEditingController();

  String _processTemplateText(String text) {
    String processed = text;

    // 1. Thông tin Khách hàng
    String customerName = 'Quý khách';
    if (currentOrder.contact != null) {
      customerName = currentOrder.contact!.fullName;
    } else if (currentOrder.customer != null) {
      customerName = currentOrder.customer!.name;
    }

    processed = processed.replaceAll('{{name}}', customerName);

    // 2. Thông tin Đơn hàng
    processed = processed.replaceAll(
      '{{orderNumber}}',
      currentOrder.orderNumber ?? 'N/A',
    );

    processed = processed.replaceAll(
      '{{orderDate}}',
      currentOrder.orderDate != null
          ? _dateFormatter.format(currentOrder.orderDate!)
          : 'N/A',
    );

    processed = processed.replaceAll(
      '{{totalAmount}}',
      _currencyFormatter.format(currentOrder.totalAmount ?? 0),
    );

    processed = processed.replaceAll(
      '{{deliveryDate}}',
      currentOrder.deliveryDate != null
          ? _dateFormatter.format(currentOrder.deliveryDate!)
          : 'Đang cập nhật',
    );

    // 3. Thông tin Giao hàng
    processed = processed.replaceAll(
      '{{receiver}}',
      currentOrder.shippingReceiver ?? 'N/A',
    );

    processed = processed.replaceAll(
      '{{phone}}',
      currentOrder.shippingPhone ?? 'N/A',
    );

    final shippingAddr = currentOrder.addresses.firstWhere(
      (a) => a.type == 'shipping',
      orElse:
          () => Address(
            addressableId: 0,
            addressableType: 'order',
            type: 'shipping',
          ),
    );

    processed = processed.replaceAll(
      '{{address}}',
      shippingAddr.fullAddress ?? 'N/A',
    );

    // 4. Thông tin Thanh toán
    final totalAmount = currentOrder.totalAmount ?? 0;
    final paidAmount = _parseDouble(currentOrder.netRevenue) ?? 0;
    final remainingAmount = totalAmount - paidAmount;

    processed = processed.replaceAll(
      '{{paidAmount}}',
      _currencyFormatter.format(paidAmount),
    );

    processed = processed.replaceAll(
      '{{remainingAmount}}',
      _currencyFormatter.format(remainingAmount),
    );

    processed = processed.replaceAll(
      '{{dueDate}}',
      currentOrder.paymentDueDate != null
          ? _dateFormatter.format(currentOrder.paymentDueDate!)
          : 'N/A',
    );

    // 5. Thông tin Người gửi
    processed = processed.replaceAll('{{my_name}}', _myName);
    processed = processed.replaceAll('{{my_company}}', _myCompany);
    processed = processed.replaceAll('{{my_phone}}', _myPhone);

    return processed;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
    currentOrder = widget.order;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && currentOrder.id != null) {
        context.read<OrderBloc>().add(FetchOrderDetail(currentOrder.id!));
      }
      context.read<ActivityBloc>().add(
        FetchActivities(orderId: currentOrder.id),
      );
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showPaymentStatusPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children:
                  _paymentStatuses.map((status) {
                    final isSelected = status == currentOrder.paymentStatus;
                    return ListTile(
                      title: Text(status),
                      trailing:
                          isSelected
                              ? const Icon(Icons.check, color: Colors.blue)
                              : null,
                      onTap: () {
                        Navigator.pop(ctx); // Đóng sheet
                        if (!isSelected) {
                          // Gọi BLoC cập nhật
                          context.read<OrderBloc>().add(
                            UpdateOrder(currentOrder.id, {
                              'paymentStatus': status,
                            }),
                          );
                        }
                      },
                    );
                  }).toList(),
            ),
          ),
    );
  }

  void _approveOrder(String status) {
    final noteController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible:
          false, // ✅ Không cho đóng bằng tap ngoài khi đang xử lý
      builder: (dialogContext) {
        return BlocListener<OrderBloc, OrderState>(
          listener: (context, state) {
            if (state is OrderUpdateSuccess) {
              // ✅ 1. Đóng dialog (chỉ dialog, không phải màn hình)
              if (Navigator.canPop(dialogContext)) {
                Navigator.of(dialogContext).pop();
              }

              // ✅ 2. Hiển thị thông báo thành công
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    status == 'Approved'
                        ? 'Đã phê duyệt đơn hàng'
                        : 'Đã từ chối đơn hàng',
                  ),
                  backgroundColor: Colors.green,
                  duration: const Duration(seconds: 2),
                ),
              );

              // ✅ 3. Reload order detail (BLoC đã tự động gọi FetchOrderDetail)
              // Không cần gọi thêm vì trong ApproveOrder handler đã có:
              // add(FetchOrderDetail(event.orderId));
            } else if (state is OrderFailure) {
              // ✅ Đóng dialog khi lỗi
              if (Navigator.canPop(dialogContext)) {
                Navigator.of(dialogContext).pop();
              }

              // Hiển thị lỗi
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Lỗi: ${state.error}'),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 3),
                ),
              );
            }
          },
          child: AlertDialog(
            title: Text(
              status == 'Approved'
                  ? 'Phê duyệt đơn hàng?'
                  : 'Từ chối đơn hàng?',
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Hành động này sẽ gửi thông báo đến người tạo đơn.'),
                const SizedBox(height: 16),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: 'Ghi chú (Tùy chọn)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  enabled: true, // ✅ Luôn cho phép nhập
                ),
                // ✅ Hiển thị loading indicator khi đang xử lý
                BlocBuilder<OrderBloc, OrderState>(
                  builder: (context, state) {
                    if (state is OrderUpdateLoading) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 16.0),
                        child: LinearProgressIndicator(),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
            actions: [
              // ✅ Nút Hủy - Chỉ disable khi đang loading
              BlocBuilder<OrderBloc, OrderState>(
                builder: (context, state) {
                  final isLoading = state is OrderUpdateLoading;
                  return TextButton(
                    onPressed:
                        isLoading
                            ? null
                            : () => Navigator.of(dialogContext).pop(),
                    child: const Text('Hủy'),
                  );
                },
              ),
              // ✅ Nút Duyệt/Từ chối - Disable khi đang loading
              BlocBuilder<OrderBloc, OrderState>(
                builder: (context, state) {
                  final isLoading = state is OrderUpdateLoading;
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          status == 'Approved' ? Colors.green : Colors.red,
                    ),
                    onPressed:
                        isLoading
                            ? null
                            : () {
                              // ✅ Gọi BLoC để duyệt
                              context.read<OrderBloc>().add(
                                ApproveOrder(
                                  currentOrder.id,
                                  status,
                                  note: noteController.text,
                                ),
                              );
                            },
                    child:
                        isLoading
                            ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                            : Text(
                              status == 'Approved' ? 'Duyệt' : 'Từ chối',
                              style: const TextStyle(color: Colors.white),
                            ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  bool _validateShippingInfo() {
    // Kiểm tra số điện thoại
    final hasPhone =
        currentOrder.shippingPhone != null &&
        currentOrder.shippingPhone!.isNotEmpty;

    // Kiểm tra địa chỉ giao hàng (trong list addresses có item nào type == 'shipping' không)
    final hasAddress = currentOrder.addresses.any(
      (addr) => addr.type == 'shipping',
    );

    if (!hasPhone || !hasAddress) {
      return false;
    }
    return true;
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Thông báo'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Đóng', style: TextStyle(color: Colors.blue)),
              ),
            ],
          ),
    );
  }

  bool get _hasPhoneNumber {
    return (currentOrder.shippingPhone != null &&
        currentOrder.shippingPhone!.isNotEmpty);
  }

  void _showPhoneSelectionDialog() {
    final phone = currentOrder.shippingPhone;

    // Logic:
    // 1. Nếu chỉ có 1 số -> Chuyển thẳng sang bước 2 (Chọn phương thức)
    if (phone != null && phone.isNotEmpty) {
      _makePhoneCall(phone);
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

  bool get _hasEmail {
    // ✅ 1. Kiểm tra email của Customer
    if (currentOrder.customer?.email != null &&
        currentOrder.customer!.email!.isNotEmpty) {
      return true;
    }

    // ✅ 2. Kiểm tra email của Contact
    if (currentOrder.contact?.emailWork != null &&
        currentOrder.contact!.emailWork!.isNotEmpty) {
      return true;
    }

    if (currentOrder.contact?.emailPersonal != null &&
        currentOrder.contact!.emailPersonal!.isNotEmpty) {
      return true;
    }

    // ✅ 3. Không có email nào
    return false;
  }

  Future<void> _sendEmail(String email, {String? subject, String? body}) async {
    final String finalSubject =
        subject ?? 'Thông tin đơn hàng ${currentOrder.orderNumber}';
    final String finalBody =
        body ?? 'Xin chào,\n\nThông tin đơn hàng của bạn...\n\nTrân trọng,';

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
    if (currentOrder.customer?.email != null &&
        currentOrder.customer!.email!.isNotEmpty) {
      emailOptions.add({
        'label': 'Khách hàng: ${currentOrder.customer!.name}',
        'email': currentOrder.customer!.email!,
        'type': 'Công ty',
      });
    }

    // ✅ 2. Thêm email của Contact
    if (currentOrder.contact != null) {
      if (currentOrder.contact!.emailWork != null &&
          currentOrder.contact!.emailWork!.isNotEmpty) {
        emailOptions.add({
          'label': currentOrder.contact!.fullName,
          'email': currentOrder.contact!.emailWork!,
          'type': 'Công việc',
        });
      }
      if (currentOrder.contact!.emailPersonal != null &&
          currentOrder.contact!.emailPersonal!.isNotEmpty) {
        emailOptions.add({
          'label': currentOrder.contact!.fullName,
          'email': currentOrder.contact!.emailPersonal!,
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
                      relatedEntityId: widget.order.id, // ID Cơ hội hiện tại
                      entityType: 'order',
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

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<OrderBloc, OrderState>(
          listener: (context, state) {
            if (state is OrderDetailSuccess) {
              setState(() {
                currentOrder = state.order;
                _hasChanges = true;
              });
            } else if (state is OrderDeleteLoading) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder:
                    (_) => const Center(child: CircularProgressIndicator()),
              );
            } else if (state is OrderDeleteSuccess) {
              Navigator.of(context).pop(); // Tắt dialog loading
              Navigator.of(
                context,
              ).pop(true); // Quay về màn hình danh sách và báo reload
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã xóa đơn hàng'),
                  backgroundColor: Colors.green,
                ),
              );
            } else if (state is OrderDeleteFailure) {
              Navigator.of(context).pop(); // Tắt dialog loading
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.error),
                  backgroundColor: Colors.red,
                ),
              );
            } else if (state is OrderUpdateSuccess) {
              // ✅ Chỉ đóng dialog loading nếu có (khi Update toàn bộ đơn hàng)
              // KHÔNG đóng dialog khi thao tác với product vì không có dialog nào mở
              if (!state.isProductUpdate && Navigator.canPop(context)) {
                Navigator.of(context).pop(); // Đóng dialog loading (nếu có)
              }

              setState(() {
                _hasChanges = true; // ✅ Đánh dấu có thay đổi
              });

              // ✅ Fetch lại order detail để cập nhật UI với dữ liệu mới từ server
              if (currentOrder.id != null) {
                context.read<OrderBloc>().add(
                  FetchOrderDetail(currentOrder.id!),
                );
              }

              if (state.isProductUpdate) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cập nhật hàng hóa thành công!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            } else if (state is OrderUpdateFailure) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.error),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
        BlocListener<ActivityBloc, ActivityState>(
          listener: (context, state) {
            if (state is ActivityUpdateSuccess) {
              // ✅ Fetch lại danh sách activities sau khi cập nhật thành công
              context.read<ActivityBloc>().add(
                FetchActivities(orderId: currentOrder.id),
              );

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã cập nhật hoạt động'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 1),
                ),
              );
            } else if (state is DeleteActivity) {
              // ✅ Fetch lại danh sách activities sau khi xóa thành công
              context.read<ActivityBloc>().add(
                FetchActivities(orderId: currentOrder.id),
              );

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã xóa hoạt động'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 1),
                ),
              );
            }
          },
        ),
      ],
      child: WillPopScope(
        onWillPop: () async {
          // ✅ Nếu shouldPopWithReload = true, trả về 'reload'
          if (widget.shouldPopWithReload) {
            Navigator.of(context).pop('reload');
            return false;
          }

          Navigator.of(context).pop(_hasChanges ? 'edit' : 'back');
          return false;
        },
        child: Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () {
                if (widget.shouldPopWithReload) {
                  Navigator.of(context).pop('reload');
                } else {
                  Navigator.of(context).pop(_hasChanges ? 'edit' : 'back');
                }
              },
            ),
            title: const Text(
              'Chi tiết Đơn hàng',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            actions: [
              WriteAccessOnly(
                child: TextButton(
                  onPressed: () async {
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EditOrderScreen(order: currentOrder),
                      ),
                    );

                    if (result == true && mounted) {
                      print('🔄 [OrderDetail] Order được sửa, reload...');
                      context.read<OrderBloc>().add(
                        FetchOrderDetail(currentOrder.id),
                      );
                      setState(() {
                        _hasChanges = true; // ✅ Đánh dấu có thay đổi
                      });
                    }
                  },
                  child: const Text(
                    'Sửa',
                    style: TextStyle(color: Colors.blue, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
          body: BlocBuilder<OrderBloc, OrderState>(
            builder: (context, state) {
              if (currentOrder.orderNumber?.isEmpty ?? true) {
                if (state is OrderDetailLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is OrderFailure) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text('Lỗi: ${state.error}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            context.read<OrderBloc>().add(
                              FetchOrderDetail(currentOrder.id),
                            );
                          },
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  );
                }

                // ✅ Mặc định hiện loading nếu chưa có data
                return const Center(child: CircularProgressIndicator());
              }

              // ✅ 2. Order đã có đầy đủ data → Hiển thị bình thường
              if (state is OrderFailure) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text('Lỗi: ${state.error}', textAlign: TextAlign.center),
                      ElevatedButton(
                        onPressed: () {
                          context.read<OrderBloc>().add(
                            FetchOrderDetail(currentOrder.id),
                          );
                        },
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  _buildOrderHeader(),
                  _buildApprovalSection(),
                  _buildTabBar(),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildDetailTab(), // Chi tiết
                        _buildRelatedTab(),
                        _buildGoodsTab(), // Hàng hóa
                        _buildExchangeTab(),
                      ],
                    ),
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

  Widget _buildApprovalSection() {
    // Lấy thông tin từ state (giả sử Order model đã update thêm approvalStatus)
    final status = currentOrder.approvalStatus ?? 'Draf';
    final isPending = status == 'Pending';
    final isApproved = status == 'Approved';

    // Lấy role user hiện tại (từ AuthBloc)
    String userRole = 'sale'; // Mặc định
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthSuccess) {
      // Chỉ lấy user khi state là AuthSuccess
      userRole = authState.user?.role ?? 'sale';
    }
    final isAdmin = userRole == 'admin';

    // 1. Nếu là Admin và đơn đang chờ duyệt -> Hiện nút Phê duyệt (Hình 1)
    if (isAdmin && isPending) {
      return Container(
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: Column(
          children: [
            // Nút Phê duyệt to màu xanh
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Phê duyệt'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  // TODO: Gọi API Approve
                  _approveOrder('Approved');
                },
              ),
            ),
          ],
        ),
      );
    }

    // 2. Hiển thị trạng thái "Chờ duyệt" (Hình 1 - nút xám bên phải)
    // Cái này bạn có thể nhét vào trong _buildOrderHeader
    return const SizedBox.shrink();
  }

  void _confirmRequestApproval() {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Gửi yêu cầu phê duyệt?'),
            content: const Text(
              'Admin sẽ nhận được thông báo để duyệt đơn hàng này.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                onPressed: () {
                  Navigator.pop(ctx);
                  // Gọi BLoC
                  context.read<OrderBloc>().add(
                    RequestApproval(currentOrder.id),
                  );
                },
                child: const Text('Gửi', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );
  }

  Widget _buildBottomActionBar() {
    String userRole = 'sale';
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthSuccess) {
      userRole = authState.user!.role;
    }
    final isAdmin = userRole == 'admin';

    // 2. Kiểm tra trạng thái đơn hàng (Draf hoặc null là chưa gửi)
    final isDraft =
        currentOrder.approvalStatus == null ||
        currentOrder.approvalStatus == 'Draft';

    final bool isProcessed =
        currentOrder.deliveryStatus != null &&
        currentOrder.deliveryStatus != 'Chưa giao hàng';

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
            if (!isAdmin && isDraft)
              _buildActionButton(Icons.send_time_extension_outlined, () {
                _confirmRequestApproval();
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
              _openMap(currentOrder.addresses);
            }),
            _buildActionButton(
              Icons.local_shipping_outlined,
              isProcessed
                  ? () {
                    // Đã giao hàng rồi, không làm gì
                  }
                  : () async {
                    // Kiểm tra thông tin giao hàng
                    if (!_validateShippingInfo()) {
                      _showErrorDialog(
                        "Không thể tạo đơn do đơn hàng trống số điện thoại, Địa chỉ (giao hàng)",
                      );
                      return;
                    }

                    // Mở màn hình Giao hàng
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (_) => MultiBlocProvider(
                              providers: [
                                BlocProvider.value(
                                  value: BlocProvider.of<OrderBloc>(context),
                                ),
                                BlocProvider.value(
                                  value: BlocProvider.of<UserManagementBloc>(
                                    context,
                                  ),
                                ),
                              ],
                              child: DeliveryAssignmentScreen(
                                order: currentOrder,
                              ),
                            ),
                      ),
                    );

                    if (result == true && mounted) {
                      // Reload Order Detail để thấy trạng thái mới
                      context.read<OrderBloc>().add(
                        FetchOrderDetail(currentOrder.id),
                      );
                    }
                  },
              isEnabled: !isProcessed, // ✅ Disable nếu đã giao hàng
            ),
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
              title: const Text('Xóa', style: TextStyle(color: Colors.red)),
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
                    currentOrder.addresses.isNotEmpty
                        ? currentOrder.addresses.first.fullAddress
                        : null;

                await showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder:
                      (_) => CommonUpdateLocationSheet(
                        currentAddress: currentAddr,
                        onUpdate: (newData) {
                          print('📍 [OrderrDetail] Data từ Map:');
                          print(newData);
                          // Logic update Lead
                          // Nếu API cần 'addresses' là list
                          final addressObject = {'type': 'order', ...newData};
                          print('📍 [OrderrDetail] addressObject gửi lên:');
                          print(addressObject);
                          // 2. Đóng gói vào key 'address' (số ít)
                          final updatePayload = {
                            'billingAddress': addressObject,
                          };

                          print('📍 [OrderrDetail] updatePayload cuối cùng:');
                          print(updatePayload);

                          context.read<OrderBloc>().add(
                            UpdateOrder(currentOrder.id, updatePayload),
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
            content: Text('Bạn có chắc chắn muốn xóa Đơn hàng này?'),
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
                  context.read<OrderBloc>().add(DeleteOrder(currentOrder.id));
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
    bool isEnabled = true, // ✅ THÊM parameter
  }) {
    return InkWell(
      onTap: isEnabled ? onTap : null, // ✅ Disable nếu isEnabled = false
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

  // Header (Mã đơn, Khách hàng, Trạng thái)
  Widget _buildOrderHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                currentOrder.orderNumber ?? 'N/A',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                _currencyFormatter.format(currentOrder.totalAmount ?? 0),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (currentOrder.approvalStatus != null &&
                  currentOrder.approvalStatus != 'Draft' &&
                  currentOrder.approvalStatus!.isNotEmpty)
                InkWell(
                  onTap: () {
                    // Mở màn hình lịch sử
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) =>
                                ApprovalHistoryScreen(orderId: currentOrder.id),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.history, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          currentOrder.approvalStatus == 'Pending'
                              ? 'Chờ duyệt'
                              : currentOrder.approvalStatus == 'Approved'
                              ? 'Đã duyệt'
                              : 'Từ chối',
                          style: TextStyle(
                            color: Colors.grey[800],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () {
              // Kiểm tra customer có tồn tại không
              if (currentOrder.customer != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => MultiBlocProvider(
                          providers: [
                            BlocProvider.value(
                              value: BlocProvider.of<CustomerBloc>(context),
                            ),
                            BlocProvider.value(
                              value: BlocProvider.of<ActivityBloc>(context),
                            ),
                            BlocProvider.value(
                              value: BlocProvider.of<OpportunityBloc>(context),
                            ),
                            BlocProvider.value(
                              value: BlocProvider.of<OrderBloc>(context),
                            ),
                          ],
                          child: CustomerDetailScreen(
                            customer: currentOrder.customer!,
                          ),
                        ),
                  ),
                );
              } else {
                // Thông báo nếu không có customer
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Không có thông tin khách hàng'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    currentOrder.customer?.name ?? 'Khách lẻ',
                    style: const TextStyle(fontSize: 16, color: Colors.blue),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.blue, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${currentOrder.status} • ',
                style: TextStyle(color: Colors.grey[600]),
              ),
              InkWell(
                onTap: _showPaymentStatusPicker,
                child: Row(
                  children: [
                    Text(
                      currentOrder.paymentStatus ?? 'Chưa thanh toán',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const Icon(
                      Icons.arrow_drop_down,
                      color: Colors.grey,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Card Giao hàng (như hình)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.local_shipping_outlined,
                      size: 18,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      currentOrder.deliveryStatus ?? 'Chưa giao hàng',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ngày đặt: ${currentOrder.orderDate != null ? _dateFormatter.format(currentOrder.orderDate!) : 'N/A'}',

                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    if (currentOrder.deliveryDate != null)
                      Text(
                        'Hạn giao: ${_dateFormatter.format(currentOrder.deliveryDate!)}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(top: 1),
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.blue,
        unselectedLabelColor: Colors.black54,
        indicatorColor: Colors.blue,
        isScrollable: true, // Cho phép cuộn nếu nhiều tab
        tabs: const [
          Tab(text: 'Chi tiết'),
          Tab(text: 'Liên quan'),
          Tab(text: 'Hàng hóa'),
          Tab(text: 'Trao đổi'),
        ],
      ),
    );
  }

  Widget _buildRelatedTab() {
    final _currencyFormatter = NumberFormat.decimalPattern('vi_VN');

    final paidAmount = _parseDouble(currentOrder.netRevenue) ?? 0;
    // (Logic lấy contact từ order)
    final contact = currentOrder.contact;

    return BlocBuilder<ActivityBloc, ActivityState>(
      builder: (context, state) {
        // Lọc activity (Giả định Activity model đã có orderId hoặc bạn fetch riêng)
        List<Activity> tasks = [];
        List<Activity> calls = [];
        List<Activity> meetings = [];

        if (state is ActivityLoadSuccess) {
          // Lọc tạm thời (nếu BLoC trả về all) hoặc lấy trực tiếp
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
            _buildRelatedItem('THỰC THU', null), // Không có nút add
            if (currentOrder.netRevenue!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: Text(
                  _currencyFormatter.format(paidAmount),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            // --- LIÊN HỆ ---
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
                context.read<OrderBloc>().add(
                  AddContactsToOrder(
                    orderId: currentOrder.id,
                    contactIds: contactIds,
                  ),
                );
              }
            }),
            ...currentOrder.contacts!.map((contact) {
              return _buildContactCard(contact); // Gọi widget mới
            }).toList(),

            // --- HOẠT ĐỘNG ---
            _buildRelatedItem(
              'NHIỆM VỤ (${tasks.length})',
              () => _navigateToAddActivity('task'),
            ),
            ...tasks.map((e) => _buildActivityTile(e)),

            _buildRelatedItem(
              'CUỘC GỌI (${calls.length})',
              () => _navigateToAddActivity('call'),
            ),
            ...calls.map((e) => _buildActivityTile(e)),

            _buildRelatedItem(
              'LỊCH HẸN (${meetings.length})',
              () => _navigateToAddActivity('meeting'),
            ),
            ...meetings.map((e) => _buildActivityTile(e)),
          ],
        );
      },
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
                customerId: currentOrder.id,
              ),
            );
            // 2. Cập nhật UI ngay lập tức (Optimistic UI)
            setState(() {
              currentOrder.contacts?.removeWhere((c) => c.id == contact.id);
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
                ],
              ),
            ),
          ],
        ),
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
                  entityId: currentOrder.id,
                  entityType: ChatEntityType.order,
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

  void _navigateToAddActivity(String type, {Customer? customer}) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => BlocProvider.value(
              value: BlocProvider.of<ActivityBloc>(context),
              child: AddActivityScreen(
                activityType: type,
                customer: customer,
                order: currentOrder,
              ),
            ),
      ),
    );

    // BLoC đã tự động tải lại, nhưng nếu cần làm gì khác thì làm ở đây
    if (result == true) {
      context.read<ActivityBloc>().add(
        FetchActivities(orderId: currentOrder.id),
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
              orderId: currentOrder.id, // Cung cấp context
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
            FetchActivities(orderId: currentOrder.id),
          );
        }
      },
    );
  }

  Widget _buildRelatedItem(String title, VoidCallback? onTap) {
    return Container(
      color: Colors.grey[50], // Nền nhẹ phân cách
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing:
            onTap != null
                ? IconButton(
                  icon: const Icon(Icons.add, color: Colors.blue),
                  onPressed: onTap,
                )
                : null,
        dense: true,
      ),
    );
  }

  // --- TAB CHI TIẾT ---
  Widget _buildDetailTab() {
    // Lọc địa chỉ
    Address? billingAddr;
    Address? shippingAddr;
    final _currencyFormatter = NumberFormat.decimalPattern('vi_VN');

    final totalAmount = currentOrder.totalAmount ?? 0;
    final paidAmount = _parseDouble(currentOrder.netRevenue) ?? 0;
    final remainingAmount = totalAmount - paidAmount;
    try {
      billingAddr = currentOrder.addresses.firstWhere(
        (a) => a.type == 'billing',
      );
      shippingAddr = currentOrder.addresses.firstWhere(
        (a) => a.type == 'shipping',
      );
    } catch (e) {}

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildSectionHeader('THÔNG TIN CHUNG'),
        _buildDetailItem('Số đơn hàng', currentOrder.orderNumber ?? ''),
        _buildDetailItem(
          'Ngày đặt hàng',
          currentOrder.orderDate.toString() ?? '',
        ),
        _buildDetailItem('Khách hàng', currentOrder.customer?.name ?? ''),
        _buildDetailItem(
          'Loại khách hàng',
          currentOrder.customer?.customerType ?? '',
        ),
        _buildDetailItem('Liên hệ', currentOrder.contact?.fullName ?? ''),
        _buildDetailItem(
          'Cơ hội bán hàng',
          currentOrder.opportunity?.opportunityName ?? '',
        ),
        _buildDetailItem(
          'Giá trị đơn hàng',
          _currencyFormatter.format(currentOrder.totalAmount),
        ),
        _buildDetailItem(
          'Giá trị thanh lý',
          _currencyFormatter.format(currentOrder.liquidationAmount),
        ),
        _buildDetailItem('Diễn giải', currentOrder.salesExplanation ?? ''),
        _buildDetailItem('Loại đơn hàng', currentOrder.orderType ?? ''),
        _buildDetailItem(
          'Số ngày được nợ',
          currentOrder.debtDuration.toString(),
        ),
        _buildDetailItem('Hạn giao hàng', currentOrder.deliveryDate.toString()),
        _buildDetailItem(
          'Hạn thanh toán',
          currentOrder.paymentDueDate.toString(),
        ),
        _buildSectionHeader('TÌNH TRẠNG THỰC HIỆN ĐƠN HÀNG'),
        _buildDetailItem('Tình trạng', currentOrder.status ?? ''),
        _buildDetailItem(
          'Tình trạng ghi doanh số',
          currentOrder.salesStatus ?? '',
        ),
        _buildDetailItem('Ngày ghi sổ', currentOrder.postingDate.toString()),
        _buildDetailItem('Ngày giao hàng', '' ?? ''),
        _buildDetailItem('Số hóa đơn', "" ?? ''),
        _buildDetailItem('Giá trị đã xuất hóa đơn', '' ?? ''),
        _buildDetailItem('Ngày hóa đơn', '' ?? ''),
        _buildDetailItem(
          'Giá trị chưa xuất hóa đơn',
          _currencyFormatter.format(currentOrder.totalAmount),
        ),
        _buildDetailItem(
          'Tình trạng giao hàng',
          currentOrder.deliveryStatus ?? '',
        ),
        _buildDetailItem(
          'Còn phải thu',
          _currencyFormatter.format(remainingAmount),
        ),
        _buildDetailItem(
          'Tình trạng thanh toán',
          currentOrder.paymentStatus ?? '',
        ),
        _buildDetailItem('Đã xuất hóa đơn', 'Đã xuất hóa đơn sẽ làm' ?? ''),
        _buildDetailItem('Thực thu', _currencyFormatter.format(paidAmount)),
        _buildDetailItem('Ngày thanh toán', ''),
        _buildDetailItem('Dự kiến chi', currentOrder.projectedExpenses ?? ''),
        _buildDetailItem(
          'Hạn sản xuất',
          currentOrder.expirationDate.toString() ?? '',
        ),
        _buildSectionHeader('THÔNG TIN HÓA ĐƠN'),
        _buildDetailItem(
          'Khách hàng (Hóa đơn)',
          currentOrder.customerBilling?.name ?? '',
        ),
        _buildDetailItem(
          'Người mua hàng (Hóa đơn)',
          currentOrder.buyer?.fullName ?? '',
        ),
        _buildDetailItem('Quốc gia (Hóa đơn)', billingAddr?.country ?? '---'),
        _buildDetailItem(
          'Tỉnh/Thành phố (Hóa đơn)',
          billingAddr?.province ?? '---',
        ),
        _buildDetailItem(
          'Quận/Huyện/Phường/Xã (Hóa đơn)',
          billingAddr?.ward ?? '---',
        ),
        _buildDetailItem(
          'Số nhà/Số đường (Hóa đơn)',
          billingAddr?.street ?? '---',
        ),
        _buildDetailItem(
          'Địa chỉ (Hóa đơn)',
          billingAddr?.fullAddress ?? '---',
        ),
        _buildSectionHeader('THÔNG TIN GIAO HÀNG'),
        _buildDetailItem(
          'Người nhận hàng',
          currentOrder.shippingReceiver ?? '---',
        ),
        _buildDetailItem('Điện thoại', currentOrder.shippingPhone ?? '---'),
        _buildDetailItem(
          'thành phố (Giao hàng)',
          shippingAddr?.country ?? '---',
        ),
        _buildDetailItem(
          'Tỉnh/Thành phố (Hóa đơn)',
          shippingAddr?.province ?? '---',
        ),
        _buildDetailItem(
          'Quận/Huyện/Phường/Xã (Giao hàng)',
          shippingAddr?.ward ?? '---',
        ),
        _buildDetailItem(
          'Số nhà/Số đường (Giao hàng)',
          shippingAddr?.street ?? '---',
        ),
        _buildDetailItem(
          'Địa chỉ (Giao hàng)',
          shippingAddr?.fullAddress ?? '---',
        ),
        _buildSectionHeader('THÔNG TIN MÔ TẢ'),
        _buildDetailItem('Mô tả', currentOrder.description ?? '---'),

        _buildSectionHeader('THÔNG TIN HỆ THỐNG'),
        _buildDetailItem(
          'Người thực hiện',
          currentOrder.assignee?.name ?? '---',
          valueColor: Colors.blue,
        ),
        Container(
          color: Colors.grey[50], // Nền nhạt cho nút
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: TextButton(
              style: TextButton.styleFrom(
                splashFactory: NoSplash.splashFactory,
              ),
              onPressed: () => setState(() => _isExpanded = !_isExpanded),
              child: Text(
                _isExpanded
                    ? 'Hiển thị thông tin rút gọn'
                    : 'Hiển thị đầy đủ thông tin trống',
                style: const TextStyle(color: Colors.blue),
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildGoodsTab() {
    final products = currentOrder.products;

    // ✅ 1. Tính subtotal và tổng chiết khấu/thuế sản phẩm
    double subTotal = 0;
    double totalProductDiscount = 0;
    double totalProductTax = 0;
    int totalQuantity = 0;

    for (var p in products) {
      final qty = p.quantity ?? 0;
      final price = p.unitPrice ?? 0;
      subTotal += qty * price;
      totalProductDiscount += p.discount ?? 0;
      totalProductTax += p.taxAmount ?? 0;
      totalQuantity += qty;
    }

    // ✅ 2. Parse tax rate
    double parseTaxRate(String? taxRateStr) {
      if (taxRateStr == null || taxRateStr.isEmpty) return 0;
      final cleaned = taxRateStr.replaceAll('%', '').trim();
      return double.tryParse(cleaned) ?? 0;
    }

    // ✅ 3. Chiết khấu và thuế đơn hàng
    final orderDiscountRate = currentOrder.orderDiscountRate ?? 0;
    final orderDiscount = (subTotal * orderDiscountRate) / 100; // 750,000

    final orderTaxRate = parseTaxRate(currentOrder.orderTaxRate);
    final orderTax = (orderDiscount * orderTaxRate) / 100; // 75,000

    // ✅ 4. Tổng tiền đúng theo công thức
    final totalAmount =
        (subTotal - totalProductDiscount - orderDiscount) +
        (totalProductTax - orderTax);

    // ✅ 5. Các giá trị hiển thị
    final totalDiscount =
        totalProductDiscount + orderDiscount; // 500,000 + 750,000 = 1,250,000
    final totalTax = totalProductTax - orderTax; // 450,000 - 75,000 = 375,000

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildSectionHeader('THÔNG TIN HÀNG HÓA'),

        if (products.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: Text('Chưa có hàng hóa')),
          ),

        ...products.map((p) => _buildProductTile(p)),

        ListTile(
          leading: const Icon(Icons.add_circle_outline, color: Colors.blue),
          title: const Text(
            'Chọn hàng hóa',
            style: TextStyle(color: Colors.blue),
          ),
          trailing: const Icon(Icons.qr_code_scanner, color: Colors.blue),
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

            if (selectedProducts != null && selectedProducts is List) {
              List<Map<String, dynamic>> productsListToSend = [];

              for (var productData in selectedProducts) {
                productsListToSend.add({
                  'productId': productData['productId'],
                  'quantity': productData['quantity'],
                  'unitPrice': productData['unitPrice'],
                  'discount': productData['discount'] ?? 0.0,
                  // Các trường khác nếu có trong logic StockLookup của bạn
                  'taxAmount': productData['taxAmount'] ?? 0.0,
                  'totalAmount': productData['totalAmount'] ?? 0.0,
                });
              }

              if (productsListToSend.isNotEmpty) {
                // 3. Gửi 1 EVENT DUY NHẤT
                context.read<OrderBloc>().add(
                  AddListProductsToOrder(currentOrder.id, productsListToSend),
                );
              }
            }
          },
        ),

        const Divider(thickness: 8, color: Color(0xFFF5F5F5)),

        // ✅ Hiển thị chiết khấu đơn hàng
        if (products.isNotEmpty)
          _buildOrderDiscountField(
            label: 'Chiết khấu đơn hàng',
            discount: orderDiscount,
            discountRate: orderDiscountRate,
            taxRate: currentOrder.orderTaxRate ?? '0%',
            onTap: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (_) => OrderDiscountScreen(
                        currentTaxRate: currentOrder.orderTaxRate ?? '0%',
                        currentDiscount: orderDiscount,
                        currentDiscountRate: orderDiscountRate,
                        curruntTaxAmount: orderTax,
                        orderAmount: subTotal, // ✅ Truyền subtotal
                      ),
                ),
              );

              if (result != null) {
                final newDiscountRate = result['discountRate'] ?? 0.0;
                final newTaxRate = result['taxRate'] ?? '0%';

                // ✅ Tính lại theo công thức đúng
                final newOrderDiscount = (subTotal * newDiscountRate) / 100;
                final newOrderTaxRate = parseTaxRate(newTaxRate);
                final newOrderTax = (newOrderDiscount * newOrderTaxRate) / 100;

                final newTotalAmount =
                    (subTotal - totalProductDiscount - newOrderDiscount) +
                    (totalProductTax - newOrderTax);

                setState(() {
                  currentOrder = currentOrder.copyWith(
                    orderDiscount: newOrderDiscount,
                    orderDiscountRate: newDiscountRate,
                    orderTaxRate: newTaxRate,
                    orderTax: newOrderTax,
                    totalAmount: newTotalAmount,
                  );
                });

                context.read<OrderBloc>().add(
                  UpdateOrder(currentOrder.id, {
                    'orderDiscount': newOrderDiscount,
                    'orderDiscountRate': newDiscountRate,
                    'orderTaxRate': newTaxRate,
                    'orderTax': newOrderTax,
                    'totalAmount': newTotalAmount,
                  }),
                );
              }
            },
          ),

        Container(
          width: double.infinity,
          margin: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.card_giftcard),
            label: const Text('Áp dụng khuyến mại'),
          ),
        ),

        // ✅ Bảng tổng
        if (products.isNotEmpty) ...[
          _buildSectionHeader('TỔNG'),
          _buildDetailItem('Số lượng', '$totalQuantity'),
          _buildDetailItem('Thành tiền', _currencyFormatter.format(subTotal)),
          _buildDetailItem(
            'Tiền chiết khấu',
            '-${_currencyFormatter.format(totalDiscount)}',
          ),
          _buildDetailItem('Tiền thuế', _currencyFormatter.format(totalTax)),
          _buildDetailItem(
            'Tổng tiền',
            _currencyFormatter.format(totalAmount),
            valueColor: Colors.blue,
          ),
        ],

        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildOrderDiscountField({
    required String label,
    required double discount,
    required double discountRate,
    String? taxRate,
    required VoidCallback onTap,
  }) {
    final formatter = NumberFormat.decimalPattern('vi_VN');
    double taxPercent = 0;
    if (taxRate != null && taxRate.contains('%')) {
      taxPercent = double.tryParse(taxRate.replaceAll('%', '')) ?? 0;
    }
    final double taxOnDiscount = discount * (taxPercent / 100);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Chiết khấu: ${formatter.format(discount)} (${discountRate.toStringAsFixed(0)}%)',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  Text(
                    'Tiền thuế: -${formatter.format(taxOnDiscount)}', // Hoặc lấy từ biến state
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '-${formatter.format(discount + taxOnDiscount)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductTile(Product p) {
    final quantity = p.quantity ?? 0;
    final unitPrice = p.unitPrice ?? 0;
    final discount = p.discount ?? 0;
    final discountRate = p.discountRate ?? 0;
    final taxRate = p.taxRate ?? '0%';
    final taxAmount = p.taxAmount ?? 0;
    final total = p.totalAmount ?? 0;
    final subtotal = quantity * unitPrice;

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: IconButton(
          icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
          onPressed: () {
            if (p.junctionId == null) return;

            showDialog(
              context: context,
              builder:
                  (ctx) => AlertDialog(
                    title: const Text('Xác nhận xóa'),
                    content: Text(
                      'Bạn có chắc muốn xóa "${p.name}" khỏi đơn hàng?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx), // Đóng dialog
                        child: const Text('Hủy'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(ctx); // Đóng dialog

                          // Gọi BLoC để xóa
                          context.read<OrderBloc>().add(
                            RemoveOrderProduct(currentOrder.id, p.junctionId!),
                          );
                        },
                        child: const Text(
                          'Xóa',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
            );
          },
        ),
        title: Text(
          p.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '$quantity x ${_currencyFormatter.format(unitPrice)} = ${_currencyFormatter.format(subtotal)}',
            ),
            if (discount > 0) ...[
              const SizedBox(height: 2),
              Text(
                'Tiền chiết khấu: ${_currencyFormatter.format(discount)} (${discountRate.toStringAsFixed(0)}%)',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
            if (taxAmount > 0) ...[
              const SizedBox(height: 2),
              Text(
                'Tiền thuế: ${_currencyFormatter.format(taxAmount)}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _currencyFormatter.format(total),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
        onTap: () async {
          // 1. Chuyển đổi Product sang OrderItem (lớp helper)
          final orderItem = OrderItem(
            product: p,
            quantity: p.quantity ?? 1,
            unitPrice: p.unitPrice ?? 0,
            discountRate: p.discountRate ?? 0,
            discount: p.discount ?? 0,
            taxAmount: p.taxAmount ?? 0,
            taxRate: p.taxRate ?? '0%',
            totalAmount: p.totalAmount ?? 0,
          );

          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (_) => BlocProvider.value(
                    value: BlocProvider.of<OpportunityBloc>(context),
                    child: EditOrderProductScreen(
                      orderItem: orderItem,
                      index: 0,
                      orderId: currentOrder.id,
                    ),
                  ),
            ),
          );

          // ✅ Không cần xử lý gì thêm vì BlocListener đã tự động:
          // - Nhận OrderUpdateSuccess -> show snackbar
          // - Nhận OrderDetailSuccess -> update currentOrder
          // if (result == true && mounted) {
          //   // BLoC đã tự động reload qua event FetchOrderDetail
          // }
        },
      ),
    );
  }

  // Helpers
  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      color: Colors.grey[100],
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[700],
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, {Color? valueColor}) {
    final displayValue = (value.isEmpty || value == '---') ? '---' : value;
    if (!_isExpanded && displayValue == '---') {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 16, color: valueColor ?? Colors.black),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
        ],
      ),
    );
  }
}
