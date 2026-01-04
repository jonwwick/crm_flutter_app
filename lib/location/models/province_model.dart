class Province {
  final int id;
  final String name;
  final int countryId;
  Province({required this.id, required this.name, required this.countryId});

  factory Province.fromJson(Map<String, dynamic> json) {
    return Province(
      id: json['Id'],
      name: json['Name'],
      countryId: json['CountryId'],
    );
  }
}
