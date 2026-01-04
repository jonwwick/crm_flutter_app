import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_event.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_state.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/view/list_customer_sceen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_event.dart';
import 'package:crm_flutter_app/location/bloc/location_state.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:crm_flutter_app/location/models/country_model.dart';
import 'package:crm_flutter_app/location/models/province_model.dart';
import 'package:crm_flutter_app/location/models/ward_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class EditContactScreen extends StatefulWidget {
  final Contact contact;

  const EditContactScreen({super.key, required this.contact});

  @override
  State<EditContactScreen> createState() => _editContactSreenState();
}

class _editContactSreenState extends State<EditContactScreen> {
  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneMobileController = TextEditingController();
  final _phoneWorkController = TextEditingController();
  final _emailPersonalController = TextEditingController();
  final _emailWorkController = TextEditingController();
  final _zaloController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _billingStreetController = TextEditingController();
  final _billingFullAddressController = TextEditingController();
  final _shippingStreetController = TextEditingController();
  final _shippingFullAddressController = TextEditingController();
  final _facebookController = TextEditingController();
  final _bankAccountNumberController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _fullAdressShippingController = TextEditingController();
  final _fullAdressBillingController = TextEditingController();

  bool _isShared = false;

  // Selected simple values
  String? _selectedSalutation;
  String? _selectedPosition;
  String? _selectedDepartment;
  String? _selectedClassification; // Phân loại
  String? _selectedCustomerName; // Sẽ dùng để tìm Customer object
  DateTime? _dateOfBirth;
  String? _selectedGender;
  String? _selectedMaritalStatus;

  // Selected objects
  Customer? _selectedCustomer; // TODO: Cần có BLoC/Repo để tìm Customer
  Country? _selectedBillingCountry;
  Province? _selectedBillingProvince;
  Ward? _selectedBillingWard;
  Country? _selectedShippingCountry;
  Province? _selectedShippingProvince;
  Ward? _selectedShippingWard;
  // Initial string values (để prefill)
  String? _initialBillingCountryName;
  String? _initialBillingProvinceName;
  String? _initialBillingWardName;
  String? _initialShippingCountryName;
  String? _initialShippingProvinceName;
  String? _initialShippingWardName;

  // Flags
  bool _isExpanded = false;
  bool _hasPrefilledObjects = false;
  bool _didFetchInitialBillingProvinces = false;
  bool _didFetchInitialBillingWards = false;
  bool _didFetchInitialShippingProvinces = false;
  bool _didFetchInitialShippingWards = false;

  final Map<String, List<String>> _selectionOptions = {
    'salutation': ['- Không chọn -', 'Anh', 'Chị', 'Ông', 'Bà'],
    'position': [
      '- Không chọn -',
      'Giám đốc',
      'Trưởng phòng',
      'Nhân viên',
      'Khác',
    ],
    'department': [
      '- Không chọn -',
      'Ban giám đốc',
      'Kinh doanh',
      'Marketing',
      'Kế toán',
    ],
    'classification': ['- Không chọn -', 'Loại A', 'Loại B', 'Loại C'],
    'gender': ['- Không chọn -', 'Nam', 'Nữ', 'Khác'],
    'maritalStatus': [
      '- Không chọn -',
      'Độc thân',
      'Đã kết hôn',
      'Ly hôn',
      'Góa',
    ],
  };

  @override
  void initState() {
    super.initState();
    context.read<UserManagementBloc>().add(LoadUsersEvent());

    _prefillForm(); // 1. Điền text và lưu tên initial

    // 2. Tải dữ liệu BLoC
    context.read<LocationBloc>().add(FetchCountries());

    // 3. Lắng nghe thay đổi
    _billingStreetController.addListener(
      () => _updateFullAddress(AddressType.billing),
    );
    _shippingStreetController.addListener(
      () => _updateFullAddress(AddressType.shipping),
    );
  }

  @override
  void dispose() {
    // Kiểm tra nếu tất cả đã xong
    _firstNameController.dispose();
    _lastNameController.dispose();
    _fullNameController.dispose();
    _phoneMobileController.dispose();
    _phoneWorkController.dispose();
    _emailPersonalController.dispose();
    _emailWorkController.dispose();
    _zaloController.dispose();
    _descriptionController.dispose();
    _billingStreetController.dispose();
    _billingFullAddressController.dispose();
    _shippingStreetController.dispose();
    _shippingFullAddressController.dispose();
    _facebookController.dispose();
    _bankAccountNumberController.dispose();
    _bankNameController.dispose();
    _fullAdressShippingController.dispose();
    _fullAdressBillingController.dispose();
    super.dispose();
  }

  void _prefillForm() {
    final contact = widget.contact;

    // Text fields
    _firstNameController.text = contact.firstName ?? '';
    _lastNameController.text = contact.lastName ?? '';
    _fullNameController.text = contact.fullName;
    _phoneMobileController.text = contact.phoneMobile ?? '';
    _phoneWorkController.text = contact.phoneWork ?? '';
    _emailPersonalController.text = contact.emailPersonal ?? '';
    _emailWorkController.text = contact.emailWork ?? '';
    _zaloController.text = contact.zalo ?? '';
    _descriptionController.text = contact.description ?? '';

    // Simple selections
    _selectedSalutation = contact.salutation;
    _selectedPosition = contact.position;
    _selectedDepartment = contact.department;
    _selectedClassification = contact.classification;
    _selectedCustomerName = contact.customerName; // Lưu tên
    _dateOfBirth = contact.dateOfBirth;
    _selectedGender = contact.gender;
    _selectedMaritalStatus = contact.maritalStatus;
    _facebookController.text = contact.facebook ?? '';
    _bankAccountNumberController.text = contact.bankAccountNumber ?? '';
    _bankNameController.text = contact.bankName ?? '';
    _isShared = contact.isShared ?? false;

    // Lấy địa chỉ
    Address? billingAddr;
    Address? shippingAddr;

    try {
      billingAddr = contact.addresses.firstWhere((a) => a.type == 'billing');
    } catch (e) {
      billingAddr = null;
    }

    try {
      shippingAddr = contact.addresses.firstWhere((a) => a.type == 'shipping');
    } catch (e) {
      shippingAddr = null;
    }

    // Điền text địa chỉ
    _billingStreetController.text = billingAddr?.street ?? '';
    _billingFullAddressController.text = billingAddr?.fullAddress ?? '';
    _shippingStreetController.text = shippingAddr?.street ?? '';
    _shippingFullAddressController.text = shippingAddr?.fullAddress ?? '';

    // Lưu tên initial để BLoC prefill
    _initialBillingCountryName = billingAddr?.country;
    _initialBillingProvinceName = billingAddr?.province;
    _initialBillingWardName = billingAddr?.ward;
    _initialShippingCountryName = shippingAddr?.country;
    _initialShippingProvinceName = shippingAddr?.province;
    _initialShippingWardName = shippingAddr?.ward;
  }

  // Hàm này sẽ được BLoCListener gọi để tự động điền các object
  void _updateSelectionsFromState(LocationState locationState) {
    if (_hasPrefilledObjects) return;
    if (locationState.status != LocationStatus.loaded) return;

    bool needsSetState = false;
    final countries = locationState.countries;

    // --- XỬ LÝ BILLING ADDRESS ---
    if (_selectedBillingCountry == null &&
        _initialBillingCountryName != null &&
        countries.isNotEmpty) {
      try {
        _selectedBillingCountry = countries.firstWhere(
          (c) => c.commonName == _initialBillingCountryName,
        );
        needsSetState = true;
        if (!_didFetchInitialBillingProvinces) {
          context.read<LocationBloc>().add(
            FetchProvinces(_selectedBillingCountry!.id, AddressType.billing),
          );
          _didFetchInitialBillingProvinces = true;
        }
      } catch (e) {
        print('Không tìm thấy billing country: $_initialBillingCountryName');
      }
    }

    if (_selectedBillingProvince == null &&
        _initialBillingProvinceName != null &&
        locationState.billingProvinces.isNotEmpty) {
      try {
        _selectedBillingProvince = locationState.billingProvinces.firstWhere(
          (p) => p.name == _initialBillingProvinceName,
        );
        needsSetState = true;
        if (!_didFetchInitialBillingWards) {
          context.read<LocationBloc>().add(
            FetchWards(_selectedBillingProvince!.id, AddressType.billing),
          );
          _didFetchInitialBillingWards = true;
        }
      } catch (e) {
        print('Không tìm thấy billing province: $_initialBillingProvinceName');
      }
    }

    if (_selectedBillingWard == null &&
        _initialBillingWardName != null &&
        locationState.billingWards.isNotEmpty) {
      try {
        _selectedBillingWard = locationState.billingWards.firstWhere(
          (w) => w.name == _initialBillingWardName,
        );
        needsSetState = true;
      } catch (e) {
        print('Không tìm thấy billing ward: $_initialBillingWardName');
      }
    }

    if (_selectedShippingCountry == null &&
        _initialShippingCountryName != null &&
        countries.isNotEmpty) {
      try {
        _selectedShippingCountry = countries.firstWhere(
          (c) => c.commonName == _initialShippingCountryName,
        );
        needsSetState = true;
        if (!_didFetchInitialShippingProvinces) {
          context.read<LocationBloc>().add(
            FetchProvinces(_selectedShippingCountry!.id, AddressType.shipping),
          );
          _didFetchInitialShippingProvinces = true;
        }
      } catch (e) {
        print('Không tìm thấy billing country: $_initialShippingCountryName');
      }
    }

    if (_selectedShippingProvince == null &&
        _initialShippingProvinceName != null &&
        locationState.shippingProvinces.isNotEmpty) {
      try {
        _selectedShippingProvince = locationState.shippingProvinces.firstWhere(
          (p) => p.name == _initialShippingProvinceName,
        );
        needsSetState = true;
        if (!_didFetchInitialShippingWards) {
          context.read<LocationBloc>().add(
            FetchWards(_selectedShippingProvince!.id, AddressType.shipping),
          );
          _didFetchInitialShippingWards = true;
        }
      } catch (e) {
        print(
          'Không tìm thấy shipping province: $_initialShippingProvinceName',
        );
      }
    }

    if (_selectedShippingWard == null &&
        _initialShippingWardName != null &&
        locationState.shippingWards.isNotEmpty) {
      try {
        _selectedShippingWard = locationState.shippingWards.firstWhere(
          (w) => w.name == _initialShippingWardName,
        );
        needsSetState = true;
      } catch (e) {
        print('Không tìm thấy shipping ward: $_initialShippingWardName');
      }
    }

    bool billingDone =
        (_initialBillingCountryName == null ||
            _selectedBillingCountry != null) &&
        (_initialBillingProvinceName == null ||
            _selectedBillingProvince != null) &&
        (_initialBillingWardName == null || _selectedBillingWard != null);

    bool shippingDone =
        (_initialShippingCountryName == null ||
            _selectedShippingCountry != null) &&
        (_initialShippingProvinceName == null ||
            _selectedShippingProvince != null) &&
        (_initialShippingWardName == null || _selectedShippingWard != null);

    if (billingDone && shippingDone) {
      _hasPrefilledObjects = true;
      print('✅ Prefill hoàn tất cả billing và shipping');
    }

    if (needsSetState && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
  }

  void _updateFullAddress(AddressType type) {
    List<String?> parts = [];
    if (type == AddressType.billing) {
      parts = [
        _billingStreetController.text,
        _selectedBillingWard?.name,
        _selectedBillingProvince?.name,
        _selectedBillingCountry?.commonName,
      ];
      _billingFullAddressController.text = parts
          .where((p) => p != null && p.isNotEmpty)
          .join(', ');
    } else {
      parts = [
        _shippingStreetController.text,
        _selectedShippingWard?.name,
        _selectedShippingProvince?.name,
        _selectedShippingCountry?.commonName,
      ];
      _shippingFullAddressController.text = parts
          .where((p) => p != null && p.isNotEmpty)
          .join(', ');
    }
  }

  void _onSave() {
    print('🔵 [EditContact] Saving with:');
    print('   _selectedCustomer: ${_selectedCustomer?.name}');
    print('   _selectedCustomer?.id: ${_selectedCustomer?.id}');
    print('   widget.contact.customerId: ${widget.contact.customerId}');
    print(
      '   Final customer_id: ${_selectedCustomer?.id ?? widget.contact.customerId}',
    );
    // 1. Thu thập dữ liệu
    final contactData = {
      'first_name': _firstNameController.text,
      'last_name': _lastNameController.text,
      'full_name': _fullNameController.text,
      'phone_mobile': _phoneMobileController.text,
      'phone_work': _phoneWorkController.text,
      'email_personal': _emailPersonalController.text,
      'email_work': _emailWorkController.text,
      'zalo': _zaloController.text,
      'description': _descriptionController.text,
      'salutation': _selectedSalutation,
      'position': _selectedPosition,
      'department': _selectedDepartment,
      'classification': _selectedClassification,
      'customerId': _selectedCustomer?.id ?? widget.contact.customerId,
      'date_of_birth': _dateOfBirth?.toIso8601String(),
      'gender': _selectedGender,
      'marital_status': _selectedMaritalStatus,
      'facebook': _facebookController.text,
      'bank_account_number': _bankAccountNumberController.text,
      'bank_name': _bankNameController.text,
      'isShared': _isShared,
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
                'full_address': _billingFullAddressController.text,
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
                'full_address': _shippingFullAddressController.text, // ✅ ĐÚNG
              }
              : null,
    };

    // 3. Gửi Event
    context.read<ContactBloc>().add(
      UpdateContact(widget.contact.id, contactData),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ContactBloc, ContactState>(
          listener: (context, state) {
            if (state is ContactUpdateLoading ||
                state is ContactDeleteLoading) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder:
                    (context) =>
                        const Center(child: CircularProgressIndicator()),
              );
            } else if (state is ContactUpdateSuccess) {
              Navigator.of(context).pop();

              Navigator.of(context).pop(true);
            } else if (state is ContactUpdateFailure ||
                state is ContactDeleteFailure) {
              Navigator.of(context).pop(); // Tắt dialog loading
              final error =
                  (state is ContactUpdateFailure)
                      ? state.error
                      : (state as ContactDeleteFailure).error;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(error), backgroundColor: Colors.red),
              );
            }
          },
        ),
        BlocListener<LocationBloc, LocationState>(
          listener: (context, locationState) {
            _updateSelectionsFromState(locationState);
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Text('Sửa Liên hệ'),
          centerTitle: true,
          leading: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Hủy',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              _buildSectionHeader('THÔNG TIN CHUNG'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    _buildSingleSelectionField<String>(
                      label: 'Xưng hô',
                      value: _selectedSalutation,
                      options: _selectionOptions['salutation']!,
                      displayItem: (i) => i,
                      onChange: (v) => setState(() => _selectedSalutation = v),
                    ),
                    _buildTextField(
                      label: 'Họ và đệm',
                      controller: _firstNameController,
                    ),
                    _buildTextField(
                      label: 'Tên',
                      controller: _lastNameController,
                      isRequired: true,
                    ),
                    _buildTextField(
                      label: 'Họ và tên',
                      controller: _fullNameController,
                    ),
                    _buildSingleSelectionField<String>(
                      label: 'Chức danh',
                      value: _selectedPosition,
                      options: _selectionOptions['position']!,
                      displayItem: (i) => i,
                      onChange: (v) => setState(() => _selectedPosition = v),
                    ),
                    _buildTextField(
                      label: 'ĐT di động',
                      controller: _phoneMobileController,
                    ),

                    if (_isExpanded) ...[
                      _buildTextField(
                        label: 'ĐT cơ quan',
                        controller: _phoneWorkController,
                      ),
                      _buildTextField(
                        label: 'Email cá nhân',
                        controller: _emailPersonalController,
                      ),
                      _buildTextField(
                        label: 'Email cơ quan',
                        controller: _emailWorkController,
                      ),
                      _buildTextField(
                        label: 'Zalo',
                        controller: _zaloController,
                      ),
                      _buildSingleSelectionField<String>(
                        label: 'Phòng ban',
                        value: _selectedDepartment,
                        options: _selectionOptions['department']!,
                        displayItem: (i) => i,
                        onChange:
                            (v) => setState(() => _selectedDepartment = v),
                      ),
                      _buildSingleSelectionField<String>(
                        label: 'Phân loại',
                        value: _selectedClassification,
                        options: _selectionOptions['classification']!,
                        displayItem: (i) => i,
                        onChange:
                            (v) => setState(() => _selectedClassification = v),
                      ),
                      _buildSelectorField(
                        'Khách hàng',
                        _selectedCustomer?.name ?? _selectedCustomerName,
                        () async {
                          final result = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (_) => BlocProvider.value(
                                    // Cung cấp BLoC đã có
                                    value: BlocProvider.of<CustomerBloc>(
                                      context,
                                    ),
                                    child: const CustomerListScreen(
                                      isPickerMode: true,
                                    ),
                                  ),
                            ),
                          );

                          if (result != null && result is Customer) {
                            setState(() {
                              _selectedCustomer = result;
                            });
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),

              // --- Khối địa chỉ Hóa đơn (Billing) ---
              if (_isExpanded) ...[
                _buildSectionHeader('THÔNG TIN ĐỊA CHỈ'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _AddressSection(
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
                    fullAddress: _billingFullAddressController,
                  ),
                ),
              ],

              // --- Khối địa chỉ Giao hàng (Shipping) ---
              if (_isExpanded) ...[
                _buildSectionHeader('THÔNG TIN ĐỊA CHỈ GIAO HÀNG'),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _AddressSection(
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
                    fullAddress: _shippingFullAddressController,
                  ),
                ),
              ],

              if (_isExpanded) ...[
                _buildSectionHeader('THÔNG TIN KHÁC'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      _buildDateField(
                        label: 'Ngày sinh',
                        value: _dateOfBirth,
                        onDataSelected: (newDate) {
                          setState(() => _dateOfBirth = newDate);
                        },
                      ),
                      _buildSingleSelectionField<String>(
                        label: 'Giới tính',
                        value: _selectedGender,
                        options: _selectionOptions['gender']!,
                        displayItem: (i) => i,
                        onChange: (v) => setState(() => _selectedGender = v),
                      ),
                      _buildSingleSelectionField<String>(
                        label: 'Tình trạng hôn nhân',
                        value: _selectedMaritalStatus,
                        options: _selectionOptions['maritalStatus']!,
                        displayItem: (i) => i,
                        onChange:
                            (v) => setState(() => _selectedMaritalStatus = v),
                      ),
                      _buildTextField(
                        label: 'Facebook',
                        controller: _facebookController,
                      ),
                      _buildTextField(
                        label: 'Tài khoản ngân hàng',
                        controller: _bankAccountNumberController,
                      ),
                      _buildTextField(
                        label: 'Mở tại ngân hàng',
                        controller: _bankNameController,
                      ),
                    ],
                  ),
                ),
              ],

              // --- Thông tin mô tả ---
              if (_isExpanded) ...[
                _buildSectionHeader('THÔNG TIN MÔ TẢ'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _buildTextField(
                    label: 'Mô tả',
                    controller: _descriptionController,
                  ),
                ),
              ],
              if (_isExpanded) ...[
                _buildSectionHeader('THÔNG TIN HỆ THỐNG'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _buildSwitchField(
                    'Dùng chung',
                    _isShared,
                    (v) => setState(() => _isShared = v),
                  ),
                ),
              ],

              // Nút Ẩn/Hiện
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
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton(
              onPressed: _onSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('LƯU', style: TextStyle(color: Colors.white)),
            ),
          ),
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

  Widget _buildDateField({
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime> onDataSelected,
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
          onDataSelected(pickedDate);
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
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.blue),
          ),
          suffixIcon: const Icon(
            Icons.calendar_today_outlined,
            size: 20,
            color: Colors.blue,
          ),
        ),
        child: Text(
          value == null ? label : _formatDate(value),
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool isRequired = false,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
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

  Widget _buildSingleSelectionField<T>({
    required String label,
    required T? value,
    required List<T> options,
    required String Function(T) displayItem,
    required ValueChanged<T?> onChange,
    bool isEnabled = true,
  }) {
    return InkWell(
      onTap:
          isEnabled
              ? () async {
                final result = await showModalBottomSheet<T>(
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
                            title: label,
                            items: options,
                            initialValue: value,
                            displayItem: displayItem,
                          ),
                        ),
                      ),
                );
                onChange(result);
              }
              : null,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            fontSize: 16,
            color: isEnabled ? Colors.grey[600] : Colors.grey[400],
          ),
          floatingLabelBehavior:
              value == null
                  ? FloatingLabelBehavior.never
                  : FloatingLabelBehavior.auto,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          contentPadding: const EdgeInsets.only(top: 10, bottom: 10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                value != null
                    ? displayItem(value)
                    : (isEnabled ? label : 'Chọn cấp trên trước'),
                style: TextStyle(
                  fontSize: 16,
                  color: isEnabled ? Colors.black : Colors.grey,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _AddressSection extends StatefulWidget {
  final AddressType type;
  final Country? initialCountry;
  final Province? initialProvince;
  final Ward? initialWard;
  final ValueChanged<Country?> onCountryChanged;
  final ValueChanged<Province?> onProvinceChanged;
  final ValueChanged<Ward?> onWardChanged;
  final TextEditingController streetController;
  final TextEditingController fullAddress;

  const _AddressSection({
    required this.type,
    this.initialCountry,
    this.initialProvince,
    this.initialWard,
    required this.onCountryChanged,
    required this.onProvinceChanged,
    required this.onWardChanged,
    required this.streetController,
    required this.fullAddress,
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
    _selectedCountry = widget.initialCountry;
    _selectedProvince = widget.initialProvince;
    _selectedWard = widget.initialWard;
  }

  @override
  void didUpdateWidget(_AddressSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCountry != oldWidget.initialCountry) {
      setState(() => _selectedCountry = widget.initialCountry);
    }
    if (widget.initialProvince != oldWidget.initialProvince) {
      setState(() => _selectedProvince = widget.initialProvince);
    }
    if (widget.initialWard != oldWidget.initialWard) {
      setState(() => _selectedWard = widget.initialWard);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationBloc, LocationState>(
      builder: (context, state) {
        final countries = state.countries;
        final provinces =
            (widget.type == AddressType.billing)
                ? state.billingProvinces
                : state.shippingProvinces;
        final wards =
            (widget.type == AddressType.billing)
                ? state.billingWards
                : state.shippingWards;

        return Column(
          children: [
            _buildSingleSelectionField<Country>(
              label: 'Quốc gia',
              value: _selectedCountry,
              options: countries,
              displayItem: (c) => c.commonName,
              onChange: (country) {
                setState(() {
                  _selectedCountry = country;
                  _selectedProvince = null;
                  _selectedWard = null;
                });
                widget.onCountryChanged(country);
                if (country != null) {
                  context.read<LocationBloc>().add(
                    FetchProvinces(country.id, widget.type),
                  );
                }
              },
            ),
            _buildSingleSelectionField<Province>(
              label: 'Tỉnh/Thành phố',
              value: _selectedProvince,
              options: provinces,
              isEnabled: _selectedCountry != null,
              displayItem: (p) => p.name,
              onChange: (province) {
                setState(() {
                  _selectedProvince = province;
                  _selectedWard = null;
                });
                widget.onProvinceChanged(province);
                if (province != null) {
                  context.read<LocationBloc>().add(
                    FetchWards(province.id, widget.type),
                  );
                }
              },
            ),
            _buildSingleSelectionField<Ward>(
              label: 'Quận/Huyện',
              value: _selectedWard,
              options: wards,
              isEnabled: _selectedProvince != null,
              displayItem: (w) => w.name,
              onChange: (ward) {
                setState(() => _selectedWard = ward);
                widget.onWardChanged(ward);
              },
            ),
            _buildTextField(
              label: 'Số nhà, Đường phố',
              controller: widget.streetController,
            ),
            _buildTextField(
              label: 'Địa chỉ đầy đủ',
              controller: widget.fullAddress,
            ),
          ],
        );
      },
    );
  }

  // --- HELPER WIDGETS CHO _AddressSection ---
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
      ),
    );
  }

  Widget _buildSingleSelectionField<T>({
    required String label,
    required T? value,
    required List<T> options,
    required String Function(T) displayItem,
    required ValueChanged<T?> onChange,
    bool isEnabled = true,
  }) {
    return InkWell(
      onTap:
          isEnabled
              ? () async {
                final result = await showModalBottomSheet<T>(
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
                            title: label,
                            items: options,
                            initialValue: value,
                            displayItem: displayItem,
                          ),
                        ),
                      ),
                );
                onChange(result);
              }
              : null,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            fontSize: 16,
            color: isEnabled ? Colors.grey[600] : Colors.grey[400],
          ),
          floatingLabelBehavior:
              value == null
                  ? FloatingLabelBehavior.never
                  : FloatingLabelBehavior.auto,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          contentPadding: const EdgeInsets.only(top: 10, bottom: 10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                value != null
                    ? displayItem(value)
                    : (isEnabled ? label : 'Chọn cấp trên trước'),
                style: TextStyle(
                  fontSize: 16,
                  color: isEnabled ? Colors.black : Colors.grey,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

// =======================================================================
// WIDGET CON: _SelectionSheet
// =======================================================================
class _SelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final String Function(T) displayItem;
  final T? initialValue; // Sửa tên từ selectedValue

  const _SelectionSheet({
    super.key,
    required this.title,
    required this.items,
    required this.displayItem,
    this.initialValue, // Sửa tên
  });

  @override
  State<_SelectionSheet<T>> createState() => _SelectionSheetState<T>();
}

class _SelectionSheetState<T> extends State<_SelectionSheet<T>> {
  late List<T> _filteredItems;
  final TextEditingController _searchController = TextEditingController();
  T? _selectedValue; // Thêm state nội bộ để xử lý radio button

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _selectedValue = widget.initialValue;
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
            AppBar(
              // Dùng AppBar cho tiện
              title: Text(widget.title),
              automaticallyImplyLeading: false,
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(_selectedValue),
                  child: const Text(
                    'Xong',
                    style: TextStyle(color: Colors.blue, fontSize: 16),
                  ),
                ),
              ],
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
                  final isSelected = item == _selectedValue;
                  return ListTile(
                    title: Text(widget.displayItem(item)),
                    trailing:
                        isSelected
                            ? const Icon(Icons.check, color: Colors.blue)
                            : null,
                    onTap: () {
                      setState(() => _selectedValue = item);
                      // Tự động đóng khi chọn
                      // Navigator.of(context).pop(item);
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
