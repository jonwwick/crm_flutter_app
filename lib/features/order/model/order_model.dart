import 'package:crm_flutter_app/auth/model/user_model.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:equatable/equatable.dart';

class Order extends Equatable {
  final int id;
  final String? orderNumber;
  final DateTime? orderDate;

  // --- TÀI CHÍNH ---
  final double? subTotal; // Tổng tiền hàng (chưa trừ CK đơn hàng)
  final double? orderDiscount; // Tiền CK đơn hàng
  final double? orderDiscountRate; // % CK đơn hàng
  final double? orderTax; // Tiền thuế đơn hàng
  final String? orderTaxRate; // % thuế đơn hàng (vd: "10%")
  final double? totalAmount; // Tổng thanh toán cuối cùng
  final double? liquidationAmount; // Giá trị thanh lý

  // --- THÔNG TIN BỔ SUNG ---
  final String? description; // Diễn giải
  final String? salesExplanation; // Diễn giải bán hàng
  final String? orderType; // Loại đơn hàng
  final int? debtDuration; // Số ngày nợ

  // --- CÁC MỐC THỜI GIAN ---
  final DateTime? paymentDueDate;
  final DateTime? deliveryDate;
  final DateTime? postingDate; // Ngày ghi sổ
  final DateTime? expirationDate; // Hạn sản xuất

  // --- TRẠNG THÁI ---
  final String? status; // Tình trạng thực hiện
  final String? salesStatus; // Tình trạng ghi doanh số
  final String? deliveryStatus; // Tình trạng giao hàng
  final String? paymentStatus; // Tình trạng thanh toán

  // --- CÁC CỜ (FLAGS) ---
  final bool? isInvoiced;
  final bool? isShared;
  final bool? syncPriceAfterDiscount;

  // --- GIAO HÀNG ---
  final String? shippingReceiver;
  final String? shippingPhone;

  // --- DỮ LIỆU KHÁC ---
  final String? netRevenue; // Thực thu
  final String? projectedExpenses; // Dự kiến chi

  // --- KHÓA NGOẠI (ID) ---
  final int? userId;
  final int? assigneeId;
  final int? customerId;
  final int? customerBillingId;
  final int? contactId;
  final int? buyerId;
  final int? opportunityId;

  // --- ĐỐI TƯỢNG LIÊN KẾT ---
  final Customer? customer;
  final Customer? customerBilling;
  final Contact? contact;
  final Contact? buyer;
  final Opportunity? opportunity;
  final User? creator;
  final UserModel? assignee;

  // --- DANH SÁCH CON ---
  final List<Product> products;
  final List<Address> addresses;
  final List<Contact> contacts;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  final String? approvalStatus;

  const Order({
    required this.id,
    this.orderNumber,
    this.orderDate,
    this.subTotal,
    this.orderDiscount,
    this.orderDiscountRate,
    this.orderTax,
    this.orderTaxRate,
    this.totalAmount,
    this.liquidationAmount,
    this.description,
    this.salesExplanation,
    this.orderType,
    this.debtDuration,
    this.paymentDueDate,
    this.deliveryDate,
    this.postingDate,
    this.expirationDate,
    this.status,
    this.salesStatus,
    this.deliveryStatus,
    this.paymentStatus,
    this.isInvoiced,
    this.isShared,
    this.syncPriceAfterDiscount,
    this.shippingReceiver,
    this.shippingPhone,
    this.netRevenue,
    this.projectedExpenses,
    this.userId,
    this.assigneeId,
    this.customerId,
    this.customerBillingId,
    this.contactId,
    this.buyerId,
    this.opportunityId,
    this.customer,
    this.customerBilling,
    this.contact,
    this.buyer,
    this.opportunity,
    this.creator,
    this.assignee,
    this.products = const [],
    this.addresses = const [],
    this.contacts = const [],
    this.createdAt,
    this.updatedAt,
    this.approvalStatus,
  });

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    status,
    totalAmount,
    products,
    addresses,
    customerId,
  ];

  double get receivable {
    final total = totalAmount ?? 0.0;
    final revenue = _parseDouble(netRevenue) ?? 0.0;
    return total - revenue;
  }

  // --- HELPERS ---
  static double? _parseDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) {
      final cleaned = v.replaceAll(',', '').trim();
      return double.tryParse(cleaned);
    }
    return null;
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v);
    return null;
  }

  static bool? _parseBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    if (v is int) return v != 0;
    return null;
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    List<Address> paresedAddress = [];
    if (json['addresses'] != null && json['addresses'] is List) {
      paresedAddress =
          (json['addresses'] as List)
              .map((addrJson) => Address.fromJson(addrJson))
              .toList();
    }
    UserModel? parsedAssignee;
    try {
      parsedAssignee =
          json['assignee'] != null
              ? UserModel.fromJson(json['assignee'] as Map<String, dynamic>)
              : null;
    } catch (e) {
      print('🔴 Lỗi tại UserModel.fromJson (Assignee): $e');
      rethrow;
    }

    List<Contact> parsedContact = [];
    if (json['linkedContacts'] != null && json['linkedContacts'] is List) {
      parsedContact =
          (json['linkedContacts'] as List)
              .map((contactJson) => Contact.fromJson(contactJson))
              .toList();
    }

    return Order(
      id: json['id'],
      orderNumber: json['orderNumber'],
      orderDate: _parseDate(json['orderDate']),

      // Tài chính
      orderDiscount: _parseDouble(json['orderDiscount']),
      orderDiscountRate: _parseDouble(json['orderDiscountRate']),
      orderTax: _parseDouble(json['orderTax']),
      orderTaxRate: json['orderTaxRate'],
      totalAmount: _parseDouble(json['totalAmount']),
      liquidationAmount: _parseDouble(json['liquidationAmount']),
      description: json['description'],
      salesExplanation: json['salesExplanation'],
      orderType: json['orderType'],
      debtDuration:
          json['debtDuration'] is int
              ? json['debtDuration']
              : int.tryParse(json['debtDuration']?.toString() ?? ''),

      paymentDueDate: _parseDate(json['paymentDueDate']),
      deliveryDate: _parseDate(json['deliveryDate']),
      postingDate: _parseDate(json['postingDate']),
      expirationDate: _parseDate(json['expirationDate']),

      status: json['status'],
      salesStatus: json['salesStatus'],
      deliveryStatus: json['deliveryStatus'],
      paymentStatus: json['paymentStatus'],

      isInvoiced: _parseBool(json['isInvoiced']),
      isShared: _parseBool(json['isShared']),
      syncPriceAfterDiscount: _parseBool(json['syncPriceAfterDiscount']),

      shippingReceiver: json['shippingReceiver'],
      shippingPhone: json['shippingPhone'],

      netRevenue:
          json['netRevenue']?.toString(), // Giữ nguyên string hoặc parse tùy ý
      projectedExpenses: json['projectedExpenses']?.toString(),

      userId: json['userId'],
      assigneeId: json['assigneeId'],
      customerId: json['customerId'],
      customerBillingId: json['customerBillingId'],
      contactId: json['contactId'],
      buyerId: json['buyerId'],
      opportunityId: json['opportunityId'],

      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),

      // Parse Objects
      customer:
          json['customer'] != null ? Customer.fromJson(json['customer']) : null,
      customerBilling:
          json['customerBilling'] != null
              ? Customer.fromJson(json['customerBilling'])
              : null,
      contact:
          json['contact'] != null ? Contact.fromJson(json['contact']) : null,
      buyer: json['buyer'] != null ? Contact.fromJson(json['buyer']) : null,
      opportunity:
          json['opportunity'] != null
              ? Opportunity.fromJson(json['opportunity'])
              : null,
      creator: json['creator'] != null ? User.fromJson(json['creator']) : null,
      assignee: parsedAssignee,

      // Parse Lists
      products:
          (json['products'] as List? ?? [])
              .map((p) => Product.fromJson(p))
              .toList(),
      contacts: parsedContact,

      addresses: paresedAddress,
      approvalStatus: json['approvalStatus'],
    );
  }

  Order copyWith({
    int? id,
    String? orderNumber,
    DateTime? orderDate,
    double? subTotal,
    double? orderDiscount,
    double? orderDiscountRate,
    double? orderTax,
    String? orderTaxRate,
    double? totalAmount,
    double? liquidationAmount,
    String? description,
    String? salesExplanation,
    String? orderType,
    int? debtDuration,
    DateTime? paymentDueDate,
    DateTime? deliveryDate,
    DateTime? postingDate,
    DateTime? expirationDate,
    String? status,
    String? salesStatus,
    String? deliveryStatus,
    String? paymentStatus,
    bool? isInvoiced,
    bool? isShared,
    bool? syncPriceAfterDiscount,
    String? shippingReceiver,
    String? shippingPhone,
    String? netRevenue,
    String? projectedExpenses,
    int? userId,
    int? assigneeId,
    int? customerId,
    int? customerBillingId,
    int? contactId,
    int? buyerId,
    int? opportunityId,
    Customer? customer,
    Customer? customerBilling,
    Contact? contact,
    Contact? buyer,
    Opportunity? opportunity,
    User? creator,
    UserModel? assignee,
    List<Product>? products,
    List<Address>? addresses,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      orderDate: orderDate ?? this.orderDate,
      subTotal: subTotal ?? this.subTotal,
      orderDiscount: orderDiscount ?? this.orderDiscount,
      orderDiscountRate: orderDiscountRate ?? this.orderDiscountRate,
      orderTax: orderTax ?? this.orderTax,
      orderTaxRate: orderTaxRate ?? this.orderTaxRate,
      totalAmount: totalAmount ?? this.totalAmount,
      liquidationAmount: liquidationAmount ?? this.liquidationAmount,
      description: description ?? this.description,
      salesExplanation: salesExplanation ?? this.salesExplanation,
      orderType: orderType ?? this.orderType,
      debtDuration: debtDuration ?? this.debtDuration,
      paymentDueDate: paymentDueDate ?? this.paymentDueDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      postingDate: postingDate ?? this.postingDate,
      expirationDate: expirationDate ?? this.expirationDate,
      status: status ?? this.status,
      salesStatus: salesStatus ?? this.salesStatus,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      isInvoiced: isInvoiced ?? this.isInvoiced,
      isShared: isShared ?? this.isShared,
      syncPriceAfterDiscount:
          syncPriceAfterDiscount ?? this.syncPriceAfterDiscount,
      shippingReceiver: shippingReceiver ?? this.shippingReceiver,
      shippingPhone: shippingPhone ?? this.shippingPhone,
      netRevenue: netRevenue ?? this.netRevenue,
      projectedExpenses: projectedExpenses ?? this.projectedExpenses,
      userId: userId ?? this.userId,
      assigneeId: assigneeId ?? this.assigneeId,
      customerId: customerId ?? this.customerId,
      customerBillingId: customerBillingId ?? this.customerBillingId,
      contactId: contactId ?? this.contactId,
      buyerId: buyerId ?? this.buyerId,
      opportunityId: opportunityId ?? this.opportunityId,
      customer: customer ?? this.customer,
      customerBilling: customerBilling ?? this.customerBilling,
      contact: contact ?? this.contact,
      buyer: buyer ?? this.buyer,
      opportunity: opportunity ?? this.opportunity,
      creator: creator ?? this.creator,
      products: products ?? this.products,
      assignee: assignee ?? this.assignee,
      addresses: addresses ?? this.addresses,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
