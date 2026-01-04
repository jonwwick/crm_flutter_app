class UnitMember {
  final int id;
  final String name;
  final String email;
  final bool isLeader;
  final String status; // Thêm trạng thái
  final String roleInUnit;

  UnitMember({
    required this.id,
    required this.name,
    required this.email,
    required this.isLeader,
    required this.status,
    required this.roleInUnit,
  });

  factory UnitMember.fromJson(Map<String, dynamic> json) {
    // Lấy dữ liệu bảng trung gian, nếu null thì gán object rỗng
    final pivot = json['UserUnit'] ?? {};

    return UnitMember(
      id: json['id'] ?? 0, // Nếu id null thì về 0
      name: json['name'] ?? 'Không tên', // <--- SỬA LỖI Ở ĐÂY (Thêm ?? '...')
      email: json['email'] ?? '', // <--- SỬA LỖI Ở ĐÂY
      // Xử lý an toàn cho bảng trung gian
      status: json['status'] ?? 'active',
      isLeader: pivot['isLeader'] == true || pivot['isLeader'] == 1,
      roleInUnit: pivot['roleInUnit'] ?? 'Thành viên',
    );
  }
}

class UnitModel {
  final int id;
  final String name;
  final String code;
  final List<UnitMember> members;

  UnitModel({
    required this.id,
    required this.name,
    required this.code,
    this.members = const [],
  });

  factory UnitModel.fromJson(Map<String, dynamic> json) {
    return UnitModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Chưa đặt tên', // <--- QUAN TRỌNG: Xử lý null name
      code: json['code'] ?? '', // <--- QUAN TRỌNG: Xử lý null code
      members:
          (json['members'] as List?)
              ?.map((e) => UnitMember.fromJson(e))
              .toList() ??
          [], // Nếu danh sách members null thì trả về list rỗng
    );
  }
}
