import 'package:collection/collection.dart';
import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/bloc/product_event.dart';
import 'package:crm_flutter_app/features/product/bloc/product_state.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:crm_flutter_app/features/product/view/add_product_screen.dart';
import 'package:crm_flutter_app/features/product/view/product_detail_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/permission_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ProductListScreen extends StatefulWidget {
  final bool isPickerMode;
  const ProductListScreen({super.key, this.isPickerMode = false});
  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _currentSearchTerm;

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(ResetProducts());
    context.read<ProductBloc>().add(const FetchProducts()); // Tải lần đầu
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      final state = context.read<ProductBloc>().state;
      if (state is ProductLoadSuccess && !state.hasReachedMax) {
        context.read<ProductBloc>().add(
          FetchProducts(searchTerm: _currentSearchTerm),
        );
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return maxScroll > 0 && currentScroll >= (maxScroll - 200);
  }

  Future<void> _onRefresh() async {
    context.read<ProductBloc>().add(
      FetchProducts(isRefreshing: true, searchTerm: _currentSearchTerm),
    );
  }

  void _navigateToAddProduct() async {
    // Thêm async
    final result = await Navigator.of(context).push(
      // Thêm await
      MaterialPageRoute(
        builder:
            (context) => MultiBlocProvider(
              providers: [
                // Cung cấp các BLoC mà AddProductScreen cần
                BlocProvider.value(
                  value: BlocProvider.of<ProductBloc>(context),
                ),
                BlocProvider.value(value: BlocProvider.of<AuthBloc>(context)),
                BlocProvider.value(
                  value: BlocProvider.of<LocationBloc>(context),
                ),
              ],
              child: const AddProductScreen(),
            ),
      ),
    );
    if (result == true) {
      _onRefresh(); // Tải lại nếu thêm thành công
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: widget.isPickerMode,
        backgroundColor: Colors.white,
        elevation: 1,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.isPickerMode ? 'Chọn Hàng hóa' : 'Tất cả Hàng hóa',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
          ],
        ),
        centerTitle: false, // Để title sang bên trái
        actions: [
          IconButton(
            icon: Icon(Icons.settings_outlined, color: Colors.grey[700]),
            onPressed: () {
              // TODO: Mở cài đặt
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Vùng tìm kiếm và lọc
          _buildSearchAndFilterBar(),

          // Dòng tổng số
          BlocBuilder<ProductBloc, ProductState>(
            builder: (context, state) {
              if (state is ProductLoadSuccess) {
                return _buildSummaryRow(state.totalItems); // Truyền tổng số
              }
              return _buildSummaryRow(0); // Mặc định
            },
          ),

          // Đường kẻ phân cách
          Container(height: 1, color: Colors.grey[200]),

          // Danh sách
          Expanded(
            child: BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) {
                if (state is ProductLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is ProductLoadFailure) {
                  return Center(child: Text('Lỗi: ${state.error}'));
                }
                if (state is ProductLoadSuccess) {
                  if (state.products.isEmpty) {
                    return const Center(child: Text('Không có dữ liệu'));
                  }

                  // Gom nhóm theo chữ cái (giống ContactListScreen)
                  final groupedProducts = groupBy<Product, String>(
                    state.products,
                    (product) {
                      if (product.name.isEmpty) return '#';
                      final firstChar = product.name[0].toUpperCase();
                      // Kiểm tra nếu là ký tự (A-Z)
                      if (RegExp(r'^[A-Z]$').hasMatch(firstChar)) {
                        return firstChar;
                      }
                      if (RegExp(r'^[Đ]$').hasMatch(firstChar)) {
                        return firstChar;
                      }
                      // Kiểm tra nếu là số
                      if (RegExp(r'^[0-9]$').hasMatch(firstChar)) {
                        return '#';
                      }
                      // (Các trường hợp khác)
                      return '#';
                    },
                  );
                  final sortedKeys = groupedProducts.keys.toList()..sort();

                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView.builder(
                      controller: _scrollController,
                      itemCount: sortedKeys.length, // Số lượng nhóm
                      itemBuilder: (context, index) {
                        final groupKey = sortedKeys[index];
                        final productsInGroup = groupedProducts[groupKey]!;

                        return ExpansionTile(
                          title: Text(
                            '$groupKey (${productsInGroup.length})',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          initiallyExpanded: true,
                          children:
                              productsInGroup.map((product) {
                                // Gọi hàm build item mới
                                return _buildProductListItem(product);
                              }).toList(),
                        );
                      },
                    ),
                  );
                }
                return const Center(child: Text('Đang tải...'));
              },
            ),
          ),
        ],
      ),
      floatingActionButton: WriteAccessOnly(
        child: FloatingActionButton(
          onPressed: () {
            _navigateToAddProduct();
          },
          child: const Icon(Icons.add),
          backgroundColor: Colors.blue,
        ),
      ),
    );
  }

  // Widget cho thanh tìm kiếm và lọc
  Widget _buildSearchAndFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 8.0, 8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm',
                prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                suffixIcon: Icon(Icons.compare_arrows, color: Colors.grey[600]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.filter_list, color: Colors.grey[700]),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(Icons.swap_vert, color: Colors.grey[700]),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  // Widget cho dòng tổng số
  Widget _buildSummaryRow(int totalItems) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Tổng số: $totalItems',
            style: TextStyle(color: Colors.grey[600]),
          ),
          Icon(Icons.info_outline, color: Colors.grey[600], size: 20),
        ],
      ),
    );
  }

  // Widget cho một item hàng hóa trong danh sách
  Widget _buildProductListItem(Product product) {
    String initials = '#';
    if (product.name.isNotEmpty) {
      initials = product.name[0].toUpperCase();
    } else if (product.productCode != null && product.productCode!.isNotEmpty) {
      initials = product.productCode![0].toUpperCase();
    }

    // Format giá
    final price =
        product.salesPrice != null
            ? NumberFormat.decimalPattern('vi_VN').format(product.salesPrice)
            : 'Chưa có giá';

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.grey[200],
        foregroundColor: Colors.black,
        child: Text(
          initials,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(
        product.productCode ?? 'Chưa có mã',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(product.name),
          Text(
            price,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      isThreeLine: true,
      onTap: () async {
        // 1. KIỂM TRA CHẾ ĐỘ
        if (widget.isPickerMode) {
          // 1a. Nếu là chế độ chọn (Picker) -> Trả về Product đã chọn
          Navigator.of(context).pop(product);
        } else {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (_) => BlocProvider.value(
                    value: BlocProvider.of<ProductBloc>(context),
                    child: ProductDetailScreen(product: product),
                  ),
            ),
          );
          if ((result == true || result == 'deleted' || result == 'back') &&
              mounted) {
            context.read<ProductBloc>().add(
              const FetchProducts(isRefreshing: true),
            );
          }
        }
      },
    );
  }
}
