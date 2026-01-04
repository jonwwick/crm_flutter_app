// check_out_confirm_sheet.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';

class CheckOutConfirmSheet extends StatefulWidget {
  final Customer customer;
  final Function(Position position, double distance) onConfirm;

  const CheckOutConfirmSheet({
    super.key,
    required this.customer,
    required this.onConfirm,
  });

  @override
  State<CheckOutConfirmSheet> createState() => _CheckOutConfirmSheetState();
}

class _CheckOutConfirmSheetState extends State<CheckOutConfirmSheet> {
  GoogleMapController? _mapController;
  Position? _currentPosition; // Vị trí Check-out
  double _distanceOut = 0;
  bool _isLoading = true;
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      // 1. Lấy vị trí thực tế lúc Check-out
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // 2. Lấy tọa độ khách hàng
      double custLat = 0;
      double custLong = 0;

      Address? targetAddress;

      // (Copy logic lấy tọa độ khách từ code cũ của bạn)
      if (widget.customer.addresses.isNotEmpty) {
        // ... Logic tìm address (billing/shipping) ...
        // Ví dụ nhanh:
        try {
          targetAddress = widget.customer.addresses.firstWhere(
            (addr) =>
                addr.type == 'billing' &&
                addr.latitude != null &&
                addr.latitude != 0,
          );
        } catch (_) {
          // B. Tìm Shipping
          try {
            targetAddress = widget.customer.addresses.firstWhere(
              (addr) =>
                  addr.type == 'shipping' &&
                  addr.latitude != null &&
                  addr.latitude != 0,
            );
          } catch (_) {
            // C. Lấy cái đầu tiên
            if (widget.customer.addresses.isNotEmpty) {
              targetAddress = widget.customer.addresses.first;
            }
          }
        }
      }

      if (targetAddress != null) {
        custLat = double.tryParse(targetAddress.latitude.toString()) ?? 0;
        custLong = double.tryParse(targetAddress.longitude.toString()) ?? 0;
      }

      // Code Test nếu null
      if (custLat == 0) {
        custLat = 10.771595;
        custLong = 106.704343;
      }

      // 3. Tính khoảng cách Check-out
      double dist = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        custLat,
        custLong,
      );

      // 4. Update Marker & Zoom
      _markers.clear();
      _markers.add(
        Marker(
          markerId: const MarkerId('me_out'),
          position: LatLng(position.latitude, position.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'Vị trí Check-out'),
        ),
      );

      // Marker Khách
      _markers.add(
        Marker(
          markerId: const MarkerId('customer'),
          position: LatLng(custLat, custLong),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );

      setState(() {
        _currentPosition = position;
        _distanceOut = dist;
        _isLoading = false;
      });

      // Zoom map
      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLng(LatLng(position.latitude, position.longitude)),
        );
      }
    } catch (e) {
      print("Lỗi lấy vị trí Check-out: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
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
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  "Check out",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 40), // Placeholder để căn giữa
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
                        zoom: 15,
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
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Colors.black, fontSize: 16),
                    children: [
                      const TextSpan(text: "Bạn đang cách khách hàng "),
                      TextSpan(
                        text: "${_distanceOut.toStringAsFixed(0)} m",
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Vui lòng thử lại.",
                  style: TextStyle(color: Colors.grey),
                ), // Logic hiển thị text này tùy bạn
                const SizedBox(height: 16),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _getCurrentLocation, // Nút Thử lại
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[300],
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text("Thử lại"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (_currentPosition != null) {
                            widget.onConfirm(_currentPosition!, _distanceOut);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(
                            0xFFFF7043,
                          ), // Màu cam như hình
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text("Check out"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
