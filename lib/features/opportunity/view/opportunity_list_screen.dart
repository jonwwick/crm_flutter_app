import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_event.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_state.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/opportunity/view/add_opportunity_screen.dart';
import 'package:crm_flutter_app/features/opportunity/view/opportunity_detail_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class OpportunityListScreen extends StatefulWidget {
  final bool isPickerMode;
  final List<int>? initialSelectedIds;
  final bool allowMultipleSelection;
  const OpportunityListScreen({
    super.key,
    this.isPickerMode = false,
    this.initialSelectedIds,
    this.allowMultipleSelection = false,
  });

  @override
  State<OpportunityListScreen> createState() => _OpportunityListScreenState();
}

class _OpportunityListScreenState extends State<OpportunityListScreen> {
  String? _currentSearchTerm;

  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    // Tải dữ liệu lần đầu (dùng isRefreshing để hiện loading)
    context.read<OpportunityBloc>().add(
      const FetchOpportunities(isRefreshing: true),
    );
  }

  // Hàm "Kéo để làm mới"
  Future<void> _onRefresh() async {
    context.read<OpportunityBloc>().add(
      FetchOpportunities(isRefreshing: true, searchTerm: _currentSearchTerm),
    );
  }

  // Điều hướng đến trang Thêm Cơ hội bán hàng
  void _navigateToAddOpportunity() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder:
                (_) => MultiBlocProvider(
                  providers: [
                    // Cung cấp các BLoC đã có cho màn hình "Add"
                    BlocProvider.value(
                      value: BlocProvider.of<OpportunityBloc>(context),
                    ),
                    BlocProvider.value(
                      value: BlocProvider.of<LocationBloc>(context),
                    ),
                    BlocProvider.value(
                      value: BlocProvider.of<CustomerBloc>(context),
                    ),
                  ],
                  // Tạo Cơ hội bán hàng mới (không có nguồn)
                  child: const AddOpportunityScreen(
                    sourceType: OpportunitySourceType.none,
                  ),
                ),
          ),
        )
        .then((result) {
          // Nếu kết quả trả về là true (tạo thành công), tải lại danh sách
          if (result is Opportunity) {
            // Nếu tạo thành công và nhận được data mới:
            // 1. KHÔNG gọi _onRefresh() ở đây để tránh giật màn hình.
            // 2. Chuyển ngay sang màn hình chi tiết.
            _navigateToDetail(result);
          } else if (result == true) {
            // Trường hợp backup (nếu màn hình Add trả về true thay vì object)
            _onRefresh();
          }
        });
  }

  // Điều hướng đến trang Chi tiết Cơ hội bán hàng
  void _navigateToDetail(Opportunity opportunity) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder:
                (_) => MultiBlocProvider(
                  // ✅ THAY ĐỔI: Dùng MultiBlocProvider
                  providers: [
                    BlocProvider.value(
                      value: BlocProvider.of<OpportunityBloc>(context),
                    ),
                    // ✅ THÊM: Các BLoC khác mà DetailScreen cần
                    BlocProvider.value(
                      value: BlocProvider.of<CustomerBloc>(context),
                    ),
                    BlocProvider.value(
                      value: BlocProvider.of<LocationBloc>(context),
                    ),
                  ],
                  child: OpportunityDetailScreen(
                    opportunity: opportunity,
                    returnToList: true, // ✅ QUAN TRỌNG
                  ),
                ),
          ),
        )
        .then((result) {
          // Nếu kết quả trả về là true (có cập nhật/xóa), tải lại danh sách
          print(
            '🔙 [OpportunityList] Returned from detail with result: $result',
          );

          if (result == true) {
            print('✅ [OpportunityList] Reloading list...');
            context.read<OpportunityBloc>().add(
              FetchOpportunities(
                isRefreshing: true,
                searchTerm: _currentSearchTerm,
              ),
            );
          } else {
            print('⏭️ [OpportunityList] Skip reload');
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OpportunityBloc, OpportunityState>(
      listener: (context, state) {
        if (state is OpportunityDeleteSuccess) {
          print('✅ [OpportunityList] Opportunity deleted, fetching list');
          context.read<OpportunityBloc>().add(
            FetchOpportunities(
              isRefreshing: true,
              searchTerm: _currentSearchTerm,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: widget.isPickerMode,
          title: Text(
            widget.isPickerMode
                ? 'Chọn Cơ hội bán hàng'
                : 'Tất cả Cơ hội bán hàng',
          ),
          actions: [
            if (widget.isPickerMode)
              TextButton(
                onPressed: () {
                  // Trả về danh sách ID đã chọn
                  Navigator.pop(context, _selectedIds.toList());
                },
                child: const Text(
                  'Xong',
                  style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        body: Column(
          children: [
            _buildSearchBar(),
            Expanded(
              child: BlocBuilder<OpportunityBloc, OpportunityState>(
                builder: (context, state) {
                  // Chỉ xử lý các state của List
                  if (state is OpportunityListLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is OpportunityListLoadFailure) {
                    return Center(child: Text('Lỗi: ${state.error}'));
                  }
                  if (state is OpportunityListLoadSuccess) {
                    if (state.stages.isEmpty) {
                      return const Center(child: Text('Không có dữ liệu'));
                    }

                    // Định dạng tiền tệ
                    final currencyFormatter = NumberFormat.compactCurrency(
                      locale: 'vi_VN',
                      symbol: 'đ',
                    );

                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: ListView(
                        // Không cần ScrollController vì chúng ta không "tải thêm"
                        children: [
                          // --- Hiển thị Tổng số & Số tiền ---
                          _buildSummaryHeader(
                            state.totalCount,
                            state.totalAmount,
                            currencyFormatter,
                          ),

                          // --- Lặp qua các nhóm (stages) ---
                          ...state.stages.map((group) {
                            return ExpansionTile(
                              initiallyExpanded: true, // Mặc định mở
                              title: Text(
                                '${group.name.toUpperCase()} (${group.count})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              trailing: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: Colors.grey,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.keyboard_arrow_down),
                                ],
                              ),
                              children:
                                  group.opportunities.map((opp) {
                                    final double oppProductTotal = opp.products
                                        .fold<double>(
                                          0.0,
                                          (sum, p) =>
                                              sum + (p.totalAmount ?? 0),
                                        );
                                    final isSelected = _selectedIds.contains(
                                      opp.id,
                                    );
                                    return ListTile(
                                      leading:
                                          widget.isPickerMode
                                              ? Checkbox(
                                                value: isSelected,
                                                onChanged: (val) {
                                                  setState(() {
                                                    if (val == true) {
                                                      _selectedIds.add(opp.id);
                                                    } else {
                                                      _selectedIds.remove(
                                                        opp.id,
                                                      );
                                                    }
                                                  });
                                                },
                                              )
                                              : null,
                                      title: Text(opp.opportunityName),
                                      subtitle: Text(
                                        opp.customer?.name ??
                                            'Chưa có khách hàng',
                                      ),
                                      trailing: Text(
                                        currencyFormatter.format(
                                          oppProductTotal,
                                        ),
                                        style: const TextStyle(
                                          color: Colors.blue,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      onTap: () {
                                        if (widget.isPickerMode) {
                                          setState(() {
                                            if (isSelected) {
                                              _selectedIds.remove(opp.id);
                                            } else {
                                              _selectedIds.add(opp.id);
                                            }
                                          });
                                          Navigator.of(context).pop(opp);
                                        } else {
                                          _navigateToDetail(opp);
                                        }
                                      },
                                    );
                                  }).toList(),
                            );
                          }).toList(),
                        ],
                      ),
                    );
                  }
                  // Trạng thái ban đầu
                  return const Center(child: Text('Đang tải...'));
                },
              ),
            ),
          ],
        ),
        floatingActionButton:
            widget.isPickerMode
                ? null // ✅ Ẩn FAB khi picker mode
                : FloatingActionButton(
                  onPressed: _navigateToAddOpportunity,
                  child: const Icon(Icons.add),
                ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm',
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
                  _currentSearchTerm = value;
                });
                _onRefresh(); // Gọi làm mới với từ khóa tìm kiếm
              },
            ),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.filter_list)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.swap_vert)),
        ],
      ),
    );
  }

  // Header hiển thị thông tin tổng
  Widget _buildSummaryHeader(
    int totalCount,
    double totalAmount,
    NumberFormat formatter,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          Text(
            'Tổng số: $totalCount',
            style: const TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'Số tiền: ${formatter.format(totalAmount)}',
            style: const TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
