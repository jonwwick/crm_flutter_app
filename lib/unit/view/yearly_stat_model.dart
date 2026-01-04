class YearlyStatModel {
  final int month;
  final double target;
  final double actual;

  YearlyStatModel({
    required this.month,
    required this.target,
    required this.actual,
  });

  factory YearlyStatModel.fromJson(Map<String, dynamic> json) {
    return YearlyStatModel(
      month: json['month'],
      target: (json['target'] ?? 0).toDouble(),
      actual: (json['actual'] ?? 0).toDouble(),
    );
  }
}
