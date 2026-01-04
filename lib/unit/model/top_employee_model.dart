class TopEmployeeModel {
  final int rank;
  final String name;
  final String unitName;
  final String? avatar;
  final double totalSales;

  TopEmployeeModel({
    required this.rank,
    required this.name,
    required this.unitName,
    this.avatar,
    required this.totalSales,
  });

  factory TopEmployeeModel.fromJson(Map<String, dynamic> json) {
    // Xử lý an toàn cho totalSales (chấp nhận cả String lẫn Number)
    double sales = 0;
    if (json['totalSales'] != null) {
      if (json['totalSales'] is String) {
        sales = double.tryParse(json['totalSales']) ?? 0;
      } else if (json['totalSales'] is num) {
        sales = (json['totalSales'] as num).toDouble();
      }
    }

    return TopEmployeeModel(
      rank: json['rank'] ?? 0,
      name: json['name'] ?? 'Không tên',
      unitName: json['unitName'] ?? 'Chưa phân phòng', // Handle null unitName
      avatar: json['avatar'], // Cho phép null
      totalSales: sales,
    );
  }
}
