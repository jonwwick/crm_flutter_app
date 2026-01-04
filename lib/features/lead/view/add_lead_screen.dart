import 'dart:math';

import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_event.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_state.dart';
import 'package:crm_flutter_app/features/customer/models/industry_model.dart';
import 'package:crm_flutter_app/features/customer/models/sector_model.dart';
import 'package:crm_flutter_app/features/lead/bloc/ead_event.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_state.dart';
import 'package:crm_flutter_app/features/lead/model/lead_type.dart';
import 'package:crm_flutter_app/features/lead/view/lead_detail_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_event.dart';
import 'package:crm_flutter_app/location/bloc/location_state.dart';
import 'package:crm_flutter_app/location/models/country_model.dart';
import 'package:crm_flutter_app/location/models/province_model.dart';
import 'package:crm_flutter_app/location/models/ward_model.dart';
import 'package:crm_flutter_app/utils/format_text_input.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class AddLeadScreen extends StatefulWidget {
  const AddLeadScreen({super.key});

  @override
  State<AddLeadScreen> createState() => __AddLeadScreenState();
}

class __AddLeadScreenState extends State<AddLeadScreen> {
  final ScrollController _scrollController = ScrollController();

  final Map<String, List<String>> _selectionOptions = {
    'salutation': ['- Không chọn -', 'Anh', 'Chị', 'Ông', 'Bà'],
    'position': [
      '- Không chọn -',
      'Chủ tịch',
      'Phó chủ tịch',
      'Tổng giám đốc',
      'Phó TCĐ',
      'Giám đốc',
      'Kế toán trưởng',
      'Trưởng phòng',
      'Trợ lý',
      'Nhân viên',
    ],
    'deparment': [
      '- Không chọn -',
      'Ban giám đốc',
      'Phòng tài chíng',
      'Phòng nhân sự',
      'Phòng makerting',
      'Phòng CSKH',
      'Phòng hành chính tổng hợp',
      'Phòng kinh doanh',
    ],
    'source': [
      '- Không chọn -',
      'Nhân viên kinh doanh tự tìm kiếm',
      'Khách hàng hoặc đối tác giới thiệu',
      'Thông qua sự kiện, hội thảo, tập huấn',
      'Khách hàng tự tìm đến',
      'Marketing',
      'Khác',
    ],
    'businessType': [
      'Công ty TNHH',
      'Công ty cổ phần',
      'Công ty có vốn đầu tư nước ngoài',
      'Công nghiệp tư nhân',
      'Tổ chức phi chính phủ',
      'Cửa hàng trung tâm',
      'Hợp tác xã',
      'Công ty hợp danh',
      'Khác',
      'Đơn vị HCSN cấp trung ương',
      'Đơn vị HCSN cấp Tỉnh/Thành phố',
      'Đơn vị HSCN cấp Quận/Huyện',
    ],
    'annualRevenue': [
      '- Không chọn -',
      'Dưới 3 tỷ đồng',
      'Từ 3 tỷ đồng đến 10 tỷ đồng',
      'Từ 10 tỷ đến 100 tỷ đồng',
      'Trên 100 tỷ đồng',
    ],
  };

  //TextField rut gon
  final _firtsName = TextEditingController();
  final _lastName = TextEditingController();
  final _phoneMoblie = TextEditingController();
  final _emailWork = TextEditingController();
  final _organization = TextEditingController();
  // TextField day du
  final _fullName = TextEditingController();
  final _phoneWord = TextEditingController();
  final _zalo = TextEditingController();
  final _emailPersonal = TextEditingController();
  final _taxCode = TextEditingController();
  final _bankNumer = TextEditingController();
  final _bankName = TextEditingController();
  final _streetController = TextEditingController();
  final _fullAddressController = TextEditingController();
  final _description = TextEditingController();
  final _idContact = TextEditingController();

  bool _isShared = false;
  // Biến cho date fields
  DateTime? _establishmentDate; // Ngày thành lập/Ngày sinh

  // Selection
  String? _selectedSalution;
  String? _selectedPosition;
  String? _selectedDepartment;
  String? _selectedSource;
  String? _selectedLeadType;
  String? _businessType;
  Sector? _selectedSector; // Lĩnh vực
  Industry? _selectedIndustry; // Ngành nghề
  String? _selectedRevenue; // Doanh thu
  Country? _selectedCountry;
  Province? _selectedProvince;
  Ward? _selectedWard;
  String? _selectedAnnualRevenue;

  bool _isExpanded = false;
  final Map<String, bool> _switchValues = {};
  @override
  void dispose() {
    _scrollController.dispose();
    _firtsName.dispose();
    _lastName.dispose();
    _phoneMoblie.dispose();
    _emailWork.dispose();
    _organization.dispose();
    _fullName.dispose();
    _phoneWord.dispose();
    _zalo.dispose();
    _emailPersonal.dispose();
    _taxCode.dispose();
    _bankNumer.dispose();
    _bankName.dispose();
    _streetController.dispose();
    _fullAddressController.dispose();
    _description.dispose();
    _idContact.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    context.read<LocationBloc>().add(FetchCountries());
    context.read<CustomerBloc>().add(
      FetchSectors(),
    ); // Không cần cái này cho Lead
    // Listener để cập nhật địa chỉ đầy đủ
    _streetController.addListener(() => _updateFullAddress());
  }

  void _updateFullAddress() {
    List<String> parts = [];
    TextEditingController streetController;
    TextEditingController fullAddressController;
    Ward? ward;
    Province? province;
    Country? country;

    streetController = _streetController;
    fullAddressController = _fullAddressController;
    ward = _selectedWard;
    province = _selectedProvince;
    country = _selectedCountry;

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

  // Use List<LeadType> for selected lead types
  List<LeadType> _selectedLeadTypes = [];

  // Define lead type options (can be loaded from API later)
  final List<LeadType> _allLeadTypes = const [
    LeadType(id: 1, name: 'Khách hàng bán lẻ'),
    LeadType(id: 2, name: 'Khách hàng dự án'),
  ];

  void onSave() {
    final rawPhoneMobile = _phoneMoblie.text.replaceAll('-', '');

    final rawPhoneWork = _phoneWord.text.replaceAll('-', '');

    final rawZalo = _zalo.text.replaceAll('-', '');

    // Đổi tên hàm cho nhất quán
    final leadData = {
      'salutation':
          _selectedSalution == '- Không chọn -' ? null : _selectedSalution,
      'first_name': _firtsName.text,
      'last_name': _lastName.text,
      'full_name':
          _fullName.text.isNotEmpty
              ? _fullName.text
              : '${_lastName.text} ${_firtsName.text}', // Sửa thứ tự tên họ
      'position':
          _selectedPosition == '- Không chọn -' ? null : _selectedPosition,
      'department':
          _selectedDepartment == '- Không chọn -' ? null : _selectedDepartment,
      'phone_mobile': rawPhoneMobile,
      'phone_work': rawPhoneWork,
      'source': _selectedSource == '- Không chọn -' ? null : _selectedSource,
      'lead_type': _selectedLeadTypes
          .map((type) => type.name)
          .join(','), // Gửi danh sách tên
      'zalo': rawZalo,
      'email_work': _emailWork.text,
      'email_personal': _emailPersonal.text,
      'organization': _organization.text,
      'tax_code': _taxCode.text,
      'bank_account_number': _bankNumer.text,
      'bank_name': _bankName.text,
      'founding_date': _establishmentDate?.toIso8601String(),
      'business_type': _businessType,
      'sector': _selectedSector?.name,
      'industry': _selectedIndustry?.name,
      'annual_revenue':
          _selectedAnnualRevenue == '- Không chọn -'
              ? null
              : _selectedAnnualRevenue,
      'description': _description.text,
      'contact_code':
          _idContact.text.isNotEmpty
              ? _idContact.text
              : null, // Thêm mã liên hệ nếu có
      'isShared': _isShared,
      // Địa chỉ
      'address':
          _selectedCountry != null
              ? {
                'country': _selectedCountry!.commonName,
                'province': _selectedProvince?.name,
                'ward': _selectedWard?.name,
                'street': _streetController.text,
                'full_address': _fullAddressController.text,
              }
              : null,
    };
    print(leadData); // In ra để kiểm tra

    // Gửi sự kiện đến LeadBloc
    context.read<LeadBloc>().add(CreateLead(leadData));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LeadBloc, LeadState>(
      listener: (context, state) {
        if (state is LeadCreationLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is LeadCreationSuccess) {
          Navigator.of(context).pop();

          // Push sang LeadDetailScreen với lead vừa tạo
          Navigator.of(context)
              .push(
                MaterialPageRoute(
                  builder: (_) => LeadDetailScreen(lead: state.newLead),
                ),
              )
              .then((result) {
                // Khi quay lại từ DetailScreen, nếu có cập nhật thì fetch list
                if (result == true) {
                  context.read<LeadBloc>().add(const FetchLeads());
                }
              });
        } else if (state is LeadCreationFailure) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: ${state.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: BlocBuilder<CustomerBloc, CustomerState>(
        builder: (context, customerState) {
          List<Sector> sectors = [];
          List<Industry> industries = [];
          if (customerState is CustomerFormLoadSuccess) {
            sectors = customerState.sectors;
            industries = customerState.industries;
          }
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              title: const Text(
                'Thêm KH tiềm năng',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              leading: TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Hủy', style: TextStyle(color: Colors.black)),
              ),
              centerTitle: true,
            ),
            body: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  _buildHeaderSection('THÔNG TIN CHUNG'),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        _buildSingleSelectionField<String>(
                          label: 'Xưng hô',
                          value: _selectedSalution,
                          options: _selectionOptions['salutation']!,
                          displayItem: (item) => item,
                          onChange: (newValue) {
                            setState(() {
                              _selectedSalution = newValue;
                            });
                          },
                        ),
                        _buildTextField(
                          label: 'Họ và đệm',
                          controller: _firtsName,
                        ),
                        _buildTextField(
                          label: 'Tên',
                          controller: _lastName,
                          isRequired: true,
                        ),
                        if (_isExpanded)
                          _buildTextField(
                            label: 'Họ và tên',
                            controller: _fullName,
                          ),
                        if (_isExpanded)
                          _buildSingleSelectionField(
                            label: 'Phòng ban',
                            value: _selectedDepartment,
                            options: _selectionOptions['deparment']!,
                            displayItem: (item) => item,
                            onChange: (newValue) {
                              setState(() {
                                _selectedDepartment = newValue;
                              });
                            },
                          ),
                        _buildSingleSelectionField<String>(
                          label: 'Chức danh',
                          value: _selectedPosition,
                          options: _selectionOptions['position']!,
                          displayItem: (item) => item,
                          onChange: (newValue) {
                            setState(() {
                              _selectedPosition = newValue;
                            });
                          },
                        ),
                        _buildTextField(
                          label: 'Điện thoại di động',
                          controller: _phoneMoblie,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                            PhoneNumberFormatter(),
                          ],
                        ),
                        if (_isExpanded)
                          _buildTextField(
                            label: 'Điện thoại Cơ quan',
                            controller: _phoneWord,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                              PhoneNumberFormatter(),
                            ],
                          ),
                        _buildSingleSelectionField<String>(
                          label: 'Nguồn gốc',
                          value: _selectedSource,
                          options: _selectionOptions['source']!,
                          displayItem: (item) => item,
                          onChange: (newValue) {
                            setState(() {
                              _selectedSource = newValue;
                            });
                          },
                        ),
                        if (_isExpanded)
                          _buildMultiSelectionField<LeadType>(
                            label: 'Loại KH tiềm năng',
                            values: _selectedLeadTypes,
                            options: _allLeadTypes, // Pass your list of options
                            displayItem: (type) => type.name,
                            onChanged: (selectedList) {
                              // Update state when selection changes
                              if (selectedList != null) {
                                setState(() {
                                  _selectedLeadTypes = selectedList;
                                });
                              }
                            },
                          ),
                        if (_isExpanded)
                          _buildTextField(
                            label: 'Zalo',
                            controller: _zalo,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                              PhoneNumberFormatter(),
                            ],
                          ),
                        if (_isExpanded)
                          _buildTextField(
                            label: 'Email cá nhân',
                            controller: _emailPersonal,
                          ),
                        _buildTextField(
                          label: 'Email cơ quan',
                          controller: _emailWork,
                        ),
                        _buildTextField(
                          label: 'Tổ chức',
                          controller: _organization,
                        ),
                        if (_isExpanded)
                          _buildTextField(
                            label: 'Mã số thuế',
                            controller: _taxCode,
                            suffixIcon: Icon(Icons.search, color: Colors.blue),
                          ),
                      ],
                    ),
                  ),
                  if (_isExpanded) _buildHeaderSection('THÔNG TIN TỔ CHỨC'),
                  if (_isExpanded)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: [
                          _buildTextField(
                            label: 'Tài khoản ngân hàng',
                            controller: _bankNumer,
                          ),
                          _buildTextField(
                            label: 'Mở tại ngân hàng',
                            controller: _bankName,
                          ),
                          _buildDateField(
                            label: 'Ngày thành lập',
                            value: _establishmentDate,
                            onDataSelected: (value) {
                              setState(() {
                                _establishmentDate = value;
                              });
                            },
                          ),
                          _buildSingleSelectionField<String>(
                            label: 'Loại hình',
                            value: _businessType,
                            options: _selectionOptions['businessType']!,
                            displayItem: (item) => item,
                            onChange: (newValue) {
                              setState(() {
                                _businessType = newValue;
                              });
                            },
                          ),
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
                              // Khi chọn lĩnh vực, fetch ngành nghề
                              if (newSector != null) {
                                context.read<CustomerBloc>().add(
                                  FetchIndustries(newSector.id),
                                );
                              }
                            },
                          ),
                          _buildSingleSelectionField<Industry>(
                            label: 'Ngành nghề',
                            value: _selectedIndustry,
                            options: industries,
                            displayItem: (industry) => industry.name,
                            onChange: (newIndustry) {
                              setState(() {
                                _selectedIndustry = newIndustry;
                              });
                            },
                          ),
                          _buildSingleSelectionField<String>(
                            label: 'Doanh thu',
                            value: _selectedAnnualRevenue,
                            options: _selectionOptions['annualRevenue']!,
                            displayItem: (item) => item,
                            onChange: (newValue) {
                              setState(() {
                                _selectedAnnualRevenue = newValue;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  if (_isExpanded) _buildHeaderSection('THÔNG ĐỊA CHỈ'),
                  if (_isExpanded)
                    _AddressSection(
                      title: '',
                      type: AddressType.primary,
                      streetController: _streetController,
                      fullAddress: _fullAddressController,
                      onCountryChanged: (country) {
                        setState(() {
                          _selectedCountry = country;
                        });
                      },
                      onProvinceChanged: (province) {
                        setState(() {
                          _selectedProvince = province;
                        });
                      },
                      onWardChanged: (ward) {
                        setState(() {
                          _selectedWard = ward;
                        });
                      },
                    ),
                  if (_isExpanded) _buildHeaderSection('THÔNG TIN MÔ TẢ'),
                  if (_isExpanded)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: [
                          _buildTextField(
                            label: 'Mô tả',
                            controller: _description,
                          ),
                        ],
                      ),
                    ),
                  if (_isExpanded) _buildHeaderSection('THÔNG TIN HỆ THỐNG'),
                  if (_isExpanded)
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
                          _buildTextField(
                            label: 'Mã liên hệ',
                            controller: _idContact,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextButton(
                      style: ButtonStyle(
                        splashFactory: NoSplash.splashFactory,
                        // Tất hiệu ứng phủ mờ khi nhấn xuống
                        overlayColor: MaterialStateProperty.all(
                          Colors.transparent,
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          _isExpanded = !_isExpanded;
                        });
                      },
                      child: Text(
                        _isExpanded
                            ? 'Hiển thị thông tin rút rọn'
                            : 'Hiển thị thông tin đầy đủ',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        onSave();
                        Navigator.of(context).pop();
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
          );
        },
      ),
    );
  }

  // Add this function inside __AddLeadScreenState
  Widget _buildMultiSelectionField<T>({
    required String label,
    required List<T> values, // <-- Accept a list
    required List<T> options,
    required String Function(T) displayItem,
    required ValueChanged<List<T>?> onChanged, // <-- Callback returns a list
  }) {
    // Format the display text for multiple items
    final String displayText =
        values.isEmpty
            ? label // Show label if nothing selected
            : values
                .map(displayItem)
                .join(', '); // Join selected items with comma

    return InkWell(
      onTap: () async {
        final result = await showModalBottomSheet<List<T>>(
          // <-- Expect a List<T>
          context: context,
          isScrollControlled: true, // Allows sheet to take more height
          builder:
              (ctx) => _MultiSelectionSheet<T>(
                // <-- Use the new sheet
                title: label,
                items: options,
                displayItem: displayItem,
                initialValues: values, // <-- Pass the current list
              ),
        );
        // No need to check for null, always call onChanged
        onChanged(
          result ?? values,
        ); // Pass back the result or original list if cancelled
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 16, color: Colors.grey),
          // Adjust floating label behavior based on whether items are selected
          floatingLabelBehavior:
              values.isEmpty
                  ? FloatingLabelBehavior.never
                  : FloatingLabelBehavior.auto,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              // Use Expanded to prevent overflow
              child: Text(
                displayText,
                style: const TextStyle(fontSize: 16),
                overflow:
                    TextOverflow.ellipsis, // Add ellipsis (...) if too long
              ),
            ),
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

  Widget _buildHeaderSection(String label) {
    return Container(
      width: double.infinity,
      color: Colors.grey[200],
      padding: EdgeInsets.all(12),
      child: Text(label),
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

class _MultiSelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final String Function(T) displayItem;
  final List<T> initialValues; // <-- Accept a list

  const _MultiSelectionSheet({
    required this.title,
    required this.items,
    required this.displayItem,
    required this.initialValues, // <-- Accept a list
  });

  @override
  State<_MultiSelectionSheet<T>> createState() =>
      _MultiSelectionSheetState<T>();
}

class _MultiSelectionSheetState<T> extends State<_MultiSelectionSheet<T>> {
  late List<T> _tempSelectedValues; // <-- Use a List
  late List<T> _filteredItems;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tempSelectedValues = List<T>.from(
      widget.initialValues,
    ); // <-- Init from list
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
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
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
                TextButton(
                  onPressed: () {
                    // Return the list of selected items
                    Navigator.of(context).pop(_tempSelectedValues);
                  },
                  child: const Text('Xong', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
          // Search Bar (Optional but recommended)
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
          const Divider(),
          // List with Checkboxes
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _filteredItems.length,
              itemBuilder: (context, index) {
                final item = _filteredItems[index];
                // Check if the current item is in the temp selected list
                final isSelected = _tempSelectedValues.contains(item);

                return CheckboxListTile(
                  title: Text(widget.displayItem(item)),
                  value: isSelected,
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        _tempSelectedValues.add(item);
                      } else {
                        _tempSelectedValues.remove(item);
                      }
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

class _SingleSelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final String Function(T) displayItem;
  final T? initialValue;

  const _SingleSelectionSheet({
    required this.items,
    required this.title,
    required this.displayItem,
    required this.initialValue,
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
    _tempSelectedValue = widget.initialValue;
    _filteredItems = widget.items;
    _searchController.addListener(_filterItems);
    super.initState();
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

  const _AddressSection({
    required this.type,
    required this.title,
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
  Widget build(BuildContext context) {
    return BlocBuilder<LocationBloc, LocationState>(
      builder: (context, state) {
        final provinces = state.primaryProvinces;
        final wards = state.primaryWards;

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
              context.read<LocationBloc>().add(
                FetchProvinces(vietnam.id, widget.type),
              );
            }
          });
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Column(
                children: [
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
