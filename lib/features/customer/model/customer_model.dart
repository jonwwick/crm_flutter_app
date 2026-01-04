import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:crm_flutter_app/features/route/model/visit_model.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  final int id;
  final String? customerCode;
  final String name;
  final String? abbreviation;
  final String? email;
  final String? phone;
  final int? createdBy;
  final String? creatorName;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? taxCode;
  final String? source;
  final dynamic customerType; // json
  final String? businessType;
  final String? sector;
  final String? industry;
  final String? website;
  final String? description;
  final DateTime? foundingDate;
  final DateTime? firstContactDate;
  final String? annualRevenue;
  final String? employeeSize;
  final String? bankAccountNumber;
  final String? bankName;
  final int? daysInDebt;
  final double? debtLimit;
  final List<Address> addresses;
  final List<Contact> contacts;
  final List<Opportunity> opportunities;
  final List<Order> orders;
  final UserModel? assignee;
  final List<Visit>? visits;

  const Customer({
    required this.id,
    this.customerCode,
    required this.name,
    this.abbreviation,
    this.email,
    this.phone,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.taxCode,
    this.source,
    this.customerType,
    this.businessType,
    this.sector,
    this.industry,
    this.website,
    this.description,
    this.foundingDate,
    this.firstContactDate,
    this.annualRevenue,
    this.employeeSize,
    this.bankAccountNumber,
    this.bankName,
    this.daysInDebt,
    this.debtLimit,
    this.creatorName,
    this.addresses = const [],
    this.contacts = const [],
    this.opportunities = const [],
    this.orders = const [],
    this.assignee,
    this.visits,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    String? parsedCreatorName;
    if (json['creator'] != null && json['creator'] is Map) {
      parsedCreatorName = json['creator']['email'] ?? json['creator']['name'];
    }

    List<Address> parsedAddress = [];
    if (json['addresses'] != null && json['addresses'] is List) {
      parsedAddress =
          (json['addresses'] as List)
              .map((addrJson) => Address.fromJson(addrJson))
              .toList();
    }

    List<Contact> parsedContact = [];
    if (json['contacts'] != null && json['contacts'] is List) {
      parsedContact =
          (json['contacts'] as List)
              .map((contactJson) => Contact.fromJson(contactJson))
              .toList();
    }

    List<Opportunity> paresdOpportunity = [];
    if (json['opportunities'] != null && json['opportunities'] is List) {
      paresdOpportunity =
          (json['opportunities'] as List)
              .map((opportunityJson) => Opportunity.fromJson(opportunityJson))
              .toList();
    }

    List<Order> parsedOrder = [];
    if (json['orders'] != null && json['orders'] is List) {
      parsedOrder =
          (json['orders'] as List)
              .map((orderJson) => Order.fromJson(orderJson))
              .toList();
    }

    return Customer(
      id: json['id'] as int,
      customerCode: json['customer_code'] as String?,
      name: json['name'] as String,
      abbreviation: json['abbreviation'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      createdBy: json['created_by'] as int?,
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      taxCode: json['tax_code'] as String?,
      source: json['source'] as String?,
      customerType: json['customer_type'],
      businessType: json['business_type'] as String?,
      sector: json['sector'] as String?,
      industry: json['industry'] as String?,
      website: json['website'] as String?,
      description: json['description'] as String?,
      foundingDate:
          json['founding_date'] != null
              ? DateTime.tryParse(json['founding_date'])
              : null,
      firstContactDate:
          json['first_contact_date'] != null
              ? DateTime.tryParse(json['first_contact_date'])
              : null,
      annualRevenue: json['annual_revenue'] as String?,
      employeeSize: json['employee_size'] as String?,
      bankAccountNumber: json['bank_account_number'] as String?,
      bankName: json['bank_name'] as String?,
      daysInDebt: json['days_in_debt'] as int?,
      debtLimit:
          json['debt_limit'] != null
              ? double.tryParse(json['debt_limit'].toString())
              : null,
      addresses: parsedAddress,
      contacts: parsedContact,
      creatorName: parsedCreatorName,
      opportunities: paresdOpportunity,
      orders: parsedOrder,
      assignee:
          json['assignee'] != null
              ? UserModel.fromJson(json['assignee'])
              : null,
      visits:
          json['visits'] != null
              ? (json['visits'] as List).map((v) => Visit.fromJson(v)).toList()
              : null,
    );
  }

  bool get hasVisitedToday {
    if (visits == null || visits!.isEmpty) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return visits!.any((visit) {
      final visitDate = visit.createdAt;
      if (visitDate == null) return false;
      final visitDay = DateTime(visitDate.year, visitDate.month, visitDate.day);
      return visitDay.isAtSameMomentAs(today);
    });
  }

  @override
  List<Object?> get props => [
    id,
    customerCode,
    name,
    abbreviation,
    email,
    phone,
    createdBy,
    createdAt,
    updatedAt,
    taxCode,
    source,
    customerType,
    businessType,
    sector,
    industry,
    website,
    description,
    foundingDate,
    firstContactDate,
    annualRevenue,
    employeeSize,
    bankAccountNumber,
    bankName,
    daysInDebt,
    debtLimit,
  ];
}
