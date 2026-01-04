abstract class VisitEvent {}

class VisitCheckInEvent extends VisitEvent {
  final int customerId;
  final double latitude;
  final double longitude;
  final int batteryLevel;
  final double distance;
  VisitCheckInEvent({
    required this.customerId,
    required this.latitude,
    required this.longitude,
    required this.batteryLevel,
    required this.distance,
  });
}

class VisitCheckOutEvent extends VisitEvent {
  final int visitId;
  final double latitude;
  final double longitude;
  final String note;
  final bool isShopOpen;
  final List<String> imagePaths;
  final List<Map<String, dynamic>> inventories;
  final String? visitType;

  VisitCheckOutEvent({
    required this.visitId,
    required this.latitude,
    required this.longitude,
    required this.note,
    required this.isShopOpen,
    this.visitType,
    required this.imagePaths,
    required this.inventories,
  });
}

class FetchVisitedList extends VisitEvent {
  final DateTime date;
  final int? userId;
  FetchVisitedList({required this.date, this.userId});
}
