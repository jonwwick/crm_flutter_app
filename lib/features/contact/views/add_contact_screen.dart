import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_event.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_state.dart';
import 'package:crm_flutter_app/features/contact/views/contact_detail_screen.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/view/list_customer_sceen.dart';
import 'package:crm_flutter_app/features/lead/bloc/ead_event.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/lead/model/lead_model.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_event.dart';
import 'package:crm_flutter_app/location/bloc/location_state.dart';
import 'package:crm_flutter_app/location/models/country_model.dart';
import 'package:crm_flutter_app/location/models/province_model.dart';
import 'package:crm_flutter_app/location/models/ward_model.dart';
import 'package:crm_flutter_app/utils/format_text_input.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class AddContactScreen extends StatefulWidget {
  final String? customTitle;
  final Lead? prefillLead;
  const AddContactScreen({super.key, this.customTitle, this.prefillLead});

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  bool _isExpanded = false;
  final Map<String, bool> _switchValues = {};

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
  final _facebookController = TextEditingController();
  final _bankAccountNumberController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _billingStreetController = TextEditingController();
  final _billingFullAddressController = TextEditingController();
  final _shippingStreetController = TextEditingController();
  final _shippingFullAddressController = TextEditingController();
  final _fullAdressShippingController = TextEditingController();
  final _fullAdressBillingController = TextEditingController();

  // Selected simple values
  String? _selectedSalutation;
  String? _selectedPosition;
  String? _selectedDepartment;
  String? _selectedClassification;
  DateTime? _dateOfBirth;
  String? _selectedGender;
  String? _selectedMaritalStatus;
  bool _isShared = false;
  // Selected objects
  Customer? _selectedCustomer; // Dùng để lưu khách hàng được chọn
  Country? _selectedBillingCountry;
  Province? _selectedBillingProvince;
  Ward? _selectedBillingWard;
  Country? _selectedShippingCountry;
  Province? _selectedShippingProvince;
  Ward? _selectedShippingWard;

  String? _prefillCountryName;
  String? _prefillProvinceName;
  String? _prefillWardName;
  bool _hasPrefillData = false;

  // Dữ liệu tĩnh cho các dropdown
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
      'Khác',
    ],
  };

  @override
  void initState() {
    super.initState();
    // Tải dữ liệu địa chỉ
    context.read<LocationBloc>().add(FetchCountries());

    // Tự động cập nhật địa chỉ đầy đủ khi gõ
    _billingStreetController.addListener(
      () => _updateFullAddress(AddressType.billing),
    );
    _shippingStreetController.addListener(
      () => _updateFullAddress(AddressType.shipping),
    );

    if (widget.prefillLead != null) {
      final lead = widget.prefillLead!;

      // 1. Thông tin cá nhân
      _firstNameController.text = lead.firstName ?? '';
      _lastNameController.text = lead.lastName ?? '';
      _fullNameController.text = lead.fullName;

      // 2. Liên hệ
      _phoneMobileController.text = lead.phoneMobile ?? '';
      _phoneWorkController.text = lead.phoneWork ?? '';
      _emailPersonalController.text = lead.emailPersonal ?? '';
      _emailWorkController.text = lead.emailWork ?? '';
      _zaloController.text = lead.zalo ?? '';

      // 3. Thông tin khác
      _descriptionController.text = lead.description ?? '';
      _bankAccountNumberController.text = lead.bankAccountNumber ?? '';
      _bankNameController.text = lead.bankName ?? '';

      // 4. Dropdown (Chỉ gán nếu giá trị khớp với danh sách options)
      if (lead.salutation != null &&
          _selectionOptions['salutation']!.contains(lead.salutation)) {
        _selectedSalutation = lead.salutation;
      }

      if (lead.position != null &&
          _selectionOptions['position']!.contains(lead.position)) {
        _selectedPosition = lead.position;
      }

      if (lead.department != null &&
          _selectionOptions['department']!.contains(lead.department)) {
        _selectedDepartment = lead.department;
      }

      // 5. Địa chỉ (Lấy địa chỉ đầu tiên của Lead đưa vào địa chỉ Hóa đơn của Contact)
      if (lead.addresses.isNotEmpty) {
        final addr = lead.addresses.first;
        _prefillCountryName = addr.country;
        _prefillProvinceName = addr.province;
        _prefillWardName = addr.ward;
        _hasPrefillData = true;

        _billingStreetController.text = addr.street ?? '';
        _billingFullAddressController.text = addr.formattedAddress ?? '';
      }
    }
  }

  @override
  void dispose() {
    // Giải phóng bộ nhớ
    _firstNameController.dispose();
    _lastNameController.dispose();
    _fullNameController.dispose();
    _phoneMobileController.dispose();
    _phoneWorkController.dispose();
    _emailPersonalController.dispose();
    _emailWorkController.dispose();
    _zaloController.dispose();
    _descriptionController.dispose();
    _facebookController.dispose();
    _bankAccountNumberController.dispose();
    _bankNameController.dispose();
    _billingStreetController.dispose();
    _billingFullAddressController.dispose();
    _shippingStreetController.dispose();
    _shippingFullAddressController.dispose();
    _fullAdressShippingController.dispose();
    _fullAdressBillingController.dispose();
    super.dispose();
  }

  void _onSave() {
    final rawPhoneMobile = _phoneMobileController.text.replaceAll('-', '');

    final rawPhoneWork = _phoneWorkController.text.replaceAll('-', '');

    final rawZalo = _zaloController.text.replaceAll('-', '');

    // 1. Thu thập dữ liệu
    final contactData = {
      'first_name': _firstNameController.text,
      'last_name': _lastNameController.text,
      'full_name': _fullNameController.text,
      'phone_mobile': rawPhoneMobile,
      'phone_work': rawPhoneWork,
      'email_personal': _emailPersonalController.text,
      'email_work': _emailWorkController.text,
      'zalo': rawZalo,
      'description': _descriptionController.text,
      'salutation': _selectedSalutation,
      'position': _selectedPosition,
      'isShared': _isShared,
      'department': _selectedDepartment,
      'classification': _selectedClassification,
      'customer_id': _selectedCustomer?.id,
      'date_of_birth': _dateOfBirth?.toIso8601String(),
      'gender': _selectedGender,
      'marital_status': _selectedMaritalStatus,
      'facebook': _facebookController.text,
      'bank_account_number': _bankAccountNumberController.text,
      'bank_name': _bankNameController.text,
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
                'full_address': _shippingFullAddressController.text,
              }
              : null,
    };

    // 3. Gửi Event
    context.read<ContactBloc>().add(CreateContact(contactData));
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

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ContactBloc, ContactState>(
          listener: (context, state) {
            if (state is ContactCreationLoading) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder:
                    (context) =>
                        const Center(child: CircularProgressIndicator()),
              );
            } else if (state is ContactCreationSuccess) {
              Navigator.of(context).pop();
              if (widget.prefillLead != null) {
                // A. Gửi lệnh xóa Lead cũ
                print("🚀 Đang xóa Lead cũ ID: ${widget.prefillLead!.id}");
                context.read<LeadBloc>().add(
                  DeleteLead(widget.prefillLead!.id),
                );

                // B. Thông báo
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Chuyển đổi thành công! Đã xóa Tiềm năng cũ.',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );

                // C. Điều hướng thông minh:
                // Xóa màn hình "Add Contact" VÀ "Lead Detail" khỏi stack.
                // Mở màn hình "Contact Detail"
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder:
                        (_) => MultiBlocProvider(
                          providers: [
                            // Cung cấp lại các Bloc cần thiết cho ContactDetail
                            BlocProvider.value(
                              value: BlocProvider.of<ContactBloc>(context),
                            ),
                            BlocProvider.value(
                              value: BlocProvider.of<ActivityBloc>(context),
                            ),
                            BlocProvider.value(
                              value: BlocProvider.of<CustomerBloc>(context),
                            ),
                            BlocProvider.value(
                              value: BlocProvider.of<OrderBloc>(context),
                            ),
                            BlocProvider.value(
                              value: BlocProvider.of<OpportunityBloc>(context),
                            ),
                            BlocProvider.value(
                              value: BlocProvider.of<LocationBloc>(context),
                            ),
                          ],
                          // state.contact chính là Contact vừa tạo
                          child: ContactDetailScreen(contact: state.contact),
                        ),
                  ),
                  (route) {
                    // Giữ lại màn hình danh sách (LeadList hoặc MainScreen)
                    // Điều chỉnh logic này tùy thuộc vào route name bạn đặt
                    return route.settings.name == '/lead_list' || route.isFirst;
                  },
                );
              } else {
                // Push sang ContactDetailScreen với contact vừa tạo
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder:
                            (_) => ContactDetailScreen(contact: state.contact),
                      ),
                    )
                    .then((result) {
                      // Khi quay lại từ DetailScreen, nếu có cập nhật thì pop với result = true
                      if (result == true) {
                        Navigator.of(
                          context,
                        ).pop(true); // Pop về ListScreen với result = true
                      }
                    });
              }
            } else if (state is ContactCreationFailure) {
              Navigator.of(context).pop(); // Tắt dialog loading
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.error),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
        BlocListener<LocationBloc, LocationState>(
          listener: (context, state) {
            if (!_hasPrefillData) return; // Nếu không cần prefill thì bỏ qua

            // 1. Tự động chọn Quốc gia
            if (state.countries.isNotEmpty &&
                _selectedBillingCountry == null &&
                _prefillCountryName != null) {
              try {
                // Tìm quốc gia theo tên (Không phân biệt hoa thường)
                final country = state.countries.firstWhere(
                  (c) =>
                      c.commonName.toLowerCase() ==
                      _prefillCountryName!.toLowerCase(),
                );
                setState(() => _selectedBillingCountry = country);

                // Kích hoạt load Tỉnh/Thành
                context.read<LocationBloc>().add(
                  FetchProvinces(country.id, AddressType.billing),
                );
              } catch (_) {}
            }

            // 2. Tự động chọn Tỉnh/Thành (Khi list BillingProvinces đã load)
            if (state.billingProvinces.isNotEmpty &&
                _selectedBillingProvince == null &&
                _prefillProvinceName != null) {
              try {
                final province = state.billingProvinces.firstWhere(
                  (p) =>
                      p.name.toLowerCase().contains(
                        _prefillProvinceName!.toLowerCase(),
                      ) ||
                      _prefillProvinceName!.toLowerCase().contains(
                        p.name.toLowerCase(),
                      ),
                );
                setState(() => _selectedBillingProvince = province);

                // Kích hoạt load Quận/Huyện
                context.read<LocationBloc>().add(
                  FetchWards(province.id, AddressType.billing),
                );
              } catch (_) {}
            }

            // 3. Tự động chọn Phường/Xã (Khi list BillingWards đã load)
            if (state.billingWards.isNotEmpty &&
                _selectedBillingWard == null &&
                _prefillWardName != null) {
              try {
                final ward = state.billingWards.firstWhere(
                  (w) =>
                      w.name.toLowerCase().contains(
                        _prefillWardName!.toLowerCase(),
                      ) ||
                      _prefillWardName!.toLowerCase().contains(
                        w.name.toLowerCase(),
                      ),
                );
                setState(() {
                  _selectedBillingWard = ward;
                  // Sau khi chọn xong ward, coi như hoàn tất prefill
                  _hasPrefillData = false;
                });
                _updateFullAddress(AddressType.billing);
              } catch (_) {
                print('⚠️ Không tìm thấy phường/xã: $_prefillWardName');
              }
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy', style: TextStyle(color: Colors.black)),
          ),
          title: Text(
            (widget.prefillLead != null)
                ? 'Chuyển đổi Liên hệ'
                : 'Thêm Liên hệ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Column(
            children: [
              _buildSectionHeader('THÔNG TIN CHUNG'),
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
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                  PhoneNumberFormatter(),
                ],
              ),

              // --- Nút mở rộng ---
              if (_isExpanded) ...[
                _buildTextField(
                  label: 'ĐT cơ quan',
                  controller: _phoneWorkController,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                    PhoneNumberFormatter(),
                  ],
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
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                    PhoneNumberFormatter(),
                  ],
                ),
                _buildSingleSelectionField<String>(
                  label: 'Phòng ban',
                  value: _selectedDepartment,
                  options: _selectionOptions['department']!,
                  displayItem: (i) => i,
                  onChange: (v) => setState(() => _selectedDepartment = v),
                ),
                _buildSingleSelectionField<String>(
                  label: 'Phân loại',
                  value: _selectedClassification,
                  options: _selectionOptions['classification']!,
                  displayItem: (i) => i,
                  onChange: (v) => setState(() => _selectedClassification = v),
                ),
                // TODO: Tạo _SelectorFormField cho Customer
                _buildSelectorField(
                  'Khách hàng',
                  _selectedCustomer?.name,
                  () async {
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (_) => BlocProvider.value(
                              // Cung cấp BLoC đã có
                              value: BlocProvider.of<CustomerBloc>(context),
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

              if (_isExpanded) ...[
                _buildSectionHeader('THÔNG TIN KHÁC'),
                _buildDateField(
                  label: 'Ngày sinh',
                  value: _dateOfBirth,
                  onDateSelected: (newDate) {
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
                  onChange: (v) => setState(() => _selectedMaritalStatus = v),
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

              if (_isExpanded) ...[
                _buildSectionHeader('THÔNG TIN ĐỊA CHỈ HÓA ĐƠN'),
                _AddressSection(
                  type: AddressType.billing,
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
                  initialCountry: _selectedBillingCountry,
                  initialProvince: _selectedBillingProvince,
                  initialWard: _selectedBillingWard,
                ),
              ],

              if (_isExpanded) ...[
                _buildSectionHeader('THÔNG TIN ĐỊA CHỈ GIAO HÀNG'),
                _AddressSection(
                  type: AddressType.shipping,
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
              ],

              if (_isExpanded) ...[
                _buildSectionHeader('THÔNG TIN MÔ TẢ'),
                _buildTextField(
                  label: 'Mô tả',
                  controller: _descriptionController,
                ),
              ],
              if (_isExpanded) ...[
                _buildSectionHeader('THÔNG TIN HỆ THỐNG'),
                _buildSwitchField(
                  'Dùng chung',
                  _isShared,
                  (v) => setState(() => _isShared = v),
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

  // --- CÁC HÀM HELPER WIDGET ---
  // (Copy toàn bộ các hàm _build... và widget _SelectionSheet từ file EditContactScreen)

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
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: TextFormField(
        controller: controller,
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
  }) {
    String _formatDate(DateTime? date) {
      if (date == null) return '';
      return DateFormat('dd/MM/yyyy').format(date);
    }

    return InkWell(
      onTap: () async {
        final DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime(2101),
        );
        if (pickedDate != null) {
          onDateSelected(pickedDate);
        }
      },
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
  final ValueChanged<Country?> onCountryChanged;
  final ValueChanged<Province?> onProvinceChanged;
  final ValueChanged<Ward?> onWardChanged;
  final TextEditingController streetController;
  final TextEditingController fullAddress;

  final Country? initialCountry;
  final Province? initialProvince;
  final Ward? initialWard;

  const _AddressSection({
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

  @override
  void initState() {
    super.initState();

    // ✅ Khởi tạo với giá trị prefill (nếu có)
    _selectedCountry = widget.initialCountry;
    _selectedProvince = widget.initialProvince;
    _selectedWard = widget.initialWard;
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

        // Tự động chọn Việt Nam nếu là lần đầu
        if (_selectedCountry == null && state.countries.isNotEmpty) {
          var vietnam = state.countries.firstWhere(
            (c) => c.id == 237,
            orElse: () => state.countries.first,
          );
          _selectedCountry = vietnam;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onCountryChanged(vietnam);
            context.read<LocationBloc>().add(
              FetchProvinces(vietnam.id, widget.type),
            );
          });
        }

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
// WIDGET CON: _SelectionSheet (Bạn cần widget này)
// =======================================================================
class _SelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final String Function(T) displayItem;
  final T? initialValue;

  const _SelectionSheet({
    super.key,
    required this.title,
    required this.items,
    required this.displayItem,
    this.initialValue,
  });

  @override
  State<_SelectionSheet<T>> createState() => _SelectionSheetState<T>();
}

class _SelectionSheetState<T> extends State<_SelectionSheet<T>> {
  late List<T> _filteredItems;
  final TextEditingController _searchController = TextEditingController();
  T? _selectedValue;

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
