class CallModel {
  DateTime startTime;
  DateTime endTime;

  // Constructor
  CallModel({required this.startTime, required this.endTime});

  // --- THÊM DÒNG NÀY ---
  // Tự động tính hiệu số giữa End và Start
  Duration get duration => endTime.difference(startTime);
}
