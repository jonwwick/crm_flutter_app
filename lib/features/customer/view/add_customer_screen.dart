import 'dart:ui';

import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_event.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_state.dart';
import 'package:crm_flutter_app/features/customer/model/customer_type.dart';
import 'package:crm_flutter_app/features/customer/models/industry_model.dart';
import 'package:crm_flutter_app/features/customer/models/sector_model.dart';
import 'package:crm_flutter_app/features/customer/view/customer_detail_screen.dart';
import 'package:crm_flutter_app/features/customer/view/customer_type_selection_screen.dart';
import 'package:crm_flutter_app/features/lead/bloc/ead_event.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/lead/model/lead_model.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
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

class AddCustomerScreen extends StatefulWidget {
  final Lead? prefillLead;
  const AddCustomerScreen({super.key, this.prefillLead});

  @override
  State<AddCustomerScreen> createState() => __AddCustomerScreenState();
}

class __AddCustomerScreenState extends State<AddCustomerScreen> {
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

  // Biến lưu dữ liệu address từ Lead
  String? _initialCountryName;
  String? _initialProvinceName;
  String? _initialWardName;
  String? _initialStreet;
  String? _initialFullAddress;

  // Flag để track việc prefill address
  bool _hasPrefilledAddress = false;
  bool _didFetchInitialProvinces = false;
  bool _didFetchInitialWards = false;

  bool _isShared = false;

  List<CustomerType> _selectedCustomerTypes = [];

  @override
  void initState() {
    super.initState();
    context.read<LocationBloc>().add(FetchCountries());

    context.read<CustomerBloc>().add(FetchSectors());

    if (widget.prefillLead != null) {
      final lead = widget.prefillLead!;

      // Tên khách hàng: Ưu tiên organization, không có thì dùng fullName
      _nameController.text = lead.organization ?? lead.fullName;

      // Các trường khác
      _taxCodeController.text = lead.taxCode ?? '';
      _phoneController.text = lead.phoneMobile ?? '';
      _emailController.text = lead.emailWork ?? lead.emailPersonal ?? '';
      _bankAccountNumber.text = lead.bankAccountNumber ?? '';
      _bankName.text = lead.bankName ?? '';
      _website.text = ''; // Lead không có website
      _description.text = ''; // Hoặc thêm field description vào Lead model

      // Prefill địa chỉ (nếu Lead có address)
      if (lead.addresses.isNotEmpty) {
        final address = lead.addresses.first;
        _initialCountryName = address.country;
        _initialProvinceName = address.province;
        _initialWardName = address.ward;
        _initialStreet = address.street;
        _initialFullAddress = address.fullAddress;

        // Điền street và fullAddress ngay lập tức
        _billingStreetController.text = _initialStreet ?? '';
        _fullAdressBillingController.text = _initialFullAddress ?? '';
      }
    }

    _billingStreetController.addListener(
      () => _updateFullAddress(AddressType.billing),
    );
    _shippingStreetController.addListener(
      () => _updateFullAddress(AddressType.shipping),
    );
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

  void _updateAddressSelectionsFromState(LocationState locationState) {
    if (_hasPrefilledAddress) return; // Đã prefill rồi thì không làm nữa

    bool needsSetState = false;

    // ✅ 1. TÌM COUNTRY
    if (_selectedBillingCountry == null &&
        _initialCountryName != null &&
        locationState.countries.isNotEmpty) {
      try {
        _selectedBillingCountry = locationState.countries.firstWhere(
          (c) => c.commonName == _initialCountryName,
        );
        needsSetState = true;
        print(
          '✅ [AddCustomer] Tìm thấy country: ${_selectedBillingCountry!.commonName}',
        );

        // Fetch provinces
        if (!_didFetchInitialProvinces) {
          context.read<LocationBloc>().add(
            FetchProvinces(_selectedBillingCountry!.id, AddressType.billing),
          );
          _didFetchInitialProvinces = true;
        }
      } catch (e) {
        print('❌ [AddCustomer] Không tìm thấy country: $_initialCountryName');
      }
    }

    // ✅ 2. TÌM PROVINCE
    if (_selectedBillingProvince == null &&
        _selectedBillingCountry != null &&
        _initialProvinceName != null &&
        locationState.billingProvinces.isNotEmpty) {
      try {
        _selectedBillingProvince = locationState.billingProvinces.firstWhere(
          (p) =>
              p.name.toLowerCase().contains(
                _initialProvinceName!.toLowerCase(),
              ) &&
              p.countryId == _selectedBillingCountry!.id,
        );
        needsSetState = true;
        print(
          '✅ [AddCustomer] Tìm thấy province: ${_selectedBillingProvince!.name}',
        );

        // Fetch wards
        if (!_didFetchInitialWards) {
          context.read<LocationBloc>().add(
            FetchWards(_selectedBillingProvince!.id, AddressType.billing),
          );
          _didFetchInitialWards = true;
        }
      } catch (e) {
        print('❌ [AddCustomer] Không tìm thấy province: $_initialProvinceName');
      }
    }

    // ✅ 3. TÌM WARD
    if (_selectedBillingWard == null &&
        _selectedBillingProvince != null &&
        _initialWardName != null &&
        locationState.billingWards.isNotEmpty) {
      try {
        _selectedBillingWard = locationState.billingWards.firstWhere(
          (w) =>
              w.name.toLowerCase().contains(_initialWardName!.toLowerCase()) &&
              w.provinceId == _selectedBillingProvince!.id,
        );
        needsSetState = true;
        print('✅ [AddCustomer] Tìm thấy ward: ${_selectedBillingWard!.name}');
      } catch (e) {
        print('❌ [AddCustomer] Không tìm thấy ward: $_initialWardName');
      }
    }

    // ✅ Kiểm tra xem đã prefill xong chưa
    bool allDone =
        (_initialCountryName == null || _selectedBillingCountry != null) &&
        (_initialProvinceName == null || _selectedBillingProvince != null) &&
        (_initialWardName == null || _selectedBillingWard != null);

    if (allDone) {
      _hasPrefilledAddress = true;
      // Cập nhật full address một lần cuối
      _updateFullAddress(AddressType.billing);
    }

    if (needsSetState && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
    }
  }

  void _copyBillingToShipping() {
    if (_selectedBillingCountry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chưa có địa chỉ hóa đơn để sao chép.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      // ✅ Sao chép các giá trị đã chọn
      _selectedShippingCountry = _selectedBillingCountry;
      _selectedShippingProvince = _selectedBillingProvince;
      _selectedShippingWard = _selectedBillingWard;

      // ✅ Sao chép text trong controller
      _shippingStreetController.text = _billingStreetController.text;
      _fullAdressShippingController.text = _fullAdressBillingController.text;
    });

    // ✅ Fetch provinces và wards cho shipping (nếu cần hiển thị trong dropdown)
    if (_selectedShippingCountry != null) {
      context.read<LocationBloc>().add(
        FetchProvinces(_selectedShippingCountry!.id, AddressType.shipping),
      );
    }

    if (_selectedShippingProvince != null) {
      context.read<LocationBloc>().add(
        FetchWards(_selectedShippingProvince!.id, AddressType.shipping),
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã sao chép địa chỉ hóa đơn sang địa chỉ giao hàng.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _onSave() {
    final rawDebtLimit = _debtLimit.text.replaceAll('.', '');

    final rawPhone = _phoneController.text.replaceAll('-', '');

    final rawPhoneContact = _phoneContactController.text.replaceAll('-', '');

    // Tạo một object riêng cho thông tin liên hệ
    final primaryContactData = {
      'full_name': _nameContactController.text,
      'phone_mobile': rawPhoneContact,
      'email_work': _emailContactController.text,
    };

    // 1. Thu thập dữ liệu từ các controller và state
    final customerData = {
      'name': _nameController.text,
      'abbreviation': _abbreviation.text,
      'email': _emailController.text,
      'phone': rawPhone,
      'customer_code': _customerCodeController.text,
      'tax_code': _taxCodeController.text,
      'website': _website.text,
      'description': _description.text,
      'bank_account_number': _bankAccountNumber.text,
      'bank_name': _bankName.text,
      'debt_limit':
          rawDebtLimit.isNotEmpty ? double.tryParse(rawDebtLimit) : null,
      'days_in_debt':
          _dayinDebt.text.isNotEmpty ? int.tryParse(_dayinDebt.text) : 0,
      'isShared': _isShared,
      // Chuyển đổi DateTime sang chuỗi ISO 8601 mà backend có thể hiểu
      'founding_date': _establishmentDate?.toIso8601String(),
      'first_contact_date': _customerSinceDate?.toIso8601String(),
      if (_selectedCustomerTypes.isNotEmpty)
        'customer_type': _selectedCustomerTypes
            .map((type) => type.name)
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

      // Thêm object liên hệ vào dữ liệu khách hàng
      // Chỉ thêm nếu người dùng có nhập tên liên hệ
      if (_nameContactController.text.isNotEmpty)
        'primaryContact': primaryContactData,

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
                'full_address': _fullAdressShippingController.text,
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
                'full_address': _fullAdressBillingController.text,
              }
              : null,
    };

    // 2. Gửi event tới CustomerBloc
    context.read<CustomerBloc>().add(CreateCustomer(customerData));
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
        if (state is CustomerCreationLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is CustomerCreationSuccess) {
          Navigator.of(context).pop();
          if (widget.prefillLead != null) {
            // A. Gửi lệnh xóa Lead cũ
            print("🚀 Đang xóa Lead cũ ID: ${widget.prefillLead!.id}");
            context.read<LeadBloc>().add(DeleteLead(widget.prefillLead!.id));

            // B. Thông báo
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Chuyển đổi thành công! Đã xóa Tiềm năng cũ.'),
                backgroundColor: Colors.green,
              ),
            );

            // C. Điều hướng thông minh:
            // Xóa màn hình "Add Customer" VÀ "Lead Detail" khỏi stack.
            // Quay về tới màn hình List (hoặc Home), sau đó đẩy CustomerDetail vào.
            // Điều này giúp khi bấm Back từ CustomerDetail, ta sẽ về List chứ không về Lead đã xóa.
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder:
                    (_) => MultiBlocProvider(
                      providers: [
                        // Cung cấp lại các Bloc cần thiết cho CustomerDetail nếu cần
                        BlocProvider.value(
                          value: BlocProvider.of<CustomerBloc>(context),
                        ),
                        BlocProvider.value(
                          value: BlocProvider.of<ActivityBloc>(context),
                        ),
                        // ... các bloc khác
                      ],
                      child: CustomerDetailScreen(
                        customer: state.customer,
                      ), // state.contact chính là Customer vừa tạo (do tên biến trong state của bạn là contact)
                    ),
              ),
              (route) {
                // Giữ lại màn hình đầu tiên (MainScreen/ListScreen)
                return route.settings.name == '/lead_list' || route.isFirst;
              },
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Tạo khách hàng thành công!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder:
                    (_) => MultiBlocProvider(
                      providers: [
                        // Truyền các BLoC hiện tại sang màn hình Detail
                        BlocProvider.value(value: context.read<CustomerBloc>()),
                        BlocProvider.value(value: context.read<LocationBloc>()),

                        // ⚠️ QUAN TRỌNG: CustomerDetailScreen cần 3 BLoC này.
                        // Đảm bảo context hiện tại đã có chúng (thường được cung cấp từ main hoặc màn hình List).
                        // Nếu chưa có, bạn phải khởi tạo mới tại đây (create) thay vì dùng .value
                        BlocProvider.value(value: context.read<ActivityBloc>()),
                        BlocProvider.value(value: context.read<ContactBloc>()),
                        BlocProvider.value(
                          value: context.read<OpportunityBloc>(),
                        ),
                      ],
                      // Truyền customer vừa tạo (state.customer) vào Detail
                      child: CustomerDetailScreen(customer: state.customer),
                    ),
              ),
              // 3. Quan trọng: Trả về 'true' cho màn hình List đang chờ ở dưới
              // Để khi user back từ Detail về List, List đã được reload sẵn.
              result: true,
            );
          }
        } else if (state is CustomerCreationFailure) {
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
            onPressed: () => Navigator.of(context).pop('true'),
            child: const Text('Hủy', style: TextStyle(color: Colors.black)),
          ),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.prefillLead != null
                    ? 'Chuyển đổi Khách hàng'
                    : 'Thêm khách hàng',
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
          actions: [
            IconButton(onPressed: () {}, icon: Icon(Icons.camera_alt_outlined)),
          ],
        ),
        body: BlocBuilder<LocationBloc, LocationState>(
          builder: (context, locationState) {
            _updateAddressSelectionsFromState(locationState);
            return BlocBuilder<CustomerBloc, CustomerState>(
              builder: (context, state) {
                if (state is CustomerFormLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is CustomerFormLoadFailure) {
                  return Center(
                    child: Text(
                      'Lỗi tải dữ liệu: ${state.error}',
                      style: TextStyle(color: Colors.red),
                    ),
                  );
                }

                List<Sector> sectors = [];
                List<Industry> industries = [];
                if (state is CustomerFormLoadSuccess) {
                  sectors = state.sectors;
                  industries = state.industries;
                } else {
                  return const Center(child: CircularProgressIndicator());
                }

                // Debug: In ra số lượng sectors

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
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                                PhoneNumberFormatter(),
                              ],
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
                    _onSave();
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
          onCopyPressed: _copyBillingToShipping,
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
              _buildTextField(
                label: 'Hạn mức nợ',
                controller: _debtLimit,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly, // Chỉ cho nhập số
                  LengthLimitingTextInputFormatter(
                    11,
                  ), // Giới hạn độ dài nhập thô
                  CurrencyInputFormatter(), // Format xxx-xxxx-xxx
                ],
              ),
              _buildTextField(
                label: 'Số ngày được nợ',
                initialValue: '0',
                controller: _dayinDebt,
              ),
            ],
          ),
        ),
        _buildSectionHeader('THÔNG TIN LIÊN HỆ ĐẠI DIỆN'),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(
                label: 'Tên liên hệ',
                controller: _nameContactController,
              ),
              _buildTextField(
                label: 'Email liên hệ',
                controller: _emailContactController,
              ),
              _buildTextField(
                label: 'Điện thoại liên hệ',
                controller: _phoneContactController,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                  PhoneNumberFormatter(),
                ],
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
              _buildSwitchField(
                'Dùng chung',
                _isShared,
                (v) => setState(() => _isShared = v),
              ),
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

  Widget _buildSwitchField(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      title: Text(
        label,
        style: const TextStyle(color: Colors.grey, fontSize: 16),
      ),
      value: value,
      onChanged: onChanged,
      activeColor: Colors.blue,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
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
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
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
  final Country? initialCountry;
  final Province? initialProvince;
  final Ward? initialWard;
  final ValueChanged<Country?> onCountryChanged;
  final ValueChanged<Province?> onProvinceChanged;
  final ValueChanged<Ward?> onWardChanged;
  final TextEditingController streetController;
  final TextEditingController fullAddress;
  final VoidCallback? onCopyPressed;
  const _AddressSection({
    required this.title,
    required this.type,
    this.initialCountry,
    this.initialProvince,
    this.initialWard,
    required this.onCountryChanged,
    required this.onProvinceChanged,
    required this.onWardChanged,
    required this.streetController,
    required this.fullAddress,
    this.onCopyPressed,
  });

  @override
  State<_AddressSection> createState() => _AddressSectionState();
}

class _AddressSectionState extends State<_AddressSection> {
  Country? _selectedCountry;
  Province? _selectedProvince;
  Ward? _selectedWard;

  @override
  void initState() {
    super.initState();
    // ✅ Khởi tạo từ initial values
    _selectedCountry = widget.initialCountry;
    _selectedProvince = widget.initialProvince;
    _selectedWard = widget.initialWard;
  }

  @override
  void didUpdateWidget(covariant _AddressSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // ✅ Cập nhật khi parent thay đổi
    if (widget.initialCountry != oldWidget.initialCountry) {
      _selectedCountry = widget.initialCountry;
    }
    if (widget.initialProvince != oldWidget.initialProvince) {
      _selectedProvince = widget.initialProvince;
    }
    if (widget.initialWard != oldWidget.initialWard) {
      _selectedWard = widget.initialWard;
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

        // Tự động chọn Việt Nam nếu chưa chọn
        if (_selectedCountry == null && state.countries.isNotEmpty) {
          var vietnam = state.countries.firstWhere(
            (c) => c.id == 237,
            orElse: () => state.countries.first,
          );
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onCountryChanged(vietnam);
            context.read<LocationBloc>().add(
              FetchProvinces(vietnam.id, widget.type),
            );
          });
          _selectedCountry = vietnam;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              // Đảm bảo widget còn tồn tại
              context.read<LocationBloc>().add(
                FetchProvinces(vietnam.id, widget.type),
              );
            }
          });
        }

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
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ),
            if (widget.onCopyPressed != null)
              GestureDetector(
                onTap: widget.onCopyPressed,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    const Icon(Icons.copy, size: 18, color: Colors.blue),
                    const SizedBox(width: 6),
                    Text(
                      'Sao chép địa chỉ hóa đơn',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
          ],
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
