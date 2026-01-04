import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/bloc/product_event.dart';
import 'package:crm_flutter_app/features/product/bloc/product_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _productCodeController = TextEditingController();
  final _nameController = TextEditingController();
  final _salesDescriptionController = TextEditingController();
  final _originController = TextEditingController();
  final _salesPriceController = TextEditingController();
  final _salesPrice1Controller = TextEditingController();
  final _salesPrice2Controller = TextEditingController();
  final _fixedSalesPriceController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _warrantyPeriodController = TextEditingController(
    text: '0',
  ); // Mặc định là 0
  final _warrantyContentController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Biến state cho các switch
  bool _isSalesPriceAfterTax = false;
  bool _defaultRecordBeforeTax = false;
  bool _isShared = false;

  // BiN cho dropdown bảo hành
  String _warrantyUnit = 'Tháng';

  // --- THÊM CÁC BIẾN LƯU TRỮ GIÁ TRỊ TỪ DROPDOWN ---
  String? _selectedProductType;
  String _selectedNature = 'Hàng hóa'; // Gán giá trị mặc định
  String? _selectedUnit;
  String? _selectedWarehouse;
  String? _selectedBrand;
  String? _selectedVatTax;

  final List<String> _natures = ['Hàng hóa', 'Dịch vụ', 'Thành phẩm'];

  final List<String> _units = [
    'Bao',
    'Bình',
    'Bộ',
    'Cái',
    'Cây',
    'Chai',
    'Chiếc',
    'Cuốn',
    'Cuộn',
    'Điếu',
    'Gói',
    'Hộp',
    'Két',
    'Kg',
    'Khối',
    'Lần',
    'Lít',
    'Lọ',
    'm2',
    'm3',
    'ml',
    'Thùng',
    'Túi',
    'Tuýp',
    'Vỉ',
    'Viên',
    'Tấn',
    'Tạ',
    'Yến',
  ];

  final List<String> _vatTaxs = ['0%', '5%', '8%', '10%', 'KCT', 'KKKNT'];

  @override
  void dispose() {
    _productCodeController.dispose();
    _nameController.dispose();
    _salesDescriptionController.dispose();
    _originController.dispose();
    _salesPriceController.dispose();
    _salesPrice1Controller.dispose();
    _salesPrice2Controller.dispose();
    _fixedSalesPriceController.dispose();
    _purchasePriceController.dispose();
    _costPriceController.dispose();
    _warrantyPeriodController.dispose();
    _warrantyContentController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _onSave() {
    // 1. Validation (Kiểm tra)
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập Tên hàng hóa'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 2. Thu thập dữ liệu
    final productData = {
      'productCode': _productCodeController.text.trim(),
      'name': _nameController.text.trim(),
      'productType': _selectedProductType,
      'nature': _selectedNature,
      'unit': _selectedUnit,
      'salesDescription': _salesDescriptionController.text.trim(),
      'origin': _originController.text.trim(),
      'defaultWarehouse': _selectedWarehouse,
      'brand': _selectedBrand,
      'salesPrice': double.tryParse(_salesPriceController.text),
      'salesPrice1': double.tryParse(_salesPrice1Controller.text),
      'salesPrice2': double.tryParse(_salesPrice2Controller.text),
      'fixedSalesPrice': double.tryParse(_fixedSalesPriceController.text),
      'purchasePrice': double.tryParse(_purchasePriceController.text),
      'isSalesPriceAfterTax': _isSalesPriceAfterTax,
      'vatTax': _selectedVatTax,
      'defaultRecordBeforeTax': _defaultRecordBeforeTax,
      'costPrice': double.tryParse(_costPriceController.text),
      'warrantyPeriod': int.tryParse(_warrantyPeriodController.text),
      'warrantyUnit': _warrantyUnit,
      'warrantyContent': _warrantyContentController.text.trim(),
      'description': _descriptionController.text.trim(),
      'isShared': _isShared,
    };

    // 3. Gửi Event
    context.read<ProductBloc>().add(CreateProduct(productData));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductBloc, ProductState>(
      listener: (context, state) {
        if (state is ProductCreationLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is ProductCreationSuccess) {
          Navigator.of(context).pop(); // Tắt dialog
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Thêm hàng hóa thành công!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true); // Trả về true
        } else if (state is ProductCreationFailure) {
          Navigator.of(context).pop(); // Tắt dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          // Nút "Hủy"
          leading: TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text(
              'Hủy',
              style: TextStyle(color: Colors.black, fontSize: 16),
            ),
          ),
          title: const Text(
            'Thêm hàng hóa',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Vùng chọn ảnh ---
              _buildImagePicker(),

              // --- Phần 1: Thông tin chung ---
              _buildSectionHeader("THÔNG TIN CHUNG"),
              _buildTextField(
                label: "Mã hàng hóa",
                controller: _productCodeController,
              ),
              _buildTextField(
                label: "Tên hàng hóa",
                controller: _nameController,
                isRequired: true,
              ),
              _buildSelectionRow(
                "Loại hàng hóa",
                value: _selectedProductType,
                onTap: () {
                  // TODO: Mở bottom sheet chọn
                },
              ),
              _buildSelectionRow(
                "Tính chất",
                value: _selectedNature,
                isRequired: true,
                onTap: () async {
                  final result = await _showSelectionSheet<String>(
                    context,
                    'Tính chất *',
                    _natures,
                    _selectedNature,
                  );
                  if (result != null) setState(() => _selectedNature = result);
                },
              ),
              _buildSelectionRow(
                "Đơn vị tính chính",
                value: _selectedUnit,
                onTap: () async {
                  final result = await _showSelectionSheet<String>(
                    context,
                    'Đơn vị tính chính',
                    _units,
                    _selectedUnit,
                  );
                  if (result != null) setState(() => _selectedUnit = result);
                },
              ),
              _buildTextField(
                label: "Diễn giải khi bán",
                controller: _salesDescriptionController,
              ),
              _buildTextField(
                label: "Nguồn gốc",
                controller: _originController,
              ),
              _buildSelectionRow(
                "Kho ngầm định",
                value: _selectedWarehouse,
                onTap: () {
                  // TODO: Mở bottom sheet chọn
                },
              ),
              _buildSelectionRow(
                "Thương hiệu",
                value: _selectedBrand,
                onTap: () {
                  // TODO: Mở bottom sheet chọn
                },
              ),

              _buildSectionHeader("THÔNG TIN GIÁ"),
              _buildTextField(
                label: "Đơn giá bán",
                controller: _salesPriceController,
                keyboardType: TextInputType.number,
              ),
              _buildTextField(
                label: "Đơn giá bán 1",
                controller: _salesPrice1Controller,
                keyboardType: TextInputType.number,
              ),
              _buildTextField(
                label: "Đơn giá bán 2",
                controller: _salesPrice2Controller,
                keyboardType: TextInputType.number,
              ),
              _buildTextField(
                label: "Đơn giá bán cố định",
                controller: _fixedSalesPriceController,
                keyboardType: TextInputType.number,
              ),
              _buildTextField(
                label: "Đơn giá mua",
                controller: _purchasePriceController,
                keyboardType: TextInputType.number,
              ),
              _buildSwitchRow(
                "Giá bán là đơn giá sau thuế",
                _isSalesPriceAfterTax,
                (newValue) => setState(() => _isSalesPriceAfterTax = newValue),
              ),
              _buildSelectionRow(
                "Thuế GTGT",
                value: _selectedVatTax,
                onTap: () async {
                  final result = await _showSelectionSheet<String>(
                    context,
                    'Thuế GTGT',
                    _vatTaxs,
                    _selectedVatTax,
                  );
                  if (result != null) setState(() => _selectedVatTax = result);
                },
              ),
              _buildSwitchRow(
                "Ngầm định ghi nhận DS trước thuế",
                _defaultRecordBeforeTax,
                (newValue) =>
                    setState(() => _defaultRecordBeforeTax = newValue),
              ),
              _buildTextField(
                label: "Đơn giá chi phí",
                controller: _costPriceController,
                keyboardType: TextInputType.number,
              ),

              _buildSectionHeader("THÔNG TIN BẢO HÀNH"),
              _buildWarrantyRow(), // Đã có controller
              _buildTextField(
                label: "Nội dung bảo hành",
                controller: _warrantyContentController,
              ),

              _buildSectionHeader("THÔNG TIN MÔ TẢ"),
              _buildTextField(
                label: "Mô tả",
                controller: _descriptionController,
                maxLines: 3,
              ),

              _buildSectionHeader("THÔNG TIN HỆ THỐNG"),
              _buildSwitchRow("Dùng chung", _isShared, (newValue) {
                setState(() => _isShared = newValue);
              }),

              // --- Nút rút gọn ---
              Center(
                child: TextButton(
                  onPressed: () {},
                  child: const Text(
                    "Hiển thị thông tin rút gọn",
                    style: TextStyle(color: Colors.blue, fontSize: 16),
                  ),
                ),
              ),

              // Khoảng trống để không bị nút "Lưu" che
              const SizedBox(height: 80),
            ],
          ),
        ),
        // Nút "Lưu" luôn ở dưới cùng
        bottomNavigationBar: BottomAppBar(
          color: Colors.white,
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
            child: ElevatedButton(
              onPressed: () {
                _onSave();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Lưu',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- CÁC WIDGET HỖ TRỢ ---

  // Widget cho phần chọn ảnh
  Widget _buildImagePicker() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      alignment: Alignment.center,
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.grey[200],
            child: Icon(
              Icons.image_outlined,
              size: 50,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Thêm',
            style: TextStyle(color: Colors.blue, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Future<T?> _showSelectionSheet<T>(
    BuildContext context,
    String title,
    List<T> items,
    T? initialValue,
  ) async {
    return await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      builder:
          (ctx) => ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16.0),
              topRight: Radius.circular(16.0),
            ),
            child: Container(
              color: Colors.white,
              child: _SelectionSheet<T>(
                title: title,
                items: items,
                displayItem:
                    (item) =>
                        item.toString(), // Cần generic hơn nếu T không phải String
                selectedValue: initialValue,
              ),
            ),
          ),
    );
  }

  // Widget cho tiêu đề của 1 mục (ví dụ: THÔNG TIN CHUNG)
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

  // Widget cho một trường văn bản (TextField)
  Widget _buildTextField({
    String? label,
    TextEditingController? controller,
    bool isRequired = false,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
      child: TextFormField(
        keyboardType: keyboardType,
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label ?? '---'),
              if (isRequired)
                const Text(' *', style: TextStyle(color: Colors.red)),
            ],
          ),
          border: const UnderlineInputBorder(),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.blue),
          ),
        ),
      ),
    );
  }

  // Widget cho một hàng chọn (có mũi tên >)
  Widget _buildSelectionRow(
    String label, {
    String? value,
    bool isRequired = false,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 4.0,
      ),
      title: RichText(
        text: TextSpan(
          text: label,
          style: TextStyle(color: Colors.grey[600], fontSize: 16),
          children: [
            if (isRequired)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red, fontSize: 16),
              ),
          ],
        ),
      ),
      subtitle:
          (value != null)
              ? Text(
                value,
                style: const TextStyle(color: Colors.black, fontSize: 16),
              )
              : null,
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey[400],
      ),
      onTap: onTap,
    );
  }

  // Widget cho một hàng có công tắc (Switch)
  Widget _buildSwitchRow(String label, bool value, Function(bool) onChanged) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 4.0,
      ),
      title: Text(
        label,
        style: const TextStyle(color: Colors.black, fontSize: 16),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue,
      ),
    );
  }

  // Widget tùy chỉnh cho hàng "Thời hạn bảo hành"
  Widget _buildWarrantyRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Thời hạn bảo hành",
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
          Row(
            children: [
              // Ô nhập số
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: _warrantyPeriodController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    border: UnderlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(vertical: 8.0),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Dropdown chọn đơn vị
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  value: _warrantyUnit,
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _warrantyUnit = newValue;
                      });
                    }
                  },
                  items:
                      <String>[
                        'Tháng',
                        'Ngày',
                        'Năm',
                      ].map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                  decoration: const InputDecoration(
                    border: UnderlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final String Function(T) displayItem; // Thêm displayItem
  final T? selectedValue;

  const _SelectionSheet({
    super.key,
    required this.title,
    required this.items,
    required this.displayItem, // Cần có
    this.selectedValue,
  });

  @override
  State<_SelectionSheet<T>> createState() => _SelectionSheetState<T>();
}

class _SelectionSheetState<T> extends State<_SelectionSheet<T>> {
  late List<T> _filteredItems;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _searchController.addListener(_filterItems);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredItems =
          widget.items.where((item) {
            return widget.displayItem(item).toLowerCase().contains(query);
          }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Tìm kiếm',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _filteredItems.length,
                itemBuilder: (context, index) {
                  final item = _filteredItems[index];
                  final isSelected = item == widget.selectedValue;
                  return ListTile(
                    title: Text(widget.displayItem(item)),
                    trailing:
                        isSelected
                            ? const Icon(Icons.check, color: Colors.blue)
                            : null,
                    onTap: () {
                      Navigator.of(context).pop(item);
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
