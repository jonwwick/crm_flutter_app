import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/features/contact/views/list_contact_sreen.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/view/list_customer_sceen.dart';
import 'package:crm_flutter_app/features/lead/model/lead_model.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_event.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_state.dart';
import 'package:crm_flutter_app/features/opportunity/view/edit_opportunity_product_local_screen.dart';
import 'package:crm_flutter_app/features/opportunity/view/edit_opportunity_product_screen.dart';
import 'package:crm_flutter_app/features/opportunity/view/opportunity_detail_screen.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:crm_flutter_app/features/product/view/stock_lookup_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_event.dart';
import 'package:crm_flutter_app/location/bloc/location_state.dart';
import 'package:crm_flutter_app/location/models/country_model.dart';
import 'package:crm_flutter_app/location/models/province_model.dart';
import 'package:crm_flutter_app/location/models/ward_model.dart';
import 'package:crm_flutter_app/utils/format_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

enum OpportunitySourceType {
  lead,
  contact,
  customer,
  none, // Khi không có nguồn cụ thể
}

class AddOpportunityScreen extends StatefulWidget {
  final Lead? lead;
  final Customer? customer;
  final OpportunitySourceType sourceType;
  final bool isFromVisit;

  const AddOpportunityScreen({
    super.key,
    this.lead,
    this.customer,
    this.sourceType = OpportunitySourceType.none,
    this.isFromVisit = false,
  });

  @override
  State<AddOpportunityScreen> createState() => _AddOpportunityScreenState();
}

class _AddOpportunityScreenState extends State<AddOpportunityScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _opportunityNameController =
      TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _fullAddressController = TextEditingController();
  final TextEditingController _opportunityCodeController =
      TextEditingController();
  final TextEditingController _successRate = TextEditingController();
  final TextEditingController _expectedRevenue = TextEditingController();

  Customer? _selectedCustomer;
  List<Contact> _selectedContacts = [];
  String? _initialContactName;
  String? _initialCustomerName;
  DateTime? _expectedCloseDate;
  String? _selectedOpportunityType;
  String? _selectedProductType;
  String? _selectedStage;
  String? _selectedSource;
  String? _selectedSalesCampaign;
  String? _selectedSalesProject;
  Country? _selectedCountry;
  Province? _selectedProvince;
  Ward? _selectedWard;
  String? _selectedPartner;

  // Biến lưu dữ liệu address từ Lead/Customer
  String? _initialCountryName;
  String? _initialProvinceName;
  String? _initialWardName;
  String? _initialStreet;
  String? _initialFullAddress;

  // Flag để track việc prefill address
  bool _hasPrefilledAddress = false;
  bool _didFetchInitialProvinces = false;
  bool _didFetchInitialWards = false;

  // Giả định các danh sách lựa chọn
  final List<String> _opportunityTypes = [
    'Bán hàng mới',
    'Gia hạn hợp đồng',
    'Bán thêm/Bán chéo',
  ];
  final List<String> _productTypes = [
    'Sản phẩm A',
    'Sản phẩm B',
    'Dịch vụ X',
    'Dịch vụ Y',
  ];
  final List<String> _stages = [
    'Mở đầu',
    'Phân tích nhu cầu',
    'Đề xuất giải pháp',
    'Đàm phán',
    'Chốt đơn',
  ];
  final List<String> _sources = [
    'Marketing',
    'Giới thiệu',
    'Cold Call',
    'Website',
  ];
  final List<String> _salesCampaigns = ['Chiến dịch Tết', 'Ưu đãi hè'];
  final List<String> _salesProjects = ['Dự án lớn 1', 'Dự án nhỏ 2'];
  final List<String> _partners = ['Đối tác A', 'CTV B'];

  bool _isShared = false;
  bool _isExpanded = true; // Mặc định mở rộng

  late TabController _tabController;

  //danh sách sản phẩm đã chọn
  List<Map<String, dynamic>> _selectedProducts = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<LocationBloc>().add(FetchCountries());
    _streetController.addListener(_updateFullAddress);
    _successRate.addListener(_formatPercentage);
    _prefillForm();
  }

  void _prefillForm() {
    // 1. Thiết lập các giá trị mặc định chung
    _expectedCloseDate = DateTime.now().add(const Duration(days: 30));
    _selectedStage = 'Mở đầu';

    // ----------------------------------------------------------------------
    // ƯU TIÊN 1: Có thông tin CUSTOMER
    // (Dùng cho: Từ màn hình Visit, hoặc sau khi Convert Lead -> Customer)
    // ----------------------------------------------------------------------
    if (widget.customer != null) {
      _selectedCustomer = widget.customer;

      // ✅ SỬA LỖI: Lấy tên từ Customer (vì đã có Customer), không lấy từ Lead
      _initialCustomerName = widget.customer!.name;

      _customerController.text = widget.customer!.name ?? '';
      _opportunityNameController.text =
          'Đơn hàng bán cho ${widget.customer!.name}';

      // ✅ SỬA LỖI: Logic lấy mô tả an toàn
      // Lấy mô tả Customer trước. Nếu rỗng thì kiểm tra Lead (nếu có Lead)
      String description = widget.customer!.description ?? '';
      if (description.isEmpty) {
        // Kiểm tra an toàn: chỉ truy cập widget.lead khi nó khác null
        if (widget.lead != null && widget.lead!.description != null) {
          description = widget.lead!.description!;
        }
      }
      _descriptionController.text = description;

      // Điền địa chỉ từ Customer
      if (widget.customer!.addresses.isNotEmpty) {
        final address = widget.customer!.addresses.first;
        _fillAddressData(address);
      }
    }
    // ----------------------------------------------------------------------
    // ƯU TIÊN 2: Chỉ có LEAD (Chưa có Customer)
    // (Dùng cho: Tạo cơ hội trực tiếp từ Lead)
    // ----------------------------------------------------------------------
    else if (widget.lead != null) {
      // Logic cũ của bạn cho Lead, giữ nguyên nhưng sắp xếp lại cho gọn
      final lead = widget.lead!; // Đã check null ở if nên an toàn

      final customerName =
          (lead.organization != null && lead.organization!.isNotEmpty)
              ? lead.organization!
              : lead.fullName;

      final contactName = lead.fullName;

      if (widget.sourceType == OpportunitySourceType.contact) {
        _initialContactName = contactName;
        _contactController.text = contactName;
        _opportunityNameController.text = 'Đơn hàng bán cho $contactName';
      } else if (widget.sourceType == OpportunitySourceType.customer) {
        _initialCustomerName = customerName;
        _customerController.text = customerName;
        _opportunityNameController.text = 'Đơn hàng bán cho $customerName';
      } else {
        // Mặc định hoặc sourceType == lead
        _contactController.text = lead.fullName;
        _customerController.text = lead.organization ?? '';
        _opportunityNameController.text = 'Đơn hàng bán cho ${lead.fullName}';
      }

      _descriptionController.text = lead.description ?? '';

      if (lead.addresses.isNotEmpty) {
        final address = lead.addresses.first;
        _fillAddressData(address);
      }
    }

    print('✅ [AddOpportunity] Prefill text fields hoàn tất');
  }

  // Hàm phụ trợ để điền địa chỉ (tránh lặp code)
  void _fillAddressData(dynamic address) {
    // Lưu ý: Đảm bảo Address của Lead và Customer có cùng tên trường
    _initialCountryName = address.country;
    _initialProvinceName = address.province;
    _initialWardName = address.ward;
    _initialStreet = address.street;
    _initialFullAddress = address.fullAddress;

    _streetController.text = _initialStreet ?? '';
    _fullAddressController.text = _initialFullAddress ?? '';
  }

  @override
  void dispose() {
    _tabController.dispose();
    _streetController.removeListener(_updateFullAddress);
    _customerController.dispose();
    _opportunityNameController.dispose();
    _contactController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _streetController.dispose();
    _fullAddressController.dispose();
    _opportunityCodeController.dispose();
    _successRate.removeListener(_formatPercentage);
    _expectedRevenue.dispose();

    super.dispose();
  }

  void _formatPercentage() {
    String text = _successRate.text;

    // Xóa '%' cũ nếu có
    text = text.replaceAll('%', '');

    // Nếu rỗng, không làm gì
    if (text.isEmpty) return;

    // Chỉ giữ số
    String digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty) {
      _successRate.text = '';
      return;
    }

    // Giới hạn 0-100
    int value = int.parse(digitsOnly);
    if (value > 100) value = 100;

    // Thêm '%' và cập nhật
    String newText = '$value%';

    // Chỉ cập nhật nếu khác với text hiện tại (tránh infinite loop)
    if (_successRate.text != newText) {
      _successRate.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length - 1),
      );
    }
  }

  void _updateFullAddress() {
    final parts = <String>[];

    if (_streetController.text.isNotEmpty) {
      parts.add(_streetController.text);
    }
    if (_selectedWard != null) {
      parts.add(_selectedWard!.name);
    }
    if (_selectedProvince != null) {
      parts.add(_selectedProvince!.name);
    }
    if (_selectedCountry != null) {
      parts.add(_selectedCountry!.commonName);
    }

    _fullAddressController.text = parts.join(', ');
  }

  Future<Country?> _showCountrySelectionSheet(
    BuildContext context,
    List<Country> countries,
  ) async {
    return await showModalBottomSheet<Country>(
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
              child: _SelectionSheet<Country>(
                title: 'Quốc gia',
                items: countries,
                displayItem: (country) => country.commonName,
                selectedValue: _selectedCountry,
              ),
            ),
          ),
    );
  }

  // Bottom sheet chọn Province
  Future<Province?> _showProvinceSelectionSheet(
    BuildContext context,
    List<Province> provinces,
  ) async {
    if (provinces.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đang tải danh sách tỉnh/thành phố...')),
      );
      return null;
    }

    return await showModalBottomSheet<Province>(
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
              child: _SelectionSheet<Province>(
                title: 'Tỉnh/Thành phố',
                items: provinces,
                displayItem: (province) => province.name,
                selectedValue: _selectedProvince,
              ),
            ),
          ),
    );
  }

  // Bottom sheet chọn Ward
  Future<Ward?> _showWardSelectionSheet(
    BuildContext context,
    List<Ward> wards,
  ) async {
    if (wards.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đang tải danh sách quận/huyện/xã...')),
      );
      return null;
    }

    return await showModalBottomSheet<Ward>(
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
              child: _SelectionSheet<Ward>(
                title: 'Quận/Huyện/Phường/Xã',
                items: wards,
                displayItem: (ward) => ward.name,
                selectedValue: _selectedWard,
              ),
            ),
          ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _expectedCloseDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _expectedCloseDate) {
      setState(() {
        _expectedCloseDate = picked;
      });
    }
  }

  void _updateAddressSelectionsFromState(LocationState locationState) {
    if (_hasPrefilledAddress) return; // Đã prefill rồi

    bool needsSetState = false;

    // 1. TÌM COUNTRY
    if (_selectedCountry == null &&
        _initialCountryName != null &&
        locationState.countries.isNotEmpty) {
      try {
        _selectedCountry = locationState.countries.firstWhere(
          (c) => c.commonName == _initialCountryName,
        );
        needsSetState = true;
        print(
          '✅ [AddOpportunity] Tìm thấy country: ${_selectedCountry!.commonName}',
        );

        // Fetch provinces
        if (!_didFetchInitialProvinces) {
          context.read<LocationBloc>().add(
            FetchProvinces(_selectedCountry!.id, AddressType.billing),
          );
          _didFetchInitialProvinces = true;
        }
      } catch (e) {
        print(
          '❌ [AddOpportunity] Không tìm thấy country: $_initialCountryName',
        );
      }
    }

    // 2. TÌM PROVINCE
    if (_selectedProvince == null &&
        _selectedCountry != null &&
        _initialProvinceName != null &&
        locationState.billingProvinces.isNotEmpty) {
      try {
        _selectedProvince = locationState.billingProvinces.firstWhere(
          (p) =>
              p.name.toLowerCase().contains(
                _initialProvinceName!.toLowerCase(),
              ) &&
              p.countryId == _selectedCountry!.id,
        );
        needsSetState = true;
        print(
          '✅ [AddOpportunity] Tìm thấy province: ${_selectedProvince!.name}',
        );

        // Fetch wards
        if (!_didFetchInitialWards) {
          context.read<LocationBloc>().add(
            FetchWards(_selectedProvince!.id, AddressType.billing),
          );
          _didFetchInitialWards = true;
        }
      } catch (e) {
        print(
          '❌ [AddOpportunity] Không tìm thấy province: $_initialProvinceName',
        );
      }
    }

    // 3. TÌM WARD
    if (_selectedWard == null &&
        _selectedProvince != null &&
        _initialWardName != null &&
        locationState.billingWards.isNotEmpty) {
      try {
        _selectedWard = locationState.billingWards.firstWhere(
          (w) =>
              w.name.toLowerCase().contains(_initialWardName!.toLowerCase()) &&
              w.provinceId == _selectedProvince!.id,
        );
        needsSetState = true;
        print('✅ [AddOpportunity] Tìm thấy ward: ${_selectedWard!.name}');
      } catch (e) {
        print('❌ [AddOpportunity] Không tìm thấy ward: $_initialWardName');
      }
    }

    // Kiểm tra xem đã prefill xong chưa
    bool allDone =
        (_initialCountryName == null || _selectedCountry != null) &&
        (_initialProvinceName == null || _selectedProvince != null) &&
        (_initialWardName == null || _selectedWard != null);

    if (allDone) {
      _hasPrefilledAddress = true;
      print('✅ [AddOpportunity] Prefill address objects hoàn tất!');
      // Cập nhật full address một lần cuối
      _updateFullAddress();
    } else {
      print('⏳ [AddOpportunity] Đang chờ thêm dữ liệu address...');
    }

    if (needsSetState && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
    }
  }

  void _onSave() {
    // 1. Validate dữ liệu bắt buộc
    if (_opportunityNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập Tên Cơ hội bán hàng'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedStage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn Giai đoạn'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_expectedCloseDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn Ngày kỳ vọng/Kết thúc'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 2. Xử lý success_rate (xóa ký tự '%')
    int? successRate;
    if (_successRate.text.isNotEmpty) {
      final cleanedRate = _successRate.text.replaceAll('%', '');
      successRate = int.tryParse(cleanedRate);
    }

    // 3. Xử lý amount
    double? amount;
    if (_amountController.text.isNotEmpty) {
      amount = double.tryParse(_amountController.text.replaceAll('.', ''));
    }

    final rawExpectedRevenue = _expectedRevenue.text.replaceAll('.', '');

    // 4. Thu thập dữ liệu opportunity
    final opportunityData = {
      'opportunity_name': _opportunityNameController.text.trim(),
      'stage': _selectedStage,
      'expected_close_date':
          _expectedCloseDate!.toIso8601String().split(
            'T',
          )[0], // Chỉ lấy phần date,
      'expected_revenue': rawExpectedRevenue,
      if (_selectedProducts.isNotEmpty)
        'products':
            _selectedProducts.map((p) {
              // Tính toán lại để đảm bảo dữ liệu đúng
              final unitPrice = (p['unitPrice'] as num?)?.toDouble() ?? 0.0;
              final quantity = (p['quantity'] as num?)?.toInt() ?? 0;
              final discountRate =
                  (p['discountRate'] as num?)?.toDouble() ?? 0.0;
              final discount = (p['discount'] as num?)?.toDouble() ?? 0.0;
              final taxAmount = (p['taxAmount'] as num?)?.toDouble() ?? 0.0;

              // Tính subtotal và total
              final subtotal = unitPrice * quantity;
              final totalAmount = subtotal - discount + taxAmount;

              return {
                'productId': p['productId'],
                'quantity': quantity,
                'unitPrice': unitPrice,
                'unit': p['unit'] ?? 'Cái', // ✅ Thêm đơn vị tính
                'discountRate': discountRate, // ✅ Tỷ lệ chiết khấu (%)
                'discount': discount, // ✅ Tiền chiết khấu
                'taxRate':
                    p['taxRate'] ?? '- Không chọn -', // ✅ Thuế suất (string)
                'taxAmount': taxAmount, // ✅ Tiền thuế
                'subtotal': subtotal, // ✅ Thành tiền (trước CK và thuế)
                'totalAmount': totalAmount, // ✅ Tổng tiền (sau CK và thuế)
              };
            }).toList(),
      // Dữ liệu không bắt buộc
      if (_selectedCustomer != null) 'customer_id': _selectedCustomer!.id,

      // ✅ Gửi contactIds dưới dạng array
      'contactIds': _selectedContacts.map((c) => c.id).toList(),
      if (amount != null) 'amount': amount,
      if (_descriptionController.text.isNotEmpty)
        'description': _descriptionController.text.trim(),
      if (_selectedOpportunityType != null)
        'opportunity_type': _selectedOpportunityType,
      if (_selectedProductType != null) 'product_type': _selectedProductType,
      if (_selectedSource != null) 'source': _selectedSource,
      if (_selectedSalesCampaign != null)
        'sales_campaign': _selectedSalesCampaign,
      if (_selectedSalesProject != null) 'sales_project': _selectedSalesProject,
      if (successRate != null) 'success_rate': successRate,
      if (_opportunityCodeController.text.isNotEmpty)
        'opportunity_code': _opportunityCodeController.text.trim(),
      'is_shared': _isShared,
    };

    // 5. Thêm thông tin chuyển đổi từ Lead
    if (widget.lead != null) {
      switch (widget.sourceType) {
        case OpportunitySourceType.contact:
          opportunityData['sourceType'] = 'contact';
          break;
        case OpportunitySourceType.customer:
          opportunityData['sourceType'] = 'customer';
          break;
        case OpportunitySourceType.lead:
          opportunityData['sourceType'] = 'lead';
          break;
        default:
          opportunityData['sourceType'] = 'customer'; // Fallback
      }
      opportunityData['sourceId'] = widget.lead!.id;
    }

    // 6. Thêm dữ liệu địa chỉ
    final hasAddressData =
        _selectedCountry != null ||
        _selectedProvince != null ||
        _selectedWard != null ||
        _streetController.text.isNotEmpty ||
        _fullAddressController.text.isNotEmpty;

    if (hasAddressData) {
      final addressData = <String, dynamic>{'type': 'primary'};

      if (_selectedCountry != null) {
        addressData['country'] = _selectedCountry!.commonName;
      }
      if (_selectedProvince != null) {
        addressData['province'] = _selectedProvince!.name;
      }
      if (_selectedWard != null) {
        addressData['ward'] = _selectedWard!.name;
      }
      if (_streetController.text.isNotEmpty) {
        addressData['street'] = _streetController.text.trim();
      }
      if (_fullAddressController.text.isNotEmpty) {
        addressData['full_address'] = _fullAddressController.text.trim();
      }

      opportunityData['address'] = addressData;
    }

    // 7. Debug: In ra dữ liệu trước khi gửi
    print('📤 [AddOpportunity] Dữ liệu gửi lên:');
    print(opportunityData);

    // 8. Gửi event đến Bloc (TODO: Tạo OpportunityBloc)
    // context.read<OpportunityBloc>().add(
    //   CreateOpportunity(opportunityData),
    // );

    // TODO: Xử lý response từ backend
    // Khi thành công: Pop màn hình và trả về true
    // Khi thất bại: Hiển thị lỗi

    // Giả lập API call
    context.read<OpportunityBloc>().add(CreateOpportunity(opportunityData));
  }

  double _calculateTotalAmount() {
    double total = 0;
    for (var product in _selectedProducts) {
      final price = (product['unitPrice'] as num?)?.toDouble() ?? 0.0;
      final qty = (product['quantity'] as num?)?.toInt() ?? 0;
      final discount = (product['discount'] as num?)?.toDouble() ?? 0.0;
      final tax = (product['taxAmount'] as num?)?.toDouble() ?? 0.0;

      final itemTotal = (price * qty) - discount + tax;
      total += itemTotal;
    }
    return total;
  }

  // Hàm cập nhật số tiền vào TextField
  void _updateAmountField() {
    final total = _calculateTotalAmount();

    // ✅ SỬA ĐỔI: Sử dụng _currencyFormatter để định dạng tiền tệ (thêm dấu chấm)
    if (total > 0) {
      _amountController.text = _currencyFormatter.format(total);
    } else {
      _amountController.text = '';
    }

    print('💰 [AddOpportunity] Cập nhật số tiền: ${_amountController.text}');
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OpportunityBloc, OpportunityState>(
      listener: (context, state) {
        if (state is OpportunityCreationLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is OpportunityCreationSuccess) {
          Navigator.of(context).pop(); // Đóng dialog loading
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tạo Cơ hội bán hàng thành công!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          if (widget.isFromVisit) {
            Navigator.of(context).pop(true); // Trả về true
            return; // Kết thúc
          }

          if (widget.lead != null) {
            // ✅ TH1: Chuyển đổi từ Lead -> Opportunity
            // Pop tất cả màn hình về LeadListScreen, sau đó push OpportunityDetailScreen
            Navigator.of(context).pop();
            Navigator.of(context).pop(true);

            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder:
                    (_) => MultiBlocProvider(
                      providers: [
                        BlocProvider.value(
                          value: BlocProvider.of<OpportunityBloc>(context),
                        ),
                        BlocProvider.value(
                          value: BlocProvider.of<ActivityBloc>(context),
                        ),
                        BlocProvider.value(
                          value: BlocProvider.of<CustomerBloc>(context),
                        ),
                        BlocProvider.value(
                          value: BlocProvider.of<ContactBloc>(context),
                        ),
                        BlocProvider.value(
                          value: BlocProvider.of<LocationBloc>(context),
                        ),
                      ],
                      child: OpportunityDetailScreen(
                        opportunity: state.opportunity,
                        returnToList:
                            false, // ✅ Flag đặc biệt để detail biết phải về list
                      ),
                    ),
              ),
            );
          } else {
            // ✅ TH2: Tạo mới từ OpportunityListScreen
            // Replace màn hình Add bằng màn hình Detail
            Navigator.of(context).pop(state.opportunity);
          }
        } else if (state is OpportunityCreationFailure) {
          Navigator.of(context).pop(); // Đóng dialog loading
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
          title: Text(
            (widget.lead != null)
                ? 'Chuyển đổi\nCơ hội bán hàng'
                : 'Thêm cơ hội\nbán hàng',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black),
          ),
          centerTitle: true,
          leading: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Hủy',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _onSave();
              },
              child: const Text(
                'Lưu',
                style: TextStyle(color: Colors.blueAccent, fontSize: 16),
              ),
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.black54,
            indicatorColor: Colors.blue,
            indicatorWeight: 3,
            tabs: const [Tab(text: 'Chi tiết'), Tab(text: 'Hàng hóa')],
          ),
        ),
        body: BlocBuilder<LocationBloc, LocationState>(
          builder: (context, locationState) {
            _updateAddressSelectionsFromState(locationState);
            return TabBarView(
              controller: _tabController,
              children: [_buildDetailTab(locationState), _buildGoodsTab()],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailItem(
    String label,
    String? value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    final displayValue = (value == null || value.isEmpty) ? '---' : value;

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
            style: TextStyle(
              fontSize: 16,
              color: valueColor ?? Colors.black,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
      ],
    );
  }

  Widget _buildGoodsTab() {
    // Tính toán tổng
    double subtotal = 0;
    double totalDiscount = 0;
    double totalTax = 0;
    int totalQuantity = 0;

    for (var product in _selectedProducts) {
      final price = (product['unitPrice'] as num?)?.toDouble() ?? 0.0;
      final qty =
          (product['quantity'] as num?)?.toInt() ?? 0; // ✅ Cast sang int
      final discount = (product['discount'] as num?)?.toDouble() ?? 0.0;
      final tax = (product['taxAmount'] as num?)?.toDouble() ?? 0.0;

      subtotal += (price * qty);
      totalDiscount += discount;
      totalQuantity += qty; // ✅ Bây giờ là int
      totalTax += tax;
    }

    double totalAmount = subtotal - totalDiscount + totalTax;

    return ListView(
      padding: const EdgeInsets.all(12.0),
      children: [
        _buildSectionHeader('THÔNG TIN HÀNG HÓA'),

        // ✅ Danh sách hàng hóa đã chọn
        ..._selectedProducts.asMap().entries.map((entry) {
          final index = entry.key;
          final product = entry.value;

          final itemSubtotal =
              (product['unitPrice'] ?? 0.0) * (product['quantity'] ?? 0);
          final itemDiscount = product['discount'] ?? 0.0;
          final itemTax = product['taxAmount'] ?? 0.0;
          final itemTotal = itemSubtotal - itemDiscount + itemTax;

          return ListTile(
            leading: IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
              onPressed: () {
                setState(() {
                  _selectedProducts.removeAt(index);
                });
              },
            ),
            title: Text(
              product['name'] ?? 'Sản phẩm',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${product['quantity']} x ${_currencyFormatter.format(product['unitPrice'])} = ${_currencyFormatter.format(itemSubtotal)}',
                  style: const TextStyle(fontSize: 13),
                ),
                if (itemDiscount > 0)
                  Text(
                    'Tiền chiết khấu: ${_currencyFormatter.format(itemDiscount)}',
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                if (itemTax > 0)
                  Text(
                    'Tiền thuế: ${_currencyFormatter.format(itemTax)}',
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
              ],
            ),
            trailing: Text(
              _currencyFormatter.format(itemTotal),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            onTap: () async {
              // 1. Lấy dữ liệu hiện tại
              final currentItem = _selectedProducts[index];

              // 2. Mở màn hình sửa LOCAL
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => EditOpportunityProductLocalScreen(
                        productData: currentItem,
                      ),
                ),
              );

              // 3. Xử lý kết quả trả về
              if (result != null) {
                setState(() {
                  if (result == 'delete') {
                    // Xóa sản phẩm
                    _selectedProducts.removeAt(index);
                    _updateAmountField();
                  } else {
                    // Cập nhật sản phẩm với dữ liệu mới
                    _selectedProducts[index] = result as Map<String, dynamic>;
                    _updateAmountField();
                  }
                });
              }
            },
          );
        }),

        // ✅ Nút "Chọn hàng hóa"
        ListTile(
          leading: const Icon(Icons.add_circle_outline, color: Colors.blue),
          title: const Text(
            'Chọn hàng hóa',
            style: TextStyle(color: Colors.blue),
          ),
          trailing: const Icon(Icons.qr_code_scanner, color: Colors.blue),
          onTap: () async {
            final selectedProducts = await Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => BlocProvider.value(
                      value: BlocProvider.of<ProductBloc>(context),
                      child: const StockLookupScreen(isPickerMode: true),
                    ),
              ),
            );

            if (selectedProducts != null && selectedProducts is List) {
              setState(() {
                for (var product in selectedProducts) {
                  // ✅ Tìm sản phẩm đã tồn tại trong danh sách
                  final existingIndex = _selectedProducts.indexWhere(
                    (p) => p['productId'] == product['productId'],
                  );

                  if (existingIndex != -1) {
                    // ✅ ĐÚNG: Cộng thêm số lượng vào quantity
                    _selectedProducts[existingIndex]['quantity'] +=
                        product['quantity'];
                  } else {
                    // ✅ Chưa có -> Thêm mới
                    _selectedProducts.add(product);
                  }
                }
                _updateAmountField();
              });

              print(
                '✅ [AddOpportunity] Đã thêm ${selectedProducts.length} sản phẩm',
              );
              print('   Tổng sản phẩm trong giỏ: ${_selectedProducts.length}');
            }
          },
        ),

        // ✅ Bảng tổng kết
        if (_selectedProducts.isNotEmpty) ...[
          _buildSectionHeader('TỔNG'),
          _buildDetailItem('Số lượng', totalQuantity.toString()),
          _buildDetailItem('Thành tiền', _currencyFormatter.format(subtotal)),
          _buildDetailItem(
            'Tiền chiết khấu',
            _currencyFormatter.format(totalDiscount),
          ),
          _buildDetailItem('Tiền thuế', _currencyFormatter.format(totalTax)),
          _buildDetailItem(
            'Tổng tiền',
            _currencyFormatter.format(totalAmount),
            valueColor: Colors.blue,
            isBold: true,
          ),
        ],

        const SizedBox(height: 24),
      ],
    );
  }

  final _currencyFormatter = NumberFormat.decimalPattern('vi_VN');

  Widget _buildDetailTab(LocationState locationState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- THÔNG TIN CHUNG ---
          _buildSectionHeader('THÔNG TIN CHUNG'),
          widget.lead != null
              ? _buildReadOnlyField(
                'Khách hàng',
                _initialCustomerName ?? '',
                isRequired: false,
              )
              : _buildSelectorField(
                'Khách hàng',
                _selectedCustomer != null
                    ? _selectedCustomer!.name ??
                        '' // Hiển thị Customer đã chọn
                    : (_initialCustomerName ?? ''),
                () async {
                  final result = await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CustomerListScreen(isPickerMode: true),
                    ),
                  );

                  if (result != null && result is Customer) {
                    print(
                      '✅ [AddOpportunity] Selected customer: ${result.name}',
                    );
                    setState(() {
                      _selectedCustomer = result;
                      _customerController.text = result.name ?? '';
                      _initialCustomerName = null;
                      _opportunityNameController.text =
                          'Đơn hàng bán cho ${result.name}';

                      // ✅ Prefill địa chỉ từ Customer
                      if (result.addresses != null &&
                          result.addresses!.isNotEmpty) {
                        final address = result.addresses!.first;
                        _initialCountryName = address.country;
                        _initialProvinceName = address.province;
                        _initialWardName = address.ward;
                        _initialStreet = address.street;
                        _initialFullAddress = address.fullAddress;

                        _streetController.text = _initialStreet ?? '';
                        _fullAddressController.text = _initialFullAddress ?? '';

                        // Reset flag để trigger prefill lại
                        _hasPrefilledAddress = false;
                        _didFetchInitialProvinces = false;
                        _didFetchInitialWards = false;
                      }
                    });
                  }
                },
              ),
          _buildTextField(
            label: 'Tên Cơ hội bán hàng',
            controller: _opportunityNameController,
            isRequired: true,
          ),
          widget.lead != null
              ? _buildReadOnlyField(
                'Liên hệ',
                _initialContactName ?? '',
                isRequired: false,
              )
              : _buildSelectorField(
                'Liên hệ',
                _selectedContacts.isNotEmpty
                    ? _selectedContacts
                        .map((c) => c.fullName)
                        .join(', ') // Hiển thị Contacts đã chọn
                    : (_initialContactName ?? ''),
                () async {
                  final result = await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (_) => MultiBlocProvider(
                            providers: [
                              BlocProvider.value(
                                value: BlocProvider.of<ContactBloc>(context),
                              ),
                              BlocProvider.value(
                                value: BlocProvider.of<CustomerBloc>(context),
                              ),
                              BlocProvider.value(
                                value: BlocProvider.of<LocationBloc>(context),
                              ),
                              BlocProvider.value(
                                value: BlocProvider.of<AuthBloc>(context),
                              ),
                            ],
                            child: const ContactListScreen(
                              isPickerMode: true,
                              allowMultipleSelection:
                                  true, // ✅ Cho phép chọn nhiều
                            ),
                          ),
                    ),
                  );

                  if (result != null && result is List<Contact>) {
                    print(
                      '✅ [AddOpportunity] Selected contacts: ${result.length}',
                    );
                    setState(() {
                      _selectedContacts = result;
                      // _contactController.text = result
                      //     .map((c) => c.fullName)
                      //     .join(', ');
                      _initialContactName = null;
                      // ✅ Nếu chưa có tên opportunity, tự động điền
                      if (_opportunityNameController.text.isEmpty &&
                          result.isNotEmpty) {
                        _opportunityNameController.text =
                            'Đơn hàng bán cho ${result.first.fullName}';
                      }
                    });
                  }
                },
              ),
          _buildSelectorField(
            'Loại Cơ hội bán hàng',
            _selectedOpportunityType,
            () async {
              final result = await _showSelectionSheet<String>(
                context,
                'Loại Cơ hội bán hàng',
                _opportunityTypes,
                _selectedOpportunityType,
              );
              if (result != null)
                setState(() => _selectedOpportunityType = result);
            },
          ),
          _buildSelectorField('Loại hàng hóa', _selectedProductType, () async {
            final result = await _showSelectionSheet<String>(
              context,
              'Loại hàng hóa',
              _productTypes,
              _selectedProductType,
            );
            if (result != null) setState(() => _selectedProductType = result);
          }),
          _buildTextField(
            label: 'Số tiền',
            controller: _amountController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              CurrencyInputFormatter(),
            ],
          ),
          _buildSelectorField('Giai đoạn', _selectedStage, () async {
            final result = await _showSelectionSheet<String>(
              context,
              'Giai đoạn',
              _stages,
              _selectedStage,
            );
            if (result != null) setState(() => _selectedStage = result);
          }, isRequired: true),

          // --- Expanded Fields ---
          if (_isExpanded) ...[
            const SizedBox(height: 16),
            _buildTextField(
              label: 'Doanh số kỳ vọng',
              controller: _expectedRevenue,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                CurrencyInputFormatter(),
              ],
            ), // Giả định
            _buildDateField(
              label: 'Ngày kỳ vọng/Kết thúc',
              value: _expectedCloseDate,
              onDateSelected:
                  (date) => setState(() => _expectedCloseDate = date),
              isRequired: true,
            ),
            _buildSelectorField('Nguồn gốc', _selectedSource, () async {
              final result = await _showSelectionSheet<String>(
                context,
                'Nguồn gốc',
                _sources,
                _selectedSource,
              );
              if (result != null) setState(() => _selectedSource = result);
            }),
            _buildSelectorField('Chiến dịch', _selectedSalesCampaign, () async {
              final result = await _showSelectionSheet<String>(
                context,
                'Chiến dịch',
                _salesCampaigns,
                _selectedSalesCampaign,
              );
              if (result != null)
                setState(() => _selectedSalesCampaign = result);
            }),
            _buildSelectorField(
              'Dự án bán hàng',
              _selectedSalesProject,
              () async {
                final result = await _showSelectionSheet<String>(
                  context,
                  'Dự án bán hàng',
                  _salesProjects,
                  _selectedSalesProject,
                );
                if (result != null)
                  setState(() => _selectedSalesProject = result);
              },
            ),

            // --- THÔNG TIN MÔ TẢ ---
            _buildSectionHeader('THÔNG TIN MÔ TẢ'),
            _buildTextField(
              label: 'Mô tả',
              controller: _descriptionController,
              maxLines: 1,
            ),

            // --- THÔNG TIN ĐỊA CHỈ ---
            _buildSectionHeader('THÔNG TIN ĐỊA CHỈ'),
            _buildSelectorField(
              'Quốc gia',
              _selectedCountry?.commonName,
              () async {
                final result = await _showCountrySelectionSheet(
                  context,
                  locationState.countries,
                );
                if (result != null) {
                  setState(() {
                    _selectedCountry = result;
                    _selectedProvince = null;
                    _selectedWard = null;
                  });
                  // Fetch provinces của country đã chọn
                  context.read<LocationBloc>().add(
                    FetchProvinces(result.id, AddressType.billing),
                  );
                }
              },
            ),
            _buildSelectorField(
              'Tỉnh/Thành phố',
              _selectedProvince?.name,
              _selectedCountry == null
                  ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Vui lòng chọn Quốc gia trước'),
                      ),
                    );
                  }
                  : () async {
                    final result = await _showProvinceSelectionSheet(
                      context,
                      locationState.billingProvinces,
                    );
                    if (result != null) {
                      setState(() {
                        _selectedProvince = result;
                        _selectedWard = null;
                      });
                      // Fetch wards của province đã chọn
                      context.read<LocationBloc>().add(
                        FetchWards(result.id, AddressType.billing),
                      );
                      _updateFullAddress();
                    }
                  },
            ),
            _buildSelectorField(
              'Quận/Huyện/Phường/Xã',
              _selectedWard?.name,
              _selectedProvince == null
                  ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Vui lòng chọn Tỉnh/Thành phố trước'),
                      ),
                    );
                  }
                  : () async {
                    final result = await _showWardSelectionSheet(
                      context,
                      locationState.billingWards,
                    );
                    if (result != null) {
                      setState(() {
                        _selectedWard = result;
                      });
                      _updateFullAddress();
                    }
                  },
            ),
            _buildTextField(
              label: 'Số nhà, Đường phố',
              controller: _streetController,
            ),
            _buildTextField(
              label: 'Địa chỉ đầy đủ',
              controller: _fullAddressController,
            ),

            // --- THÔNG TIN HỆ THỐNG ---
            _buildSectionHeader('THÔNG TIN HỆ THỐNG'),
            _buildSwitchField(
              'Dùng chung',
              _isShared,
              (value) => setState(() => _isShared = value),
            ),
            _buildTextField(
              label: 'Mã Cơ hội bán hàng',
              controller: _opportunityCodeController,
            ),
            _buildSelectorField(
              'Đối tác/CTV giới thiệu',
              _selectedPartner,
              () async {
                final result = await _showSelectionSheet<String>(
                  context,
                  'Đối tác/CTV giới thiệu',
                  _partners,
                  _selectedPartner,
                );
                if (result != null) setState(() => _selectedPartner = result);
              },
            ),
          ],
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Text(
                _isExpanded
                    ? 'Ẩn thông tin mở rộng'
                    : 'Hiển thị thông tin đầy đủ',
                style: const TextStyle(color: Colors.blueAccent),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                backgroundColor: Colors.blueAccent,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'LƯU',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Widget hiển thị field read-only (không cho phép chỉnh sửa)
  Widget _buildReadOnlyField(
    String label,
    String value, {
    bool isRequired = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InputDecorator(
        decoration: InputDecoration(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label),
              if (isRequired)
                const Text(' *', style: TextStyle(color: Colors.red)),
            ],
          ),
          floatingLabelBehavior:
              value.isEmpty
                  ? FloatingLabelBehavior.never
                  : FloatingLabelBehavior.auto,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          // ✅ Thêm icon lock để chỉ rõ field bị khóa
          suffixIcon: const Icon(
            Icons.lock_outline,
            size: 16,
            color: Colors.grey,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                value.isEmpty ? 'Không có dữ liệu' : value,
                style: TextStyle(
                  fontSize: 16,
                  color: value.isEmpty ? Colors.grey : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildTabs() {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.blue, width: 2),
                ),
              ),
              child: const Text(
                'Chi tiết',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: const Text(
                'Hàng hóa',
                style: TextStyle(color: Colors.black54),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      color: Colors.grey[200],
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[700],
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool isRequired = false,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label),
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

  Widget _buildSelectorField(
    String label,
    String? value,
    VoidCallback onTap, {
    bool isRequired = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: InputDecorator(
          decoration: InputDecoration(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label),
                if (isRequired)
                  const Text(' *', style: TextStyle(color: Colors.red)),
              ],
            ),
            floatingLabelBehavior:
                value == null || value.isEmpty
                    ? FloatingLabelBehavior.never
                    : FloatingLabelBehavior.auto,
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.blue),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value != null && value.isNotEmpty ? value : label,
                style: const TextStyle(fontSize: 16, color: Colors.black),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime?> onDateSelected,
    bool isRequired = false,
  }) {
    String _formatDate(DateTime? date) {
      if (date == null) return '';
      return DateFormat('dd/MM/yyyy').format(date);
    }

    return GestureDetector(
      onTap: () => _selectDate(context),
      behavior: HitTestBehavior.translucent,
      child: InputDecorator(
        decoration: InputDecoration(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label),
              if (isRequired)
                const Text(' *', style: TextStyle(color: Colors.red)),
            ],
          ),
          floatingLabelBehavior:
              value == null
                  ? FloatingLabelBehavior.never
                  : FloatingLabelBehavior.auto,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.blue),
          ),
          suffixIcon: const Icon(
            Icons.calendar_today_outlined,
            size: 20,
            color: Colors.blue,
          ),
        ),
        child: Text(_formatDate(value), style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  Widget _buildPercentageField(String label, int percentage) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.blue),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
        child: Text(
          '$percentage%',
          style: const TextStyle(fontSize: 16, color: Colors.black),
        ),
      ),
    );
  }

  Widget _buildSwitchField(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.blueAccent,
          ),
        ],
      ),
    );
  }

  // Hàm để hiển thị bottom sheet chọn item đơn lẻ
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
}

// Lớp _SelectionSheet đã được định nghĩa trong EditLeadScreen, có thể tái sử dụng
// Nhưng tốt nhất nên định nghĩa nó ở một file riêng hoặc tạo bản copy cho mỗi màn hình
// Hoặc truyền một hàm `displayItem` linh hoạt hơn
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
