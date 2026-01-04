import 'package:crm_flutter_app/features/customer/model/customer_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class CustomerTypeSelectionScreen extends StatefulWidget {
  final List<CustomerType> initiallySelectedTypes;

  const CustomerTypeSelectionScreen({
    Key? key,
    this.initiallySelectedTypes = const [],
  }) : super(key: key);

  @override
  State<CustomerTypeSelectionScreen> createState() =>
      _CustomerTypeSelectionScreenState();
}

class _CustomerTypeSelectionScreenState
    extends State<CustomerTypeSelectionScreen> {
  final List<CustomerType> _allCustomerTypes = [
    CustomerType(id: 1, name: 'Khách hàng bán lẽ', code: 'KHBL'),
    CustomerType(id: 2, name: 'Khách hàng dự án', code: 'KHDA'),
  ];

  late List<CustomerType> _tempSelectedTypes;
  late List<CustomerType> _filteredCustomerTypes;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Tạo list mới và chỉ thêm các item có trong _allCustomerTypes
    _tempSelectedTypes = [];
    for (var initialType in widget.initiallySelectedTypes) {
      // Tìm CustomerType tương ứng trong _allCustomerTypes dựa trên name
      final matchingType = _allCustomerTypes.firstWhere(
        (type) => type.name == initialType.name,
        orElse: () => initialType, // Nếu không tìm thấy, giữ nguyên
      );
      if (!_tempSelectedTypes.contains(matchingType)) {
        _tempSelectedTypes.add(matchingType);
      }
    }

    print(
      '🔵 [CustomerTypeSelection] Initial types: ${_tempSelectedTypes.map((t) => t.name).join(", ")}',
    );
    _filteredCustomerTypes = List.from(_allCustomerTypes);
  }

  void _filterCustomerTypes() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCustomerTypes =
          _allCustomerTypes.where((type) {
            final nameLower = type.name.toLowerCase();
            final codeLower = type.code!.toLowerCase();
            return nameLower.contains(query) || codeLower.contains(query);
          }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Loại khách hàng'),
        leading: TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy', style: TextStyle(color: Colors.black)),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) => _filterCustomerTypes(),
              decoration: InputDecoration(
                hintText: 'Nhập tên hoặc mã loại khách hàng',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[200],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredCustomerTypes.length,
                itemBuilder: (context, index) {
                  final customerType = _filteredCustomerTypes[index];
                  final isSelected = _tempSelectedTypes.any(
                    (selected) => selected.id == customerType.id,
                  );

                  return Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 1.0,
                          color: Colors.grey.shade300,
                        ),
                      ),
                    ),
                    child: CheckboxListTile(
                      title: Text(customerType.name),
                      subtitle: Text(customerType.code!),
                      value: isSelected,
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
                            if (!_tempSelectedTypes.any(
                              (t) => t.id == customerType.id,
                            )) {
                              _tempSelectedTypes.add(customerType);
                              print('✅ Thêm: ${customerType.name}');
                            }
                          } else {
                            _tempSelectedTypes.removeWhere(
                              (t) => t.id == customerType.id,
                            );
                            print('❌ Xóa: ${customerType.name}');
                            _tempSelectedTypes.remove(customerType);
                          }
                          print(
                            '📋 Selected: ${_tempSelectedTypes.map((t) => t.name).join(", ")}',
                          );
                        });
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: ElevatedButton(
            onPressed: () {
              print(
                '🔵 [CustomerTypeSelection] Trả về: ${_tempSelectedTypes.map((t) => t.name).join(", ")}',
              );

              Navigator.of(context).pop(_tempSelectedTypes);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              'Xong (${_tempSelectedTypes.length})',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}
