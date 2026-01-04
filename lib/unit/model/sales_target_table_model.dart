class SalesTargetItemModel {
  final String name;
  final String? avatar;
  final double target;
  final double actual;
  final double percentDone;
  final double remaining;
  final double percentRemaining;

  SalesTargetItemModel({
    required this.name,
    this.avatar,
    required this.target,
    required this.actual,
    required this.percentDone,
    required this.remaining,
    required this.percentRemaining,
  });

  factory SalesTargetItemModel.fromJson(Map<String, dynamic> json) {
    return SalesTargetItemModel(
      name: json['name'] ?? 'N/A',
      avatar: json['avatar'],
      target: (json['target'] ?? 0).toDouble(),
      actual: (json['actual'] ?? 0).toDouble(),
      percentDone: (json['percentDone'] ?? 0).toDouble(),
      remaining: (json['remaining'] ?? 0).toDouble(),
      percentRemaining: (json['percentRemaining'] ?? 0).toDouble(),
    );
  }
}

class SalesTargetTableModel {
  final List<SalesTargetItemModel> list;
  final SalesTargetItemModel total;

  SalesTargetTableModel({required this.list, required this.total});

  factory SalesTargetTableModel.fromJson(Map<String, dynamic> json) {
    return SalesTargetTableModel(
      list:
          (json['list'] as List? ?? [])
              .map((e) => SalesTargetItemModel.fromJson(e))
              .toList(),
      total: SalesTargetItemModel.fromJson(json['total'] ?? {}),
    );
  }
}
