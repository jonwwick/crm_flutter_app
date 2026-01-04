class Industry {
  final int id;
  final int sectorId;
  final String name;

  Industry({required this.id, required this.sectorId, required this.name});

  factory Industry.fromJson(Map<String, dynamic> json) {
    return Industry(
      id: json['id'],
      sectorId: json['sectorId'],
      name: json['name'],
    );
  }
}
