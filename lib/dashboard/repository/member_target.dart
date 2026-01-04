class MemberTargetModel {
  final int userId;
  final String name;
  final String email;
  final double monthTarget;
  final double quarterTarget;
  final double yearTarget;

  MemberTargetModel({
    required this.userId,
    required this.name,
    required this.email,
    required this.monthTarget,
    required this.quarterTarget,
    required this.yearTarget,
  });

  factory MemberTargetModel.fromJson(Map<String, dynamic> json) {
    return MemberTargetModel(
      userId: json['userId'],
      name: json['name'] ?? 'No Name',
      email: json['email'] ?? '',
      monthTarget: (json['monthTarget'] ?? 0).toDouble(),
      quarterTarget: (json['quarterTarget'] ?? 0).toDouble(),
      yearTarget: (json['yearTarget'] ?? 0).toDouble(),
    );
  }
}
