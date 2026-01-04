// features/route/model/visit_model.dart (hoặc file chứa Visit của bạn)
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart'; // Để format ngày giờ

class Visit extends Equatable {
  final int id;
  final int? userId;
  final int? customerId;
  final String? customerName; // <--- THÊM: Tên khách hàng để hiển thị
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String? status;
  final double? latitudeIn;
  final double? longitudeIn;
  final double? latitudeOut;
  final double? longitudeOut;
  final String? note;
  final bool? isShopOpen;
  final List<String>? images;
  final DateTime? createdAt;
  final int? batteryLevel; // Thêm pin (nếu backend có lưu)
  final double? distance; // Khoảng cách (nếu backend có lưu)
  const Visit({
    required this.id,
    this.userId,
    this.customerId,
    this.customerName,
    this.checkInTime,
    this.checkOutTime,
    this.status,
    this.latitudeIn,
    this.longitudeIn,
    this.latitudeOut,
    this.longitudeOut,
    this.note,
    this.isShopOpen,
    this.images,
    this.createdAt,
    this.batteryLevel,
    this.distance,
  });

  // Getter tính thời gian ghé thăm (VD: "5 phút")
  String get durationText {
    if (checkInTime == null || checkOutTime == null) return "--";
    final diff = checkOutTime!.difference(checkInTime!);
    if (diff.inMinutes < 1) return "${diff.inSeconds} giây";
    return "${diff.inMinutes} phút";
  }

  // Getter hiển thị giờ (VD: 08:30 - 08:35)
  String get timeRangeText {
    final fmt = DateFormat('HH:mm');
    final start = checkInTime != null ? fmt.format(checkInTime!) : '--:--';
    final end = checkOutTime != null ? fmt.format(checkOutTime!) : '--:--';
    return "$start - $end";
  }

  // Giả lập logic tính khoảng cách (nếu backend không trả về sẵn)
  String get distanceText {
    // Nếu bạn muốn tính chính xác, cần dùng Geolocator.distanceBetween
    // Ở đây tạm thời trả về mock hoặc logic đơn giản
    return "0m";
  }

  // Giả lập logic đúng tuyến (thực tế cần so sánh tọa độ CheckIn với Customer Address)
  bool get isRightRoute => true;

  factory Visit.fromJson(Map<String, dynamic> json) {
    List<String> parsedImages = [];
    if (json['images'] != null) {
      if (json['images'] is List) {
        parsedImages = List<String>.from(json['images']);
      }
    }

    // Xử lý lấy tên khách hàng từ nested object (nếu backend có include)
    String? custName;
    if (json['customer'] != null && json['customer'] is Map) {
      custName = json['customer']['name'];
    }

    return Visit(
      id: json['id'],
      userId: json['userId'],
      customerId: json['customerId'],
      customerName: custName ?? 'Khách hàng #${json['customerId']}', // Fallback
      checkInTime:
          json['checkInTime'] != null
              ? DateTime.tryParse(json['checkInTime'])
              : null,
      checkOutTime:
          json['checkOutTime'] != null
              ? DateTime.tryParse(json['checkOutTime'])
              : null,
      status: json['status'],
      latitudeIn: double.tryParse(json['latitudeIn'].toString()),
      longitudeIn: double.tryParse(json['longitudeIn'].toString()),
      latitudeOut: double.tryParse(json['latitudeOut'].toString()),
      longitudeOut: double.tryParse(json['longitudeOut'].toString()),
      note: json['note'],
      isShopOpen: json['isShopOpen'] == true || json['isShopOpen'] == 'true',
      images: parsedImages,
      createdAt:
          json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt'])
              : null,
      batteryLevel: json['batteryLevel'],
      distance: double.tryParse(json['distance'].toString()),
    );
  }
  String get durationString {
    if (checkInTime == null || checkOutTime == null) return "--";
    final diff = checkOutTime!.difference(checkInTime!);
    if (diff.inMinutes < 60) {
      return "${diff.inMinutes} phút";
    } else {
      return "${diff.inHours} giờ ${diff.inMinutes % 60} phút";
    }
  }

  @override
  List<Object?> get props => [id, userId, customerId, checkInTime, status];
}
