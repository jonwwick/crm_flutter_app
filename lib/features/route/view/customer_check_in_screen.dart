import 'package:battery_plus/battery_plus.dart';
import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_bloc.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_event.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_state.dart';
import 'package:crm_flutter_app/features/route/view/visit_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class CustomerCheckInScreen extends StatefulWidget {
  final Customer customer;
  const CustomerCheckInScreen({super.key, required this.customer});

  @override
  State<CustomerCheckInScreen> createState() => _CustomerCheckInScreenState();
}

class _CustomerCheckInScreenState extends State<CustomerCheckInScreen> {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  Set<Marker> _markers = {};
  double _distanceInMeters = 0;
  bool _isLoading = true;

  double? _custLat;
  double? _custLong;
  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    // 1. Lấy vị trí hiện tại (Nhân viên)
    try {
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print("Lỗi lấy vị trí: $e");
      return;
    }

    String custAddress = 'Chưa có địa chỉ';

    Address? targetAddress;

    if (widget.customer.addresses.isNotEmpty) {
      try {
        targetAddress = widget.customer.addresses.firstWhere(
          (addr) =>
              addr.type == 'billing' &&
              addr.latitude != null &&
              addr.latitude != 0,
        );
      } catch (_) {
        // B. Nếu không có Billing, tìm Shipping có tọa độ
        try {
          targetAddress = widget.customer.addresses.firstWhere(
            (addr) =>
                addr.type == 'shipping' &&
                addr.latitude != null &&
                addr.latitude != 0,
          );
        } catch (_) {
          // C. Nếu không có cái nào có tọa độ, lấy cái đầu tiên để hiện text
          targetAddress = widget.customer.addresses.first;
        }
      }

      if (targetAddress != null) {
        // custLat = targetAddress.latitude; // Model Address đã parse double rồi
        // _custLong = targetAddress.longitude;
        // custAddress = targetAddress.fullAddress ?? '';

        // Nếu model chưa parse double mà là string/dynamic, dùng dòng dưới:
        _custLat = double.tryParse(targetAddress.latitude.toString());
        _custLong = double.tryParse(targetAddress.longitude.toString());
      }

      // --- 🛠️ CODE TEST: NẾU DỮ LIỆU THẬT BỊ NULL/0 THÌ DÙNG MẪU ---
      if (_custLat == null ||
          _custLat == 0 ||
          _custLong == null ||
          _custLong == 0) {
        print(
          "⚠️ Khách hàng chưa có tọa độ. Đang dùng tọa độ mẫu (TP.HCM) để test.",
        );

        // Tọa độ mẫu: Một vị trí gần vị trí hiện tại của bạn (hoặc trung tâm TP)
        // Ví dụ: Bitexco, Q1, HCM
        _custLat = 10.771595;
        _custLong = 106.704343;

        // Hoặc bạn có thể giả lập nó nằm cách bạn 500m để test tính khoảng cách
        if (_currentPosition != null) {
          _custLat = _currentPosition!.latitude + 0.005;
          _custLong = _currentPosition!.longitude + 0.005;
        }
      }
      // -----------------------------------------------------------
    } else {
      // Trường hợp khách chưa có address nào trong list
      print("⚠️ Khách hàng chưa có địa chỉ. Dùng tọa độ mẫu.");
      _custLat = 10.771595;
      _custLong = 106.704343;
    }
    if (!mounted) return;

    // 3. Tạo Markers
    setState(() {
      _isLoading = false;

      if (_currentPosition != null) {
        _markers.add(
          Marker(
            markerId: const MarkerId('me'),
            position: LatLng(
              _currentPosition!.latitude,
              _currentPosition!.longitude,
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue,
            ),
            infoWindow: const InfoWindow(title: 'Vị trí của bạn'),
          ),
        );
      }

      if (_custLat != null && _custLong != null) {
        _markers.add(
          Marker(
            markerId: const MarkerId('customer'),
            position: LatLng(
              _custLat!,
              _custLong!,
            ), // Sử dụng tọa độ (thật hoặc mẫu)
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
            infoWindow: InfoWindow(
              title: widget.customer.name,
              snippet: custAddress,
            ),
          ),
        );

        // 4. Tính khoảng cách
        if (_currentPosition != null) {
          _distanceInMeters = Geolocator.distanceBetween(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
            _custLat!,
            _custLong!,
          );
        }
      }
    });

    // 5. Zoom bản đồ để bao quát cả 2 điểm
    if (_custLat != null &&
        _custLong != null &&
        _mapController != null &&
        _currentPosition != null) {
      // Tạo bounds để zoom vừa khít 2 điểm
      LatLngBounds bounds;
      if (_currentPosition!.latitude > _custLat! &&
          _currentPosition!.longitude > _custLong!) {
        bounds = LatLngBounds(
          southwest: LatLng(_custLat!, _custLong!),
          northeast: LatLng(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
          ),
        );
      } else if (_currentPosition!.longitude > _custLong!) {
        bounds = LatLngBounds(
          southwest: LatLng(_currentPosition!.latitude, _custLong!),
          northeast: LatLng(_custLat!, _currentPosition!.longitude),
        );
      } else if (_currentPosition!.latitude > _custLat!) {
        bounds = LatLngBounds(
          southwest: LatLng(_custLat!, _currentPosition!.longitude),
          northeast: LatLng(_currentPosition!.latitude, _custLong!),
        );
      } else {
        bounds = LatLngBounds(
          southwest: LatLng(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
          ),
          northeast: LatLng(_custLat!, _custLong!),
        );
      }

      // Chờ map render xong chút rồi mới animate
      Future.delayed(const Duration(milliseconds: 500), () {
        _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
      });
    }
  }

  void _onCheckIn() async {
    // 1. Hiển thị loading nhẹ hoặc chặn nút bấm để tránh spam (Optional)
    // Ở đây mình check null đơn giản

    try {
      // 2. Lấy vị trí MỚI NHẤT (Quan trọng: User có thể đã di chuyển sau khi mở app)
      Position currentPos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // 3. Lấy thông tin Pin
      final Battery battery = Battery();
      int batteryLevel = await battery.batteryLevel;

      // 4. Tính toán lại khoảng cách thực tế lúc bấm nút
      double realDistance = 0;
      if (_custLat != null && _custLong != null) {
        realDistance = Geolocator.distanceBetween(
          currentPos.latitude,
          currentPos.longitude,
          _custLat!,
          _custLong!,
        );
      } else {
        // Trường hợp không có tọa độ khách thì lấy tạm khoảng cách cũ hoặc = 0
        realDistance = _distanceInMeters;
      }

      // 5. Gửi sự kiện Check-in lên Server
      if (mounted) {
        context.read<VisitBloc>().add(
          VisitCheckInEvent(
            customerId: widget.customer.id, // ID Khách hàng
            latitude: currentPos.latitude, // Tọa độ thực tế nhân viên
            longitude: currentPos.longitude, // Tọa độ thực tế nhân viên
            batteryLevel: batteryLevel, // Pin
            distance: realDistance, // Khoảng cách tính được
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi khi lấy vị trí: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    Address addressForAddressText = widget.customer.addresses.firstWhere(
      (addr) =>
          addr.type == 'billing' && addr.latitude != null && addr.latitude != 0,
    );
    String addressText = addressForAddressText.fullAddress.toString();

    return BlocListener<VisitBloc, VisitState>(
      listener: (context, state) {
        if (state is VisitLoading) {
          // Hiện loading
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is VisitCheckInSuccess) {
          // 1. Tắt dialog Loading
          Navigator.of(context).pop();
          // 4. Chuyển sang màn hình VisitScreen với visitId THẬT từ server
          Navigator.of(context).pop(state.visitId);
        } else if (state is VisitFailure) {
          Navigator.of(context).pop(); // Tắt loading
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: ${state.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Container(
        height: MediaQuery.of(context).size.height * 0.7, // Chiều cao sheet
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Check in",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Map
            Expanded(
              child:
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(
                            _currentPosition?.latitude ?? 10.7,
                            _currentPosition?.longitude ?? 106.6,
                          ),
                          zoom: 14,
                        ),
                        markers: _markers,
                        myLocationEnabled: true,
                        onMapCreated: (ctrl) => _mapController = ctrl,
                      ),
            ),

            // Footer Info
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.blue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          addressText,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Khoảng cách đến khách hàng: ${_distanceInMeters.toStringAsFixed(0)} m",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _onCheckIn,
                      icon: const Icon(Icons.location_on),
                      label: const Text("Checkin"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
