import 'dart:async';
import 'dart:io';
import 'package:battery_plus/battery_plus.dart';
import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_event.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_state.dart';
import 'package:crm_flutter_app/features/opportunity/view/add_opportunity_screen.dart';
import 'package:crm_flutter_app/features/opportunity/view/opportunity_detail_screen.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_event.dart';
import 'package:crm_flutter_app/features/order/bloc/order_state.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:crm_flutter_app/features/order/view/add_order_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_detail_screen.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/view/stock_lookup_screen.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_bloc.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_event.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_state.dart';
import 'package:crm_flutter_app/features/route/repository/visit_repository.dart';
import 'package:crm_flutter_app/features/route/view/check_out_confirm.dart';
import 'package:crm_flutter_app/features/route/view/visit_note_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class VisitScreen extends StatefulWidget {
  final Customer customer;
  final bool
  isRightRoute; // Đúng tuyến hay trái tuyến (tính từ khoảng cách checkin)
  final int visitId;
  const VisitScreen({
    super.key,
    required this.customer,
    this.isRightRoute = true,
    required this.visitId,
  });

  @override
  State<VisitScreen> createState() => _VisitScreenState();
}

class _VisitScreenState extends State<VisitScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool _isLoadingData = false;

  // Biến đếm giờ
  Timer? _timer;
  int _secondsElapsed = 0;
  DateTime _checkInTime = DateTime.now();
  double _savedCheckInDistance = 0;
  int _savedCheckInBattery = 0;
  // Biến UI
  bool _isOpen = true; // Mở cửa
  final List<File> _capturedImages = [];
  final _noteController = TextEditingController();

  int _batteryLevel = 0;
  BatteryState _batteryState = BatteryState.unknown;
  String _distanceText = 'Đang tính...';
  final Battery _battery = Battery();

  bool _isCheckedOut = false;
  DateTime? _checkOutTime;

  String? _selectedVisitType;
  final List<String> _visitTypes = [
    'Chào hàng',
    'Bán hàng',
    'Chăm sóc KH',
    'Giao hàng',
    'Thu hồi công nợ',
    'Khác',
  ];

  List<String> _networkImages = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _getCurrentBattery();
    _checkInTime = DateTime.now();
    _startTimer();
    _checkIfReviewMode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OpportunityBloc>().add(
        FetchOpportunities(customerId: widget.customer.id, isRefreshing: true),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderBloc>().add(
        FetchOrders(customerId: widget.customer.id, isRefreshing: true),
      );
    });
  }

  Future<void> _checkIfReviewMode() async {
    // Nếu visitId hợp lệ, ta thử gọi API lấy chi tiết
    if (widget.visitId > 0) {
      setState(() => _isLoadingData = true);
      try {
        final repo =
            context.read<VisitRepository>(); // Hoặc khởi tạo Repository
        final data = await repo.getVisitDetail(widget.visitId);
        print('📦 [VisitScreen] Raw data from backend:');
        print(data);
        print(
          '🔋 Battery: ${data['batteryLevel']} or ${data['battery_level']}',
        );
        print('📏 Distance: ${data['distance']}');
        if (data['checkInTime'] != null) {
          // Parse string từ server thành DateTime
          final serverTime = DateTime.parse(data['checkInTime']);
          // Chuyển sang giờ địa phương (nếu server trả về UTC)
          _checkInTime = serverTime.toLocal();

          // Cập nhật ngay số giây đã trôi qua để UI không bị 00:00 lúc mới vào
          _secondsElapsed = DateTime.now().difference(_checkInTime).inSeconds;
        }

        var svBattery = data['batteryLevel'] ?? data['battery_level'];
        if (svBattery != null) {
          _savedCheckInBattery = int.tryParse(svBattery.toString()) ?? 0;
          _batteryLevel = _savedCheckInBattery;
        }

        // 2. Lấy Khoảng cách
        var rawDistance = data['distance'];
        if (rawDistance != null) {
          _savedCheckInDistance =
              double.tryParse(rawDistance.toString()) ?? 0.0;

          // Cập nhật text hiển thị khoảng cách ngay lập tức
          if (_savedCheckInDistance < 1000) {
            _distanceText = '${_savedCheckInDistance.toStringAsFixed(0)} m';
          } else {
            _distanceText =
                '${(_savedCheckInDistance / 1000).toStringAsFixed(1)} km';
          }
        }
        // 1. Kiểm tra trạng thái
        if (data['status'] == 'CheckOut') {
          _timer?.cancel();
          setState(() {
            _isCheckedOut = true;
            _isOpen = data['isShopOpen'] ?? true;

            // 2. Điền ghi chú
            _noteController.text = data['note'] ?? '';

            // 3. Điền thời gian (để hiển thị đúng Header)
            if (data['checkInTime'] != null) {
              _checkInTime = DateTime.parse(data['checkInTime']);
            }
            if (data['checkOutTime'] != null) {
              _checkOutTime = DateTime.parse(data['checkOutTime']);
              _timer?.cancel(); // Dừng đếm giờ vì đã xong
            }

            // 4. Điền hàng tồn kho
            if (data['inventories'] != null) {
              _inventoryItems =
                  (data['inventories'] as List)
                      .map((inv) {
                        final product = inv['product'] ?? {};
                        return {
                          'id': inv['productId'],
                          'name':
                              product['name'] ??
                              'Sản phẩm #${inv['productId']}',
                          'code': product['productCode'] ?? '',
                          'quantity': inv['quantity'],
                        };
                      })
                      .toList()
                      .cast<Map<String, dynamic>>();
            }

            if (data['type'] != null) {
              _selectedVisitType = data['type'];
            }

            if (data['images'] != null) {
              _networkImages = List<String>.from(data['images']);
            }

            // 5. Điền ảnh (Nếu có)
            // Lưu ý: data['images'] trả về List<String> URL.
            // Bạn cần sửa logic hiển thị ảnh để hỗ trợ cả File và Network Image.
          });
        } else {
          // Nếu đang live, có thể bạn muốn hiển thị Pin hiện tại của điện thoại thay vì Pin lúc Checkin cũ
          _getCurrentBattery(); // Hàm lấy pin thực tế (xem phần 2)
        }
      } catch (e) {
        print("Lỗi tải chi tiết visit: $e");
      } finally {
        if (mounted) setState(() => _isLoadingData = false);
      }
    }
  }

  Future<void> _getCurrentBattery() async {
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      if (mounted) {
        setState(() {
          _batteryLevel = level;
          _batteryState = state;
        });
      }
    } catch (e) {
      print("Lỗi lấy pin: $e");
    }
  }

  IconData _getBatteryIcon() {
    if (_batteryState == BatteryState.charging)
      return Icons.battery_charging_full;
    if (_batteryState == BatteryState.full) return Icons.battery_full;
    if (_batteryLevel >= 90) return Icons.battery_full;
    if (_batteryLevel >= 60) return Icons.battery_6_bar;
    if (_batteryLevel >= 50) return Icons.battery_5_bar;
    if (_batteryLevel >= 30) return Icons.battery_3_bar;
    if (_batteryLevel >= 10) return Icons.battery_1_bar;
    return Icons.battery_alert; // Pin yếu
  }

  Color _getBatteryColor() {
    if (_batteryState == BatteryState.charging) return Colors.green;
    if (_batteryLevel <= 20) return Colors.red;
    return Colors.grey;
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && !_isCheckedOut) {
        setState(() {
          // ✅ LOGIC MỚI: Tính khoảng cách từ lúc Check-in đến Hiện tại
          final now = DateTime.now();
          _secondsElapsed = now.difference(_checkInTime).inSeconds;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tabController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _capturedImages.add(File(pickedFile.path));
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _capturedImages.removeAt(index);
    });
  }

  void _onCheckOut() async {
    Position pos = await Geolocator.getCurrentPosition();
    // Chuẩn bị data tồn kho gửi lên
    List<Map<String, dynamic>> inventoriesToSend =
        _inventoryItems.map((e) {
          // ✅ SỬA LOGIC: Ưu tiên lấy 'id', nếu null thì lấy 'productId'
          // Vì StockLookup trả về 'productId', còn API xem lại trả về 'id' hoặc 'productId' tùy lúc map
          final id = e['id'] ?? e['productId'];

          return {
            'productId': id,
            'quantity': e['quantity'],
            'note': e['note'] ?? '', // Thêm check null cho note
          };
        }).toList();
    // List ảnh (String path)
    List<String> imagesToSend = _capturedImages.map((e) => e.path).toList();

    // Gọi BLoC
    context.read<VisitBloc>().add(
      VisitCheckOutEvent(
        visitId: widget.visitId,
        latitude: pos.latitude,
        longitude: pos.longitude,
        note: _noteController.text,
        isShopOpen: _isOpen,
        visitType: _selectedVisitType,
        imagePaths: imagesToSend,
        inventories: inventoriesToSend,
      ),
    );
  }

  void _showVisitTypePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder:
          (context) => Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Loại đi tuyến',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Divider(),
                ..._visitTypes.map(
                  (type) => ListTile(
                    title: Text(type),
                    trailing:
                        _selectedVisitType == type
                            ? const Icon(Icons.check, color: Colors.blue)
                            : null,
                    onTap: () {
                      setState(() => _selectedVisitType = type);
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _openNoteScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VisitNoteScreen(initialNote: _noteController.text),
      ),
    );

    if (result != null && result is String) {
      setState(() {
        _noteController.text = result;
      });
    }
  }

  String _getStaticDurationString() {
    if (_checkOutTime == null) return "--:--";

    // Tính khoảng thời gian giữa Check-in và Check-out
    // Lưu ý: Đảm bảo biến _checkInTime của bạn khớp với server trả về
    final duration = _checkOutTime!.difference(_checkInTime);

    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _showFullImage(BuildContext context, ImageProvider imageProvider) {
    showDialog(
      context: context,
      builder:
          (_) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.zero,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Widget cho phép zoom ảnh
                InteractiveViewer(
                  panEnabled: true,
                  minScale: 0.5,
                  maxScale: 4,
                  child: Image(image: imageProvider, fit: BoxFit.contain),
                ),
                // Nút đóng
                Positioned(
                  top: 40,
                  right: 20,
                  child: IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 30,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  // Hàm này được gọi khi bấm nút "Check out" màu cam ở BottomNavigationBar
  void _onCheckOutPressed() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Để map hiển thị cao
      backgroundColor: Colors.transparent,
      enableDrag: false,
      builder:
          (_) => CheckOutConfirmSheet(
            customer: widget.customer,
            onConfirm: (Position positionOut, double distanceOut) {
              // Sau khi người dùng bấm xác nhận trong popup
              Navigator.pop(context); // Đóng popup map

              // Gọi hàm xử lý API Check-out
              _processCheckOutApi(positionOut, distanceOut);
            },
          ),
    );
  }

  // Tách logic gọi API ra hàm riêng
  void _processCheckOutApi(Position pos, double distanceOut) {
    // Chuẩn bị data tồn kho
    List<Map<String, dynamic>> inventoriesToSend =
        _inventoryItems.map((e) {
          final id = e['id'] ?? e['productId'];
          return {
            'productId': id,
            'quantity': e['quantity'],
            'note': e['note'] ?? '',
          };
        }).toList();

    List<String> imagesToSend = _capturedImages.map((e) => e.path).toList();

    // Gọi Bloc -> Repository -> API Update Visit
    context.read<VisitBloc>().add(
      VisitCheckOutEvent(
        visitId: widget.visitId,
        latitude: pos.latitude, // ✅ Vị trí Out vừa lấy từ popup
        longitude: pos.longitude, // ✅ Vị trí Out vừa lấy từ popup
        note: _noteController.text,
        isShopOpen: _isOpen,
        visitType: _selectedVisitType,
        imagePaths: imagesToSend,
        inventories: inventoriesToSend,
        // Có thể gửi thêm distanceOut nếu server cần lưu khoảng cách lúc về
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VisitBloc, VisitState>(
      listener: (context, state) {
        if (state is VisitLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is VisitCheckOutSuccess) {
          Navigator.pop(context); // Tắt loading
          Navigator.of(context).pop(true);

          // Show Success Dialog và thoát
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (ctx) => AlertDialog(
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 60,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Check out thành công!",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx); // Đóng dialog
                          // Có thể pop thêm 1 lần nữa nếu muốn đóng CheckInScreen
                        },
                        child: const Text("Hoàn tất"),
                      ),
                    ],
                  ),
                ),
          );
        } else if (state is VisitFailure) {
          Navigator.pop(context); // Tắt loading
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: ${state.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              color: Colors.black,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Row(
            children: [
              const Text(
                "Đi tuyến",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _isCheckedOut
                      ? _getStaticDurationString() // 1. Xem lại: Hiện tổng thời gian
                      : _formatDuration(_secondsElapsed),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.white,
        body: Column(
          children: [
            // 1. Header Thông tin khách hàng & Checkin info
            _buildHeaderInfo(),
            // 2. Tab Bar
            _buildTabBar(),

            // 3. Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildVisitTab(), // Tab Ghé thăm (Quan trọng nhất)
                  _buildRelatedTab(),
                  _buildGoodsTab(),
                  const Center(child: Text("Tab Trao đổi")),
                ],
              ),
            ),
          ],
        ),

        // Bottom Bar: Nút Check out
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child:
              _isCheckedOut
                  ? _buildCheckedOutButton() // Nút đã checkout (Xám/Trắng)
                  : _buildCheckOutButton(), // Nút Check out (Cam)
        ),
      ),
    );
  }

  Widget _buildCheckOutButton() {
    return ElevatedButton.icon(
      onPressed: _onCheckOutPressed,
      icon: const Icon(Icons.exit_to_app),
      label: const Text("Check out"),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFFF7043), // Màu cam
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // --- WIDGET NÚT ĐÃ CHECKOUT (XÁM/TRẮNG - NHƯ HÌNH) ---
  Widget _buildCheckedOutButton() {
    return ElevatedButton.icon(
      onPressed: null, // Disable nút
      icon: const Icon(Icons.check, color: Colors.grey), // Icon check xám
      label: const Text("Đã checkout", style: TextStyle(color: Colors.grey)),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey[200], // Nền xám nhạt
        disabledBackgroundColor: Colors.grey[200], // Màu khi disable
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0, // Bỏ bóng đổ
      ),
    );
  }

  Widget _buildHeaderInfo() {
    // Tính toán hiển thị thời gian
    String timeText;
    if (!_isCheckedOut) {
      // Chưa checkout: Hiện giờ vào (Đang đếm...)
      timeText = "${DateFormat('HH:mm').format(_checkInTime)} (Chưa check out)";
    } else {
      // Đã checkout: Hiện "Giờ vào - Giờ ra (Tổng phút)"
      final format = DateFormat('HH:mm');
      final duration = _checkOutTime!.difference(_checkInTime).inMinutes;
      timeText =
          "${format.format(_checkInTime)} - ${format.format(_checkOutTime!)} ($duration phút)";
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Ghé thăm - ${widget.customer.name}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.blue),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                timeText,
                style: TextStyle(
                  fontSize: 14,
                  color:
                      _isCheckedOut
                          ? Colors.black87
                          : Colors.orange, // Đổi màu chữ
                  fontWeight:
                      _isCheckedOut ? FontWeight.normal : FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.swap_horiz, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                _distanceText,
                style: TextStyle(fontSize: 14),
              ), // Khoảng cách thực tế
              const SizedBox(width: 16),
              Icon(
                widget.isRightRoute ? Icons.check_circle_outline : Icons.route,
                size: 16,
                color: widget.isRightRoute ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 4),
              Text(
                widget.isRightRoute ? "Đúng tuyến" : "Trái tuyến",
                style: TextStyle(
                  color: widget.isRightRoute ? Colors.green : Colors.red,
                  fontSize: 14,
                ),
              ),

              const Spacer(),
              Icon(_getBatteryIcon(), size: 16, color: _getBatteryColor()),
              Text(
                "$_batteryLevel%",
                style: TextStyle(
                  fontSize: 12,
                  color: _getBatteryColor(),
                  fontWeight: FontWeight.bold,
                ),
              ), // Giả lập pin
            ],
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _inventoryItems = []; // Danh sách hàng kiểm tồn

  // --- TAB TỒN KHO ---
  Widget _buildGoodsTab() {
    if (_isLoadingData) return const Center(child: CircularProgressIndicator());
    // Tính tổng số lượng
    int totalQty = _inventoryItems.fold(
      0,
      (sum, item) => sum + (item['quantity'] as int),
    );

    return Column(
      children: [
        // 1. Header & Nút chọn
        Container(
          padding: const EdgeInsets.all(12),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "THÔNG TIN HÀNG HÓA",
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (!_isCheckedOut)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          // Mở màn hình chọn hàng (StockLookupScreen)
                          // Tương tự như bên Opportunity/Order
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => BlocProvider.value(
                                    value:
                                        context
                                            .read<
                                              ProductBloc
                                            >(), // Cần ProductBloc ở context cha
                                    child: const StockLookupScreen(
                                      isPickerMode: true,
                                    ),
                                  ),
                            ),
                          );

                          if (result != null && result is List) {
                            setState(() {
                              // Thêm hàng vào danh sách kiểm tồn
                              for (var p in result) {
                                // Kiểm tra trùng, cộng dồn...
                                _inventoryItems.add({
                                  'id': p['productId'],
                                  'name': p['name'],
                                  'code': 'HH000...', // Lấy từ product
                                  'quantity': p['quantity'],
                                });
                              }
                            });
                          }
                        },
                        icon: const Icon(Icons.add),
                        label: const Text("Chọn HH"),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.blue),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.check),
                        label: const Text("Chọn từ tồn kho và ĐH"),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.blue),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const Divider(height: 1),

        // 2. Danh sách hàng hóa
        Expanded(
          child:
              _inventoryItems.isEmpty
                  ? const Center(
                    child: Text(
                      "Chưa có hàng hóa",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                  : ListView.separated(
                    itemCount: _inventoryItems.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = _inventoryItems[index];
                      return ListTile(
                        leading: IconButton(
                          icon:
                              _isCheckedOut
                                  ? const Icon(
                                    Icons.circle,
                                    size: 8,
                                    color: Colors.blue,
                                  )
                                  : Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.blue,
                                  ),
                          onPressed: () {
                            setState(() {
                              _inventoryItems.removeAt(index);
                            });
                          },
                        ),
                        title: Text(
                          item['name'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(item['code'] ?? ''),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "${item['quantity']}",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: Colors.grey),
                          ],
                        ),
                      );
                    },
                  ),
        ),

        // 3. Footer Tổng
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade200,
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "TỔNG",
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              const Text("Tổng số lượng tồn", style: TextStyle(fontSize: 16)),
              const SizedBox(width: 16),
              Text(
                "$totalQty",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- TAB LIÊN QUAN ---
  Widget _buildRelatedTab() {
    // Sử dụng ListView để cuộn được
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _buildRelatedItem('TÀI LIỆU ĐÍNH KÈM', () {
          // TODO: Mở màn hình upload file/ảnh
        }),
        _buildRelatedItem('CƠ HỘI', () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (_) => MultiBlocProvider(
                    providers: [
                      // Cung cấp các BLoC cần thiết cho màn hình AddOpportunity
                      BlocProvider.value(
                        value: context.read<OpportunityBloc>(),
                      ),
                      BlocProvider.value(value: context.read<CustomerBloc>()),
                      BlocProvider.value(value: context.read<LocationBloc>()),
                      BlocProvider.value(value: context.read<ContactBloc>()),
                      BlocProvider.value(value: context.read<AuthBloc>()),
                      // (Thêm ProductBloc nếu trong đó có chọn sản phẩm)
                      BlocProvider.value(value: context.read<ProductBloc>()),
                    ],
                    child: AddOpportunityScreen(
                      // ✅ QUAN TRỌNG: Truyền khách hàng để Fill sẵn
                      customer: widget.customer,
                      sourceType: OpportunitySourceType.customer,
                      isFromVisit: true,
                    ),
                  ),
            ),
          );
          if (result == true && mounted) {
            print("🔄 Reloading opportunities list in Visit Screen...");
            context.read<OpportunityBloc>().add(
              FetchOpportunities(
                customerId: widget.customer.id,
                isRefreshing: true,
              ),
            );
          }
        }),
        BlocBuilder<OpportunityBloc, OpportunityState>(
          builder: (context, state) {
            if (state is OpportunityListLoadSuccess) {
              // Gom tất cả cơ hội từ các stage lại thành 1 list phẳng để hiển thị
              final allOpportunities =
                  state.stages.expand((stage) => stage.opportunities).toList();

              if (allOpportunities.isEmpty) {
                return const SizedBox.shrink(); // Ẩn nếu không có
              }

              return Column(
                children:
                    allOpportunities.map((opp) {
                      final currencyFormatter = NumberFormat.currency(
                        locale: 'vi_VN',
                        symbol: 'đ',
                      );
                      final dateStr =
                          opp.expectedCloseDate != null
                              ? DateFormat(
                                'dd/MM/yyyy',
                              ).format(opp.expectedCloseDate!)
                              : '';

                      return Container(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.grey.shade200),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: const CircleAvatar(
                            backgroundColor: Colors.blue,
                            radius: 16,
                            child: Icon(
                              Icons.lightbulb_outline,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          title: Text(
                            opp.opportunityName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                "$dateStr • ${opp.stage ?? 'Mở đầu'}",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          trailing: Text(
                            currencyFormatter.format(opp.amount ?? 0),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          onTap: () async {
                            // Mở chi tiết cơ hội (nếu cần)
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => BlocProvider.value(
                                      value: context.read<OpportunityBloc>(),
                                      child: OpportunityDetailScreen(
                                        opportunity: opp,
                                      ),
                                    ),
                              ),
                            );
                            if (result == true && mounted) {
                              print(
                                "🔄 Reloading opportunities list in Visit Screen...",
                              );

                              // 3. Gọi Event fetch lại danh sách
                              context.read<OpportunityBloc>().add(
                                FetchOpportunities(
                                  customerId: widget.customer.id,
                                  isRefreshing:
                                      true, // Force loading state nếu cần
                                ),
                              );
                            }
                          },
                        ),
                      );
                    }).toList(),
              );
            } else if (state is OpportunityListLoading) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
        _buildRelatedItem('ĐƠN HÀNG', () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => MultiBlocProvider(
                    providers: [
                      // Cung cấp các Bloc cần thiết
                      BlocProvider.value(
                        value: context.read<OrderBloc>(),
                      ), // Quan trọng
                      BlocProvider.value(value: context.read<CustomerBloc>()),
                      BlocProvider.value(value: context.read<LocationBloc>()),
                      BlocProvider.value(value: context.read<ContactBloc>()),
                      BlocProvider.value(value: context.read<AuthBloc>()),
                      BlocProvider.value(value: context.read<ProductBloc>()),
                      BlocProvider.value(
                        value: context.read<OpportunityBloc>(),
                      ),
                    ],
                    child: AddOrderScreen(
                      prefillCustomer: widget.customer, // ✅ Fill sẵn khách hàng
                      shouldNavigateToDetail:
                          false, // ✅ Để quay lại Visit sau khi lưu
                    ),
                  ),
            ),
          );

          // 2. Reload nếu thêm thành công (result == true)
          if (result == true && mounted) {
            print("🔄 Reloading orders for customer: ${widget.customer.id}");

            // Gọi BLoC để tải lại danh sách Đơn hàng của khách hàng này
            context.read<OrderBloc>().add(
              FetchOrders(customerId: widget.customer.id, isRefreshing: true),
            );
          }
        }),
        BlocBuilder<OrderBloc, OrderState>(
          builder: (context, state) {
            if (state is OrderListSuccess) {
              // Lọc đơn của khách hàng này (hoặc tin tưởng backend đã lọc nếu dùng FetchOrders có customerId)
              final customerOrders = state.orders;
              // Nếu backend trả về chung chung thì lọc: .where((o) => o.customerId == widget.customer.id).toList();

              if (customerOrders.isEmpty) return const SizedBox.shrink();

              return Column(
                children:
                    customerOrders.map((order) {
                      final currencyFormatter = NumberFormat.currency(
                        locale: 'vi_VN',
                        symbol: 'đ',
                      );
                      final dateStr =
                          order.orderDate != null
                              ? DateFormat(
                                'dd/MM/yyyy',
                              ).format(order.orderDate!)
                              : '';

                      return Container(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.grey.shade200),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: const CircleAvatar(
                            backgroundColor: Colors.orange,
                            radius: 16,
                            child: Icon(
                              Icons.receipt_long,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          title: Text(
                            order.orderNumber ?? '---',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Text(
                            "$dateStr • ${order.status ?? 'Mới'}",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                          trailing: Text(
                            currencyFormatter.format(order.totalAmount ?? 0),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          onTap: () async {
                            // Mở chi tiết đơn hàng
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => BlocProvider.value(
                                      value: context.read<OrderBloc>(),
                                      child: OrderDetailScreen(order: order),
                                    ),
                              ),
                            );
                            if (result == true && mounted) {
                              context.read<OrderBloc>().add(
                                FetchOrders(
                                  customerId: widget.customer.id,
                                  isRefreshing: true,
                                ),
                              );
                            }
                          },
                        ),
                      );
                    }).toList(),
              );
            }
            // else if (state is OrderListLoading) ...
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  // Widget item tiêu đề nhóm (màu xám nhạt)
  Widget _buildRelatedItem(String title, VoidCallback? onTap) {
    return Container(
      color: Colors.grey[50],
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing:
            onTap != null
                ? IconButton(
                  icon: const Icon(Icons.add, color: Colors.blue),
                  onPressed: onTap,
                )
                : null,
        dense: true,
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.blue,
        unselectedLabelColor: Colors.black54,
        indicatorColor: Colors.blue,
        indicatorWeight: 3,
        isScrollable: true,
        tabs: const [
          Tab(text: 'Ghé thăm'),
          Tab(text: 'Liên quan'),
          Tab(text: 'Tồn kho'),
          Tab(text: 'Trao đổi'),
        ],
      ),
    );
  }

  Widget _buildVisitTab() {
    if (_isLoadingData) return const Center(child: CircularProgressIndicator());

    // BỎ AbsorbPointer ở đây để cho phép bấm vào ảnh
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 1. Switch Mở cửa
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Mở cửa", style: TextStyle(fontSize: 16)),
              Switch(
                value: _isOpen,
                // Nếu đã checkout thì disable switch (set null)
                onChanged:
                    _isCheckedOut
                        ? null
                        : (val) => setState(() => _isOpen = val),
                activeColor: Colors.blue,
              ),
            ],
          ),
          const Divider(),

          // 2. Loại đi tuyến
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text("Loại đi tuyến", style: TextStyle(fontSize: 16)),
            subtitle: Text(
              _selectedVisitType ?? "- Không chọn -",
              style: TextStyle(
                color:
                    _selectedVisitType == null ? Colors.grey : Colors.black87,
              ),
            ),
            // Ẩn icon mũi tên nếu đã checkout
            trailing: _isCheckedOut ? null : const Icon(Icons.chevron_right),
            // Nếu đã checkout thì không cho bấm chọn lại
            onTap: _isCheckedOut ? null : _showVisitTypePicker,
          ),
          const Divider(),

          // 3. Ghi chú
          InkWell(
            // Nếu đã checkout thì không cho sửa ghi chú
            onTap: _isCheckedOut ? null : _openNoteScreen,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Ghi chú", style: TextStyle(fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(
                          _noteController.text.isEmpty
                              ? "Nhập ghi chú"
                              : _noteController.text,
                          style: TextStyle(
                            color:
                                _noteController.text.isEmpty
                                    ? Colors.grey
                                    : Colors.black87,
                          ),
                          maxLines: 10, // Cho hiện nhiều dòng hơn khi xem lại
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // Ẩn nút Mic và mũi tên nếu đã checkout
                  if (!_isCheckedOut) ...[
                    IconButton(
                      icon: const Icon(Icons.mic, color: Colors.blue),
                      onPressed: () {},
                    ),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ],
              ),
            ),
          ),
          const Divider(),

          // 4. Hình ảnh Header
          Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Hình ảnh", style: TextStyle(fontSize: 16)),
                if (!_isCheckedOut) // Chỉ hiện nút Phân loại khi chưa checkout
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      "Phân loại",
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // 5. Ô Chụp và Danh sách ảnh
          // Đã sửa lỗi lồng nhau (SizedBox > Row > SizedBox > Row)
          SizedBox(
            height: 110,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 5.1 Nút chụp ảnh (Chỉ hiện nếu chưa checkout)
                  if (!_isCheckedOut)
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: 100,
                        height: 100,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.blue, width: 1.5),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.blue.withOpacity(0.05),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.blue,
                              size: 30,
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Thêm ảnh",
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // 5.2 HIỂN THỊ ẢNH TỪ SERVER (Cho phép bấm vào xem)
                  ..._networkImages.map((url) {
                    final baseUrl = "http://192.168.1.17:8000";
                    final fullUrl =
                        url.startsWith('http') ? url : "$baseUrl$url";

                    return Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: GestureDetector(
                        // SỰ KIỆN: Bấm vào để xem ảnh full
                        onTap:
                            () =>
                                _showFullImage(context, NetworkImage(fullUrl)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            fullUrl,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) => Container(
                                  width: 100,
                                  height: 100,
                                  color: Colors.grey[200],
                                  child: const Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                  ),
                                ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),

                  // 5.3 HIỂN THỊ ẢNH VỪA CHỤP (File)
                  ..._capturedImages.asMap().entries.map((entry) {
                    int index = entry.key;
                    File imageFile = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: Stack(
                        children: [
                          GestureDetector(
                            // SỰ KIỆN: Bấm vào để xem ảnh full
                            onTap:
                                () => _showFullImage(
                                  context,
                                  FileImage(imageFile),
                                ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                imageFile,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          // Chỉ cho xóa khi chưa checkout
                          if (!_isCheckedOut)
                            Positioned(
                              top: -8,
                              right: -8,
                              child: IconButton(
                                onPressed: () => _removeImage(index),
                                icon: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
