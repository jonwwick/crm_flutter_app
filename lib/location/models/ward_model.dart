class Ward {
  final int id;
  final String name;
  final String type;
  final int provinceId;
  Ward({
    required this.id,
    required this.name,
    required this.type,
    required this.provinceId,
  });

  factory Ward.fromJson(Map<String, dynamic> json) {
    return Ward(
      id: json['Id'],
      name: json['Name'],
      type: json['Type'],
      provinceId: json['ProvinceId'],
    );
  }
}
