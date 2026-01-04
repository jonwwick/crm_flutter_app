import 'dart:ui';

import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_event.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_state.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/model/customer_type.dart';
import 'package:crm_flutter_app/features/customer/models/industry_model.dart';
import 'package:crm_flutter_app/features/customer/models/sector_model.dart';
import 'package:crm_flutter_app/features/customer/view/customer_type_selection_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_event.dart';
import 'package:crm_flutter_app/location/bloc/location_state.dart';
import 'package:crm_flutter_app/location/models/country_model.dart';
import 'package:crm_flutter_app/location/models/province_model.dart';
import 'package:crm_flutter_app/location/models/ward_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class EditCustomerScreen extends StatefulWidget {
  final Customer customer;
  const EditCustomerScreen({super.key, required this.customer});

  @override
  State<EditCustomerScreen> createState() => _EditCustomerScreenState();
}

class _EditCustomerScreenState extends State<EditCustomerScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, List<String>> _selectionOptions = {
    'Nguồn gốc': [
      '- Không chọn -',
      'Nhân viên kinh doanh tự tìm kiếm',
      'Khách hàng hoặc đối tác giới thiệu',
      'Thông qua sự kiện, hội thảo, tập huấn',
      'Khách hàng tự tìm đến',
      'Khác',
    ],
    'Loại hình': ['Doanh nghiệp', 'Hộ cá thể', 'Hành chính sự nghiệp', 'Khác'],
    'Lĩnh vực': [
      'Thương mại',
      'Dịch vụ',
      'Sản xuất',
      'Xây lắp',
      'Công nghiệp nhẹ',
    ],
    'Doanh thu': [
      '- Không chọn -',
      'Dưới 3 tỷ đồng',
      'Từ 3 tỷ đồng đến 10 tỷ đồng',
      'Từ 10 tỷ đồng đến 100 tỷ đồng',
      'Trên 100 tỷ đồng',
    ],
    'Quy mô nhân sự': [
      '- Không chọn -',
      'Dưới 10',
      'Từ 10 đến 100',
      'Từ 100 đến 200',
      'Từ 200 đến 1000',
      'Trên 1000',
    ],
    //
  };
  bool _isExpanded = false;
  final Map<String, bool> _switchValues = {};

  final _customerCodeController = TextEditingController();
  final _nameController = TextEditingController();
  final _abbreviation = TextEditingController();
  final _taxCodeController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _bankAccountNumber = TextEditingController();
  final _bankName = TextEditingController();
  final _website = TextEditingController();
  final _debtLimit = TextEditingController();
  final _dayinDebt = TextEditingController();
  final _description = TextEditingController();
  final _billingStreetController = TextEditingController();
  final _shippingStreetController = TextEditingController();
  final _fullAdressShippingController = TextEditingController();
  final _fullAdressBillingController = TextEditingController();
  final _nameContactController = TextEditingController();
  final _emailContactController = TextEditingController();
  final _phoneContactController = TextEditingController();

  String? _selectedCustomerType; // Loại khách hàng
  String? _selectedOrigin; // Nguồn gốc
  String? _selectedBusinessType; // Loại hình
  Sector? _selectedSector; // Lĩnh vực
  Industry? _selectedIndustry; // Ngành nghề
  String? _selectedRevenue; // Doanh thu
  String? _selectedEmployeeScale; // Quy mô nhân sự
  String? _selectedPartner; // Đối tác/CTV giới thiệu
  Country? _selectedBillingCountry;
  Province? _selectedBillingProvince;
  Ward? _selectedBillingWard;

  Country? _selectedShippingCountry;
  Province? _selectedShippingProvince;
  Ward? _selectedShippingWard;

  // Biến cho date fields
  DateTime? _establishmentDate; // Ngày thành lập/Ngày sinh
  DateTime? _customerSinceDate;

  List<CustomerType> _selectedCustomerTypes = [];

  String? _initialSectorName;
  String? _initialIndustryName;
  String? _initialBillingCountryName;
  String? _initialBillingProvinceName;
  String? _initialBillingWardName;
  String? _initialShippingCountryName;
  String? _initialShippingProvinceName;
  String? _initialShippingWardName;

  bool _hasPrefilledObjects = false; // Flag để tránh prefill nhiều lần
  bool _didFetchInitialIndustries = false;
  bool _didFetchInitialBillingProvinces = false;
  bool _didFetchInitialBillingWards = false;
  bool _didFetchInitialShippingProvinces = false;
  bool _didFetchInitialShippingWards = false;

  @override
  void initState() {
    super.initState();
    context.read<LocationBloc>().add(FetchCountries());

    context.read<CustomerBloc>().add(FetchSectors());
    context.read<UserManagementBloc>().add(LoadUsersEvent());

    _prefillForm();

    _billingStreetController.addListener(
      () => _updateFullAddress(AddressType.billing),
    );
    _shippingStreetController.addListener(
      () => _updateFullAddress(AddressType.shipping),
    );
  }

  String _normalizeProvinceName(String input) {
    return input
        .toLowerCase()
        .replaceAll('tp ', '')
        .replaceAll('tp.', '')
        .replaceAll('thành phố ', '')
        .replaceAll('tỉnh ', '')
        .replaceAll('t.p ', '')
        .replaceAll('t.p.', '')
        .trim();
  }

  String _normalizeWardName(String input) {
    return input
        .toLowerCase()
        .replaceAll('phường ', '')
        .replaceAll('xã ', '')
        .replaceAll('thị trấn ', '')
        .replaceAll('p.', '')
        .replaceAll('p ', '')
        .trim();
  }

  void _prefillForm() {
    final customer = widget.customer;

    print(
      '📋 [EditCustomer] Bắt đầu prefill form cho customer: ${customer.name}',
    );

    // 1. ĐIỀN CÁC TEXT FIELD ĐƠN GIẢN
    _customerCodeController.text = customer.customerCode ?? '';
    _nameController.text = customer.name ?? '';
    _abbreviation.text = customer.abbreviation ?? '';
    _taxCodeController.text = customer.taxCode ?? '';
    _phoneController.text = customer.phone ?? '';
    _emailController.text = customer.email ?? '';
    _bankAccountNumber.text = customer.bankAccountNumber ?? '';
    _bankName.text = customer.bankName ?? '';
    _website.text = customer.website ?? '';
    _description.text = customer.description ?? '';

    if (customer.debtLimit != null) {
      _debtLimit.text = customer.debtLimit!.toStringAsFixed(0);
    }
    if (customer.daysInDebt != null) {
      _dayinDebt.text = customer.daysInDebt.toString();
    }

    // 2. ĐIỀN CÁC SELECTION ĐƠN GIẢN (String)
    _selectedOrigin = customer.source;
    _selectedBusinessType = customer.businessType;
    _selectedRevenue = customer.annualRevenue;
    _selectedEmployeeScale = customer.employeeSize;

    // 3. ĐIỀN LOẠI KHÁCH HÀNG (customerType - có thể nhiều giá trị)
    if (customer.customerType != null && customer.customerType is String) {
      final typeNames =
          (customer.customerType as String)
              .split(',')
              .map((e) => e.trim())
              .toList();
      // TODO: Load từ danh sách CustomerType có sẵn

      // Tìm CustomerType từ danh sách có sẵn (nếu có thể lấy từ API)
      // Hiện tại hardcode như trong CustomerTypeSelectionScreen
      final allTypes = [
        CustomerType(id: 1, name: 'Khách hàng bán lẻ', code: 'KHBL'),
        CustomerType(id: 2, name: 'Khách hàng dự án', code: 'KHDA'),
      ];

      _selectedCustomerTypes = [];
      for (var typeName in typeNames) {
        final matchingType = allTypes.firstWhere(
          (type) => type.name == typeName,
          orElse: () => CustomerType(id: 0, name: typeName, code: ''),
        );
        if (!_selectedCustomerTypes.any((t) => t.name == matchingType.name)) {
          _selectedCustomerTypes.add(matchingType);
        }
      }
      print('📋 [EditCustomer] Customer types: ${typeNames.join(", ")}');
    }

    // 4. ĐIỀN NGÀY THÁNG
    _establishmentDate = customer.foundingDate;
    _customerSinceDate = customer.firstContactDate;

    // 5. LƯU TÊN BAN ĐẦU CHO CÁC OBJECT (để tìm sau khi API load xong)
    _initialSectorName = customer.sector;
    _initialIndustryName = customer.industry;

    // 6. XỬ LÝ ĐỊA CHỈ
    if (customer.addresses != null && customer.addresses!.isNotEmpty) {
      // Tìm địa chỉ hóa đơn (billing)
      try {
        final billingAddress = customer.addresses!.firstWhere(
          (addr) => addr.type == 'billing',
        );
        _billingStreetController.text = billingAddress.street ?? '';
        _fullAdressBillingController.text = billingAddress.fullAddress ?? '';

        _initialBillingCountryName = billingAddress.country;
        _initialBillingProvinceName = billingAddress.province;
        _initialBillingWardName = billingAddress.ward;

        print(
          '🏠 [EditCustomer] Billing address: ${billingAddress.fullAddress}',
        );
      } catch (e) {
        print('⚠️ [EditCustomer] Không tìm thấy địa chỉ hóa đơn');
      }

      // Tìm địa chỉ giao hàng (shipping)
      try {
        final shippingAddress = customer.addresses!.firstWhere(
          (addr) => addr.type == 'shipping',
        );
        _shippingStreetController.text = shippingAddress.street ?? '';
        _fullAdressShippingController.text = shippingAddress.fullAddress ?? '';

        _initialShippingCountryName = shippingAddress.country;
        _initialShippingProvinceName = shippingAddress.province;
        _initialShippingWardName = shippingAddress.ward;

        print(
          '🏠 [EditCustomer] Shipping address: ${shippingAddress.fullAddress}',
        );
      } catch (e) {
        print('⚠️ [EditCustomer] Không tìm thấy địa chỉ giao hàng');
      }
    }

    // 7. XỬ LÝ LIÊN HỆ ĐẠI DIỆN (contact đầu tiên)
    if (customer.contacts != null && customer.contacts!.isNotEmpty) {
      final primaryContact = customer.contacts!.first;
      _nameContactController.text = primaryContact.fullName ?? '';
      _emailContactController.text = primaryContact.emailWork ?? '';
      _phoneContactController.text = primaryContact.phoneMobile ?? '';

      print('👤 [EditCustomer] Primary contact: ${primaryContact.fullName}');
    }

    print('✅ [EditCustomer] Prefill text fields hoàn tất');
  }

  void _updateSelectionsFromState(
    CustomerState customerState,
    LocationState locationState,
  ) {
    if (_hasPrefilledObjects) return; // Đã prefill rồi thì không làm nữa

    print('🔄 [EditCustomer] Đang cố gắng prefill objects...');

    bool needsSetState = false;

    // 1. TÌM SECTOR
    if (customerState is CustomerFormLoadSuccess &&
        _selectedSector == null &&
        _initialSectorName != null) {
      try {
        _selectedSector = customerState.sectors.firstWhere(
          (s) => s.name == _initialSectorName,
        );
        needsSetState = true;
        print('✅ [EditCustomer] Đã tìm thấy sector: ${_selectedSector!.name}');

        // Fetch industries cho sector này
        if (!_didFetchInitialIndustries) {
          context.read<CustomerBloc>().add(
            FetchIndustries(_selectedSector!.id),
          );
          _didFetchInitialIndustries = true;
        }
      } catch (e) {
        print('❌ [EditCustomer] Không tìm thấy sector: $_initialSectorName');
      }
    }

    // 2. TÌM INDUSTRY
    if (customerState is CustomerFormLoadSuccess &&
        _selectedIndustry == null &&
        _selectedSector != null &&
        _initialIndustryName != null &&
        customerState.industries.isNotEmpty) {
      try {
        _selectedIndustry = customerState.industries.firstWhere(
          (i) =>
              i.name == _initialIndustryName &&
              i.sectorId == _selectedSector!.id,
        );
        needsSetState = true;
        print(
          '✅ [EditCustomer] Đã tìm thấy industry: ${_selectedIndustry!.name}',
        );
      } catch (e) {
        print(
          '❌ [EditCustomer] Không tìm thấy industry: $_initialIndustryName',
        );
      }
    }

    // 3. TÌM BILLING COUNTRY
    if (_selectedBillingCountry == null &&
        _initialBillingCountryName != null &&
        locationState.countries.isNotEmpty) {
      try {
        _selectedBillingCountry = locationState.countries.firstWhere(
          (c) => c.commonName == _initialBillingCountryName,
        );
        needsSetState = true;
        print(
          '✅ [EditCustomer] Đã tìm thấy billing country: ${_selectedBillingCountry!.commonName}',
        );

        if (!_didFetchInitialBillingProvinces) {
          context.read<LocationBloc>().add(
            FetchProvinces(_selectedBillingCountry!.id, AddressType.billing),
          );
          _didFetchInitialBillingProvinces = true;
        }
      } catch (e) {
        print(
          '❌ [EditCustomer] Không tìm thấy billing country: $_initialBillingCountryName',
        );
      }
    }

    // 4. TÌM BILLING PROVINCE - SỬA LẠI ĐÂY
    if (_selectedBillingProvince == null &&
        _selectedBillingCountry != null &&
        _initialBillingProvinceName != null &&
        locationState.billingProvinces.isNotEmpty) {
      try {
        final normalizedSearch = _normalizeProvinceName(
          _initialBillingProvinceName!,
        );
        print(
          '🔍 [Billing] Tìm province với tên normalized: "$normalizedSearch"',
        );

        _selectedBillingProvince = locationState.billingProvinces.firstWhere((
          p,
        ) {
          final normalizedProvinceName = _normalizeProvinceName(p.name);
          final matches =
              normalizedProvinceName == normalizedSearch &&
              p.countryId == _selectedBillingCountry!.id;

          if (matches) {
            print(
              '   ✓ Khớp: "${p.name}" (normalized: "$normalizedProvinceName")',
            );
          }
          return matches;
        });
        needsSetState = true;
        print(
          '✅ [EditCustomer] Đã tìm thấy billing province: ${_selectedBillingProvince!.name}',
        );

        if (!_didFetchInitialBillingWards) {
          context.read<LocationBloc>().add(
            FetchWards(_selectedBillingProvince!.id, AddressType.billing),
          );
          _didFetchInitialBillingWards = true;
        }
      } catch (e) {
        print(
          '❌ [EditCustomer] Không tìm thấy billing province: $_initialBillingProvinceName',
        );
        print('💡 Danh sách billing provinces có sẵn:');
        for (var p in locationState.billingProvinces.take(5)) {
          print('   - ${p.name} (countryId: ${p.countryId})');
        }
      }
    }

    // 5. TÌM BILLING WARD - SỬA LẠI ĐÂY
    if (_selectedBillingWard == null &&
        _selectedBillingProvince != null &&
        _initialBillingWardName != null &&
        locationState.billingWards.isNotEmpty) {
      try {
        final normalizedSearch = _normalizeWardName(_initialBillingWardName!);
        print('🔍 [Billing] Tìm ward với tên normalized: "$normalizedSearch"');

        _selectedBillingWard = locationState.billingWards.firstWhere((w) {
          final normalizedWardName = _normalizeWardName(w.name);
          final matches =
              normalizedWardName == normalizedSearch &&
              w.provinceId == _selectedBillingProvince!.id;

          if (matches) {
            print('   ✓ Khớp: "${w.name}" (normalized: "$normalizedWardName")');
          }
          return matches;
        });
        needsSetState = true;
        print(
          '✅ [EditCustomer] Đã tìm thấy billing ward: ${_selectedBillingWard!.name}',
        );
      } catch (e) {
        print(
          '❌ [EditCustomer] Không tìm thấy billing ward: $_initialBillingWardName',
        );
        print('💡 Danh sách billing wards có sẵn:');
        for (var w in locationState.billingWards.take(5)) {
          print('   - ${w.name} (provinceId: ${w.provinceId})');
        }
      }
    }

    // 6-8. TƯƠNG TỰ CHO SHIPPING ADDRESS
    if (_selectedShippingCountry == null &&
        _initialShippingCountryName != null &&
        locationState.countries.isNotEmpty) {
      try {
        _selectedShippingCountry = locationState.countries.firstWhere(
          (c) => c.commonName == _initialShippingCountryName,
        );
        needsSetState = true;
        print(
          '✅ [EditCustomer] Đã tìm thấy shipping country: ${_selectedShippingCountry!.commonName}',
        );

        if (!_didFetchInitialShippingProvinces) {
          context.read<LocationBloc>().add(
            FetchProvinces(_selectedShippingCountry!.id, AddressType.shipping),
          );
          _didFetchInitialShippingProvinces = true;
        }
      } catch (e) {
        print(
          '❌ [EditCustomer] Không tìm thấy shipping country: $_initialShippingCountryName',
        );
      }
    }

    if (_selectedShippingProvince == null &&
        _selectedShippingCountry != null &&
        _initialShippingProvinceName != null &&
        locationState.shippingProvinces.isNotEmpty) {
      try {
        final normalizedSearch = _normalizeProvinceName(
          _initialShippingProvinceName!,
        );
        print(
          '🔍 [Shipping] Tìm province với tên normalized: "$normalizedSearch"',
        );

        _selectedShippingProvince = locationState.shippingProvinces.firstWhere((
          p,
        ) {
          final normalizedProvinceName = _normalizeProvinceName(p.name);
          final matches =
              normalizedProvinceName == normalizedSearch &&
              p.countryId == _selectedShippingCountry!.id;

          if (matches) {
            print(
              '   ✓ Khớp: "${p.name}" (normalized: "$normalizedProvinceName")',
            );
          }
          return matches;
        });
        needsSetState = true;
        print(
          '✅ [EditCustomer] Đã tìm thấy shipping province: ${_selectedShippingProvince!.name}',
        );

        if (!_didFetchInitialShippingWards) {
          context.read<LocationBloc>().add(
            FetchWards(_selectedShippingProvince!.id, AddressType.shipping),
          );
          _didFetchInitialShippingWards = true;
        }
      } catch (e) {
        print(
          '❌ [EditCustomer] Không tìm thấy shipping province: $_initialShippingProvinceName',
        );
        print('💡 Danh sách shipping provinces có sẵn:');
        for (var p in locationState.shippingProvinces.take(5)) {
          print('   - ${p.name} (countryId: ${p.countryId})');
        }
      }
    }

    if (_selectedShippingWard == null &&
        _selectedShippingProvince != null &&
        _initialShippingWardName != null &&
        locationState.shippingWards.isNotEmpty) {
      try {
        final normalizedSearch = _normalizeWardName(_initialShippingWardName!);
        print('🔍 [Shipping] Tìm ward với tên normalized: "$normalizedSearch"');

        _selectedShippingWard = locationState.shippingWards.firstWhere((w) {
          final normalizedWardName = _normalizeWardName(w.name);
          final matches =
              normalizedWardName == normalizedSearch &&
              w.provinceId == _selectedShippingProvince!.id;

          if (matches) {
            print('   ✓ Khớp: "${w.name}" (normalized: "$normalizedWardName")');
          }
          return matches;
        });
        needsSetState = true;
        print(
          '✅ [EditCustomer] Đã tìm thấy shipping ward: ${_selectedShippingWard!.name}',
        );
      } catch (e) {
        print(
          '❌ [EditCustomer] Không tìm thấy shipping ward: $_initialShippingWardName',
        );
        print('💡 Danh sách shipping wards có sẵn:');
        for (var w in locationState.shippingWards.take(5)) {
          print('   - ${w.name} (provinceId: ${w.provinceId})');
        }
      }
    }

    // Kiểm tra xem đã prefill xong chưa
    bool allDone =
        (_initialSectorName == null || _selectedSector != null) &&
        (_initialIndustryName == null || _selectedIndustry != null) &&
        (_initialBillingCountryName == null ||
            _selectedBillingCountry != null) &&
        (_initialBillingProvinceName == null ||
            _selectedBillingProvince != null) &&
        (_initialBillingWardName == null || _selectedBillingWard != null) &&
        (_initialShippingCountryName == null ||
            _selectedShippingCountry != null) &&
        (_initialShippingProvinceName == null ||
            _selectedShippingProvince != null) &&
        (_initialShippingWardName == null || _selectedShippingWard != null);

    if (allDone) {
      _hasPrefilledObjects = true;
      print('✅ [EditCustomer] Prefill objects hoàn tất!');
    } else {
      print('⏳ [EditCustomer] Đang chờ thêm dữ liệu...');
    }

    if (needsSetState && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    // Giải phóng bộ nhớ cho tất cả controller
    _customerCodeController.dispose();
    _nameController.dispose();
    _abbreviation.dispose();
    _taxCodeController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _bankAccountNumber.dispose();
    _bankName.dispose();
    _website.dispose();
    _debtLimit.dispose();
    _dayinDebt.dispose();
    _description.dispose();
    _billingStreetController.dispose();
    _shippingStreetController.dispose();
    _fullAdressBillingController.dispose();
    _fullAdressShippingController.dispose();
    _nameContactController.dispose();
    _phoneContactController.dispose();
    _emailContactController.dispose();
    super.dispose();
  }

  void _onUpdate() {
    // 1. Thu thập dữ liệu từ các controller và state
    final customerData = {
      'name': _nameController.text,
      'abbreviation': _abbreviation.text,
      'email': _emailController.text,
      'phone': _phoneController.text,
      'customer_code': _customerCodeController.text,
      'tax_code': _taxCodeController.text,
      'website': _website.text,
      'description': _description.text,
      'bank_account_number': _bankAccountNumber.text,
      'bank_name': _bankName.text,
      'debt_limit':
          _debtLimit.text.isNotEmpty ? double.tryParse(_debtLimit.text) : null,
      'days_in_debt':
          _dayinDebt.text.isNotEmpty ? int.tryParse(_dayinDebt.text) : 0,
      // Chuyển đổi DateTime sang chuỗi ISO 8601 mà backend có thể hiểu
      'founding_date': _establishmentDate?.toIso8601String(),
      'first_contact_date': _customerSinceDate?.toIso8601String(),
      if (_selectedCustomerTypes.isNotEmpty)
        'customer_type': _selectedCustomerTypes
            .map((type) => type.name)
            .toSet()
            .join(','),
      'source':
          _selectedOrigin == '- Không chọn'
              ? null
              : _selectedOrigin, // Nguồn gốc

      'business_type': _selectedBusinessType, // Loại hình
      'sector': _selectedSector?.name, // Lĩnh vực
      'industry': _selectedIndustry?.name, // Ngành nghề
      'annual_revenue': _selectedRevenue, // Doanh thu
      'employee_size': _selectedEmployeeScale,

      // Dữ liệu địa chỉ hóa đơn
      'billingAddress':
          _selectedBillingCountry != null
              ? {
                'country': _selectedBillingCountry!.commonName,
                'province': _selectedBillingProvince?.name,
                'ward': _selectedBillingWard?.name,
                'street':
                    _billingStreetController
                        .text, // Bạn cần tạo controller cho các trường này,
                'full_address': _fullAdressBillingController.text, // ✅ ĐÚNG
              }
              : null,

      // Dữ liệu địa chỉ giao hàng
      'shippingAddress':
          _selectedShippingCountry != null
              ? {
                'country': _selectedShippingCountry!.commonName,
                'province': _selectedShippingProvince?.name,
                'ward': _selectedShippingWard?.name,
                'street': _shippingStreetController.text,
                'full_address': _fullAdressShippingController.text, // ✅ ĐÚNG
              }
              : null,
    };

    // 2. Gửi event tới CustomerBloc
    context.read<CustomerBloc>().add(
      UpdateCustomer(widget.customer.id, customerData),
    );
  }

  void _updateFullAddress(AddressType type) {
    List<String> parts = [];
    TextEditingController streetController;
    TextEditingController fullAddressController;
    Ward? ward;
    Province? province;
    Country? country;

    if (type == AddressType.billing) {
      streetController = _billingStreetController;
      fullAddressController = _fullAdressBillingController;
      ward = _selectedBillingWard;
      province = _selectedBillingProvince;
      country = _selectedBillingCountry;
    } else {
      streetController = _shippingStreetController;
      fullAddressController = _fullAdressShippingController;
      ward = _selectedShippingWard;
      province = _selectedShippingProvince;
      country = _selectedShippingCountry;
    }

    if (streetController.text.isNotEmpty) {
      parts.add(streetController.text);
    }
    if (ward?.name != null && ward!.name.isNotEmpty) {
      parts.add(ward.name);
    }
    if (province?.name != null && province!.name.isNotEmpty) {
      parts.add(province.name);
    }
    if (country?.commonName != null && country!.commonName.isNotEmpty) {
      parts.add(country.commonName);
    }

    fullAddressController.text = parts.join(', ');
  }

  // Hàm để mở màn hình lựa chọn
  void _openCustomerTypeSelection() async {
    final result = await Navigator.of(context).push<List<CustomerType>>(
      MaterialPageRoute(
        builder:
            (context) => CustomerTypeSelectionScreen(
              // Truyền danh sách đã chọn hiện tại vào màn hình lựa chọn
              initiallySelectedTypes: _selectedCustomerTypes,
            ),
      ),
    );
    // Nếu người dùng nhấn "Xong" (result không null), cập nhật lại state
    if (result != null) {
      setState(() {
        _selectedCustomerTypes = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CustomerBloc, CustomerState>(
      listener: (context, state) {
        if (state is CustomerUpdateLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is CustomerUpdateSuccess) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tạo khách hàng thành công!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(state.updatedCustomer);
        } else if (state is CustomerUpdateFailure) {
          Navigator.of(context).pop(); // Tắt dialog loading
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hủy', style: TextStyle(color: Colors.black)),
          ),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Sửa khách hàng',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Mẫu tiêu chuẩn', style: TextStyle(fontSize: 14)),
                  Icon(Icons.arrow_drop_down),
                ],
              ),
            ],
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<CustomerBloc, CustomerState>(
          builder: (context, customerState) {
            if (customerState is CustomerFormLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (customerState is CustomerFormLoadFailure) {
              return Center(
                child: Text(
                  'Lỗi tải dữ liệu: ${customerState.error}',
                  style: TextStyle(color: Colors.red),
                ),
              );
            }

            List<Sector> sectors = [];
            List<Industry> industries = [];
            if (customerState is CustomerFormLoadSuccess) {
              sectors = customerState.sectors;
              industries = customerState.industries;
            } else {
              return const Center(child: CircularProgressIndicator());
            }

            // Debug: In ra số lượng sectors

            return BlocBuilder<LocationBloc, LocationState>(
              builder: (context, locationState) {
                // GỌI HÀM PREFILL OBJECTS SAU KHI CÓ DỮ LIỆU
                _updateSelectionsFromState(customerState, locationState);

                return SingleChildScrollView(
                  controller: _scrollController,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    children: [
                      _buildSectionHeader('THÔNG TIN CHUNG'),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTextField(
                              label: 'Mã khách hàng',
                              controller: _customerCodeController,
                            ),
                            _buildTextField(
                              label: 'Tên khách hàng',
                              isRequired: true,
                              controller: _nameController,
                            ),
                            if (_isExpanded)
                              _buildTextField(
                                label: 'Tên viết tắt',
                                controller: _abbreviation,
                              ),
                            _buildTextField(
                              label: 'Mã số thuế',
                              suffixIcon: Icon(
                                Icons.search,
                                color: Colors.blue,
                              ),
                              controller: _taxCodeController,
                            ),
                            _buildTextField(
                              label: 'Số điện thoại',
                              keyboardType: TextInputType.phone,
                              controller: _phoneController,
                            ),
                            _buildTextField(
                              label: 'Email',
                              keyboardType: TextInputType.emailAddress,
                              controller: _emailController,
                            ),
                            if (_isExpanded) _buildCustomerTypeField(),
                            if (_isExpanded)
                              _buildSingleSelectionField<String>(
                                label: 'Nguồn gốc',
                                value: _selectedOrigin,
                                options: _selectionOptions['Nguồn gốc']!,
                                displayItem: (item) => item,
                                onChange: (newValue) {
                                  setState(() {
                                    _selectedOrigin = newValue;
                                  });
                                },
                              ),
                            if (_isExpanded)
                              _buildSingleSelectionField<String>(
                                label: 'Loại hình',
                                value: _selectedBusinessType,
                                options: _selectionOptions['Loại hình']!,
                                displayItem: (item) => item,
                                onChange: (newValue) {
                                  setState(() {
                                    _selectedBusinessType = newValue;
                                  });
                                },
                              ),
                            if (_isExpanded)
                              _buildSingleSelectionField<Sector>(
                                label: 'Lĩnh vực',
                                value: _selectedSector,
                                options: sectors,
                                displayItem: (sector) => sector.name,
                                onChange: (newSector) {
                                  setState(() {
                                    _selectedSector = newSector;
                                    _selectedIndustry = null;
                                  });
                                  if (newSector != null) {
                                    context.read<CustomerBloc>().add(
                                      FetchIndustries(newSector.id),
                                    );
                                  }
                                },
                              ),
                            if (_isExpanded)
                              _buildSingleSelectionField<Industry>(
                                label: 'Ngành nghề',
                                value: _selectedIndustry,
                                options: industries,
                                displayItem: (industry) => industry.name,
                                onChange:
                                    (newIndustry) => setState(() {
                                      _selectedIndustry = newIndustry;
                                    }),
                              ),
                          ],
                        ),
                      ),
                      if (_isExpanded) _buildExpandedFormFields(),
                    ],
                  ),
                );
              },
            );
          },
        ),

        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min, // <-- rất quan trọng để không mở rộng
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextButton(
                  style: ButtonStyle(
                    splashFactory: NoSplash.splashFactory,
                    // Tắt hiệu ứng phủ mờ (highlight) khi nhấn xuống
                    overlayColor: MaterialStateProperty.all(Colors.transparent),
                  ),
                  onPressed: () {
                    setState(() {
                      _isExpanded = !_isExpanded;
                    });
                  },
                  child: Text(
                    _isExpanded
                        ? 'Hiển thị thông tin rút gọn'
                        : 'Hiển thị thông tin đầy đủ',
                    style: TextStyle(color: Colors.blueAccent),
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    _onUpdate();
                  },
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    backgroundColor: Colors.blueAccent,
                  ),
                  child: const Text(
                    'LƯU',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Xác nhận xóa'),
            content: Text(
              'Bạn có chắc chắn muốn xóa Khách hàng "${widget.customer.name}"?',
            ),
            actions: [
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                label: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(true);
                  context.read<CustomerBloc>().add(
                    DeleteCustomer(widget.customer.id),
                  );
                },
                child: const Text('Xác nhận'),
              ),
            ],
          ),
    );
  }

  Widget _buildExpandedFormFields() {
    return Column(
      children: [
        _AddressSection(
          title: 'THÔNG TIN HÓA ĐƠN',
          type: AddressType.billing,
          initialCountry: _selectedBillingCountry,
          initialProvince: _selectedBillingProvince,
          initialWard: _selectedBillingWard,
          onCountryChanged: (country) {
            setState(() => _selectedBillingCountry = country);
            _updateFullAddress(AddressType.billing);
          },

          onProvinceChanged: (province) {
            setState(() => _selectedBillingProvince = province);
            _updateFullAddress(AddressType.billing);
          },
          onWardChanged: (ward) {
            setState(() => _selectedBillingWard = ward);
            _updateFullAddress(AddressType.billing);
          },
          streetController: _billingStreetController,
          fullAddress: _fullAdressBillingController,
        ),
        _AddressSection(
          title: 'THÔNG TIN GIAO HÀNG',
          type: AddressType.shipping,
          initialCountry: _selectedShippingCountry,
          initialProvince: _selectedShippingProvince,
          initialWard: _selectedShippingWard,
          onCountryChanged: (country) {
            setState(() => _selectedShippingCountry = country);
            _updateFullAddress(AddressType.shipping);
          },
          onProvinceChanged: (province) {
            setState(() => _selectedShippingProvince = province);
            _updateFullAddress(AddressType.shipping);
          },
          onWardChanged: (ward) {
            setState(() => _selectedShippingWard = ward);
            _updateFullAddress(AddressType.shipping);
          },
          streetController: _shippingStreetController,
          fullAddress: _fullAdressShippingController,
        ),
        _buildSectionHeader('THÔNG TIN BỔ SUNG'),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(
                label: 'Tài khoản ngân hàng',
                controller: _bankAccountNumber,
              ),
              _buildTextField(label: 'Mở tại ngân hàng', controller: _bankName),
              _buildDateField(
                label: 'Ngày thành lập/Ngày sinh',
                value: _establishmentDate,
                onDateSelected: (newDate) {
                  setState(() {
                    _establishmentDate = newDate;
                  });
                },
              ),
              _buildDateField(
                label: 'Là khách hàng từ',
                value: _customerSinceDate,
                onDateSelected: (newDate) {
                  setState(() {
                    _customerSinceDate = newDate;
                  });
                },
              ),
              _buildSingleSelectionField<String>(
                label: 'Doanh thu',
                value: _selectedRevenue,
                options: _selectionOptions['Doanh thu']!,
                displayItem: (item) => item,
                onChange: (newValue) {
                  setState(() {
                    _selectedRevenue = newValue;
                  });
                },
              ),
              _buildSingleSelectionField(
                label: 'Quy mô nhân sự',
                value: _selectedEmployeeScale,
                options: _selectionOptions['Quy mô nhân sự']!,
                displayItem: (item) => item,
                onChange: (newValue) {
                  setState(() {
                    _selectedEmployeeScale = newValue;
                  });
                },
              ),
              _buildTextField(label: 'Website', controller: _website),
              _buildTextField(label: 'Hạn mức nợ', controller: _debtLimit),
              _buildTextField(
                label: 'Số ngày được nợ',
                initialValue: '0',
                controller: _dayinDebt,
              ),
            ],
          ),
        ),
        _buildSectionHeader('THÔNG TIN MÔ TẢ'),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(label: 'Mô tả', controller: _description),
            ],
          ),
        ),
        _buildSectionHeader('THÔNG TIN HỆ THỐNG'),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSwitchField(label: 'Dùng chung'),
              _buildSwitchField(label: 'Là KH cá nhân'),
              _buildselectedField(label: 'Đối tác/CTV giới thiệu'),
              _buildSwitchField(label: 'Là đối tác/cộng tác viên'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerTypeField() {
    final displayText = _selectedCustomerTypes
        .map((type) => type.name)
        .join(',');

    return InkWell(
      onTap: _openCustomerTypeSelection,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Loại khách hàng',
          labelStyle: const TextStyle(fontSize: 18),
          floatingLabelBehavior:
              displayText.isEmpty
                  ? FloatingLabelBehavior.never
                  : FloatingLabelBehavior.auto,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              displayText.isEmpty ? 'Loại khách hàng' : displayText,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchField({required String label}) {
    final current = _switchValues[label] ?? false;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 16)),
          Switch(
            activeColor: Colors.white,
            activeTrackColor: Colors.blueAccent.withOpacity(0.9),
            inactiveThumbColor: Colors.white,
            value: current,
            onChanged: (value) {
              setState(() {
                _switchValues[label] = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime> onDateSelected,
  }) {
    String _formatDate(DateTime? date) {
      if (date == null) return '';
      return DateFormat('dd/MM/yyyy').format(date);
    }

    return GestureDetector(
      onTap: () async {
        final DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime(2101),
        );
        if (pickedDate != null && pickedDate != value) {
          onDateSelected(pickedDate);
        }
      },
      behavior: HitTestBehavior.translucent,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          floatingLabelBehavior:
              value == null
                  ? FloatingLabelBehavior.never
                  : FloatingLabelBehavior.auto,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.blue),
          ),
          suffixIcon: Icon(
            Icons.calendar_today_outlined,
            size: 20,
            color: Colors.blue,
          ),
        ),
        child: Text(
          value == null ? label : _formatDate(value),
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildselectedField({required String label, String? value}) {
    return GestureDetector(
      onTap: () {
        print('da nhan');
      },
      behavior: HitTestBehavior.translucent,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade300, width: 1.0),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 16)),
            Row(
              children: [
                if (value != null)
                  Text(
                    value,
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool isRequired = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? initialValue,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        suffixIcon: suffixIcon,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label),
            if (isRequired)
              const Text(' *', style: TextStyle(color: Colors.red)),
          ],
        ),
        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blue),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String label) {
    return Container(
      width: double.infinity,
      color: Colors.grey[200],
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Text(label, style: TextStyle(fontSize: 18, color: Colors.grey)),
      ),
    );
  }

  Widget _buildSingleSelectionField<T>({
    required String label,
    required T? value,
    required List<T> options,
    required String Function(T) displayItem,
    required ValueChanged<T?> onChange,
  }) {
    return Container(
      height: 70,
      alignment: Alignment.center,
      child: InkWell(
        onTap: () async {
          final result = await showModalBottomSheet<T>(
            context: context,
            isScrollControlled: true,
            builder:
                (ctx) => _SingleSelectionSheet<T>(
                  title: label,
                  items: options,
                  initialValue: value,
                  displayItem: displayItem,
                ),
          );
          if (result != null) {
            onChange(result);
          }
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(fontSize: 16),
            floatingLabelBehavior:
                value == null
                    ? FloatingLabelBehavior.never
                    : FloatingLabelBehavior.auto,
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            contentPadding: const EdgeInsets.only(bottom: 13),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value != null ? displayItem(value) : label,
                style: const TextStyle(fontSize: 16),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SingleSelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final String Function(T) displayItem;
  final T? initialValue;

  const _SingleSelectionSheet({
    required this.title,
    required this.items,
    required this.displayItem,
    this.initialValue,
  });

  @override
  State<_SingleSelectionSheet<T>> createState() =>
      _SingleSelectionSheetState<T>();
}

class _SingleSelectionSheetState<T> extends State<_SingleSelectionSheet<T>> {
  late T? _tempSelectedValue;
  late List<T> _filteredItems;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tempSelectedValue = widget.initialValue;
    _filteredItems = widget.items;
    _searchController.addListener(_filterItems);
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
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(_tempSelectedValue);
                  },
                  child: const Text('Xong', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
          const Divider(),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: widget.items.length,
              itemBuilder: (context, index) {
                final item = widget.items[index];
                final isSelected = item == _tempSelectedValue;
                return ListTile(
                  title: Text(widget.displayItem(item)),
                  trailing:
                      isSelected
                          ? const Icon(Icons.check, color: Colors.blue)
                          : null,
                  onTap: () {
                    setState(() {
                      _tempSelectedValue = item;
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressSection extends StatefulWidget {
  final String title;
  final AddressType type;
  final ValueChanged<Country?> onCountryChanged;
  final ValueChanged<Province?> onProvinceChanged;
  final ValueChanged<Ward?> onWardChanged;
  final TextEditingController streetController;
  final TextEditingController fullAddress;
  final Country? initialCountry;
  final Province? initialProvince;
  final Ward? initialWard;
  const _AddressSection({
    required this.title,
    required this.type,
    required this.onCountryChanged,
    required this.onProvinceChanged,
    required this.onWardChanged,
    required this.streetController,
    required this.fullAddress,
    this.initialCountry,
    this.initialProvince,
    this.initialWard,
  });

  @override
  State<_AddressSection> createState() => _AddressSectionState();
}

class _AddressSectionState extends State<_AddressSection> {
  Country? _selectedCountry;
  Province? _selectedProvince;
  Ward? _selectedWard;
  bool _hasInitializedCountry = false;

  @override
  void initState() {
    super.initState();
    // Prefill từ widget properties
    _selectedCountry = widget.initialCountry;
    _selectedProvince = widget.initialProvince;
    _selectedWard = widget.initialWard;

    print('🏠 [AddressSection ${widget.type}] initState:');
    print('   Country: ${_selectedCountry?.commonName}');
    print('   Province: ${_selectedProvince?.name}');
    print('   Ward: ${_selectedWard?.name}');
  }

  @override
  void didUpdateWidget(_AddressSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Cập nhật khi parent truyền xuống giá trị mới
    if (widget.initialCountry != oldWidget.initialCountry) {
      _selectedCountry = widget.initialCountry;
      print(
        '🔄 [AddressSection ${widget.type}] Updated country: ${_selectedCountry?.commonName}',
      );
    }
    if (widget.initialProvince != oldWidget.initialProvince) {
      _selectedProvince = widget.initialProvince;
      print(
        '🔄 [AddressSection ${widget.type}] Updated province: ${_selectedProvince?.name}',
      );
    }
    if (widget.initialWard != oldWidget.initialWard) {
      _selectedWard = widget.initialWard;
      print(
        '🔄 [AddressSection ${widget.type}] Updated ward: ${_selectedWard?.name}',
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Chỉ chạy 1 lần khi có dữ liệu countries
    if (!_hasInitializedCountry && widget.initialCountry == null) {
      final locationState = context.read<LocationBloc>().state;
      if (locationState.countries.isNotEmpty) {
        _hasInitializedCountry = true;

        // Tìm Việt Nam (id = 237)
        final vietnam = locationState.countries.firstWhere(
          (c) => c.id == 237,
          orElse: () => locationState.countries.first,
        );

        // Cập nhật state một cách an toàn
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _selectedCountry = vietnam;
            });
            widget.onCountryChanged(vietnam);
            context.read<LocationBloc>().add(
              FetchProvinces(vietnam.id, widget.type),
            );
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationBloc, LocationState>(
      builder: (context, state) {
        // Lấy đúng danh sách provinces và wards dựa trên type
        final provinces =
            widget.type == AddressType.billing
                ? state.billingProvinces
                : state.shippingProvinces;
        final wards =
            widget.type == AddressType.billing
                ? state.billingWards
                : state.shippingWards;

        return Column(
          children: [
            _buildSectionHeader(
              widget.title,
            ), // Sử dụng hàm build header có sẵn
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Column(
                children: [
                  // --- Selector Quốc gia ---
                  _SelectorFormField<Country>(
                    label: 'Quốc gia',
                    items: state.countries,
                    value: _selectedCountry,
                    displayItem: (country) => country.commonName,
                    onChanged: (newValue) {
                      setState(() {
                        _selectedCountry = newValue;
                        _selectedProvince = null;
                        _selectedWard = null;
                      });
                      widget.onCountryChanged(newValue);
                      widget.onProvinceChanged(null);
                      widget.onWardChanged(null);
                      context.read<LocationBloc>().add(
                        FetchProvinces(newValue.id, widget.type),
                      );
                    },
                  ),
                  // --- Selector Tỉnh/Thành phố ---
                  _SelectorFormField<Province>(
                    label: 'Tỉnh/Thành phố',
                    items: provinces,
                    value: _selectedProvince,
                    displayItem: (province) => province.name,
                    onChanged: (newValue) {
                      setState(() {
                        _selectedProvince = newValue;
                        _selectedWard = null;
                      });
                      widget.onProvinceChanged(newValue);
                      widget.onWardChanged(null);
                      context.read<LocationBloc>().add(
                        FetchWards(newValue.id, widget.type),
                      );
                    },
                  ),
                  // --- Selector Quận/Huyện/Phường/Xã ---
                  _SelectorFormField<Ward>(
                    label: 'Quận/Huyện/Phường/Xã',
                    items: wards,
                    value: _selectedWard,
                    displayItem: (ward) => ward.name,
                    onChanged: (newValue) {
                      setState(() {
                        _selectedWard = newValue;
                      });
                      widget.onWardChanged(newValue);
                    },
                  ),
                  _buildTextField(
                    label: 'Số nhà, Đường phố',
                    controller: widget.streetController,
                  ),
                  _buildTextField(
                    label: 'địa chỉ',
                    controller: widget.fullAddress,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // Hàm này được copy từ code gốc của bạn
  Widget _buildSectionHeader(String label) {
    return Container(
      width: double.infinity,
      color: Colors.grey[200],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          label,
          style: const TextStyle(fontSize: 18, color: Colors.grey),
        ),
      ),
    );
  }

  // Hàm này được copy từ code gốc của bạn
  Widget _buildTextField({
    required String label,
    bool isRequired = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    required TextEditingController controller,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        suffixIcon: suffixIcon,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label),
            if (isRequired)
              const Text(' *', style: TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}

class _SelectorFormField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) displayItem;
  final ValueChanged<T> onChanged;

  const _SelectorFormField({
    super.key,
    required this.label,
    this.value,
    required this.items,
    required this.displayItem,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final selectedValue = await showModalBottomSheet<T>(
          context: context,
          isScrollControlled: true,
          builder: (ctx) {
            return _SelectionSheet<T>(
              title: label,
              items: items,
              displayItem: displayItem,
              selectedValue: value,
            );
          },
        );
        if (selectedValue != null) {
          onChanged(selectedValue);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 18),
          floatingLabelBehavior:
              value == null
                  ? FloatingLabelBehavior.never
                  : FloatingLabelBehavior.auto,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value == null
                  ? label
                  : value != null
                  ? displayItem(value as T)
                  : '',
              style: const TextStyle(fontSize: 16),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _SelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final String Function(T) displayItem;
  final T? selectedValue;

  const _SelectionSheet({
    super.key,
    required this.title,
    required this.items,
    required this.displayItem,
    this.selectedValue,
  });

  @override
  State<_SelectionSheet<T>> createState() => _SelectionSheetState<T>();
}

class _SelectionSheetState<T> extends State<_SelectionSheet<T>> {
  late List<T> _filteredItems;
  final TextEditingController _SearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _SearchController.addListener(_filterItems);
  }

  @override
  void dispose() {
    _SearchController.dispose();
    super.dispose();
  }

  void _filterItems() {
    final query = _SearchController.text.toLowerCase();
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
      builder: (_, ScrollController) {
        return Column(
          children: [
            // Header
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
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                controller: _SearchController,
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
            // List
            Expanded(
              child: ListView.builder(
                controller: ScrollController,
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
