import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/bloc/product_event.dart';
import 'package:crm_flutter_app/features/product/bloc/product_state.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:crm_flutter_app/features/product/view/edit_product_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
// (Import EditProductScreen sau này)
// import 'edit_product_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Product currentProduct;
  bool _isExpanded = false;
  bool _hasUpdated = false; // Báo cho list screen biết cần reload

  final _currencyFormatter = NumberFormat.decimalPattern('vi_VN');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this); // 2 tab
    currentProduct = widget.product;

    // Tải dữ liệu chi tiết mới nhất
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProductBloc>().add(FetchProductDetail(currentProduct.id));
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool _hasValue(dynamic value) {
    if (value == null) return false;
    if (value is String && value.trim().isEmpty) return false;
    if (value is num && value == 0) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductBloc, ProductState>(
      listener: (context, state) {
        if (state is ProductDetailLoadSuccess) {
          setState(() {
            currentProduct = state.product;
            _hasUpdated = true;
          });
        } else if (state is ProductUpdateSuccess) {
          setState(() {
            currentProduct = state.product;
            _hasUpdated = true;
          });
        } else if (state is ProductDeleteSuccess) {
          Navigator.of(context).pop('deleted'); // Trả về 'deleted'
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop('back'),
          ),
          title: const Text(
            'Chi tiết Hàng hóa',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            TextButton(
              child: const Text(
                'Sửa',
                style: TextStyle(color: Colors.blue, fontSize: 16),
              ),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => BlocProvider.value(
                          value: BlocProvider.of<ProductBloc>(context),
                          child: EditProductScreen(product: currentProduct),
                        ),
                  ),
                );
                if (result == true) {
                  context.read<ProductBloc>().add(
                    FetchProductDetail(currentProduct.id),
                  );
                } else if (result == 'deleted' && mounted) {
                  Navigator.of(
                    context,
                  ).pop('deleted'); // Pop về ProductListScreen
                }
              },
            ),
          ],
        ),
        body: BlocBuilder<ProductBloc, ProductState>(
          builder: (context, state) {
            if (state is ProductDetailLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: [
                _buildProductHeader(),
                _buildTabBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [_buildDetailsTab(), _buildRelatedTab()],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProductHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentProduct.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                // (Thêm trạng thái "Hết hàng" nếu cần)
                Text(
                  'Hết hàng',
                  style: TextStyle(color: Colors.red[700], fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  '${currentProduct.productCode ?? '---'} • ${_currencyFormatter.format(currentProduct.salesPrice ?? 0)}/${currentProduct.unit ?? 'Cái'}',
                  style: const TextStyle(color: Colors.black54, fontSize: 14),
                ),
              ],
            ),
          ),
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey[200],
            child: Icon(Icons.person, size: 30, color: Colors.grey[400]),
          ),
        ],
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
        tabs: const [Tab(text: 'Chi tiết'), Tab(text: 'Liên quan')],
      ),
    );
  }

  Widget _buildRelatedTab() {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _buildRelatedItem('GHI CHÚ'),
        _buildRelatedItem('TÀI LIỆU ĐÍNH KÈM'),
        _buildRelatedItem('LỊCH SỬ GIÁ'),
      ],
    );
  }

  Widget _buildRelatedItem(String title) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontSize: 16)),
      trailing: IconButton(
        icon: const Icon(Icons.add, color: Colors.blue),
        onPressed: () {},
      ),
      dense: true,
      onTap: () {},
    );
  }

  Widget _buildDetailsTab() {
    // (Lấy dữ liệu chi tiết từ currentProduct, bạn cần thêm các trường này vào Model)
    final product = currentProduct;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildSectionHeader('THÔNG TIN CHUNG'),
        _buildDetailItem(
          'Tính chất',
          product.nature ?? '---',
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Loại hàng hóa',
          product.productType ?? '---',
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Đơn vị tính chính',
          product.unit ?? '---',
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Diễn giải khi bán',
          product.salesDescription ?? '---',
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Nguồn gốc',
          product.origin ?? '---',
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Kho ngầm định',
          product.defaultWarehouse ?? '---',
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Thương hiệu',
          product.brand ?? '---',
          hideIfEmpty: !_isExpanded,
        ),

        _buildSectionHeader('THÔNG TIN GIÁ'),
        _buildDetailItem(
          'Đơn giá bán',
          _currencyFormatter.format(product.salesPrice ?? 0),
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Đơn giá bán 1',
          _currencyFormatter.format(product.salesPrice1 ?? 0),
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Đơn giá bán 2',
          _currencyFormatter.format(product.salesPrice2 ?? 0),
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Đơn giá bán cố định',
          _currencyFormatter.format(product.fixedSalesPrice ?? 0),
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Đơn giá mua',
          _currencyFormatter.format(product.purchasePrice ?? 0),
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Giá bán là đơn giá sau thuế',
          product.isSalesPriceAfterTax == false ? 'Không' : 'Có',
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Thuế GTGT',
          product.vatTax ?? '---',
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Ngầm định ghi nhận DS trước thuế',
          product.defaultRecordBeforeTax == false ? 'Không' : 'Có',
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Đơn giá chi phí',
          _currencyFormatter.format(product.costPrice ?? 0),
          hideIfEmpty: !_isExpanded,
        ),

        _buildSectionHeader('THÔNG TIN BẢO HÀNH'),
        _buildDetailItem(
          'Thời hạn bảo hành',
          _currencyFormatter.format(product.warrantyPeriod ?? 0) +
              product.warrantyUnit!,
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Nội dung bảo hành',
          product.warrantyContent ?? '---',
          hideIfEmpty: !_isExpanded,
        ),

        _buildSectionHeader('THÔNG TIN MÔ TẢ'),
        _buildDetailTextItem('Mô tả', product.description ?? '---'),

        _buildSectionHeader('THÔNG TIN HỆ THỐNG'),
        _buildDetailItem(
          'Dùng chung',
          product.isShared == false ? 'Không' : 'Có',
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Người tạo',
          product.creator?.name,
          hideIfEmpty: !_isExpanded,
        ),
        _buildDetailItem(
          'Ngày tạo',
          product.createdAt.toString(),
          hideIfEmpty: !_isExpanded,
        ),
        TextButton(
          onPressed: () => setState(() => _isExpanded = !_isExpanded),
          child: Text(
            _isExpanded
                ? 'Hiển thị thông tin rút gọn'
                : 'Hiển thị thông tin đầy đủ',
            style: const TextStyle(color: Colors.blueAccent),
          ),
        ),
      ],
    );
  }

  // --- Widget Helpers (Copy từ CustomerDetailScreen) ---
  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      color: Colors.grey[100],
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[700],
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildDetailItem(
    String label,
    String? value, {
    bool hideIfEmpty = false,
  }) {
    final displayValue =
        (value == null || value.isEmpty || value == '---') ? '---' : value;

    if (hideIfEmpty && displayValue == '---') return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
          child: Text(
            displayValue,
            style: const TextStyle(fontSize: 16, color: Colors.black),
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
      ],
    );
  }

  Widget _buildDetailTextItem(String label, String? value) {
    // Dùng cho Mô tả
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
          child: Text(
            value ?? '---',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
              height: 1.4,
            ),
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
      ],
    );
  }
}
