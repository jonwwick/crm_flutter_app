class Address {
  final int? id;
  final int? addressableId;
  final String? addressableType; // 'lead' or 'customer'
  final String? type; // 'primary', 'billing', 'shipping'
  final String? country;
  final String? province;
  final String? ward;
  final String? street;
  final String? postalCode;
  final String? fullAddress;
  final double? latitude; // <-- Thêm dòng này
  final double? longitude;
  Address({
    this.id,
    this.addressableId,
    this.addressableType,
    this.type,
    this.country,
    this.province,
    this.ward, // hoặc district
    this.street,
    this.postalCode,
    this.fullAddress,
    this.latitude, // <-- Thêm dòng này
    this.longitude,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'],
      addressableId: json['addressableId'],
      addressableType: json['addressableType'],
      type: json['type'],
      country: json['country']?.toString() ?? '',
      province: json['province']?.toString() ?? '',
      ward: json['ward']?.toString() ?? '',
      street: json['street']?.toString() ?? '',
      postalCode: json['postalCode']?.toString() ?? '',
      fullAddress: json['full_address']?.toString() ?? '',
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
    );
  }

  // Helper để lấy địa chỉ dạng text dễ đọc
  String get formattedAddress {
    List<String?> parts = [
      street,
      ward,
      province,
      country,
    ]; // Sắp xếp theo ý bạn
    parts.removeWhere((part) => part == null || part.isEmpty);
    return parts.join(', ');
  }
}
