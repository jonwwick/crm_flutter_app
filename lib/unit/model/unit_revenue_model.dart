class UnitRevenueModel {
  final String name;
  final double revenue;

  UnitRevenueModel({required this.name, required this.revenue});

  factory UnitRevenueModel.fromJson(Map<String, dynamic> json) {
    double val = 0;
    if (json['revenue'] != null) {
      if (json['revenue'] is String) {
        val = double.tryParse(json['revenue']) ?? 0;
      } else {
        val = (json['revenue'] as num).toDouble();
      }
    }

    return UnitRevenueModel(name: json['name'] ?? 'Khác', revenue: val);
  }
}
