class Country {
  final int id;
  final String commonName;

  Country({required this.id, required this.commonName});

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(id: json['Id'], commonName: json['CommonName']);
  }
}
