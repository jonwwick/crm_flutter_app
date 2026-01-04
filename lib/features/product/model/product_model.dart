import 'package:crm_flutter_app/auth/model/user_model.dart';
import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String? productCode;
  final String name;
  final String? productType;
  final String? nature;
  final String? unit;
  final String? salesDescription;
  final String? origin;
  final String? defaultWarehouse;
  final String? brand;

  // Giá
  final double? salesPrice;
  final double? salesPrice1;
  final double? salesPrice2;
  final double? fixedSalesPrice;
  final double? purchasePrice;
  final bool? isSalesPriceAfterTax;
  final String? vatTax; // API trả "10%" — giữ string để tránh mất thông tin
  final bool? defaultRecordBeforeTax;
  final double? costPrice;

  // Bảo hành
  final int? warrantyPeriod;
  final String? warrantyUnit;
  final String? warrantyContent;

  final User? creator;
  final String? description;
  final bool? isShared;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  final int? quantity;
  final double? unitPrice; // Đơn giá lúc bán
  final double? discount;
  final int? junctionId;
  final int? stockQuantity;
  final double? discountRate;
  final String? taxRate;
  final double? taxAmount;
  final double? totalAmount;

  const Product({
    required this.id,
    this.productCode,
    required this.name,
    this.productType,
    this.nature,
    this.unit,
    this.salesDescription,
    this.origin,
    this.defaultWarehouse,
    this.brand,
    this.salesPrice,
    this.salesPrice1,
    this.salesPrice2,
    this.fixedSalesPrice,
    this.purchasePrice,
    this.isSalesPriceAfterTax,
    this.vatTax,
    this.defaultRecordBeforeTax,
    this.costPrice,
    this.warrantyPeriod,
    this.warrantyUnit,
    this.warrantyContent,
    this.description,
    this.isShared,
    this.creator,
    this.createdAt,
    this.updatedAt,
    this.quantity,
    this.unitPrice,
    this.discount,
    this.junctionId,
    this.stockQuantity,
    this.discountRate,
    this.taxRate,
    this.taxAmount,
    this.totalAmount,
  });

  @override
  List<Object?> get props => [
    id,
    productCode,
    name,
    productType,
    nature,
    unit,
    salesPrice,
    purchasePrice,
    costPrice,
    isShared,
    salesPrice,
    quantity,
    unitPrice,
    junctionId,
    stockQuantity,
    discountRate,
    taxRate,
    taxAmount,
    totalAmount,
  ];

  /// Helpers
  static double? _parseDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) {
      // some APIs give "25000000.00" string
      return double.tryParse(v.replaceAll(',', ''));
    }
    return null;
  }

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    if (v is double) return v.toInt();
    return null;
  }

  static bool? _parseBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    if (v is int) return v != 0;
    if (v is String) {
      final s = v.toLowerCase();
      if (s == 'true' || s == '1') return true;
      if (s == 'false' || s == '0') return false;
    }
    return null;
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v);
    return null;
  }

  /// Factory từ JSON
  factory Product.fromJson(Map<String, dynamic> json) {
    int? jId;
    int? junctionId;
    int? qty;
    double? price;
    double? disc;
    double? discRate;
    String? tax;
    double? taxAmt;
    double? totalAmt;

    if (json['OpportunityProduct'] != null) {
      final pivot = json['OpportunityProduct'];
      junctionId = _parseInt(pivot['id']);
      qty = _parseInt(pivot['quantity']);
      price = _parseDouble(pivot['unitPrice']);
      disc = _parseDouble(pivot['discount']);
      discRate = _parseDouble(pivot['discountRate']);
      tax = pivot['taxRate'] as String?;
      taxAmt = _parseDouble(pivot['taxAmount']);
      totalAmt = _parseDouble(pivot['totalAmount']);
    }
    // 2. Kiểm tra nếu là dữ liệu từ Đơn hàng (Order) - THÊM MỚI
    else if (json['OrderProduct'] != null) {
      final pivot = json['OrderProduct'];
      junctionId = _parseInt(pivot['id']);
      qty = _parseInt(pivot['quantity']);
      price = _parseDouble(pivot['unitPrice']);
      disc = _parseDouble(pivot['discount']);
      discRate = _parseDouble(pivot['discountRate']);
      tax = pivot['taxRate'] as String?;
      taxAmt = _parseDouble(pivot['taxAmount']);
      totalAmt = _parseDouble(pivot['totalAmount']);
    }
    return Product(
      id:
          json['id'] is int
              ? json['id'] as int
              : int.parse(json['id'].toString()),
      productCode: json['productCode'] as String?,
      name: json['name'] as String? ?? '',
      productType: json['productType'] as String?,
      nature: json['nature'] as String?,
      unit: json['unit'] as String?,
      salesDescription: json['salesDescription'] as String?,
      origin: json['origin'] as String?,
      defaultWarehouse: json['defaultWarehouse'] as String?,
      brand: json['brand'] as String?,
      salesPrice: _parseDouble(json['salesPrice']),
      salesPrice1: _parseDouble(json['salesPrice1']),
      salesPrice2: _parseDouble(json['salesPrice2']),
      fixedSalesPrice: _parseDouble(json['fixedSalesPrice']),
      purchasePrice: _parseDouble(json['purchasePrice']),
      isSalesPriceAfterTax: _parseBool(json['isSalesPriceAfterTax']),
      vatTax: json['vatTax'] as String?,
      defaultRecordBeforeTax: _parseBool(json['defaultRecordBeforeTax']),
      costPrice: _parseDouble(json['costPrice']),
      warrantyPeriod: _parseInt(json['warrantyPeriod']),
      warrantyUnit: json['warrantyUnit'] as String?,
      warrantyContent: json['warrantyContent'] as String?,
      description: json['description'] as String?,
      isShared: _parseBool(json['isShared']),
      creator: json['creator'] != null ? User.fromJson(json['creator']) : null,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      quantity: qty,
      unitPrice: price,
      discount: disc,
      junctionId: junctionId,
      discountRate: discRate,
      taxRate: tax,
      taxAmount: taxAmt,
      totalAmount: totalAmt,
      stockQuantity: json['stockQuantity'] as int?,
    );
  }

  /// Chuyển về JSON (thường dùng khi gửi lên API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productCode': productCode,
      'name': name,
      'productType': productType,
      'nature': nature,
      'unit': unit,
      'salesDescription': salesDescription,
      'origin': origin,
      'defaultWarehouse': defaultWarehouse,
      'brand': brand,
      'salesPrice': salesPrice?.toStringAsFixed(2),
      'salesPrice1': salesPrice1?.toStringAsFixed(2),
      'salesPrice2': salesPrice2?.toStringAsFixed(2),
      'fixedSalesPrice': fixedSalesPrice?.toStringAsFixed(2),
      'purchasePrice': purchasePrice?.toStringAsFixed(2),
      'isSalesPriceAfterTax': isSalesPriceAfterTax,
      'vatTax': vatTax,
      'defaultRecordBeforeTax': defaultRecordBeforeTax,
      'costPrice': costPrice?.toStringAsFixed(2),
      'warrantyPeriod': warrantyPeriod,
      'warrantyUnit': warrantyUnit,
      'warrantyContent': warrantyContent,
      'description': description,
      'isShared': isShared,

      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  Product copyWith({
    int? id,
    String? productCode,
    String? name,
    String? productType,
    String? nature,
    String? unit,
    String? salesDescription,
    String? origin,
    String? defaultWarehouse,
    String? brand,
    double? salesPrice,
    double? salesPrice1,
    double? salesPrice2,
    double? fixedSalesPrice,
    double? purchasePrice,
    bool? isSalesPriceAfterTax,
    String? vatTax,
    bool? defaultRecordBeforeTax,
    double? costPrice,
    int? warrantyPeriod,
    String? warrantyUnit,
    String? warrantyContent,
    String? description,
    bool? isShared,
    int? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? quantity,
  }) {
    return Product(
      id: id ?? this.id,
      productCode: productCode ?? this.productCode,
      name: name ?? this.name,
      productType: productType ?? this.productType,
      nature: nature ?? this.nature,
      unit: unit ?? this.unit,
      salesDescription: salesDescription ?? this.salesDescription,
      origin: origin ?? this.origin,
      defaultWarehouse: defaultWarehouse ?? this.defaultWarehouse,
      brand: brand ?? this.brand,
      salesPrice: salesPrice ?? this.salesPrice,
      salesPrice1: salesPrice1 ?? this.salesPrice1,
      salesPrice2: salesPrice2 ?? this.salesPrice2,
      fixedSalesPrice: fixedSalesPrice ?? this.fixedSalesPrice,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      isSalesPriceAfterTax: isSalesPriceAfterTax ?? this.isSalesPriceAfterTax,
      vatTax: vatTax ?? this.vatTax,
      defaultRecordBeforeTax:
          defaultRecordBeforeTax ?? this.defaultRecordBeforeTax,
      costPrice: costPrice ?? this.costPrice,
      warrantyPeriod: warrantyPeriod ?? this.warrantyPeriod,
      warrantyUnit: warrantyUnit ?? this.warrantyUnit,
      warrantyContent: warrantyContent ?? this.warrantyContent,
      description: description ?? this.description,
      isShared: isShared ?? this.isShared,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      quantity: quantity ?? this.quantity,
    );
  }
}
