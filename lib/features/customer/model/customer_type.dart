class CustomerType {
  final int id;
  final String name;
  final String? code;

  const CustomerType({required this.id, required this.name, this.code});

  // Cần thiết để so sánh các đối tượng trong List
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerType &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
