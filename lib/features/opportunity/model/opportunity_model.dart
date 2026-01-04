import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';

class Opportunity {
  final int id;
  final String opportunityName;
  final int? customerId;
  final int? contactId;
  final int? userId;
  final double? amount;
  final String? stage;
  final DateTime? expectedCloseDate;
  final String? description;
  final String? opportunityType;
  final String? productType;
  final String? source;
  final String? salesCampaign;
  final String? salesProject;
  final int? successRate; // % (0-100)
  final double? expectedRevenue;
  final String? opportunityCode;
  final bool? isShared;
  final String? salesTeam;
  final String? ownerName;
  final Customer? customer;
  final List<Contact> contacts;
  final List<Address> addresses;
  final List<Order> orders;
  final dynamic winLostAnalysis;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<Product> products;
  final UserModel? assignee;

  Opportunity({
    required this.id,
    required this.opportunityName,
    this.customerId,
    this.contactId,
    this.userId,
    this.amount,
    this.stage,
    this.expectedCloseDate,
    this.description,
    this.opportunityType,
    this.productType,
    this.source,
    this.salesCampaign,
    this.salesProject,
    this.successRate,
    this.expectedRevenue,
    this.opportunityCode,
    this.isShared,
    this.salesTeam,
    this.ownerName,
    this.products = const [],
    this.customer,
    this.contacts = const [],
    this.addresses = const [],
    this.orders = const [],
    this.winLostAnalysis,
    this.createdAt,
    this.updatedAt,
    this.assignee,
  });

  factory Opportunity.fromJson(Map<String, dynamic> json) {
    // Parse owner name
    String? parsedOwnerName;
    if (json['owner'] != null && json['owner'] is Map) {
      parsedOwnerName = json['owner']['name'];
    }
    List<Address> paresedAddress = [];
    if (json['addresses'] != null && json['addresses'] is List) {
      paresedAddress =
          (json['addresses'] as List)
              .map((addrJson) => Address.fromJson(addrJson))
              .toList();
    }

    List<Order> paresedOrders = [];
    if (json['orders'] != null && json['orders'] is List) {
      paresedOrders =
          (json['orders'] as List)
              .map((ordJson) => Order.fromJson(ordJson))
              .toList();
    }

    // Hàm helper để parse số (amount, expectedRevenue) một cách an toàn
    double? _parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    // Parse ngày tháng an toàn
    DateTime? _parseDateTime(dynamic value) {
      if (value == null) return null;
      if (value is String) {
        try {
          return DateTime.parse(value);
        } catch (e) {
          print('⚠️ Cannot parse date: $value');
          return null;
        }
      }
      return null;
    }

    return Opportunity(
      id: json['id'] as int,
      opportunityName: json['opportunity_name'] as String? ?? 'Chưa có tên',
      customerId: json['customer_id'] as int?,
      contactId: json['contact_id'] as int?,
      userId: json['user_id'] as int?,
      amount: _parseDouble(json['amount']),
      stage: json['stage'] as String?,
      expectedCloseDate: _parseDateTime(json['expected_close_date']),
      description: json['description'] as String?,
      opportunityType: json['opportunity_type'] as String?,
      productType: json['product_type'] as String?,
      source: json['source'] as String?,
      salesCampaign: json['sales_campaign'] as String?,
      salesProject: json['sales_project'] as String?,
      successRate: json['success_rate'] as int?,
      expectedRevenue: _parseDouble(json['expected_revenue']),
      opportunityCode: json['opportunity_code'] as String?,
      isShared: json['is_shared'] == true || json['is_shared'] == 1,
      salesTeam: json['sales_team'] as String?,
      ownerName: parsedOwnerName,
      customer:
          json['customer'] != null ? Customer.fromJson(json['customer']) : null,
      contacts:
          (json['contacts'] as List? ?? [])
              .map((c) => Contact.fromJson(c))
              .toList(),
      addresses: paresedAddress,
      orders: paresedOrders,
      winLostAnalysis: json['win_loss_analysis'],
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
      products:
          (json['products'] as List? ?? [])
              .map((p) => Product.fromJson(p))
              .toList(),
      assignee:
          json['assignee'] != null
              ? UserModel.fromJson(json['assignee'])
              : null,
    );
  }
}
