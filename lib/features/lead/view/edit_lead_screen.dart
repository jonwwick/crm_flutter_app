import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_event.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_state.dart';
import 'package:crm_flutter_app/features/customer/models/industry_model.dart';
import 'package:crm_flutter_app/features/customer/models/sector_model.dart';
import 'package:crm_flutter_app/features/lead/bloc/ead_event.dart'; // SỬA LỖI GÕ
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_state.dart';
import 'package:crm_flutter_app/features/lead/model/lead_model.dart';
import 'package:crm_flutter_app/features/lead/model/lead_type.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_event.dart';
import 'package:crm_flutter_app/location/bloc/location_state.dart';
import 'package:crm_flutter_app/location/models/country_model.dart';
import 'package:crm_flutter_app/location/models/province_model.dart';
import 'package:crm_flutter_app/location/models/ward_model.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

// --- WIDGET CHÍNH ---

class EditLeadScreen extends StatefulWidget {
  final Lead lead;
  const EditLeadScreen({super.key, required this.lead});

  @override
  State<EditLeadScreen> createState() => _EditLeadScreeState();
}

class _EditLeadScreeState extends State<EditLeadScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, bool> _switchValues = {};
  bool _isExpanded = false;

  // Cờ để đảm bảo chỉ prefill 1 lần
  bool _hasPrefilledObjects = false;
  bool _didFetchInitialProvinces = false;
  bool _didFetchInitialWards = false;
  bool _didFetchInitialIndustries = false;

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

  // Controllers
  final _firstNameController = TextEditingController(); // Đổi tên
  final _lastNameController = TextEditingController(); // Đổi tên
  final _phoneMoblie = TextEditingController();
  final _emailWork = TextEditingController();
  final _organization = TextEditingController();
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
  DateTime? _establishmentDate;

  // Selection States
  String? _selectedSalution;
  String? _selectedPosition;
  String? _selectedDepartment;
  String? _selectedSource;
  String? _businessType;
  Sector? _selectedSector;
  Industry? _selectedIndustry;
  String? _selectedAnnualRevenue; // Đổi tên
  Country? _selectedCountry;
  Province? _selectedProvince;
  Ward? _selectedWard;
  // Biến tạm lưu tên ban đầu
  String? _initialSectorName;
  String? _initialIndustryName;
  String? _initialCountryName;
  String? _initialProvinceName;
  String? _initialWardName;

  List<LeadType> _selectedLeadTypes = [];
  final List<LeadType> _allLeadTypes = const [
    LeadType(id: 1, name: 'Khách hàng bán lẻ'),
    LeadType(id: 2, name: 'Khách hàng dự án'),
  ];

  @override
  void initState() {
    super.initState();
    context.read<UserManagementBloc>().add(LoadUsersEvent());

    _prefillForm(); // Chỉ điền dữ liệu cơ bản, lưu tên vào biến _initial...

    print('🔄 [EditLead] Fetching initial data...');
    // Kiểm tra nếu CustomerBloc đang ở trạng thái failure, fetch lại
    final customerState = context.read<CustomerBloc>().state;
    if (customerState is! CustomerFormLoadSuccess) {
      context.read<CustomerBloc>().add(FetchSectors());
    }

    // Gọi tải dữ liệu gốc
    context.read<LocationBloc>().add(FetchCountries());

    // Listener cập nhật địa chỉ
    _streetController.addListener(() => _updateFullAddress());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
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

  void _prefillForm() {
    final lead = widget.lead;
    // Điền Controllers
    _firstNameController.text = lead.firstName ?? ''; // Sửa lại controller
    _lastNameController.text = lead.lastName ?? ''; // Sửa lại controller
    _fullName.text = lead.fullName;
    _phoneMoblie.text = lead.phoneMobile ?? '';
    _phoneWord.text = lead.phoneWork ?? '';
    _zalo.text = lead.zalo ?? '';
    _emailPersonal.text = lead.emailPersonal ?? '';
    _emailWork.text = lead.emailWork ?? '';
    _organization.text = lead.organization ?? '';
    _taxCode.text = lead.taxCode ?? '';
    _bankNumer.text = lead.bankAccountNumber ?? '';
    _bankName.text = lead.bankName ?? '';
    _description.text = lead.description ?? '';
    // _idContact.text = lead.contactCode ?? ''; // Model Lead của bạn cần có trường này

    // Điền địa chỉ (chỉ text fields)
    if (lead.addresses.isNotEmpty) {
      _streetController.text = lead.addresses.first.street ?? '';
      _fullAddressController.text = lead.addresses.first.fullAddress ?? '';
    }

    // Điền các lựa chọn String đơn giản
    _selectedSalution = lead.salutation;
    _selectedPosition = lead.position;
    _selectedDepartment = lead.department;
    _selectedSource = lead.source;
    _businessType = lead.businessType;
    _selectedAnnualRevenue = lead.annualRevenue;

    // Điền Loại KH tiềm năng
    if (lead.leadType != null && lead.leadType!.isNotEmpty) {
      final typeNames = lead.leadType!.split(',').map((e) => e.trim()).toList();
      _selectedLeadTypes =
          _allLeadTypes.where((type) => typeNames.contains(type.name)).toList();
    }

    // Điền Ngày tháng
    _establishmentDate = lead.foundingDate;

    // Chỉ lưu tên ban đầu cho các object
    _initialSectorName = lead.sector;
    _initialIndustryName = lead.industry;
    if (lead.addresses.isNotEmpty) {
      _initialCountryName = lead.addresses.first.country;
      _initialProvinceName = lead.addresses.first.province;
      _initialWardName = lead.addresses.first.ward;
    }

    print("--- _prefillForm completed ---");
  }

  // Thêm helper function để normalize tên province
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

  // Hàm tìm và gán các object khi BLoC load xong
  void _updateSelectionsFromState(
    CustomerState customerState,
    LocationState locationState,
  ) {
    if (_hasPrefilledObjects || customerState is! CustomerFormLoadSuccess)
      return;

    print("--- Running _updateSelectionsFromState ---");

    final sectors = customerState.sectors;
    final industries = customerState.industries;
    final countries =
        (locationState.status == LocationStatus.loaded)
            ? locationState.countries
            : <Country>[];
    final provinces =
        (locationState.status == LocationStatus.loaded)
            ? locationState.primaryProvinces
            : <Province>[];
    final wards =
        (locationState.status == LocationStatus.loaded)
            ? locationState.primaryWards
            : <Ward>[];

    bool needsSetState = false;

    // Tìm Sector
    if (_selectedSector == null &&
        _initialSectorName != null &&
        sectors.isNotEmpty) {
      try {
        _selectedSector = sectors.firstWhere(
          (s) => s.name == _initialSectorName,
        );
        needsSetState = true;
        print('✅ Đã tìm thấy sector: ${_selectedSector!.name}');
        if (!_didFetchInitialIndustries && _selectedSector != null) {
          print('🔄 Found Sector, Fetching Industries...');
          context.read<CustomerBloc>().add(
            FetchIndustries(_selectedSector!.id),
          );
          _didFetchInitialIndustries = true;
        }
      } catch (e) {
        print('❌ Cannot find Sector: $_initialSectorName');
      }
    }

    // Tìm Industry
    if (!_hasPrefilledObjects &&
        _selectedIndustry == null &&
        _selectedSector != null &&
        _initialIndustryName != null &&
        industries.isNotEmpty) {
      try {
        _selectedIndustry = industries.firstWhere(
          (i) =>
              i.name == _initialIndustryName &&
              i.sectorId == _selectedSector!.id,
        );
        needsSetState = true;
        print('✅ Đã tìm thấy industry: ${_selectedIndustry!.name}');
      } catch (e) {
        print('❌ Cannot find Industry: $_initialIndustryName');
        print('💡 Danh sách industries có sẵn:');
        for (var ind in industries.take(5)) {
          print('   - ${ind.name} (sectorId: ${ind.sectorId})');
        }
      }
    }

    // Tìm Country
    if (_selectedCountry == null &&
        _initialCountryName != null &&
        countries.isNotEmpty) {
      try {
        _selectedCountry = countries.firstWhere(
          (c) => c.commonName == _initialCountryName,
        );
        needsSetState = true;
        print('✅ Đã tìm thấy country: ${_selectedCountry!.commonName}');
        if (!_didFetchInitialProvinces && _selectedCountry != null) {
          print('🔄 Found Country, Fetching Provinces...');
          context.read<LocationBloc>().add(
            FetchProvinces(_selectedCountry!.id, AddressType.primary),
          );
          _didFetchInitialProvinces = true;
        }
      } catch (e) {
        print('❌ Cannot find Country: $_initialCountryName');
      }
    }

    // Tìm Province - SỬA LẠI ĐÂY
    if (!_hasPrefilledObjects &&
        _selectedProvince == null &&
        _selectedCountry != null &&
        _initialProvinceName != null &&
        provinces.isNotEmpty) {
      try {
        final normalizedSearch = _normalizeProvinceName(_initialProvinceName!);
        print('🔍 Tìm province với tên normalized: "$normalizedSearch"');

        _selectedProvince = provinces.firstWhere((p) {
          final normalizedProvinceName = _normalizeProvinceName(p.name);
          final matches =
              normalizedProvinceName == normalizedSearch &&
              p.countryId == _selectedCountry!.id;

          if (matches) {
            print(
              '   ✓ Khớp: "${p.name}" (normalized: "$normalizedProvinceName")',
            );
          }
          return matches;
        });
        needsSetState = true;
        print('✅ Đã tìm thấy province: ${_selectedProvince!.name}');
        if (!_didFetchInitialWards && _selectedProvince != null) {
          print('🔄 Found Province, Fetching Wards...');
          context.read<LocationBloc>().add(
            FetchWards(_selectedProvince!.id, AddressType.primary),
          );
          _didFetchInitialWards = true;
        }
      } catch (e) {
        print('❌ Cannot find Province: $_initialProvinceName');
        // In ra danh sách provinces để debug
        print('💡 Danh sách provinces có sẵn:');
        for (var p in provinces.take(5)) {
          print('   - ${p.name} (countryId: ${p.countryId})');
        }
      }
    }

    // Tìm Ward - SỬA LẠI ĐÂY
    if (!_hasPrefilledObjects &&
        _selectedWard == null &&
        _selectedProvince != null &&
        _initialWardName != null &&
        wards.isNotEmpty) {
      try {
        final normalizedSearch = _normalizeWardName(_initialWardName!);
        print('🔍 Tìm ward với tên normalized: "$normalizedSearch"');

        _selectedWard = wards.firstWhere((w) {
          final normalizedWardName = _normalizeWardName(w.name);
          final matches =
              normalizedWardName == normalizedSearch &&
              w.provinceId == _selectedProvince!.id;

          if (matches) {
            print('   ✓ Khớp: "${w.name}" (normalized: "$normalizedWardName")');
          }
          return matches;
        });
        needsSetState = true;
        print('✅ Đã tìm thấy ward: ${_selectedWard!.name}');
      } catch (e) {
        print('❌ Cannot find Ward: $_initialWardName');
        // In ra danh sách wards để debug
        print('💡 Danh sách wards có sẵn:');
        for (var w in wards.take(5)) {
          print('   - ${w.name} (provinceId: ${w.provinceId})');
        }
      }
    }

    // Đánh dấu đã chạy xong prefill object
    if (_selectedSector != null &&
        _selectedCountry != null &&
        (_initialIndustryName == null || _selectedIndustry != null) &&
        (_initialProvinceName == null || _selectedProvince != null) &&
        (_initialWardName == null || _selectedWard != null)) {
      _hasPrefilledObjects = true;
      print("--- ✅ _updateSelectionsFromState COMPLETED (all prefilled) ---");
    } else {
      print(
        "--- ⏳ _updateSelectionsFromState finished (waiting for more data) ---",
      );
    }
    if (needsSetState && mounted) {
      print("--- Calling setState after updating selections ---");
      setState(() {});
    }
  }

  void onSave() {
    final leadData = <String, dynamic>{
      'salutation':
          _selectedSalution == '- Không chọn -' ? null : _selectedSalution,
      'first_name': _firstNameController.text, // Sửa lại controller
      'last_name': _lastNameController.text, // Sửa lại controller
      'full_name':
          _fullName.text.isNotEmpty
              ? _fullName.text
              : '${_lastNameController.text} ${_firstNameController.text}',
      'position':
          _selectedPosition == '- Không chọn -' ? null : _selectedPosition,
      'department':
          _selectedDepartment == '- Không chọn -' ? null : _selectedDepartment,
      'phone_mobile': _phoneMoblie.text.isNotEmpty ? _phoneMoblie.text : null,
      'phone_work': _phoneWord.text.isNotEmpty ? _phoneWord.text : null,
      'source': _selectedSource == '- Không chọn -' ? null : _selectedSource,
      'lead_type': _selectedLeadTypes.map((type) => type.name).join(','),
      'email_work': _emailWork.text.isNotEmpty ? _emailWork.text : null,
      'email_personal':
          _emailPersonal.text.isNotEmpty ? _emailPersonal.text : null,
      'organization': _organization.text.isNotEmpty ? _organization.text : null,
      'tax_code': _taxCode.text.isNotEmpty ? _taxCode.text : null,
      'bank_account_number':
          _bankNumer.text.isNotEmpty ? _bankNumer.text : null,
      'bank_name': _bankName.text.isNotEmpty ? _bankName.text : null,
      'founding_date': _establishmentDate?.toIso8601String(),
      'business_type': _businessType,
      'sector': _selectedSector?.name,
      'industry': _selectedIndustry?.name,
      'annual_revenue':
          _selectedAnnualRevenue == '- Không chọn -'
              ? null
              : _selectedAnnualRevenue,
      'description': _description.text.isNotEmpty ? _description.text : null,
      'contact_code': _idContact.text.isNotEmpty ? _idContact.text : null,
    };
    // Loại bỏ các key có giá trị null
    final hasAddressData =
        _selectedCountry != null ||
        _selectedProvince != null ||
        _selectedWard != null ||
        _streetController.text.isNotEmpty ||
        _fullAddressController.text.isNotEmpty;

    if (hasAddressData) {
      final addressData = <String, dynamic>{};

      addressData['type'] = 'primary';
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
        addressData['street'] = _streetController.text;
      }
      if (_fullAddressController.text.isNotEmpty) {
        addressData['full_address'] = _fullAddressController.text;
      }

      // Chỉ thêm address nếu có ít nhất 1 trường
      if (addressData.isNotEmpty) {
        leadData['address'] = addressData;
        print('✅ [EditLead] Address data to update: $addressData');
      }
    } else {
      print('⚠️ [EditLead] Không có dữ liệu địa chỉ');
    }

    // Loại bỏ các key có giá trị null
    leadData.removeWhere((key, value) => value == null);

    print("--- Data to Update ---");
    print(leadData);
    context.read<LeadBloc>().add(UpdateLead(widget.lead.id, leadData));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LeadBloc, LeadState>(
          listener: (context, state) {
            if (state is LeadUpdateLoading) {
              print('🔄 [EditLead] Đang update lead...');
              showDialog(
                context: context,
                barrierDismissible: false,
                builder:
                    (context) =>
                        const Center(child: CircularProgressIndicator()),
              );
            } else if (state is LeadUpdateSuccess) {
              print('✅ [EditLead] Update thành công!');
              if (Navigator.canPop(context))
                Navigator.pop(context); // Tắt dialog loading
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cập nhật KH tiềm năng thành công!'),
                  backgroundColor: Colors.green,
                ),
              );
              context.read<LeadBloc>().add(const FetchLeads());
              print('🔙 [EditLead] Quay về màn hình trước với result=true');
              Navigator.of(context).pop(true);
            } else if (state is LeadUpdateFailure) {
              print('❌ [EditLead] Update thất bại: ${state.error}');
              if (Navigator.canPop(context))
                Navigator.pop(context); // Tắt dialog loading
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Lỗi cập nhật: ${state.error}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
        // Lắng nghe cả hai BLoC dữ liệu
        BlocListener<LocationBloc, LocationState>(
          listener: (context, locationState) {
            final customerState = context.read<CustomerBloc>().state;
            if (customerState is CustomerFormLoadSuccess) {
              _updateSelectionsFromState(customerState, locationState);
            }
          },
        ),
        BlocListener<CustomerBloc, CustomerState>(
          listener: (context, customerState) {
            final locationState = context.read<LocationBloc>().state;
            if (locationState.status == LocationStatus.loaded) {
              _updateSelectionsFromState(customerState, locationState);
            }
          },
        ),
      ],
      child: BlocBuilder<CustomerBloc, CustomerState>(
        // Builder chính
        builder: (context, customerState) {
          // Dùng context.watch để lắng nghe thay đổi của LocationBloc
          final locationState = context.watch<LocationBloc>().state;

          print("--- Build - CustomerBloc State: ${customerState.runtimeType}");
          print("--- Build - LocationBloc State: ${locationState.runtimeType}");

          Widget bodyContent;
          bool isDataReady =
              customerState is CustomerFormLoadSuccess &&
              locationState.status == LocationStatus.loaded;

          if (!isDataReady && !_hasPrefilledObjects) {
            if (customerState is CustomerFormLoading) {
              bodyContent = const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Đang tải dữ liệu...'),
                  ],
                ),
              );
            } else if (customerState is CustomerFormLoadFailure) {
              bodyContent = Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: Colors.red),
                    SizedBox(height: 16),
                    Text('Lỗi tải dữ liệu: ${customerState.error}'),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<CustomerBloc>().add(FetchSectors());
                        context.read<LocationBloc>().add(FetchCountries());
                      },
                      child: Text('Thử lại'),
                    ),
                  ],
                ),
              );
            } else {
              bodyContent = const Center(child: CircularProgressIndicator());
            }
          } else if (customerState is CustomerFormLoadFailure) {
            bodyContent = Center(
              child: Text('Lỗi tải dữ liệu KH: ${customerState.error}'),
            );
          } else if (locationState.status == LocationStatus.error) {
            bodyContent = Center(child: const Text('Lỗi tải địa chỉ'));
          } else {
            // Lấy dữ liệu (ngay cả khi state không phải là Success, nhưng có thể đã load xong)
            final sectors =
                (customerState is CustomerFormLoadSuccess)
                    ? customerState.sectors
                    : <Sector>[];
            final industries =
                (customerState is CustomerFormLoadSuccess)
                    ? customerState.industries
                    : <Industry>[];

            bodyContent = SingleChildScrollView(
              controller: _scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Column(
                      children: [
                        const Center(
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.grey,
                            child: Icon(
                              Icons.person,
                              size: 30,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextButton(
                          onPressed: () {},
                          style: TextButton.styleFrom(
                            minimumSize: Size.zero,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 0,
                            ),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            splashFactory: NoSplash.splashFactory,
                          ),
                          child: const Text(
                            'Thêm',
                            style: TextStyle(color: Colors.blue),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildHeaderSection('THÔNG TIN CHUNG'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        _buildSingleSelectionField<String>(
                          label: 'Xưng hô',
                          value: _selectedSalution,
                          options: _selectionOptions['salutation']!,
                          displayItem: (i) => i,
                          onChange:
                              (v) => setState(() => _selectedSalution = v),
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
                        if (_isExpanded)
                          _buildTextField(
                            label: 'Họ và tên',
                            controller: _fullName,
                          ),
                        if (_isExpanded)
                          _buildSingleSelectionField<String>(
                            label: 'Phòng ban',
                            value: _selectedDepartment,
                            options: _selectionOptions['deparment']!,
                            displayItem: (i) => i,
                            onChange:
                                (v) => setState(() => _selectedDepartment = v),
                          ),
                        _buildSingleSelectionField<String>(
                          label: 'Chức danh',
                          value: _selectedPosition,
                          options: _selectionOptions['position']!,
                          displayItem: (i) => i,
                          onChange:
                              (v) => setState(() => _selectedPosition = v),
                        ),
                        _buildTextField(
                          label: 'Điện thoại di động',
                          controller: _phoneMoblie,
                        ),
                        if (_isExpanded)
                          _buildTextField(
                            label: 'Điện thoại Cơ quan',
                            controller: _phoneWord,
                          ),
                        _buildSingleSelectionField<String>(
                          label: 'Nguồn gốc',
                          value: _selectedSource,
                          options: _selectionOptions['source']!,
                          displayItem: (i) => i,
                          onChange: (v) => setState(() => _selectedSource = v),
                        ),
                        if (_isExpanded)
                          _buildMultiSelectionField<LeadType>(
                            label: 'Loại KH tiềm năng',
                            values: _selectedLeadTypes,
                            options: _allLeadTypes,
                            displayItem: (type) => type.name,
                            onChanged: (selectedList) {
                              if (selectedList != null)
                                setState(
                                  () => _selectedLeadTypes = selectedList,
                                );
                            },
                          ),
                        if (_isExpanded)
                          _buildTextField(label: 'Zalo', controller: _zalo),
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
                  if (_isExpanded)
                    _buildExpandedFormFields(
                      sectors,
                      industries,
                      locationState,
                    ),
                ],
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              title: const Text('Sửa KH tiềm năng'),
              centerTitle: true,
              leading: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'hủy',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
            ),
            body: bodyContent,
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
                      style: TextButton.styleFrom(
                        splashFactory: NoSplash.splashFactory,
                      ),
                      onPressed:
                          () => setState(() => _isExpanded = !_isExpanded),
                      child: Text(
                        _isExpanded
                            ? 'Hiển thị thông tin rút gọn'
                            : 'Hiển thị thông tin đầy đủ',
                        style: const TextStyle(color: Colors.blueAccent),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: onSave, // Gọi hàm onSave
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
                  ],
                ),
              ),
            ),
          );
        },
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
              'Bạn có chắc chắn muốn xóa lead "${widget.lead.fullName}"?',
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
                  Navigator.of(context).pop();
                  context.read<LeadBloc>().add(DeleteLead(widget.lead.id));
                },
                child: const Text('Xác nhận'),
              ),
            ],
          ),
    );
  }

  Widget _buildExpandedFormFields(
    List<Sector> sectors,
    List<Industry> industries,
    LocationState locationState,
  ) {
    return Column(
      children: [
        _buildHeaderSection('THÔNG TIN TỔ CHỨC'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              _buildTextField(
                label: 'Tài khoản ngân hàng',
                controller: _bankNumer,
              ),
              _buildTextField(label: 'Mở tại ngân hàng', controller: _bankName),
              _buildDateField(
                label: 'Ngày thành lập',
                value: _establishmentDate,
                onDataSelected: (v) => setState(() => _establishmentDate = v),
              ),
              _buildSingleSelectionField<String>(
                label: 'Loại hình',
                value: _businessType,
                options: _selectionOptions['businessType']!,
                displayItem: (i) => i,
                onChange: (v) => setState(() => _businessType = v),
              ),
              _buildSingleSelectionField<Sector>(
                label: 'Lĩnh vực',
                value: _selectedSector,
                options: sectors,
                displayItem: (s) => s.name,
                onChange: (newSector) {
                  setState(() {
                    _selectedSector = newSector;
                    _selectedIndustry = null;
                    _didFetchInitialIndustries = false;
                  });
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
                isEnabled: _selectedSector != null,
                displayItem: (i) => i.name,
                onChange:
                    (newIndustry) =>
                        setState(() => _selectedIndustry = newIndustry),
              ),
              _buildSingleSelectionField<String>(
                label: 'Doanh thu',
                value: _selectedAnnualRevenue,
                options: _selectionOptions['annualRevenue']!,
                displayItem: (i) => i,
                onChange: (v) => setState(() => _selectedAnnualRevenue = v),
              ),
            ],
          ),
        ),
        _buildHeaderSection('THÔNG TIN ĐỊA CHỈ'),
        _AddressSection(
          title: '',
          type: AddressType.primary,
          streetController: _streetController,
          fullAddress: _fullAddressController,
          initialCountry: _selectedCountry,
          initialProvince: _selectedProvince,
          initialWard: _selectedWard,
          onCountryChanged: (country) {
            setState(() {
              _selectedCountry = country;
              _selectedProvince = null; // Reset khi đổi quốc gia
              _selectedWard = null;
            });
            _updateFullAddress();
          },
          onProvinceChanged: (province) {
            setState(() {
              _selectedProvince = province;
              _selectedWard = null; // Reset khi đổi tỉnh
            });
            _updateFullAddress();
          },
          onWardChanged: (ward) {
            setState(() {
              _selectedWard = ward;
            });
            _updateFullAddress();
          },
        ),
        _buildHeaderSection('THÔNG TIN MÔ TẢ'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _buildTextField(label: 'Mô tả', controller: _description),
        ),
        _buildHeaderSection('THÔNG TIN HỆ THỐNG'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              _buildSwitchField(label: 'Dùng chung'),
              _buildTextField(label: 'Mã liên hệ', controller: _idContact),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchField({required String label}) {
    final current = _switchValues[label] ?? false;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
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
                          child: _SingleSelectionSheet<T>(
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
          // Bỏ labelText, chỉ giữ border
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                value != null
                    ? displayItem(value)
                    : label, // Hiển thị label nếu không có value
                style: TextStyle(
                  fontSize: 16,
                  color:
                      value != null
                          ? (isEnabled ? Colors.black : Colors.grey)
                          : Colors.grey[600], // Màu xám cho label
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

  Widget _buildMultiSelectionField<T extends Equatable>({
    required String label,
    required List<T> values,
    required List<T> options,
    required String Function(T) displayItem,
    required ValueChanged<List<T>?> onChanged,
  }) {
    final String displayText =
        values.isEmpty ? label : values.map(displayItem).join(', ');

    return InkWell(
      onTap: () async {
        final result = await showModalBottomSheet<List<T>>(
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
                  child: _MultiSelectionSheet<T>(
                    title: label,
                    items: options,
                    displayItem: displayItem,
                    initialValues: values,
                  ),
                ),
              ),
        );
        onChanged(result ?? values);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 16, color: Colors.grey),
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
              child: Text(
                displayText,
                style: const TextStyle(fontSize: 16),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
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
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blue),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(String label) {
    return Container(
      width: double.infinity,
      color: Colors.grey[200],
      padding: const EdgeInsets.all(12),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[700],
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Cập nhật hàm cập nhật địa chỉ đầy đủ
  void _updateFullAddress() {
    List<String?> parts = [
      _streetController.text,
      _selectedWard?.name,
      _selectedProvince?.name,
      _selectedCountry?.commonName,
    ];
    parts.removeWhere((part) => part == null || part.isEmpty);
    _fullAddressController.text = parts.join(', ');
  }
} // Kết thúc class _EditLeadScreeState

class _MultiSelectionSheet<T extends Equatable> extends StatefulWidget {
  final String title;
  final List<T> items;
  final List<T> initialValues;
  final String Function(T) displayItem;

  const _MultiSelectionSheet({
    required this.title,
    required this.items,
    required this.initialValues,
    required this.displayItem,
  });

  @override
  State<_MultiSelectionSheet<T>> createState() =>
      _MultiSelectionSheetState<T>();
}

class _MultiSelectionSheetState<T extends Equatable>
    extends State<_MultiSelectionSheet<T>> {
  late List<T> _selectedValues;

  @override
  void initState() {
    super.initState();
    _selectedValues = List.from(widget.initialValues);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppBar(
          title: Text(widget.title),
          automaticallyImplyLeading: false,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(_selectedValues),
              child: const Text('Xong', style: TextStyle(color: Colors.blue)),
            ),
          ],
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: widget.items.length,
            itemBuilder: (context, index) {
              final item = widget.items[index];
              final isSelected = _selectedValues.contains(item);
              return CheckboxListTile(
                title: Text(widget.displayItem(item)),
                value: isSelected,
                onChanged: (bool? checked) {
                  setState(() {
                    if (checked == true) {
                      _selectedValues.add(item);
                    } else {
                      _selectedValues.remove(item);
                    }
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SingleSelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final T? initialValue;
  final String Function(T) displayItem;

  const _SingleSelectionSheet({
    required this.title,
    required this.items,
    required this.initialValue,
    required this.displayItem,
  });

  @override
  State<_SingleSelectionSheet<T>> createState() =>
      _SingleSelectionSheetState<T>();
}

class _SingleSelectionSheetState<T> extends State<_SingleSelectionSheet<T>> {
  T? _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppBar(
          title: Text(widget.title),
          automaticallyImplyLeading: false,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(_selectedValue),
              child: const Text('Xong', style: TextStyle(color: Colors.blue)),
            ),
          ],
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: widget.items.length,
            itemBuilder: (context, index) {
              final item = widget.items[index];
              final isSelected = _selectedValue == item;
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

  const _AddressSection({
    required this.type,
    required this.title,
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
        final countries = state.countries;
        final provinces =
            widget.type == AddressType.primary
                ? state.primaryProvinces
                : widget.type == AddressType.billing
                ? state.billingProvinces
                : state.shippingProvinces;
        final wards =
            widget.type == AddressType.primary
                ? state.primaryWards
                : widget.type == AddressType.billing
                ? state.billingWards
                : state.shippingWards;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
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
                label: 'Đường/Phố',
                controller: widget.streetController,
              ),
              _buildTextField(
                label: 'Địa chỉ đầy đủ',
                controller: widget.fullAddress,
              ),
            ],
          ),
        );
      },
    );
  }

  // Trong class _AddressSectionState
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
                          child: _SingleSelectionSheet<T>(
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
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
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
                  color:
                      value != null
                          ? (isEnabled ? Colors.black : Colors.grey)
                          : Colors.grey[600],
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

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blue),
        ),
      ),
    );
  }
}
