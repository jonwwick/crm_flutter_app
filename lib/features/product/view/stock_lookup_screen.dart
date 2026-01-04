import 'package:crm_flutter_app/features/product/view/product_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// (Giả định chúng ta dùng lại ProductModel đã tạo)
import 'package:crm_flutter_app/features/product/model/product_model.dart';
// (Và ProductBloc)
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/bloc/product_state.dart';
import 'package:crm_flutter_app/features/product/bloc/product_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StockLookupScreen extends StatefulWidget {
  final bool isPickerMode;

  const StockLookupScreen({super.key, this.isPickerMode = false});

  @override
  State<StockLookupScreen> createState() => _StockLookupScreenState();
}

class _StockLookupScreenState extends State<StockLookupScreen> {
  // Biến state cho 2 công tắc
  bool _showOrderInfo = false;
  bool _onlyShowInStock = false;
  String _currentSearchTerm = '';
  // (Chúng ta sẽ dùng chung ProductBloc để tải dữ liệu)
  final Map<int, int> _selectedQuantities = {};

  @override
  void initState() {
    super.initState();
    // Tải tất cả sản phẩm khi vào
    context.read<ProductBloc>().add(const FetchProducts(isRefreshing: true));
  }

  int get _totalSelectedCount {
    return _selectedQuantities.values.fold(0, (sum, qty) => sum + qty);
  }

  void _incrementQuantity(int productId) {
    setState(() {
      _selectedQuantities[productId] =
          (_selectedQuantities[productId] ?? 0) + 1;
    });
  }

  void _decrementQuantity(int productId) {
    setState(() {
      final currentQty = _selectedQuantities[productId] ?? 0;
      if (currentQty > 0) {
        _selectedQuantities[productId] = currentQty - 1;
        if (_selectedQuantities[productId] == 0) {
          _selectedQuantities.remove(productId); // Xóa khỏi map nếu = 0
        }
      }
    });
  }

  void _confirmSelection(List<Product> allProducts) {
    final selectedProducts = <Map<String, dynamic>>[];

    _selectedQuantities.forEach((productId, quantity) {
      if (quantity > 0) {
        final product = allProducts.firstWhere((p) => p.id == productId);
        final unitPrice = product.salesPrice ?? 0.0;
        final subtotal = unitPrice * quantity;
        const discountRate = 0.0; // Mặc định không chiết khấu
        const discount = 0.0;
        const taxRate = '- Không chọn -'; // Mặc định không thuế
        const taxAmount = 0.0;
        final totalAmount =
            subtotal - discount + taxAmount; // = subtotal ban đầu

        selectedProducts.add({
          'productId': product.id,
          'name': product.name,
          'productCode': product.productCode, // ✅ Thêm mã sản phẩm
          'quantity': quantity,
          'unitPrice': unitPrice,
          'unit': product.unit ?? 'Cái', // ✅ Đơn vị tính
          'discount': discount, // ✅ Tiền chiết khấu
          'discountRate': discountRate, // ✅ Tỷ lệ chiết khấu (%)
          'taxRate': taxRate, // ✅ Thuế suất (string)
          'taxAmount': taxAmount, // ✅ Tiền thuế
          'subtotal': subtotal, // ✅ Thành tiền (trước CK và thuế)
          'totalAmount': totalAmount, // ✅ Tổng tiền (sau CK và thuế)
        });
      }
    });

    if (selectedProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ít nhất 1 sản phẩm'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.of(context).pop(selectedProducts);
  }

  // --- HÀM MỚI: Hiển thị Dialog (giống image_29b769.jpg) ---
  void _showDisplaySettingsDialog() {
    // Dùng StatefulBuilder để dialog có thể tự cập nhật state
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (stfContext, stfSetState) {
            return AlertDialog(
              title: const Text('Thiết lập hiển thị kết quả'),
              contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // SwitchListTile(
                  //   title: const Text('Hiển thị thông tin đặt hàng'),
                  //   value: _showOrderInfo,
                  //   onChanged: (newValue) {
                  //     stfSetState(() {
                  //       _showOrderInfo = newValue;
                  //     });
                  //     // Cập nhật state của màn hình chính
                  //     setState(() {});
                  //   },
                  // ),
                  SwitchListTile(
                    title: const Text('Chỉ hiển thị hàng tồn kho'),
                    value: _onlyShowInStock,
                    onChanged: (newValue) {
                      stfSetState(() {
                        _onlyShowInStock = newValue;
                      });
                      // Cập nhật state của màn hình chính
                      setState(() {});
                      context.read<ProductBloc>().add(
                        FetchProducts(
                          isRefreshing: true, // Tải lại từ đầu
                          inStockOnly: newValue, // Áp dụng bộ lọc
                          searchTerm: _currentSearchTerm,
                        ),
                      );
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Xong'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        // Dùng `leading` để hiển thị nút "<"
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Tất cả kho',
              style: TextStyle(color: Colors.black, fontSize: 18),
            ),
            Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _showDisplaySettingsDialog, // <-- GỌI DIALOG
            child: const Text(
              'Thiết lập hiển thị',
              style: TextStyle(color: Colors.blue, fontSize: 16),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          // Đường kẻ phân cách
          Container(height: 1, color: Colors.grey[200]),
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
                  // Lọc danh sách dựa trên state
                  final filteredList =
                      state.products.where((product) {
                        if (_onlyShowInStock) {
                          // (Giả sử bạn có trường `stockQuantity` trong model Product)
                          // return product.stockQuantity > 0;
                          return (product.nature == 'Hàng hóa' &&
                                  (product.stockQuantity ?? 0) > 0) ||
                              product.nature == 'Dịch vụ';
                        }
                        return true;
                      }).toList();

                  if (filteredList.isEmpty) {
                    return const Center(child: Text('Không có dữ liệu'));
                  }

                  return ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      return _buildProductListItem(filteredList[index]);
                    },
                  );
                }
                return const Center(child: Text('Đang tải...'));
              },
            ),
          ),
          if (widget.isPickerMode && _totalSelectedCount > 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: BlocBuilder<ProductBloc, ProductState>(
                builder: (context, state) {
                  final allProducts =
                      state is ProductLoadSuccess
                          ? state.products
                          : <Product>[];

                  return ElevatedButton(
                    onPressed: () => _confirmSelection(allProducts),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Xong ($_totalSelectedCount)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // Thanh tìm kiếm
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 12.0),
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
              onSubmitted: (value) {
                setState(() {
                  _currentSearchTerm = value;
                });
                context.read<ProductBloc>().add(
                  FetchProducts(isRefreshing: true, searchTerm: value),
                );
              },
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  // Widget cho một item hàng hóa
  Widget _buildProductListItem(Product product) {
    final bool inStock = (product.stockQuantity ?? 0) > 0;
    final price =
        product.salesPrice != null
            ? NumberFormat.decimalPattern('vi_VN').format(product.salesPrice)
            : '0';

    final selectedQty = _selectedQuantities[product.id] ?? 0;
    final bool isSelected = selectedQty > 0;

    return Container(
      // ✅ Highlight nếu đã chọn
      decoration: BoxDecoration(
        color:
            (widget.isPickerMode && isSelected)
                ? Colors.blue.shade50
                : Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: ListTile(
        leading: Stack(
          children: [
            Icon(Icons.inventory_2_outlined, size: 40, color: Colors.grey),
            // ✅ Hiển thị icon edit nếu đã chọn
            if (widget.isPickerMode && isSelected)
              Positioned(
                top: 0,
                left: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, size: 12, color: Colors.white),
                ),
              ),
          ],
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${product.productCode ?? '---'} • $price/${product.unit ?? 'Cái'}',
            ),
            Text(
              (inStock || product.nature == 'Dịch vụ')
                  ? 'Còn hàng'
                  : 'Hết hàng',
              style: TextStyle(
                color:
                    (inStock || product.nature == 'Dịch vụ')
                        ? Colors.green
                        : Colors.red,
              ),
            ),
          ],
        ),
        // ✅ Hiển thị nút +/- hoặc số tồn kho
        trailing:
            widget.isPickerMode
                ? ((inStock || product.nature == 'Dịch vụ')
                    ? _buildQuantityControls(
                      product,
                    ) // Hiện nút cộng trừ nếu là Picker
                    : Text(
                      '${product.stockQuantity}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ))
                : const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () async {
          if (widget.isPickerMode) {
            if (!inStock && product.nature != 'Dịch vụ') {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${product.name} đã hết hàng!'),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }
            _incrementQuantity(product.id);
          } else {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: product),
              ),
            );
            if (result == 'back') {
              context.read<ProductBloc>().add(
                const FetchProducts(isRefreshing: true),
              );
            }
          }
        },
      ),
    );
  }

  Widget _buildQuantityControls(Product product) {
    final selectedQty = _selectedQuantities[product.id] ?? 0;

    if (selectedQty == 0) {
      return IconButton(
        icon: const Icon(Icons.add_circle_outline, color: Colors.blue),
        onPressed: () => _incrementQuantity(product.id),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.shade200),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove_circle_outline, color: Colors.grey),
            iconSize: 24,
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
            onPressed: () => _decrementQuantity(product.id),
          ),
          Container(
            constraints: const BoxConstraints(),
            alignment: Alignment.center,
            child: Text(
              '$selectedQty',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.blue),
            iconSize: 24,
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
            onPressed: () => _incrementQuantity(product.id),
          ),
        ],
      ),
    );
  }
}
