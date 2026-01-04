import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';

class Lead {
  final int id;
  final String? salutation;
  final String? firstName;
  final String? lastName;
  final String fullName;
  final String? department;
  final String? position;
  final String? phoneMobile;
  final String? phoneWork;
  final String? source;
  final String? leadType;
  final String? zalo;
  final String? emailPersonal;
  final String? emailWork;
  final String? organization;
  final String? description;
  // Thong tin to chuc
  final String? bankAccountNumber;
  final String? bankName;
  final DateTime? foundingDate;
  final String? businessType;
  final String? sector;
  final String? industry;
  final String? annualRevenue;
  final String? taxCode;
  final String? status;
  final String? idLead;
  final DateTime createdAt;

  final List<Address> addresses;
  final String? ownerName;
  final UserModel? assignee;

  Lead({
    required this.id,
    this.salutation,
    this.firstName,
    this.lastName,
    required this.fullName,
    this.department,
    this.position,
    this.phoneMobile,
    this.phoneWork,
    this.source,
    this.leadType,
    this.zalo,
    this.emailPersonal,
    this.emailWork,
    this.organization,
    this.bankAccountNumber,
    this.bankName,
    this.foundingDate,
    this.taxCode,
    this.businessType,
    this.sector,
    this.industry,
    this.annualRevenue,
    this.status,
    required this.createdAt,
    this.addresses = const [],
    this.ownerName,
    this.description,
    this.idLead,
    this.assignee,
  });

  factory Lead.fromJson(Map<String, dynamic> json) {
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
    return Lead(
      id: json['id'],
      salutation: json['salutation'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      fullName: json['full_name'] ?? '',
      department: json['department'],
      position: json['position'],
      phoneMobile: json['phone_mobile'],
      phoneWork: json['phone_work'],
      source: json['source'],
      leadType: json['lead_type'],
      zalo: json['zalo'],
      emailPersonal: json['email_personal'],
      emailWork: json['email_work'],
      organization: json['organization'],
      bankAccountNumber: json['bank_account_number'],
      bankName: json['bank_name'],
      businessType: json['business_type'],
      taxCode: json['tax_code'],
      sector: json['sector'],
      industry: json['industry'],
      annualRevenue: json['annual_revenue'],
      description: json['description'],
      idLead: json['id_lead'],
      status: json['status'],

      foundingDate:
          json['founding_date'] != null
              ? DateTime.tryParse(json['founding_date']) // An toàn hơn
              : null,
      createdAt:
          json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt']) ??
                  DateTime.now() // An toàn hơn, có thể dùng DateTime.now() làm giá trị mặc định nếu parse lỗi
              : DateTime.now(), // Hoặc throw lỗi nếu createdAt bắt buộc phải có
      addresses: paresedAddress,
      ownerName: parsedOwnerName,
      assignee:
          json['assignee'] != null
              ? UserModel.fromJson(json['assignee'])
              : null,
    );
  }
}
