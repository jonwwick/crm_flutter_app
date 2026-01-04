import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:crm_flutter_app/features/monitoring/model/monitoring_user.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_bloc.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_event.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_state.dart';
import 'package:crm_flutter_app/features/route/model/visit_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

class EmployeeRouteMapScreen extends StatefulWidget {
  final MonitoringUser employee;
  final List<Visit> visits;
  final DateTime date;

  const EmployeeRouteMapScreen({
    super.key,
    required this.employee,
    required this.visits,
    required this.date,
  });

  @override
  State<EmployeeRouteMapScreen> createState() => _EmployeeRouteMapScreenState();
}

class _EmployeeRouteMapScreenState extends State<EmployeeRouteMapScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  late PageController _pageController;

  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  List<Visit> _validVisits = [];
  int _selectedIndex = 0;

  late DateTime _currentDate;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.9);
    _currentDate = widget.date; // Khởi tạo bằng ngày truyền vào
    _processAndLoadMap(widget.visits);
    // 1. Lọc các visit có tọa độ hợp lệ
    _validVisits =
        widget.visits
            .where(
              (v) =>
                  v.latitudeIn != null &&
                  v.longitudeIn != null &&
                  v.latitudeIn != 0,
            )
            .toList();

    // Đảo ngược danh sách nếu muốn hiển thị theo thứ tự thời gian tăng dần (CheckIn sớm nhất là số 1)
    // Giả sử API trả về mới nhất trước, nên cần reverse để vẽ lộ trình từ sáng -> chiều
    _validVisits = _validVisits.reversed.toList();

    _loadMapData();
  }

  void _processAndLoadMap(List<Visit> rawVisits) {
    // 1. Lọc và Đảo ngược (Mới -> Cũ => Sáng -> Chiều)
    var filtered =
        rawVisits
            .where(
              (v) =>
                  v.latitudeIn != null &&
                  v.longitudeIn != null &&
                  v.latitudeIn != 0,
            )
            .toList();

    // Sort lại theo thời gian CheckIn tăng dần (Sáng -> Chiều)
    filtered.sort((a, b) {
      if (a.checkInTime == null || b.checkInTime == null) return 0;
      return a.checkInTime!.compareTo(b.checkInTime!);
    });

    setState(() {
      _validVisits = filtered;
      _selectedIndex = 0; // Reset về điểm đầu tiên
    });

    // 2. Vẽ Marker và Line
    _generateMapItems();

    // 3. Reset PageView về đầu
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
  }

  Future<void> _generateMapItems() async {
    Set<Marker> markers = {};
    List<LatLng> polylineCoordinates = [];

    for (int i = 0; i < _validVisits.length; i++) {
      final visit = _validVisits[i];
      final LatLng position = LatLng(visit.latitudeIn!, visit.longitudeIn!);

      final BitmapDescriptor icon = await _createCustomMarkerBitmap(i + 1);

      markers.add(
        Marker(
          markerId: MarkerId(visit.id.toString()),
          position: position,
          icon: icon,
          onTap: () {
            _pageController.animateToPage(
              i,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
            setState(() => _selectedIndex = i);
          },
        ),
      );
      polylineCoordinates.add(position);
    }

    Set<Polyline> polylines = {
      Polyline(
        polylineId: const PolylineId("route"),
        color: Colors.blue,
        points: polylineCoordinates,
        width: 4,
      ),
    };

    if (mounted) {
      setState(() {
        _markers = markers;
        _polylines = polylines;
      });

      // Zoom map fit bounds sau khi vẽ xong
      final GoogleMapController? controller = await _controller.future;
      if (controller != null) {
        _zoomToFitRoute(controller);
      }
    }
  }

  // Hàm chọn ngày mới
  void _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _currentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _currentDate) {
      setState(() {
        _currentDate = picked;
        // Xóa map tạm thời hoặc hiện loading nếu muốn
      });

      // GỌI BLOC ĐỂ LẤY DỮ LIỆU MỚI
      context.read<VisitBloc>().add(
        FetchVisitedList(date: picked, userId: widget.employee.id),
      );
    }
  }

  Future<void> _loadMapData() async {
    Set<Marker> markers = {};
    List<LatLng> polylineCoordinates = [];

    for (int i = 0; i < _validVisits.length; i++) {
      final visit = _validVisits[i];
      final LatLng position = LatLng(visit.latitudeIn!, visit.longitudeIn!);

      // Tạo icon marker có số (1, 2, 3...)
      final BitmapDescriptor icon = await _createCustomMarkerBitmap(i + 1);

      markers.add(
        Marker(
          markerId: MarkerId(visit.id.toString()),
          position: position,
          icon: icon,
          // Khi bấm vào marker thì scroll PageView đến item đó
          onTap: () {
            _pageController.animateToPage(
              i,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
            setState(() => _selectedIndex = i);
          },
        ),
      );

      polylineCoordinates.add(position);
    }

    // Tạo đường nối
    Set<Polyline> polylines = {
      Polyline(
        polylineId: const PolylineId("route"),
        color: Colors.blue,
        points: polylineCoordinates,
        width: 4,
      ),
    };

    if (mounted) {
      setState(() {
        _markers = markers;
        _polylines = polylines;
      });
    }
  }

  // Hàm vẽ Marker hình tròn đỏ có số ở giữa
  Future<BitmapDescriptor> _createCustomMarkerBitmap(int number) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Paint paint = Paint()..color = const Color(0xFFD32F2F); // Màu đỏ đậm
    final double size = 80; // Kích thước marker

    // Vẽ hình tròn đỏ (Pin)
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2, paint);

    // Vẽ viền trắng
    final Paint borderPaint =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4;
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2 - 2, borderPaint);

    // Vẽ số
    TextPainter textPainter = TextPainter(textDirection: ui.TextDirection.ltr);
    textPainter.text = TextSpan(
      text: number.toString(),
      style: TextStyle(
        fontSize: size / 2,
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset((size - textPainter.width) / 2, (size - textPainter.height) / 2),
    );

    final ui.Image img = await pictureRecorder.endRecording().toImage(
      size.toInt(),
      size.toInt(),
    );
    final ByteData? byteData = await img.toByteData(
      format: ui.ImageByteFormat.png,
    );
    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  void _onPageChanged(int index) async {
    setState(() => _selectedIndex = index);
    final visit = _validVisits[index];
    final GoogleMapController controller = await _controller.future;

    // Di chuyển camera tới điểm được chọn
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(visit.latitudeIn!, visit.longitudeIn!),
          zoom: 15,
        ),
      ),
    );
    // Có thể highlight marker tại đây nếu muốn (đổi màu marker)
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VisitBloc, VisitState>(
      listener: (context, state) {
        if (state is VisitedListLoaded) {
          // KHI CÓ DATA MỚI -> VẼ LẠI MAP
          _processAndLoadMap(state.visits);

          if (state.visits.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Không có lộ trình trong ngày này")),
            );
          }
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            // 1. Google Map Fullscreen
            GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(10.762622, 106.660172), // Default HCM
                zoom: 10,
              ),
              markers: _markers,
              polylines: _polylines,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              onMapCreated: (GoogleMapController controller) {
                _controller.complete(controller);
                // Zoom fit tất cả điểm khi map load xong
                if (_validVisits.isNotEmpty) {
                  Future.delayed(const Duration(milliseconds: 500), () {
                    _zoomToFitRoute(controller);
                  });
                }
              },
            ),

            // 2. Custom Top Bar (Giống hình)
            Positioned(
              top: 50,
              left: 16,
              right: 16,
              child: Column(
                children: [
                  // Thanh Search giả lập
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.grey,
                          child: Icon(
                            Icons.person,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.employee.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.search,
                          size: 24,
                          color: Colors.black54,
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Hàng Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildChip(
                          "Đã ghé thăm (${widget.visits.length})",
                          isSelected: true,
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _pickDate, // Bắt sự kiện chọn ngày
                          child: _buildChip(
                            DateFormat('dd/MM/yyyy').format(_currentDate),
                            showIcon: true, // Icon mũi tên xuống
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Thêm chip "Vị trí" checkbox nếu cần
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 3. Bottom List (PageView)
            if (_validVisits.isNotEmpty)
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                height: 160, // Chiều cao card
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _validVisits.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final visit = _validVisits[index];
                    final isSelected = index == _selectedIndex;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical:
                            isSelected
                                ? 0
                                : 10, // Hiệu ứng scale nhẹ cho item chọn
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                        border:
                            isSelected
                                ? Border.all(color: Colors.blue, width: 2)
                                : null,
                      ),
                      child: _buildVisitCard(visit, index + 1),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Hàm zoom map để thấy hết các marker
  void _zoomToFitRoute(GoogleMapController controller) {
    if (_validVisits.isEmpty) return;

    double minLat = _validVisits.first.latitudeIn!;
    double maxLat = _validVisits.first.latitudeIn!;
    double minLong = _validVisits.first.longitudeIn!;
    double maxLong = _validVisits.first.longitudeIn!;

    for (var visit in _validVisits) {
      if (visit.latitudeIn! < minLat) minLat = visit.latitudeIn!;
      if (visit.latitudeIn! > maxLat) maxLat = visit.latitudeIn!;
      if (visit.longitudeIn! < minLong) minLong = visit.longitudeIn!;
      if (visit.longitudeIn! > maxLong) maxLong = visit.longitudeIn!;
    }

    controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLong),
          northeast: LatLng(maxLat, maxLong),
        ),
        100, // padding
      ),
    );
  }

  Widget _buildChip(
    String label, {
    bool isSelected = false,
    bool showIcon = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? Colors.blue : Colors.grey.shade300,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.blue : Colors.black87,
            ),
          ),
          if (showIcon) ...[
            const SizedBox(width: 4),
            const Icon(Icons.calendar_today, size: 14, color: Colors.blue),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ],
      ),
    );
  }

  Widget _buildVisitCard(Visit visit, int index) {
    final checkIn =
        visit.checkInTime != null
            ? DateFormat('HH:mm').format(visit.checkInTime!)
            : '--';
    final checkOut =
        visit.checkOutTime != null
            ? DateFormat('HH:mm').format(visit.checkOutTime!)
            : '--';

    final bool isRightRoute = visit.isRightRoute ?? false;
    final Color statusColor = isRightRoute ? Colors.green : Colors.red;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Header: Số thứ tự + Tên
          Text(
            "$index. ${visit.customerName}",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // Địa chỉ (Placeholder vì API chưa trả về address, thay bằng logic thực tế của bạn)
          const Text(
            "Hiệp Sơn, Hòn Đất, Kiên Giang, Việt Nam",
            style: TextStyle(color: Colors.black54, fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // Thời gian
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                "$checkIn - $checkOut (${visit.durationString})",
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Info row
          Row(
            children: [
              const Icon(Icons.swap_horiz, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                "Khoảng cách: ${visit.distance != null ? visit.distance!.toInt() : 0} m",
                style: const TextStyle(color: Colors.black87),
              ),

              const Spacer(),

              // Icon tuyến
              Icon(
                isRightRoute ? Icons.check_circle_outline : Icons.alt_route,
                size: 16,
                color: statusColor,
              ),
              const SizedBox(width: 4),

              const SizedBox(width: 12),
              const Icon(Icons.battery_std, size: 16, color: Colors.grey),
              const SizedBox(width: 2),
              Text(
                "${visit.batteryLevel ?? '--'}%",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
