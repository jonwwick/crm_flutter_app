class MonitoringUser {
  final int id;
  final String name;
  final int? batteryLevel;
  final String email;
  final DateTime? lastActiveTime;

  MonitoringUser({
    required this.id,
    required this.name,
    this.batteryLevel,
    this.lastActiveTime,
    required this.email,
  });

  factory MonitoringUser.fromJson(Map<String, dynamic> json) {
    return MonitoringUser(
      id: json['id'],
      name: json['name'] ?? 'Nhân viên',
      email: json['email'],

      batteryLevel: json['batteryLevel'],
      lastActiveTime:
          json['lastActiveTime'] != null
              ? DateTime.parse(json['lastActiveTime']).toLocal()
              : null,
    );
  }
}
