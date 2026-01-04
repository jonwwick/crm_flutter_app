import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:equatable/equatable.dart';

class Contact extends Equatable {
  final int id;
  final dynamic salutation; // json
  final String? firstName;
  final String? lastName;
  final String fullName;
  final dynamic position; // json
  final dynamic department; // json
  final dynamic classification; // json
  final String? phoneMobile;
  final String? phoneWork;
  final String? phoneOther;
  final String? emailPersonal;
  final String? emailWork;
  final String? zalo;
  final String? source;
  final bool? doNotEmail;
  final bool? doNotCall;
  final bool? isShared;
  final String? contactCode;
  final int? customerId;
  final int? userId;
  final List<Address> addresses;
  final String? owner;
  final String? customerName;
  final String? description;
  final String? bankAccountNumber;
  final String? bankName;
  final DateTime? dateOfBirth;
  final String? gender; // 'Nam', 'Nữ', 'Khác'
  final dynamic maritalStatus; // JSON - có thể là List hoặc Map
  final List<Opportunity> opportunities;
  final String? facebook;
  final List<String> roles;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<Order> orders;
  final UserModel? assignee;

  const Contact({
    required this.id,
    this.salutation,
    this.firstName,
    this.lastName,
    required this.fullName,
    this.position,
    this.department,
    this.classification,
    this.phoneMobile,
    this.phoneWork,
    this.phoneOther,
    this.emailPersonal,
    this.emailWork,
    this.zalo,
    this.source,
    this.doNotEmail,
    this.doNotCall,
    this.isShared,
    this.contactCode,
    this.customerId,
    this.addresses = const [],
    this.customerName,
    this.owner,
    this.userId,
    this.description,
    this.bankAccountNumber,
    this.bankName,
    this.dateOfBirth,
    this.gender,
    this.maritalStatus,
    this.facebook,
    required this.createdAt,
    this.updatedAt,
    this.opportunities = const [],
    this.roles = const [],
    this.orders = const [],
    this.assignee,
  });

  factory Contact.fromJson(Map<String, dynamic> json) {
    List<Opportunity> parsedOpportunities = [];
    if (json['opportunities'] != null && json['opportunities'] is List) {
      parsedOpportunities =
          (json['opportunities'] as List)
              .map((oppJson) => Opportunity.fromJson(oppJson))
              .toList();
    }

    List<Address> paresedAddress = [];
    if (json['addresses'] != null && json['addresses'] is List) {
      paresedAddress =
          (json['addresses'] as List)
              .map((addrJson) => Address.fromJson(addrJson))
              .toList();
    }
    String? parsedOwnerName;
    if (json['owner'] != null && json['owner'] is Map) {
      parsedOwnerName = json['owner']['name'];
    }

    String? parsedCustomerName;
    if (json['customer'] != null && json['customer'] is Map) {
      parsedCustomerName = json['customer']['name'] as String?;
      print('   ✅ Customer: $parsedCustomerName');
    } else {
      print('   ⚠️ No customer field in JSON');
    }

    DateTime? parsedDateOfBirth;
    if (json['date_of_birth'] != null) {
      try {
        parsedDateOfBirth = DateTime.parse(json['date_of_birth']);
      } catch (e) {
        print('⚠️ Cannot parse date_of_birth: ${json['date_of_birth']}');
      }
    }

    List<String> parsedRoles = [];
    if (json['contact_role'] != null) {
      if (json['contact_role'] is List) {
        // Nếu backend trả về mảng JSON: ["LH Đại diện", "LH Khác"]
        parsedRoles = List<String>.from(json['contact_role']);
      } else if (json['contact_role'] is String) {
        // Nếu backend trả về 1 chuỗi (dự phòng)
        parsedRoles = [json['contact_role'] as String];
      }
    }

    List<Order> parsedOrder = [];
    if (json['orders'] != null && json['orders'] is List) {
      parsedOrder =
          (json['orders'] as List)
              .map((orderJson) => Order.fromJson(orderJson))
              .toList();
    }

    return Contact(
      id: json['id'] as int,
      salutation: json['salutation'],
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      fullName: json['full_name'] as String,
      position: json['position'],
      department: json['department'],
      classification: json['classification'],
      phoneMobile: json['phone_mobile'] as String?,
      phoneWork: json['phone_work'] as String?,
      phoneOther: json['phone_other'] as String?,
      emailPersonal: json['email_personal'] as String?,
      emailWork: json['email_work'] as String?,
      zalo: json['zalo'] as String?,
      source: json['source'] as String?,
      doNotEmail: json['do_not_email'] == true || json['do_not_email'] == 1,
      doNotCall: json['do_not_call'] == true || json['do_not_call'] == 1,
      isShared: json['isShared'] == true || json['isShared'] == 1,
      contactCode: json['contact_code'] as String?,
      customerId: json['customerId'] as int?,
      userId: json['userId'] as int?,
      addresses: paresedAddress,
      owner: parsedOwnerName,
      description: json['description'],
      bankAccountNumber: json['bank_account_number'] as String?,
      bankName: json['bank_name'] as String?,
      dateOfBirth: parsedDateOfBirth,
      gender: json['gender'] as String?,
      maritalStatus: json['marital_status'], // Giữ nguyên kiểu dynamic (JSON)
      facebook: json['facebook'] as String?,
      customerName: parsedCustomerName,
      opportunities: parsedOpportunities,
      roles: parsedRoles,
      createdAt:
          json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt']) ??
                  DateTime.now() // An toàn hơn, có thể dùng DateTime.now() làm giá trị mặc định nếu parse lỗi
              : DateTime.now(),
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      orders: parsedOrder,
      assignee:
          json['assignee'] != null
              ? UserModel.fromJson(json['assignee'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'salutation': salutation,
      'first_name': firstName,
      'last_name': lastName,
      'full_name': fullName,
      'position': position,
      'department': department,
      'classification': classification,
      'phone_mobile': phoneMobile,
      'phone_work': phoneWork,
      'phone_other': phoneOther,
      'email_personal': emailPersonal,
      'email_work': emailWork,
      'zalo': zalo,
      'source': source,
      'do_not_email': doNotEmail == true ? 1 : 0,
      'do_not_call': doNotCall == true ? 1 : 0,
      'contact_code': contactCode,
      'customerId': customerId,
      'userId': userId,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    salutation,
    firstName,
    lastName,
    fullName,
    position,
    department,
    classification,
    phoneMobile,
    phoneWork,
    phoneOther,
    emailPersonal,
    emailWork,
    zalo,
    source,
    doNotEmail,
    doNotCall,
    contactCode,
    customerId,
    userId,
    createdAt,
    updatedAt,
  ];
}
