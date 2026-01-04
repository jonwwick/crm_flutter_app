import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/customer/view/customer_detail_screen.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_bloc.dart';
import 'package:crm_flutter_app/features/route/model/visit_model.dart';
import 'package:crm_flutter_app/features/route/view/customer_check_in_screen.dart';
import 'package:crm_flutter_app/features/route/view/visit_screen.dart';
import 'package:crm_flutter_app/permission_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:collection/collection.dart'; // Import package collection
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_event.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_state.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/view/add_customer_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:geolocator/geolocator.dart';
// Import màn hình chi tiết (chúng ta sẽ tạo sau)
// import 'package:crm_flutter_app/features/customer/view/customer_detail_screen.dart';

class CustomerListScreen extends StatefulWidget {
  final bool isPickerMode;
  final bool filterHasOrders;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool isRouteMode;
  const CustomerListScreen({
    super.key,
    this.isPickerMode = false,
    this.filterHasOrders = false,
    this.fromDate,
    this.toDate,
    this.isRouteMode = false,
  });

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _currentSearchTerm;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    if (widget.isRouteMode) {
      _getCurrentLocation();
    }
    context.read<CustomerBloc>().add(const ResetCustomers());
    // Tải dữ liệu lần đầu khi màn hình được mở
    context.read<CustomerBloc>().add(
      FetchCustomers(
        fromDate: widget.fromDate,
        toDate: widget.toDate,
        hasOrders: widget.filterHasOrders,
      ),
    );
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  // Hàm xử lý khi cuộn
  void _onScroll() {
    if (_isBottom) {
      final state = context.read<CustomerBloc>().state;
      // Chỉ tải thêm nếu state là Success và chưa tải hết
      if (state is CustomerLoadSuccess && !state.hasReachedMax) {
        context.read<CustomerBloc>().add(
          FetchCustomers(searchTerm: _currentSearchTerm),
        );
      }
    }
  }

  // Kiểm tra xem đã cuộn đến gần cuối chưa
  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    // Chỉ coi là "ở cuối" nếu:
    // 1. Có thanh cuộn (maxScroll > 0)
    // 2. VÀ đã cuộn đến gần cuối
    return maxScroll > 0 && currentScroll >= (maxScroll - 200);
  }

  // Hàm "Kéo để làm mới"
  Future<void> _onRefresh() async {
    context.read<CustomerBloc>().add(
      FetchCustomers(
        isRefreshing: true,
        searchTerm: _currentSearchTerm,
        fromDate: widget.fromDate,
        toDate: widget.toDate,
        hasOrders: widget.filterHasOrders,
      ),
    );
  }

  // Hàm điều hướng đến trang Thêm Khách hàng
  void _navigateToAddCustomer() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder:
                (_) =>
                // Cung cấp các BLoC mà AddCustomerScreen cần
                MultiBlocProvider(
                  providers: [
                    // Cung cấp instance CustomerBloc và LocationBloc đã có
                    BlocProvider.value(
                      value: BlocProvider.of<CustomerBloc>(context),
                    ),
                    BlocProvider.value(
                      value: BlocProvider.of<LocationBloc>(context),
                    ),
                    // Thêm các BLoC khác nếu AddCustomerScreen cần
                  ],
                  child: const AddCustomerScreen(),
                ),
          ),
          // Sau khi quay lại từ màn hình AddCustomer,
          // tải lại danh sách nếu có kết quả (ví dụ: pop(true))
        )
        .then((result) {
          if (result == true) {
            if (widget.isPickerMode) {
              Navigator.of(context).pop(result); // Gửi kết quả về
            } else {
              context.read<CustomerBloc>().add(
                FetchCustomers(
                  isRefreshing: true,
                  searchTerm: _currentSearchTerm,
                ),
              );
            }
          }
        });
  }

  // Hàm điều hướng đến trang Chi tiết Khách hàng (sẽ làm sau)
  void _navigateToCustomerDetail(Customer customer) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder:
                (_) => MultiBlocProvider(
                  providers: [
                    BlocProvider.value(
                      value: BlocProvider.of<CustomerBloc>(context),
                    ),
                    BlocProvider.value(
                      value: BlocProvider.of<LocationBloc>(context),
                    ),
                    // Thêm các BLoC khác nếu CustomerDetailScreen cần
                    BlocProvider.value(
                      value: BlocProvider.of<ActivityBloc>(context),
                    ),
                  ],
                  child: CustomerDetailScreen(customer: customer),
                ),
          ),
        )
        .then((result) {
          context.read<CustomerBloc>().add(
            FetchCustomers(isRefreshing: true, searchTerm: _currentSearchTerm),
          );
        });
    print('Điều hướng đến chi tiết khách hàng: ${customer.name}');
  }

  Future<void> _getCurrentLocation() async {
    try {
      // Kiểm tra quyền nhanh (giả định đã xin quyền ở Main hoặc RouteScreen rồi)
      // Nếu kỹ hơn bạn có thể copy logic check quyền đầy đủ vào đây
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (mounted) {
        setState(() {
          _currentPosition = position;
        });
      }
    } catch (e) {
      print("Lỗi lấy vị trí: $e");
    }
  }

  String _calculateDistance(Customer customer) {
    if (_currentPosition == null) return '---';

    // Tìm tọa độ của khách hàng (Ưu tiên Billing -> Shipping -> Đầu tiên)
    double? custLat;
    double? custLong;

    if (customer.addresses.isNotEmpty) {
      // 1. Thử tìm trong Billing
      try {
        final billing = customer.addresses.firstWhere(
          (a) => a.type == 'billing' && a.latitude != null && a.latitude != 0,
        );
        custLat = billing.latitude;
        custLong = billing.longitude;
      } catch (_) {
        // 2. Không có thì tìm Shipping
        try {
          final shipping = customer.addresses.firstWhere(
            (a) =>
                a.type == 'shipping' && a.latitude != null && a.latitude != 0,
          );
          custLat = shipping.latitude;
          custLong = shipping.longitude;
        } catch (_) {
          // 3. Lấy cái đầu tiên có tọa độ
          try {
            final any = customer.addresses.firstWhere(
              (a) => a.latitude != null && a.latitude != 0,
            );
            custLat = any.latitude;
            custLong = any.longitude;
          } catch (_) {}
        }
      }
    }

    if (custLat == null || custLong == null) return '---';

    // Tính khoảng cách (mét)
    final distanceInMeters = Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      custLat,
      custLong,
    );

    // Format hiển thị
    if (distanceInMeters < 1000) {
      return '${distanceInMeters.toStringAsFixed(0)}m';
    } else {
      return '${(distanceInMeters / 1000).toStringAsFixed(1)}km';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CustomerBloc, CustomerState>(
      listener: (context, state) {
        if (state is CustomerCreationSuccess) {
          print('✅ [CustomerList] Customer created, fetching list');
          context.read<CustomerBloc>().add(
            FetchCustomers(isRefreshing: true, searchTerm: _currentSearchTerm),
          );
        }
        // ✅ Tự động fetch lại khi có customer bị xóa
        if (state is CustomerDeleteSuccess) {
          print('✅ [CustomerList] Customer deleted, fetching list');
          context.read<CustomerBloc>().add(
            FetchCustomers(isRefreshing: true, searchTerm: _currentSearchTerm),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: widget.isPickerMode,
          title: Text(
            widget.isPickerMode ? 'Chọn Khách hàng' : 'Tất cả Khách hàng',
          ),
          actions: [
            // Nếu là đi tuyến thì hiện icon bản đồ góc phải (giống hình)
            if (widget.isRouteMode)
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.map_outlined, color: Colors.black),
              ),

            if (!widget.isRouteMode && !widget.isPickerMode)
              IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
          ],
        ),
        body: Column(
          children: [
            _buildSearchBar(),
            Expanded(
              child: BlocBuilder<CustomerBloc, CustomerState>(
                builder: (context, state) {
                  // Chỉ lắng nghe các state liên quan đến tải danh sách
                  if (state is CustomerLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is CustomerLoadFailure) {
                    return Center(child: Text('Lỗi: ${state.error}'));
                  }
                  if (state is CustomerLoadSuccess) {
                    if (state.customers.isEmpty) {
                      return const Center(child: Text('Không có dữ liệu'));
                    }

                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: ListView.separated(
                        controller: _scrollController, // Gắn controller
                        // +1 item cho vòng quay loading ở cuối (nếu chưa hết)
                        itemCount:
                            state.hasReachedMax
                                ? state.customers.length
                                : state.customers.length + 1,
                        separatorBuilder: (context, index) {
                          // Không hiển thị divider sau item loading cuối cùng
                          if (index >= state.customers.length - 1 &&
                              !state.hasReachedMax) {
                            return const SizedBox.shrink();
                          }
                          return const Divider(
                            height: 1,
                            thickness: 1,
                            indent: 0,
                            endIndent: 0,
                          );
                        },
                        itemBuilder: (context, index) {
                          // Nếu là item cuối cùng VÀ chưa tải hết -> hiển thị loading
                          if (index >= state.customers.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          // Nếu là item dữ liệu -> hiển thị ListTile nhỏ gọn
                          final customer = state.customers[index];
                          if (widget.isRouteMode) {
                            return _buildRouteCustomerItem(
                              customer,
                            ); // Giao diện Đi tuyến
                          } else {
                            return _buildNormalCustomerItem(
                              customer,
                            ); // Giao diện thường
                          }
                        },
                      ),
                    );
                  }
                  // Trạng thái ban đầu hoặc không xác định
                  return const Center(child: Text('Đang tải...'));
                },
              ),
            ),
          ],
        ),

        floatingActionButton:
            widget.isPickerMode
                ? null
                : WriteAccessOnly(
                  child: FloatingActionButton(
                    onPressed: _navigateToAddCustomer,
                    child: const Icon(Icons.add),
                  ),
                ),
      ),
    );
  }

  void _navigateToVisitScreen(Customer customer, int visitId) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => MultiBlocProvider(
              providers: [
                BlocProvider.value(value: BlocProvider.of<VisitBloc>(context)),
                BlocProvider.value(
                  value: BlocProvider.of<ProductBloc>(context),
                ),
                BlocProvider.value(
                  value: BlocProvider.of<OpportunityBloc>(context),
                ),
                BlocProvider.value(
                  value: BlocProvider.of<CustomerBloc>(context),
                ),
                BlocProvider.value(
                  value: BlocProvider.of<ContactBloc>(context),
                ),
                BlocProvider.value(value: BlocProvider.of<AuthBloc>(context)),
                BlocProvider.value(
                  value: BlocProvider.of<LocationBloc>(context),
                ),
                BlocProvider.value(value: BlocProvider.of<OrderBloc>(context)),
                // Nếu có LeadBloc thì thêm vào
              ],
              child: VisitScreen(
                customer: customer,
                visitId: visitId, // ID lấy từ danh sách visits của customer
                isRightRoute:
                    true, // Khi xem lại có thể không cần check đúng tuyến
              ),
            ),
      ),
    );
    if (result == true) {
      print("🔄 Đã check-out, đang tải lại danh sách...");
      _onRefresh();
    }
  }

  Widget _buildRouteCustomerItem(Customer customer) {
    String distance = _calculateDistance(customer);
    final now = DateTime.now();

    // 1. Tìm lượt ghé thăm hôm nay
    // Lưu ý: customer.visits có thể null hoặc rỗng
    final visits = customer.visits ?? [];

    Visit? todayVisit;

    // Dùng vòng lặp hoặc firstWhereOrNull (cần import 'package:collection/collection.dart')
    // Ở đây viết thủ công cho chắc chắn:
    try {
      todayVisit = visits.firstWhere((v) {
        if (v.createdAt == null) return false;

        // Chuyển đổi giờ server (thường là UTC) sang giờ máy (Local) trước khi so sánh
        final vDate = v.createdAt!.toLocal();

        return vDate.year == now.year &&
            vDate.month == now.month &&
            vDate.day == now.day;
      });
    } catch (e) {
      todayVisit = null; // Không tìm thấy
    }

    final bool hasVisit = todayVisit != null;
    // Nếu status là CheckOut thì là đã xong, còn CheckIn là đang đi
    final bool isFinished = hasVisit && todayVisit!.status == 'CheckOut';

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // --- PHẦN GIAO DIỆN TEXT (GIỮ NGUYÊN) ---
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      customer.customerCode ?? 'KH---',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.directions, size: 16, color: Colors.blue[700]),
                      const SizedBox(width: 4),
                      Text(
                        distance,
                        style: TextStyle(
                          color: Colors.blue[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // --- PHẦN NÚT BẤM (QUAN TRỌNG) ---
          SizedBox(
            width: double.infinity,
            child:
                hasVisit
                    ? OutlinedButton.icon(
                      onPressed: () {
                        print(
                          "👉 Bấm vào nút Đã ghé/Đang ghé. VisitID: ${todayVisit!.id}",
                        );
                        // Chuyển thẳng vào VisitScreen (Màn hình tác nghiệp)
                        _navigateToVisitScreen(customer, todayVisit!.id);
                      },
                      icon: Icon(
                        isFinished ? Icons.check_circle : Icons.timelapse,
                        color: isFinished ? Colors.green : Colors.orange,
                        size: 18,
                      ),
                      label: Text(
                        isFinished
                            ? 'Đã ghé thăm (Xem lại)'
                            : 'Đang ghé (Tiếp tục)',
                        style: TextStyle(
                          color: isFinished ? Colors.green : Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: isFinished ? Colors.green : Colors.orange,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    )
                    : ElevatedButton.icon(
                      onPressed: () async {
                        print("👉 Bấm vào nút Check in (Mới)");
                        // Mở bản đồ để check-in mới
                        final result = await showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          enableDrag: false,
                          builder:
                              (_) => CustomerCheckInScreen(customer: customer),
                        );

                        // 2. Kiểm tra nếu có visitId trả về (Check-in thành công)
                        if (result != null && result is int) {
                          print("✅ Check-in thành công, VisitID: $result");

                          // 3. Reload list ngay lập tức để chuyển nút sang màu Vàng (Đang ghé)
                          _onRefresh();

                          // 4. Chuyển ngay sang màn hình VisitScreen để tác nghiệp
                          if (mounted) {
                            _navigateToVisitScreen(customer, result);
                          }
                        }
                      },
                      icon: const Icon(Icons.location_on_outlined, size: 18),
                      label: const Text('Check in'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2962FF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildNormalCustomerItem(Customer customer) {
    return ListTile(
      // Bỏ leading (avatar)
      title: Text(
        customer.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        customer.phone ?? customer.email ?? 'Không có thông tin',
        style: const TextStyle(color: Colors.grey),
      ),
      onTap: () {
        if (widget.isPickerMode) {
          // Nếu là chế độ chọn -> Trả về Customer đã chọn
          Navigator.of(context).pop(customer);
        } else {
          // Nếu là chế độ xem -> Mở chi tiết
          _navigateToCustomerDetail(customer);
        }
      },
      dense: true, // Làm cho ListTile nhỏ gọn hơn
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 0.0,
      ), // Giảm padding
    );
  }

  // Widget thanh tìm kiếm
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm khách hàng...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[200],
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: (value) {
                setState(() {
                  _currentSearchTerm = value.isEmpty ? null : value;
                });

                // Khi nhấn enter, gọi BLoC để tìm kiếm
                context.read<CustomerBloc>().add(
                  FetchCustomers(
                    searchTerm: value.isEmpty ? null : value,
                    isRefreshing: true, // Bắt đầu lại từ trang 1
                  ),
                );
              },
            ),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.filter_list)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.swap_vert)),
        ],
      ),
    );
  }
}
