import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// Callback trả về dữ liệu vị trí mới
typedef OnLocationUpdated = void Function(Map<String, dynamic> newLocationData);

class CommonUpdateLocationSheet extends StatefulWidget {
  final String? currentAddress; // Địa chỉ hiện tại để hiển thị
  final OnLocationUpdated onUpdate; // Hàm xử lý khi bấm nút Cập nhật
  final bool
  isAddressUpdateRequired; // Có cho phép update full address text không?

  const CommonUpdateLocationSheet({
    super.key,
    this.currentAddress,
    required this.onUpdate,
    this.isAddressUpdateRequired = true,
  });

  @override
  State<CommonUpdateLocationSheet> createState() =>
      _CommonUpdateLocationSheetState();
}

class _CommonUpdateLocationSheetState extends State<CommonUpdateLocationSheet> {
  bool _isLoading = true;
  String _newAddressText = 'Đang lấy vị trí...';
  Placemark? _currentPlacemark;
  Position? _currentPosition;
  String? _errorMsg;
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    try {
      // 1. Kiểm tra dịch vụ vị trí (GPS) có được bật không
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Nếu chưa bật, thử yêu cầu bật hoặc báo lỗi
        // Lưu ý: Một số thiết bị không cho phép app tự bật GPS
        setState(() {
          _isLoading = false;
          _errorMsg =
              'Dịch vụ vị trí (GPS) chưa được bật. Vui lòng bật GPS và thử lại.';
        });
        return;
      }

      // 2. Kiểm tra quyền truy cập vị trí
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _isLoading = false;
            _errorMsg = 'Quyền truy cập vị trí bị từ chối.';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Quyền bị từ chối vĩnh viễn, không thể xin lại được từ trong app
        setState(() {
          _isLoading = false;
          _errorMsg =
              'Quyền vị trí bị từ chối vĩnh viễn. Vui lòng cấp quyền trong Cài đặt.';
        });
        return;
      }

      // 3. Lấy vị trí hiện tại
      // Dùng LocationAccuracy.high để có độ chính xác tốt nhất cho bản đồ
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // 4. Lấy địa chỉ từ tọa độ (Reverse Geocoding)
      // LocaleIdentifier: 'vi_VN' để lấy địa chỉ tiếng Việt (nếu hỗ trợ)
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        _currentPosition = position;

        // Tạo Marker tại vị trí hiện tại
        _markers = {
          Marker(
            markerId: const MarkerId('current_location'),
            position: LatLng(position.latitude, position.longitude),
            infoWindow: const InfoWindow(title: 'Vị trí của bạn'),
          ),
        };

        // Xử lý text địa chỉ
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          _currentPlacemark = place;

          // Ghép chuỗi địa chỉ từ các thành phần chi tiết
          // street: Số nhà/Tên đường
          // subLocality: Phường/Xã (thường dùng ở VN)
          // subAdministrativeArea: Quận/Huyện
          // administrativeArea: Tỉnh/Thành phố
          // country: Quốc gia
          List<String> parts = [
            place.street ?? '',
            place.subLocality ?? '',
            place.subAdministrativeArea ?? '',
            place.administrativeArea ?? '',
            place.country ?? '',
          ];

          // Lọc bỏ các chuỗi rỗng và ghép lại bằng dấu phẩy
          _newAddressText = parts.where((s) => s.trim().isNotEmpty).join(', ');
        } else {
          _newAddressText = "Không tìm thấy địa chỉ cụ thể";
        }

        _isLoading = false;
      });

      // 5. Di chuyển Camera bản đồ đến vị trí vừa lấy được
      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(position.latitude, position.longitude),
            15, // Mức zoom (15 là mức phố, nhìn rõ đường)
          ),
        );
      }
    } catch (e) {
      print("Lỗi lấy vị trí: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMsg = 'Đã xảy ra lỗi khi lấy vị trí: $e';
        });
      }
    }
  }

  void _handleUpdate(bool updateFullText) {
    if (_currentPosition == null) return;

    final Map<String, dynamic> data = {
      'latitude': _currentPosition!.latitude,
      'longitude': _currentPosition!.longitude,
    };

    // Nếu cập nhật cả Text địa chỉ
    if (updateFullText && _currentPlacemark != null) {
      data['street'] = _currentPlacemark!.street;
      data['ward'] =
          _currentPlacemark!.subLocality; // Hoặc field khác tùy logic
      data['district'] = _currentPlacemark!.subAdministrativeArea;
      data['province'] = _currentPlacemark!.administrativeArea;
      data['country'] = _currentPlacemark!.country;
      data['full_address'] = _newAddressText;
    }

    print('🗺️ [CommonUpdateLocationSheet] Data trả về:');
    print(data);
    print('📍 updateFullText: $updateFullText');

    // Gọi callback trả về cho màn hình cha
    widget.onUpdate(data);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          // Header & Map giả
          Stack(
            children: [
              SizedBox(
                height: 250,
                width: double.infinity,
                child:
                    _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: LatLng(
                              _currentPosition?.latitude ?? 10.762622,
                              _currentPosition?.longitude ?? 106.660172,
                            ), // Mặc định HCM nếu chưa có vị trí
                            zoom: 15,
                          ),
                          markers: _markers,
                          myLocationEnabled: true,
                          myLocationButtonEnabled: true,
                          gestureRecognizers:
                              <Factory<OneSequenceGestureRecognizer>>{
                                Factory<OneSequenceGestureRecognizer>(
                                  () => EagerGestureRecognizer(),
                                ),
                              },
                          onMapCreated: (controller) {
                            _mapController = controller;
                            if (_currentPosition != null) {
                              // Nếu đã có vị trí thì move ngay
                              controller.moveCamera(
                                CameraUpdate.newLatLng(
                                  LatLng(
                                    _currentPosition!.latitude,
                                    _currentPosition!.longitude,
                                  ),
                                ),
                              );
                            }
                          },
                        ),
              ),
              Positioned(
                top: 16,
                left: 16,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
              const Positioned(
                top: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'Cập nhật vị trí',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Địa chỉ',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 16),

                  // Vị trí cũ
                  if (widget.currentAddress != null) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on, color: Colors.red),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Vị trí cũ',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              Text(widget.currentAddress!),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32),
                  ],

                  // Vị trí mới
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.my_location, color: Colors.blue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Vị trí mới',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              _newAddressText,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Buttons
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        _isLoading || _currentPosition == null
                            ? null
                            : () => _handleUpdate(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[50],
                      foregroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Cập nhật kèm địa chỉ'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
