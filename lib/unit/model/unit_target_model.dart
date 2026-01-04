class UnitTargetModel {
  final int id;
  final String code;
  final String name;
  final double monthTarget;
  final double quarterTarget;
  final double yearTarget;

  UnitTargetModel({
    required this.id,
    required this.code,
    required this.name,
    required this.monthTarget,
    required this.quarterTarget,
    required this.yearTarget,
  });

  factory UnitTargetModel.fromJson(Map<String, dynamic> json) {
    return UnitTargetModel(
      id: json['id'],
      code: json['code'] ?? '',
      name: json['name'] ?? 'Không tên',
      monthTarget: (json['monthTarget'] ?? 0).toDouble(),
      quarterTarget: (json['quarterTarget'] ?? 0).toDouble(),
      yearTarget: (json['yearTarget'] ?? 0).toDouble(),
    );
  }
}
