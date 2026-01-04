// --- File: features/opportunity/view/edit_opportunity_screen.dart ---

import 'dart:convert';

import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/features/contact/views/list_contact_sreen.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/view/list_customer_sceen.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_event.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_state.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_event.dart';
import 'package:crm_flutter_app/location/bloc/location_state.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:crm_flutter_app/location/models/country_model.dart';
import 'package:crm_flutter_app/location/models/province_model.dart';
import 'package:crm_flutter_app/location/models/ward_model.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
// Import các BLoC khác mà bạn cần
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';

// Helper class cho Giai đoạn (Stage)
class OpportunityStage {
  final String name;
  final int successRate;
  final IconData icon;

  const OpportunityStage({
    required this.name,
    required this.successRate,
    required this.icon,
  });
}

class EditOpportunityScreen extends StatefulWidget {
  final Opportunity opportunity;

  const EditOpportunityScreen({super.key, required this.opportunity});

  @override
  State<EditOpportunityScreen> createState() => _EditOpportunityScreenState();
}

class _EditOpportunityScreenState extends State<EditOpportunityScreen> {
  bool _isExpanded = false;
  List<Contact> _selectedContacts = []; // <-- THÊM BIẾN NÀY
  String? _initialContactName;
  // Controllers
  final _opportunityNameController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _opportunityCodeController = TextEditingController();
  final _successRateController = TextEditingController();
  final _expectedRevenueController = TextEditingController(); // Thêm
  final _billingStreetController = TextEditingController();
  final _billingFullAddressController = TextEditingController();

  // Selected simple values
  DateTime? _expectedCloseDate;
  String? _selectedOpportunityType;
  String? _selectedProductType;
  String? _selectedWinLostAnalysis;
  String? _selectedStage;
  String? _selectedSource;
  String? _selectedSalesCampaign;
  String? _selectedSalesProject;
  String? _selectedPartner;
  bool _isShared = false;
  String? _initialCustomerName;
  UserModel? _selectedAssignee;
  List<String> _selectedWinLossReasons = [];

  // Selected objects
  Customer? _selectedCustomer;
  // (Chúng ta không quản lý Contact ở đây vì Opportunity có nhiều Contact)
  Country? _selectedBillingCountry;
  Province? _selectedBillingProvince;
  Ward? _selectedBillingWard;

  // Initial string values (để prefill)
  String? _initialBillingCountryName;
  String? _initialBillingProvinceName;
  String? _initialBillingWardName;

  // Flags
  bool _hasPrefilledObjects = false;
  bool _didFetchInitialBillingProvinces = false;
  bool _didFetchInitialBillingWards = false;

  // --- DANH SÁCH GIAI ĐOẠN ---
  final List<OpportunityStage> _stages = const [
    OpportunityStage(
      name: 'Mở đầu',
      successRate: 10,
      icon: Icons.brightness_1_outlined,
    ),
    OpportunityStage(
      name: 'Khách hàng quan tâm',
      successRate: 30,
      icon: Icons.pie_chart_outline,
    ),
    OpportunityStage(
      name: 'Demo/Giới thiệu',
      successRate: 50,
      icon: Icons.pie_chart,
    ),
    OpportunityStage(
      name: 'Đàm phán thương lượng',
      successRate: 70,
      icon: Icons.brightness_high,
    ),
    OpportunityStage(
      name: 'Kết thúc thành công',
      successRate: 100,
      icon: Icons.check_circle_outline,
    ),
    OpportunityStage(
      name: 'Kết thúc thất bại',
      successRate: 0,
      icon: Icons.thumb_down_outlined,
    ),
  ];

  // (Giả định các danh sách lựa chọn khác)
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
  final List<String> _sources = [
    'Marketing',
    'Giới thiệu',
    'Cold Call',
    'Website',
  ];
  final List<String> _salesCampaigns = ['Chiến dịch Tết', 'Ưu đãi hè'];
  final List<String> _salesProjects = ['Dự án lớn 1', 'Dự án nhỏ 2'];
  final List<String> _partners = ['Đối tác A', 'CTV B'];
  final List<String> _winAnalysis = [
    'Giá cả và chính sách bán hàng tốt',
    'Dịch vụ chăm sóc khách hàng của công ty tốt',
    'Tin tưởng thương hiệu công ty',
    'Khả năng thuyết phục khách hàng của NVKD tốt',
    'Sản phẩm đáp ứng yêu cầu của KH',
  ];
  final List<String> _lostAnalysis = [
    'Giá cả và chính sách bán hàng chưa tốt',
    'Dịch vụ chăm sóc khách hàng của công ty chưa tốt',
    'Thương hiệu công ty không có uy tín',
    'Khả năng thuyết phục khách hàng của NVKD chưa tốt',
    'Sản phẩm không đáp ứng yêu cầu của KH',
    'Khách hàng sử dụng gói miễn phí',
  ];

  @override
  void initState() {
    super.initState();
    context.read<UserManagementBloc>().add(LoadUsersEvent());

    _prefillForm(); // 1. Điền text và lưu tên initial
    context.read<LocationBloc>().add(FetchCountries()); // 2. Tải dữ liệu BLoC

    // 3. Lắng nghe thay đổi
    _billingStreetController.addListener(
      () => _updateFullAddress(AddressType.billing),
    );
    _successRateController.addListener(_formatPercentage);
  }

  @override
  void dispose() {
    _opportunityNameController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _opportunityCodeController.dispose();
    _successRateController.dispose();
    _expectedRevenueController.dispose();
    _billingStreetController.dispose();
    _billingFullAddressController.dispose();
    super.dispose();
  }

  void _prefillForm() {
    final opp = widget.opportunity;

    // Text fields
    _opportunityNameController.text = opp.opportunityName;
    _amountController.text = opp.amount?.toStringAsFixed(0) ?? '';
    _descriptionController.text = opp.description ?? '';
    _opportunityCodeController.text = opp.opportunityCode ?? '';
    _successRateController.text = '${opp.successRate ?? 0}%';
    _expectedRevenueController.text =
        opp.expectedRevenue?.toStringAsFixed(0) ?? '';

    // Simple selections
    _expectedCloseDate = opp.expectedCloseDate;
    _selectedOpportunityType = opp.opportunityType;
    _selectedProductType = opp.productType;
    _selectedStage = opp.stage;
    _selectedSource = opp.source;
    _selectedSalesCampaign = opp.salesCampaign;
    _selectedSalesProject = opp.salesProject;
    _isShared = opp.isShared ?? false;

    // Khách hàng
    _selectedCustomer = opp.customer;
    _initialCustomerName = opp.customer?.name;

    _selectedContacts = List.from(opp.contacts); // ✅ Copy toàn bộ danh sách
    if (_selectedContacts.isNotEmpty) {
      _initialContactName = _selectedContacts.map((c) => c.fullName).join(', ');
    }
    if (opp.winLostAnalysis != null && opp.winLostAnalysis is String) {
      // Tách chuỗi "Lý do A,Lý do B" thành List
      _selectedWinLossReasons =
          (opp.winLostAnalysis as String)
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();
    }

    // Lấy địa chỉ
    Address? billingAddr;
    try {
      billingAddr = opp.addresses.firstWhere((a) => a.type == 'primary');
    } catch (e) {
      billingAddr = null;
    }

    _billingStreetController.text = billingAddr?.street ?? '';
    _billingFullAddressController.text = billingAddr?.fullAddress ?? '';
    _initialBillingCountryName = billingAddr?.country;
    _initialBillingProvinceName = billingAddr?.province;
    _initialBillingWardName = billingAddr?.ward;

    if (opp.assignee != null) {
      _selectedAssignee = opp.assignee;
    }
  }

  // Tự động điền các object (Country, Province, Ward) khi BLoC load xong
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

    // --- XỬ LÝ SHIPPING ADDRESS ---

    // Kiểm tra nếu tất cả đã xong
    bool billingDone =
        (_initialBillingCountryName == null ||
            _selectedBillingCountry != null) &&
        (_initialBillingProvinceName == null ||
            _selectedBillingProvince != null) &&
        (_initialBillingWardName == null || _selectedBillingWard != null);

    if (billingDone) {
      _hasPrefilledObjects = true;
      print('✅ Prefill địa chỉ Cơ hội bán hàng hoàn tất');
    }

    if (needsSetState && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
  }

  // Tự động ghép chuỗi địa chỉ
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
    }
  }

  // Xử lý định dạng %
  void _formatPercentage() {
    String text = _successRateController.text;
    text = text.replaceAll('%', '');
    if (text.isEmpty) return;
    String digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty) {
      _successRateController.text = '';
      return;
    }
    int value = int.parse(digitsOnly);
    if (value > 100) value = 100;
    String newText = '$value%';
    if (_successRateController.text != newText) {
      _successRateController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length - 1),
      );
    }
  }

  void _onSave() {
    // 1. Thu thập dữ liệu
    final opportunityData = {
      'opportunity_name': _opportunityNameController.text,
      'customer_id': _selectedCustomer?.id,
      'contactIds':
          _selectedContacts.map((c) => c.id).toList(), // ✅ Gửi array IDs
      'amount':
          _amountController.text.isNotEmpty
              ? double.tryParse(_amountController.text)
              : null,
      'stage': _selectedStage,
      'expected_close_date': _expectedCloseDate?.toIso8601String(),
      'description': _descriptionController.text,
      'opportunity_type': _selectedOpportunityType,
      'product_type': _selectedProductType,
      'source': _selectedSource,
      'sales_campaign': _selectedSalesCampaign,
      'sales_project': _selectedSalesProject,
      'success_rate':
          _successRateController.text.isNotEmpty
              ? int.tryParse(_successRateController.text.replaceAll('%', ''))
              : null,
      'expected_revenue':
          _expectedRevenueController.text.isNotEmpty
              ? double.tryParse(_expectedRevenueController.text)
              : null,
      'opportunity_code': _opportunityCodeController.text,
      'is_shared': _isShared,
      'win_loss_analysis': _selectedWinLossReasons.join(','),
      'assigneeId': _selectedAssignee?.id,
    };

    // 2. Thêm các object địa chỉ vào cấp cao nhất của Map
    // (Khớp với backend `updateContact` bạn đã gửi)
    final hasAddressData =
        _selectedBillingCountry != null ||
        _selectedBillingProvince != null ||
        _selectedBillingWard != null ||
        _billingStreetController.text.isNotEmpty ||
        _billingFullAddressController.text.isNotEmpty;

    if (hasAddressData) {
      final addressData = <String, dynamic>{};

      addressData['type'] = 'primary';
      if (_selectedBillingCountry != null) {
        addressData['country'] = _selectedBillingCountry!.commonName;
      }
      if (_selectedBillingProvince != null) {
        addressData['province'] = _selectedBillingProvince!.name;
      }
      if (_selectedBillingWard != null) {
        addressData['ward'] = _selectedBillingWard!.name;
      }
      if (_billingStreetController.text.isNotEmpty) {
        addressData['street'] = _billingStreetController.text;
      }
      if (_billingFullAddressController.text.isNotEmpty) {
        addressData['full_address'] = _billingFullAddressController.text;
      }

      // Chỉ thêm address nếu có ít nhất 1 trường
      if (addressData.isNotEmpty) {
        opportunityData['address'] = addressData;
        print('✅ [EditLead] Address data to update: $addressData');
      }
    } else {
      print('⚠️ [EditLead] Không có dữ liệu địa chỉ');
    }
    print('🔵 [EditOpportunity] Final data sent to backend:');
    print(json.encode(opportunityData));
    // Xóa các key có giá trị null
    opportunityData.removeWhere((key, value) => value == null);

    // 3. Gửi Event
    context.read<OpportunityBloc>().add(
      UpdateOpportunity(widget.opportunity.id, opportunityData),
    );
  }

  void _showAssigneePicker() {
    context.read<UserManagementBloc>().add(LoadUsersEvent());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            maxChildSize: 0.9,
            minChildSize: 0.5,
            builder:
                (_, scrollController) => Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Chọn người thực hiện',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: BlocBuilder<UserManagementBloc, UserState>(
                          builder: (context, state) {
                            if (state is UserLoading) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }
                            if (state is UserLoaded) {
                              return ListView.builder(
                                controller: scrollController,
                                itemCount: state.users.length,
                                itemBuilder: (context, index) {
                                  final user = state.users[index];
                                  return ListTile(
                                    leading: CircleAvatar(
                                      child: Text(user.name[0].toUpperCase()),
                                    ),
                                    title: Text(user.name),
                                    subtitle: Text(user.role),
                                    onTap: () {
                                      setState(() => _selectedAssignee = user);
                                      Navigator.pop(context);
                                    },
                                  );
                                },
                              );
                            }
                            return const SizedBox();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Lắng nghe kết quả Cập nhật/Xóa
        BlocListener<OpportunityBloc, OpportunityState>(
          listener: (context, state) {
            if (state is OpportunityUpdateLoading
            //||  state is OpportunityDeleteLoading
            ) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder:
                    (context) =>
                        const Center(child: CircularProgressIndicator()),
              );
            } else if (state is OpportunityUpdateSuccess) {
              Navigator.of(context).pop(); // Tắt dialog loading
              // Trả về 'true' để màn hình Detail biết cần reload
              Navigator.of(context).pop(true);
            }
          },
        ),
        // Lắng nghe dữ liệu Location
        BlocListener<LocationBloc, LocationState>(
          listener: (context, locationState) {
            _updateSelectionsFromState(locationState);
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Text('Sửa Cơ hội bán hàng'),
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
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Column(
            children: [
              _buildSectionHeader('THÔNG TIN CHUNG'),
              _buildSelectorField(
                'Khách hàng',
                _selectedCustomer?.name ?? _initialCustomerName,
                () async {
                  final result = await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (_) => MultiBlocProvider(
                            providers: [
                              BlocProvider.value(
                                value: BlocProvider.of<CustomerBloc>(context),
                              ),
                              BlocProvider.value(
                                value: BlocProvider.of<LocationBloc>(
                                  context,
                                ), // ✅ THÊM DÒNG NÀY
                              ),
                              BlocProvider.value(
                                value: BlocProvider.of<AuthBloc>(context),
                              ),
                            ],
                            child: const CustomerListScreen(isPickerMode: true),
                          ),
                    ),
                  );
                  if (result != null && result is Customer) {
                    setState(() {
                      _selectedCustomer = result;
                      _initialCustomerName = null; // ✅ Xóa tên prefill

                      // ✅ Prefill địa chỉ từ Customer
                      if (result.addresses != null &&
                          result.addresses!.isNotEmpty) {
                        final address = result.addresses!.first;

                        // Cập nhật initial names để trigger prefill
                        _initialBillingCountryName = address.country;
                        _initialBillingProvinceName = address.province;
                        _initialBillingWardName = address.ward;

                        // Cập nhật text fields
                        _billingStreetController.text = address.street ?? '';
                        _billingFullAddressController.text =
                            address.fullAddress ?? '';

                        // Reset các object để trigger prefill lại
                        _selectedBillingCountry = null;
                        _selectedBillingProvince = null;
                        _selectedBillingWard = null;

                        // Reset flags để cho phép prefill lại
                        _hasPrefilledObjects = false;
                        _didFetchInitialBillingProvinces = false;
                        _didFetchInitialBillingWards = false;

                        if (mounted) {
                          context.read<LocationBloc>().add(FetchCountries());
                        }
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
              _buildSelectorField(
                'Liên hệ',
                _selectedContacts.isEmpty
                    ? _initialContactName
                    : _selectedContacts.map((c) => c.fullName).join(', '),
                () async {
                  // Mở màn hình danh sách Contact ở chế độ Picker
                  final result = await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (_) => MultiBlocProvider(
                            providers: [
                              BlocProvider.value(
                                value: BlocProvider.of<ContactBloc>(context),
                              ),
                              // Thêm các BLoC khác nếu ContactListScreen cần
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
                              allowMultipleSelection: true,
                            ),
                          ),
                    ),
                  );

                  // Nhận kết quả trả về (là một đối tượng Contact)
                  if (result != null && result is List<Contact>) {
                    // ✅ Nhận List
                    setState(() {
                      _selectedContacts = result;
                    });
                  }
                },
              ),
              _buildSingleSelectionField<String>(
                label: 'Loại Cơ hội bán hàng',
                value: _selectedOpportunityType,
                options: _opportunityTypes,
                displayItem: (i) => i,
                onChange: (v) => setState(() => _selectedOpportunityType = v),
              ),
              _buildSingleSelectionField<String>(
                label: 'Loại hàng hóa',
                value: _selectedProductType,
                options: _productTypes,
                displayItem: (i) => i,
                onChange: (v) => setState(() => _selectedProductType = v),
              ),
              _buildTextField(
                label: 'Số tiền',
                controller: _amountController,
                keyboardType: TextInputType.number,
              ),
              _buildSingleSelectionField<String>(
                label: 'Giai đoạn',
                value: _selectedStage,
                options: _stages.map((s) => s.name).toList(), // Chỉ lấy tên
                displayItem: (i) => i,
                onChange: (v) {
                  setState(() {
                    if (_selectedStage != v) {
                      _selectedWinLossReasons.clear();
                    }
                    _selectedStage = v;
                    // Tự động cập nhật tỷ lệ %
                    if (v != null) {
                      final rate =
                          _stages.firstWhere((s) => s.name == v).successRate;
                      _successRateController.text = '$rate%';
                    }
                  });
                },
                isEnabled: true,
              ),
              if (_selectedStage == 'Kết thúc thành công')
                _buildMultiSelectionField<String>(
                  label: 'Lý do thắng',
                  values: _selectedWinLossReasons,
                  options: _winAnalysis,
                  displayItem: (reason) => reason,
                  onChanged: (selectedList) {
                    setState(
                      () => _selectedWinLossReasons = selectedList ?? [],
                    );
                  },
                )
              else if (_selectedStage == 'Kết thúc thất bại')
                _buildMultiSelectionField<String>(
                  label: 'Lý do thua',
                  values: _selectedWinLossReasons,
                  options: _lostAnalysis,
                  displayItem: (reason) => reason,
                  onChanged: (selectedList) {
                    setState(
                      () => _selectedWinLossReasons = selectedList ?? [],
                    );
                  },
                ),

              // --- Nút mở rộng ---
              if (_isExpanded) ...[
                _buildTextField(
                  label: 'Tỷ lệ thành công',
                  controller: _successRateController,
                  keyboardType: TextInputType.number,
                ),
                _buildTextField(
                  label: 'Doanh số kỳ vọng',
                  controller: _expectedRevenueController,
                  keyboardType: TextInputType.number,
                ),
                _buildDateField(
                  label: 'Ngày kỳ vọng/Kết thúc',
                  value: _expectedCloseDate,
                  onDateSelected:
                      (date) => setState(() => _expectedCloseDate = date),
                  isRequired: true,
                ),
                _buildSingleSelectionField<String>(
                  label: 'Nguồn gốc',
                  value: _selectedSource,
                  options: _sources,
                  displayItem: (i) => i,
                  onChange: (v) => setState(() => _selectedSource = v),
                ),
                _buildSingleSelectionField<String>(
                  label: 'Chiến dịch',
                  value: _selectedSalesCampaign,
                  options: _salesCampaigns,
                  displayItem: (i) => i,
                  onChange: (v) => setState(() => _selectedSalesCampaign = v),
                ),
                _buildSingleSelectionField<String>(
                  label: 'Dự án bán hàng',
                  value: _selectedSalesProject,
                  options: _salesProjects,
                  displayItem: (i) => i,
                  onChange: (v) => setState(() => _selectedSalesProject = v),
                ),
              ],

              // --- Khối địa chỉ Hóa đơn (Billing) ---
              if (_isExpanded) ...[
                _buildSectionHeader('THÔNG TIN ĐỊA CHỈ HÓA ĐƠN'),
                _AddressSection(
                  type: AddressType.billing,
                  initialCountry: _selectedBillingCountry,
                  initialProvince: _selectedBillingProvince,
                  initialWard: _selectedBillingWard,
                  onCountryChanged: (c) {
                    setState(() => _selectedBillingCountry = c);
                    _updateFullAddress(AddressType.billing);
                  },
                  onProvinceChanged: (p) {
                    setState(() => _selectedBillingProvince = p);
                    _updateFullAddress(AddressType.billing);
                  },
                  onWardChanged: (w) {
                    setState(() => _selectedBillingWard = w);
                    _updateFullAddress(AddressType.billing);
                  },
                  streetController: _billingStreetController,
                  fullAddress: _billingFullAddressController,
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
                _buildTextField(
                  label: 'Mã Cơ hội bán hàng',
                  controller: _opportunityCodeController,
                ),
                _buildSwitchField(
                  'Dùng chung',
                  _isShared,
                  (v) => setState(() => _isShared = v),
                ),
                _buildSelectorField(
                  'Người thực hiện',
                  _selectedAssignee?.name,
                  () => _showAssigneePicker(),
                ),
                // (Thêm các trường hệ thống khác)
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

  // --- CÁC HÀM HELPER WIDGET ---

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
              Expanded(
                child: Text(
                  value != null && value.isNotEmpty ? value : label,
                  style: const TextStyle(fontSize: 16, color: Colors.black),
                  overflow: TextOverflow.ellipsis,
                ),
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
          suffixIcon: const Icon(
            Icons.calendar_today_outlined,
            size: 20,
            color: Colors.blue,
          ),
        ),
        child: Text(
          value == null
              ? (isRequired ? '$label *' : label)
              : _formatDate(value),
          style: TextStyle(
            fontSize: 16,
            color: value == null ? Colors.grey[600] : Colors.black,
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

  Widget _buildMultiSelectionField<T>({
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
                    // Widget này chúng ta sẽ thêm ở bước 4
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
}

// =======================================================================
// WIDGET CON: _AddressSection (Cần thiết)
// =======================================================================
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

class _MultiSelectionSheet<T> extends StatefulWidget {
  // ✅ Bỏ extends Equatable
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

class _MultiSelectionSheetState<T> // ✅ Bỏ extends Equatable
    extends State<_MultiSelectionSheet<T>> {
  late List<T> _selectedValues;
  late List<T> _filteredItems;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedValues = List.from(widget.initialValues);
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
            AppBar(
              title: Text(widget.title),
              automaticallyImplyLeading: false,
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(_selectedValues),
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
                  // ✅ Dùng any() để so sánh với displayItem (an toàn hơn với mọi type)
                  final isSelected = _selectedValues.any(
                    (selected) =>
                        widget.displayItem(selected) ==
                        widget.displayItem(item),
                  );
                  return CheckboxListTile(
                    title: Text(widget.displayItem(item)),
                    value: isSelected,
                    onChanged: (bool? checked) {
                      setState(() {
                        if (checked == true) {
                          if (!isSelected) {
                            _selectedValues.add(item);
                          }
                        } else {
                          _selectedValues.removeWhere(
                            (selected) =>
                                widget.displayItem(selected) ==
                                widget.displayItem(item),
                          );
                        }
                      });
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
