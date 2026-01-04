import 'dart:convert';

import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/features/contact/views/list_contact_sreen.dart';
import 'package:crm_flutter_app/features/customer/view/list_customer_sceen.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart'; // Import BLoC
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart'; // Import BLoC
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/opportunity/view/opportunity_list_screen.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_event.dart';
import 'package:crm_flutter_app/features/order/bloc/order_state.dart';
import 'package:crm_flutter_app/features/order/view/edit_order_product_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_detail_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_discount_screen.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:crm_flutter_app/features/product/view/stock_lookup_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart'; // Import BLoC
import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart'; // Import BLoC
import 'package:crm_flutter_app/location/bloc/location_event.dart';
import 'package:crm_flutter_app/location/bloc/location_state.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:crm_flutter_app/location/models/country_model.dart';
import 'package:crm_flutter_app/location/models/province_model.dart';
import 'package:crm_flutter_app/location/models/ward_model.dart';
import 'package:crm_flutter_app/utils/format_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class OrderItem {
  Product product;
  int quantity;
  double unitPrice;
  double discount;
  double discountRate;
  String taxRate;
  double taxAmount;
  double totalAmount;

  OrderItem({
    required this.product,
    this.quantity = 1,
    required this.unitPrice,
    this.discount = 0,
    this.discountRate = 0,
    this.taxRate = '0%',
    this.taxAmount = 0,
    this.totalAmount = 0,
  });

  String get name => product.name;
}

class AddOrderScreen extends StatefulWidget {
  final String? customTitle;
  final Customer? prefillCustomer;
  final bool shouldNavigateToDetail;
  final Contact? prefillContact;
  final Opportunity? prefillOpp;
  const AddOrderScreen({
    super.key,
    this.customTitle,
    this.prefillCustomer,
    this.prefillContact,
    this.prefillOpp,
    this.shouldNavigateToDetail = true,
  });

  @override
  State<AddOrderScreen> createState() => _AddOrderScreenState();
}

class _AddOrderScreenState extends State<AddOrderScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<OrderItem> _selectedProducts = [];

  bool _isExpanded = false;

  // Controllers

  final _orderNumberController = TextEditingController();
  final _orderAmountController = TextEditingController(text: '0');
  final _liquidationAmountController = TextEditingController(text: '0');
  final _descriptionController = TextEditingController();
  final _debtDaysController = TextEditingController(text: '0');
  final _shippingReceiverController = TextEditingController();
  final _shippingPhoneController = TextEditingController();
  final _billingStreetController = TextEditingController();
  final _shippingStreetController = TextEditingController();
  final _fullAdressShippingController = TextEditingController();
  final _fullAdressBillingController = TextEditingController();
  final _netRevenueController = TextEditingController(); // Thực thu
  final _projectedExpensesController = TextEditingController();
  final _salesExplanationControler = TextEditingController();
  // Selection State

  DateTime _orderDate = DateTime.now();
  DateTime _paymentDueDate = DateTime.now();
  DateTime? _deliveryDate;
  Customer? _selectedCustomer;
  Contact? _selectedContact;
  Contact? _selectedBuyer;
  UserModel? _selectedAssignee;
  Opportunity? _selectedOpp;
  Customer? _selectedBillingCustomer;
  DateTime? _expirationDateController; // Hạn sản xuất
  DateTime _postingDateController = DateTime.now();

  // (Thêm các biến cho Order cha, Báo giá, Chiến dịch nếu cần)

  String? _selectedOrderType;
  String? _selectedStatus;
  String? _selectedSalesStatus;
  String? _selectedDeliveryStatus;
  String? _selectedPaymentStatus;
  bool _isInvoiced = false;
  bool _isShared = false;
  bool _syncPrice = false;
  Country? _selectedBillingCountry;
  Province? _selectedBillingProvince;
  Ward? _selectedBillingWard;
  Country? _selectedShippingCountry;
  Province? _selectedShippingProvince;
  Ward? _selectedShippingWard;

  double _orderDiscount = 0;
  double _orderDiscountRate = 0;
  String _orderTaxRate = '0%';
  double _orderTaxAmount = 0;

  final List<String> _orderTypes = ['Bán mới', 'Bán lại', 'Bảo hành'];
  final List<String> _statuses = [
    'Chưa thực hiện',

    'Đang thực hiện',

    'Hoàn thành',

    'Hủy',
  ];
  final List<String> _salesStatuses = ['Bản nháp', 'Đã ghi nhận'];
  final List<String> _deliveryStatuses = [
    'Chưa giao hàng',

    'Đang giao hàng',

    'Đã giao',
  ];
  final List<String> _paymentStatuses = [
    'Chưa thanh toán',

    'Thanh toán một phần',

    'Đã thanh toán',
  ];

  @override
  void initState() {
    super.initState();
    context.read<LocationBloc>().add(FetchCountries());
    _tabController = TabController(length: 2, vsync: this);
    _billingStreetController.addListener(
      () => _updateFullAddress(AddressType.billing),
    );
    _shippingStreetController.addListener(
      () => _updateFullAddress(AddressType.shipping),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthSuccess && authState.user != null) {
        setState(() {
          _selectedAssignee = authState.user;
        });
      }
    });

    if (widget.prefillCustomer != null) {
      _prefillFromCustomer(widget.prefillCustomer!);
    }

    // ✅ 2. PREFILL CONTACT (bao gồm địa chỉ)
    if (widget.prefillContact != null) {
      _prefillFromContact(widget.prefillContact!);
    }

    // ✅ 3. PREFILL OPPORTUNITY (Customer + Contact + địa chỉ)
    if (widget.prefillOpp != null) {
      _prefillFromOpportunity(widget.prefillOpp!);
    }
  }

  void _prefillFromCustomer(Customer customer) {
    setState(() {
      _selectedCustomer = customer;
      _selectedBillingCustomer = customer;
      _shippingReceiverController.text = customer.name;
      _shippingPhoneController.text = customer.phone ?? '';
    });

    // ✅ Prefill địa chỉ Billing (nếu Customer có địa chỉ)
    if (customer.addresses != null && customer.addresses!.isNotEmpty) {
      final address = customer.addresses!.first; // Lấy địa chỉ đầu tiên
      _prefillAddress(address, AddressType.billing);
    }

    // ✅ Prefill địa chỉ Shipping (copy từ billing)
    if (customer.addresses != null && customer.addresses!.isNotEmpty) {
      final address = customer.addresses!.first;
      _prefillAddress(address, AddressType.shipping);
    }
  }

  void _prefillFromContact(Contact contact) {
    setState(() {
      _selectedContact = contact;
      _selectedBuyer = contact;
      _shippingReceiverController.text = contact.fullName;
      _shippingPhoneController.text =
          contact.phoneMobile ?? contact.phoneWork ?? contact.phoneOther ?? '';
    });

    // ✅ Prefill địa chỉ (nếu Contact có địa chỉ)
    if (contact.addresses != null && contact.addresses!.isNotEmpty) {
      final address = contact.addresses!.first;
      _prefillAddress(address, AddressType.billing);
    }
  }

  void _prefillFromOpportunity(Opportunity opportunity) {
    setState(() {
      _selectedOpp = opportunity;
    });

    // ✅ 3a. Nếu có Customer
    if (opportunity.customer != null) {
      _prefillFromCustomer(opportunity.customer!);
    }

    // ✅ 3b. Nếu có Contact (và chưa có Customer)
    if (opportunity.contacts.isNotEmpty) {
      final firstContact = opportunity.contacts.first;

      setState(() {
        _selectedContact = firstContact;
        _selectedBuyer = firstContact;
      });

      // Chỉ override shipping info nếu chưa có từ customer
      if (_shippingReceiverController.text.isEmpty) {
        _shippingReceiverController.text = firstContact.fullName;
      }

      if (_shippingPhoneController.text.isEmpty) {
        _shippingPhoneController.text =
            firstContact.phoneMobile ??
            firstContact.phoneWork ??
            firstContact.phoneOther ??
            '';
      }

      // ✅ Prefill địa chỉ từ Contact (nếu chưa có từ Customer)
      if (opportunity.customer == null &&
          firstContact.addresses != null &&
          firstContact.addresses!.isNotEmpty) {
        _prefillAddress(firstContact.addresses!.first, AddressType.shipping);
      }
    }
  }

  void _prefillAddress(Address address, AddressType type) {
    // ✅ Tìm Country từ tên (hoặc ID nếu có)
    final locationBloc = context.read<LocationBloc>();
    final locationState = locationBloc.state;

    if (locationState.countries.isEmpty) {
      print('⚠️ [Prefill] Countries not loaded yet, skipping prefill');
      return;
    }

    final countries = locationState.countries;
    Country? matchedCountry;

    if (address.country != null) {
      matchedCountry = countries.firstWhere(
        (c) => c.commonName.toLowerCase() == address.country!.toLowerCase(),
        orElse: () {
          final vietnam = countries.where((c) => c.id == 237).firstOrNull;
          return vietnam ?? countries.first;
        },
      );
    }

    if (matchedCountry != null) {
      setState(() {
        if (type == AddressType.billing) {
          _selectedBillingCountry = matchedCountry;
          _billingStreetController.text = address.street ?? '';
          _fullAdressBillingController.text = address.fullAddress ?? '';
        } else {
          _selectedShippingCountry = matchedCountry;
          _shippingStreetController.text = address.street ?? '';
          _fullAdressShippingController.text = address.fullAddress ?? '';
        }
      });

      // ✅ Fetch provinces
      locationBloc.add(FetchProvinces(matchedCountry.id, type));

      // ✅ Đợi provinces load xong rồi mới prefill province
      Future.delayed(const Duration(milliseconds: 500), () {
        _prefillProvinceAndWard(address, type);
      });
    }
  }

  void _prefillProvinceAndWard(Address address, AddressType type) {
    final locationBloc = context.read<LocationBloc>();
    final provinces =
        type == AddressType.billing
            ? locationBloc.state.billingProvinces
            : locationBloc.state.shippingProvinces;

    if (provinces.isEmpty) {
      print('⚠️ [Prefill] Provinces not loaded yet');
      return;
    }

    Province? matchedProvince;
    if (address.province != null && provinces.isNotEmpty) {
      matchedProvince = provinces.firstWhere(
        (p) => p.name.toLowerCase().contains(address.province!.toLowerCase()),
        orElse: () => provinces.first,
      );
    }

    if (matchedProvince != null) {
      setState(() {
        if (type == AddressType.billing) {
          _selectedBillingProvince = matchedProvince;
        } else {
          _selectedShippingProvince = matchedProvince;
        }
      });

      // ✅ Fetch wards
      locationBloc.add(FetchWards(matchedProvince.id, type));

      // ✅ Đợi wards load xong rồi mới prefill ward
      Future.delayed(const Duration(milliseconds: 500), () {
        _prefillWard(address, type);
      });
    }
  }

  void _prefillWard(Address address, AddressType type) {
    final locationBloc = context.read<LocationBloc>();
    final wards =
        type == AddressType.billing
            ? locationBloc.state.billingWards
            : locationBloc.state.shippingWards;

    if (wards.isEmpty) {
      print('⚠️ [Prefill] Wards not loaded yet');
      return;
    }

    Ward? matchedWard;
    if (address.ward != null && wards.isNotEmpty) {
      matchedWard = wards.firstWhere(
        (w) => w.name.toLowerCase().contains(address.ward!.toLowerCase()),
        orElse: () => wards.first,
      );
    }

    if (matchedWard != null) {
      setState(() {
        if (type == AddressType.billing) {
          _selectedBillingWard = matchedWard;
        } else {
          _selectedShippingWard = matchedWard;
        }
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _orderNumberController.dispose();
    _orderAmountController.dispose();
    _liquidationAmountController.dispose();
    _descriptionController.dispose();
    _debtDaysController.dispose();
    _shippingReceiverController.dispose();
    _shippingPhoneController.dispose();
    _netRevenueController.dispose();
    _projectedExpensesController.dispose();
    _salesExplanationControler.dispose();

    super.dispose();
  }

  double _calculateSubtotal() {
    return _selectedProducts.fold(0.0, (sum, item) => sum + item.unitPrice);
  }

  double _calculateTotalProductDiscount() {
    return _selectedProducts.fold(0.0, (sum, item) => sum + item.discount);
  }

  double _calculateTotalAmount() {
    double subtotal = _calculateSubtotal(); // Tổng tiền hàng (SL * Đơn giá)
    double productDiscount =
        _calculateTotalProductDiscount(); // Tổng CK hàng hóa

    // Công thức: (Tiền hàng - CK Hàng hóa - CK Đơn hàng) + Thuế
    // Lưu ý: CK Đơn hàng (_orderDiscount) là số tiền giảm thêm trên tổng đơn
    double amountBeforeTax = subtotal - productDiscount - _orderDiscount;

    double taxAmount = _calculateTaxAmount();

    return amountBeforeTax + taxAmount;
  }

  void _updateOrderAmounts() {
    final formatter = NumberFormat.decimalPattern('vi_VN');
    final totalAmount = _calculateTotalAmount();

    setState(() {
      _orderAmountController.text = formatter.format(totalAmount);
      _liquidationAmountController.text = formatter.format(totalAmount);
    });
  }

  double _calculateTaxAmount() {
    // 1. Tính tổng thuế của tất cả hàng hóa
    final double totalProductTax = _selectedProducts.fold(
      0.0,
      (sum, item) => sum + item.taxAmount,
    );

    // 2. Tính thuế trên phần chiết khấu của toàn đơn hàng
    double taxPercent = 0;
    if (_orderTaxRate.contains('%')) {
      taxPercent = double.tryParse(_orderTaxRate.replaceAll('%', '')) ?? 0;
    }
    final double taxOnOrderDiscount = _orderDiscount * (taxPercent / 100);

    // 3. Thuế cuối cùng = Tổng thuế HH - Thuế được giảm từ chiết khấu
    final double finalTax = totalProductTax - taxOnOrderDiscount;

    // Đảm bảo thuế không bị âm
    return finalTax > 0 ? finalTax : 0;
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
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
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
                            } else if (state is UserError) {
                              return Center(
                                child: Text('Lỗi: ${state.message}'),
                              );
                            } else if (state is UserLoaded) {
                              if (state.users.isEmpty) {
                                return const Center(
                                  child: Text('Chưa có nhân viên nào'),
                                );
                              }

                              return ListView.builder(
                                controller: scrollController,
                                itemCount: state.users.length,
                                itemBuilder: (context, index) {
                                  final user = state.users[index];
                                  final isSelected =
                                      _selectedAssignee?.id == user.id;

                                  return ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.blue[100],
                                      child: Text(
                                        user.name.isNotEmpty
                                            ? user.name[0].toUpperCase()
                                            : 'U',
                                        style: const TextStyle(
                                          color: Colors.blue,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      user.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Text(
                                      user.email,
                                      style: TextStyle(color: Colors.blue),
                                    ),
                                    trailing:
                                        isSelected
                                            ? const Icon(
                                              Icons.check,
                                              color: Colors.blue,
                                            )
                                            : null,
                                    onTap: () {
                                      setState(() {
                                        _selectedAssignee = user;
                                      });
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
    return BlocListener<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is OrderSuccess) {
          if (Navigator.of(context, rootNavigator: true).canPop()) {
            Navigator.of(context, rootNavigator: true).pop();
          }
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tạo đơn hàng thành công!'),
              backgroundColor: Colors.green,
            ),
          );
          if (widget.shouldNavigateToDetail) {
            Navigator.of(context)
                .push(
                  MaterialPageRoute(
                    builder:
                        (_) => BlocProvider.value(
                          value: BlocProvider.of<OrderBloc>(context),
                          child: OrderDetailScreen(
                            order: state.newOrder,
                            shouldPopWithReload: true,
                          ),
                        ),
                  ),
                )
                .then((result) {
                  // ✅ Khi OrderDetailScreen pop về, pop thêm AddOrderScreen
                  // và trả result về OrderListScreen
                  if (result == 'reload' && mounted) {
                    Navigator.of(context).pop('reload');
                  }
                });
          } else {
            Navigator.of(context).pop(true);
          }
        } else if (state is OrderFailure) {
          Navigator.of(context).pop(); // Tắt dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: ${state.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: TextButton(
            onPressed: () => Navigator.of(context).pop(),

            child: const Text(
              'Hủy',

              style: TextStyle(color: Colors.black, fontSize: 16),
            ),
          ),

          title: Column(
            children: [
              Text(
                widget.customTitle ?? 'Thêm đơn hàng',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const Text(
                'Mẫu tiêu chuẩn ⌄', // Có thể làm dropdown chọn mẫu
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),

          centerTitle: true,

          bottom: TabBar(
            controller: _tabController,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.black54,
            indicatorColor: Colors.blue,
            tabs: const [Tab(text: 'Chi tiết'), Tab(text: 'Hàng hóa')],
          ),
        ),

        body: TabBarView(
          controller: _tabController,

          children: [_buildDetailTab(), _buildGoodsTab()],
        ),

        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(16),

          decoration: const BoxDecoration(
            color: Colors.white,

            border: Border(top: BorderSide(color: Color(0xFFE0E0E0))),
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              if (_isExpanded)
                TextButton(
                  onPressed: () => setState(() => _isExpanded = false),

                  child: const Text(
                    'Hiển thị thông tin rút gọn',

                    style: TextStyle(color: Colors.blue),
                  ),
                )
              else
                TextButton(
                  onPressed: () => setState(() => _isExpanded = true),

                  child: const Text(
                    'Hiển thị đầy đủ thông tin trống',

                    style: TextStyle(color: Colors.blue),
                  ),
                ),

              const SizedBox(height: 8),

              ElevatedButton(
                onPressed: _onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),

                child: const Text(
                  'Lưu',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onSave() {
    final rawRevenue = _netRevenueController.text.replaceAll('.', '');

    // 2. Thu thập dữ liệu Đơn hàng
    final Map<String, dynamic> orderData = {
      'orderNumber':
          _orderNumberController.text.isNotEmpty
              ? _orderNumberController.text
              : null,
      'orderDate': _orderDate.toIso8601String(),
      'customerId': _selectedCustomer?.id,
      'contactId': _selectedContact?.id,
      'buyerId': _selectedBuyer?.id,
      'opportunityId': _selectedOpp?.id,
      'orderDiscount': _orderDiscount,
      'orderDiscountRate': _orderDiscountRate,
      'orderTax': _orderTaxAmount,
      'orderTaxRate': _orderTaxRate,
      'totalAmount':
          double.tryParse(_orderAmountController.text.replaceAll('.', '')) ?? 0,
      'liquidationAmount':
          double.tryParse(
            _liquidationAmountController.text.replaceAll('.', ''),
          ) ??
          0,
      'description': _descriptionController.text,
      'orderType': _selectedOrderType,
      'debtDuration': int.tryParse(_debtDaysController.text) ?? 0,

      'paymentDueDate': _paymentDueDate.toIso8601String(),
      'deliveryDate': _deliveryDate?.toIso8601String(),
      'salesExplanation': _salesExplanationControler.text,

      'status': _selectedStatus,
      'salesStatus': _selectedSalesStatus,
      'deliveryStatus': _selectedDeliveryStatus,
      'paymentStatus': _selectedPaymentStatus,

      'isInvoiced': _isInvoiced,
      'isShared': _isShared,
      'assigneeId': _selectedAssignee?.id,
      'syncPriceAfterDiscount': _syncPrice,

      'shippingReceiver': _shippingReceiverController.text,
      'shippingPhone': _shippingPhoneController.text,

      'postingDate': _postingDateController?.toIso8601String(),
      'expirationDate': _expirationDateController?.toIso8601String(),
      'netRevenue': rawRevenue,
      'projectedExpenses': _projectedExpensesController.text,
      'customerBillingId': _selectedBillingCustomer?.id, // nếu có biến này
      'products':
          _selectedProducts
              .map(
                (p) => {
                  'productId': p.product.id,
                  'quantity': p.quantity,
                  'unitPrice': p.unitPrice,
                  'discount': p.discount,
                  'taxAmount': p.taxAmount,
                  'totalAmount': p.totalAmount,
                  'taxRate': p.taxRate,
                  'discountRate': p.discountRate,
                },
              )
              .toList(),
    };

    // 3. Thu thập Địa chỉ Hóa đơn (Billing)
    if (_selectedBillingCountry != null) {
      orderData['billingAddress'] = {
        'country': _selectedBillingCountry?.commonName,
        'province': _selectedBillingProvince?.name,
        'ward': _selectedBillingWard?.name,
        'street': _billingStreetController.text,
        'full_address': _fullAdressBillingController.text,
      };
    }

    // 4. Thu thập Địa chỉ Giao hàng (Shipping)
    if (_selectedShippingCountry != null) {
      orderData['shippingAddress'] = {
        'country': _selectedShippingCountry?.commonName,
        'province': _selectedShippingProvince?.name,
        'ward': _selectedShippingWard?.name,
        'street': _shippingStreetController.text,
        'full_address': _fullAdressShippingController.text,
      };
    }

    // 5. Gửi sự kiện
    context.read<OrderBloc>().add(CreateOrder(orderData));
  }

  Widget _buildGoodsTab() {
    // Tính tổng
    int totalQty = _selectedProducts.fold(
      0,
      (sum, item) => sum + item.quantity,
    );

    final formatter = NumberFormat.decimalPattern('vi_VN');

    return SingleChildScrollView(
      child: Column(
        children: [
          // Nút "Cập nhật TT tất cả HH" (như hình)
          Container(
            width: double.infinity,
            color: Colors.blue[50],
            padding: const EdgeInsets.all(12),
            child: const Text(
              'Cập nhật TT tất cả HH',
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
          ),

          // Danh sách hàng hóa đã chọn
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _selectedProducts.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = _selectedProducts[index];
              final subtotal = item.quantity * item.unitPrice;

              return ListTile(
                leading: IconButton(
                  icon: const Icon(
                    Icons.remove_circle_outline,
                    color: Colors.blue,
                  ),
                  onPressed: () {
                    setState(() {
                      _selectedProducts.removeAt(index);
                    });
                  },
                ),
                title: Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.quantity} x ${formatter.format(item.unitPrice)} = ${formatter.format(subtotal)}',
                    ),
                    if (item.discount > 0)
                      Text(
                        'Tiền chiết khấu: ${formatter.format(item.discount)} (${item.discountRate.toStringAsFixed(0)}%)',
                        style: const TextStyle(color: Colors.black54),
                      ),
                    if (item.taxAmount > 0)
                      Text(
                        'Tiền thuế: ${formatter.format(item.taxAmount)}',
                        style: const TextStyle(color: Colors.black54),
                      ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatter.format(item.totalAmount),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ],
                ),
                onTap: () async {
                  final result = await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (_) => EditOrderProductScreen(
                            orderItem: item,
                            index: index,
                          ),
                    ),
                  );

                  if (result == 'delete') {
                    setState(() {
                      _selectedProducts.removeAt(index);
                      _updateOrderAmounts();
                    });
                  } else if (result != null && result is OrderItem) {
                    setState(() {
                      _selectedProducts[index] = result;
                      _updateOrderAmounts();
                    });
                  }
                },
              );
            },
          ),

          // Nút "Chọn hàng hóa"
          ListTile(
            leading: const Icon(Icons.add_circle_outline, color: Colors.blue),
            title: const Text(
              'Chọn hàng hóa',
              style: TextStyle(color: Colors.blue),
            ),
            trailing: const Icon(Icons.qr_code_scanner, color: Colors.blue),
            onTap: () async {
              // 1. Mở StockLookupScreen ở chế độ chọn
              final selectedProducts = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (_) => BlocProvider.value(
                        value: BlocProvider.of<ProductBloc>(context),
                        child: const StockLookupScreen(
                          isPickerMode: true,
                        ), // <-- Sử dụng isPickerMode
                      ),
                ),
              );

              // 2. Nhận kết quả và thêm vào danh sách
              if (selectedProducts != null && selectedProducts is List) {
                setState(() {
                  // Kiểm tra xem đã có chưa, nếu có thì tăng số lượng (hoặc thêm dòng mới tùy logic)
                  for (var productData in selectedProducts) {
                    // ✅ Tạo Product object từ productId
                    final product = Product(
                      id: productData['productId'],
                      name: productData['name'],
                      productCode: productData['productCode'],
                      salesPrice: productData['unitPrice'],
                      unit: productData['unit'],
                    );

                    // ✅ Kiểm tra xem sản phẩm đã có chưa
                    final existingIndex = _selectedProducts.indexWhere(
                      (item) => item.product.id == product.id,
                    );

                    if (existingIndex != -1) {
                      // ✅ Đã có -> Cộng thêm số lượng
                      _selectedProducts[existingIndex].quantity +=
                          (productData['quantity'] as num).toInt();
                    } else {
                      // ✅ Chưa có -> Thêm mới
                      _selectedProducts.add(
                        OrderItem(
                          product: product,
                          quantity:
                              (productData['quantity'] as num)
                                  .toInt(), // ✅ Cast ở đây nữa
                          unitPrice:
                              (productData['unitPrice'] as num).toDouble(),
                          discount:
                              (productData['discount'] as num?)?.toDouble() ??
                              0.0,
                          discountRate:
                              (productData['discountRate'] as num?)
                                  ?.toDouble() ??
                              0.0,
                          taxRate: productData['taxRate'] ?? '0%',
                          taxAmount:
                              (productData['taxAmount'] as num?)?.toDouble() ??
                              0.0,
                          totalAmount:
                              (productData['totalAmount'] as num?)
                                  ?.toDouble() ??
                              0.0,
                        ),
                      );
                    }
                  }
                  _updateOrderAmounts();
                });
              }
            },
          ),

          const Divider(
            thickness: 8,
            color: Color(0xFFF5F5F5),
          ), // Khoảng cách xám dày
          // Các trường thông tin khác (Chiết khấu đơn hàng...)
          if (_selectedProducts.isNotEmpty) ...[
            _buildOrderDiscountField(
              label: 'Chiết khấu đơn hàng',
              discount: _orderDiscount,
              discountRate: _orderDiscountRate,
              taxRate: _orderTaxRate,
              onTap: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (_) => OrderDiscountScreen(
                          currentTaxRate: _orderTaxRate,
                          currentDiscount: _orderDiscount,
                          currentDiscountRate: _orderDiscountRate,
                          curruntTaxAmount: _orderTaxAmount,
                          orderAmount: _calculateSubtotal(),
                        ),
                  ),
                );
                if (result != null) {
                  setState(() {
                    _orderDiscount = result['discount'] ?? 0;
                    _orderDiscountRate = result['discountRate'] ?? 0;
                    _orderTaxRate = result['taxRate'];
                    _orderTaxAmount = result['taxAmount'] ?? 0;
                    _updateOrderAmounts();
                  });
                }
              },
            ),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.card_giftcard),
                label: const Text('Áp dụng khuyến mại'),
              ),
            ),

            _buildSectionHeader('TỔNG'),
            _buildSummaryItem('Số lượng', '$totalQty'),
            _buildSummaryItem('Số lượng giao', '0'), // Giả định
            _buildSummaryItem(
              'Thành tiền',
              formatter.format(_calculateSubtotal()),
            ),
            _buildSummaryItem(
              'Tiền chiết khấu',
              formatter.format(
                _calculateTotalProductDiscount() + _orderDiscount,
              ),
            ),
            _buildSummaryItem(
              'Tiền thuế',
              formatter.format(_calculateTaxAmount()),
            ),
            _buildSummaryItem(
              'Tổng tiền',
              formatter.format(_calculateTotalAmount()),
              isBold: true,
            ),
            const SizedBox(height: 80),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderDiscountField({
    required String label,
    required double discount,
    required double discountRate,
    String? taxRate,
    required VoidCallback onTap,
  }) {
    final formatter = NumberFormat.decimalPattern('vi_VN');
    double taxPercent = 0;
    if (taxRate != null && taxRate.contains('%')) {
      taxPercent = double.tryParse(taxRate.replaceAll('%', '')) ?? 0;
    }
    final double taxOnDiscount = discount * (taxPercent / 100);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Chiết khấu: ${formatter.format(discount)} (${discountRate.toStringAsFixed(0)}%)',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  Text(
                    'Tiền thuế: -${formatter.format(taxOnDiscount)}', // Hoặc lấy từ biến state
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '-${formatter.format(discount + taxOnDiscount)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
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

  Widget _buildSummaryItem(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // 1. THÔNG TIN CHUNG
          _buildSectionHeader('THÔNG TIN CHUNG'),

          _buildTextField(
            label: 'Số đơn hàng',

            controller: _orderNumberController,

            hint: 'Mã tự sinh',
          ),

          _buildDateField(
            label: 'Ngày đặt hàng',

            value: _orderDate,

            isRequired: true,

            onChanged: (d) => setState(() => _orderDate = d!),
          ),

          const Divider(height: 1),

          _buildSelectorField('Khách hàng', _selectedCustomer?.name, () async {
            // Mở màn hình chọn Khách hàng

            final result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => BlocProvider.value(
                      value: BlocProvider.of<CustomerBloc>(context),

                      child: const CustomerListScreen(isPickerMode: true),
                    ),
              ),
            );

            if (result != null && result is Customer) {
              setState(() {
                _selectedCustomer = result;
                if (_selectedBillingCustomer == null ||
                    _selectedBillingCustomer == _selectedCustomer) {
                  _selectedBillingCustomer = result;
                }
                _shippingReceiverController.text = result.name;
                _shippingPhoneController.text = result.phone ?? '';
              });
              if (result.addresses.isNotEmpty) {
                // A. Điền địa chỉ Billing (ưu tiên loại 'billing', nếu không lấy đầu tiên)
                Address billingAddr;
                try {
                  billingAddr = result.addresses.firstWhere(
                    (a) => a.type == 'billing',
                  );
                } catch (_) {
                  billingAddr = result.addresses.first;
                }
                _prefillAddress(billingAddr, AddressType.billing);

                // B. Điền địa chỉ Shipping (ưu tiên loại 'shipping', nếu không lấy đầu tiên)
                Address shippingAddr;
                try {
                  shippingAddr = result.addresses.firstWhere(
                    (a) => a.type == 'shipping',
                  );
                } catch (_) {
                  shippingAddr = result.addresses.first;
                }
                _prefillAddress(shippingAddr, AddressType.shipping);
              }
            }
          }),

          _buildSelectorField('Liên hệ', _selectedContact?.fullName, () async {
            // Mở màn hình chọn Liên hệ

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
                      child: const ContactListScreen(isPickerMode: true),
                    ),
              ),
            );
            if (result != null && result is Contact) {
              setState(() {
                _selectedContact = result;
                _selectedBuyer =
                    result; // Thường người liên hệ cũng là người mua

                // Tự động điền người nhận hàng nếu chưa có
                if (_shippingReceiverController.text.isEmpty) {
                  _shippingReceiverController.text = result.fullName;
                }

                // Tự động điền số điện thoại nếu chưa có
                if (_shippingPhoneController.text.isEmpty) {
                  _shippingPhoneController.text =
                      result.phoneMobile ?? result.phoneWork ?? '';
                }
              });

              // ✅ BỔ SUNG: Logic điền địa chỉ từ Contact (QUAN TRỌNG)
              if (result.addresses != null && result.addresses.isNotEmpty) {
                // Lấy địa chỉ đầu tiên của liên hệ
                final contactAddress = result.addresses.first;

                // Điền vào Billing (hoặc Shipping tùy nghiệp vụ của bạn)
                // Ở đây mình điền vào Billing giống như hàm _prefillFromContact
                _prefillAddress(contactAddress, AddressType.billing);

                // Nếu muốn điền cả Shipping luôn thì thêm dòng này:
                _prefillAddress(contactAddress, AddressType.shipping);
              }
            }
          }),

          // 2. THÔNG TIN CHI TIẾT (Tách ra từ ảnh 2)
          _buildSelectorField(
            'Cơ hội bán hàng',
            _selectedOpp?.opportunityName,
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
                        child: const OpportunityListScreen(isPickerMode: true),
                      ),
                ),
              );
              if (result != null && result is Opportunity) {
                setState(() => _selectedOpp = result);
              }
            },
          ),

          _buildTextField(
            label: 'Giá trị đơn hàng',
            controller: _orderAmountController,
            isRequired: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
              CurrencyInputFormatter(),
            ],
          ),

          if (_isExpanded)
            _buildTextField(
              label: 'Giá trị thanh lý',
              controller: _liquidationAmountController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
                CurrencyInputFormatter(),
              ],
            ),

          _buildTextField(
            label: 'Diễn giải',
            controller: _salesExplanationControler,
          ),

          _buildSingleSelectionField(
            label: 'Loại đơn hàng',
            value: _selectedOrderType,
            options: _orderTypes,
            displayItem: (i) => i,
            onChange: (value) {
              setState(() => _selectedOrderType = value);
            },
          ),

          if (_isExpanded)
            _buildTextField(
              label: 'Số ngày được nợ',
              controller: _debtDaysController,
              keyboardType: TextInputType.number,
            ),

          if (_isExpanded)
            _buildDateField(
              label: 'Hạn giao hàng',
              value: _deliveryDate,
              onChanged: (d) => setState(() => _deliveryDate = d),
            ),

          _buildDateField(
            label: 'Hạn thanh toán',
            value: _paymentDueDate,
            isRequired: true,
            onChanged: (d) => setState(() => _paymentDueDate = d!),
          ),

          // 3. TÌNH TRẠNG THỰC HIỆN
          _buildSectionHeader('TÌNH TRẠNG THỰC HIỆN ĐƠN HÀNG'),
          _buildSingleSelectionField(
            label: 'Tình trạng',
            value: _selectedStatus,
            options: _statuses,
            displayItem: (i) => i,
            onChange: (value) {
              setState(() => _selectedStatus = value);
            },
            isRequired: true,
          ),

          _buildSingleSelectionField(
            label: 'Tình trạng ghi doanh số',
            value: _selectedSalesStatus,
            options: _salesStatuses,
            displayItem: (i) => i,
            onChange: (value) {
              setState(() => _selectedSalesStatus = value);
            },
          ),

          if (_isExpanded)
            _buildDateField(
              label: 'Ngày ghi sổ',
              value: _postingDateController,
              onChanged: (value) {
                setState(() {
                  _postingDateController = value!;
                });
              },
            ),
          _buildSingleSelectionField(
            label: 'Tình trạng giao hàng',
            value: _selectedDeliveryStatus,
            options: _deliveryStatuses,
            displayItem: (i) => i,
            onChange: (value) {
              setState(() => _selectedDeliveryStatus = value);
            },
          ),
          _buildSingleSelectionField(
            label: 'Tình trạng thanh toán',
            value: _selectedPaymentStatus,
            options: _paymentStatuses,
            displayItem: (i) => i,
            onChange: (value) {
              setState(() => _selectedPaymentStatus = value);
            },
          ),
          _buildSwitchField(
            'Đã xuất hóa đơn',
            _isInvoiced,
            (v) => setState(() => _isInvoiced = v),
          ),
          if (_isExpanded) ...[
            _buildTextField(
              label: 'Thực thu',
              controller: _netRevenueController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
                CurrencyInputFormatter(),
              ],
            ),
            _buildTextField(
              label: 'Dự kiến chi',
              controller: _projectedExpensesController,
              keyboardType: TextInputType.number,
            ),
            _buildDateField(
              label: 'Hạn sản xuất',
              value: _expirationDateController,
              onChanged: (value) {
                setState(() {
                  _expirationDateController = value;
                });
              },
            ),
          ],
          if (_isExpanded) ...[_buildExpandedFormFields()],
          // 6. THÔNG TIN MÔ TẢ
          if (_isExpanded) ...[
            _buildSectionHeader('THÔNG TIN MÔ TẢ'),
            _buildTextField(
              label: 'Mô tả',
              controller: _descriptionController,
              maxLines: 3,
            ),
          ],

          // 7. THÔNG TIN HỆ THỐNG
          if (_isExpanded) ...[
            _buildSectionHeader('THÔNG TIN HỆ THỐNG'),
            _buildSelectorField('Người thực hiện', _selectedAssignee?.name, () {
              _showAssigneePicker();
            }),
            _buildSelectorField('Đơn vị', 'Company Ex', () {}),

            _buildSwitchField(
              'Dùng chung',
              _isShared,
              (v) => setState(() => _isShared = v),
            ),
            _buildSwitchField(
              'Đồng bộ đơn giá sau CK',
              _syncPrice,
              (v) => setState(() => _syncPrice = v),
            ),
            _buildSelectorField('Đối tác/CTV giới thiệu', null, () {}),
          ],
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  // --- CÁC WIDGET HELPER ---

  Widget _buildExpandedFormFields() {
    return Column(
      children: [
        _AddressSection(
          title: 'THÔNG TIN HÓA ĐƠN',
          type: AddressType.billing,
          initialCustomer: _selectedBillingCustomer,
          onCustomerChanged: (customer) {
            setState(() => _selectedBillingCustomer = customer);
            if (customer?.addresses != null && customer!.addresses.isNotEmpty) {
              _prefillAddress(customer.addresses.first, AddressType.billing);
            }
          },
          initialContact: _selectedBuyer,
          onBuyerChanged: (buyer) {
            setState(() => _selectedBuyer = buyer);
          },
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
          shippingReceiverController: _shippingReceiverController,
          shippingPhoneController: _shippingPhoneController,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF5F5F5),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      child: Text(
        title,
        style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSectionHeaderWithActions(String title) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF5F5F5),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: [
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('Sao chép'),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.local_shipping_outlined, size: 16),
                label: const Text('Thay đổi'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    bool isRequired = false,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    int maxLines = 1,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        maxLines: maxLines,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          labelText: label + (isRequired ? ' *' : ''),
          labelStyle: TextStyle(
            color: isRequired ? Colors.red : Colors.grey[600],
          ),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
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

          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 12.0,
              vertical: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    value != null && value.isNotEmpty
                        ? value
                        : (isRequired ? '$label *' : label),
                    style: TextStyle(
                      fontSize: 16,
                      color: value != null ? Colors.black : Colors.grey[600],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime?> onChanged,
    bool isRequired = false,
  }) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) onChanged(picked);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    text: label,
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    children: [
                      if (isRequired)
                        const TextSpan(
                          text: ' *',
                          style: TextStyle(color: Colors.red),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value != null ? DateFormat('dd/MM/yyyy').format(value) : '',
                  style: const TextStyle(fontSize: 16, color: Colors.black),
                ),
              ],
            ),
            const Icon(
              Icons.calendar_today_outlined,
              size: 20,
              color: Colors.blue,
            ),
          ],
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
    bool isRequired = false,
  }) {
    return InkWell(
      onTap: () async {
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
                    selectedValue: value,
                    displayItem: displayItem,
                  ),
                ),
              ),
        );
        if (result != null) {
          onChange(result);
        }
      },

      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0),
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
            contentPadding: const EdgeInsets.only(top: 10, bottom: 10),
          ),

          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  value != null
                      ? displayItem(value)
                      : (isRequired ? '$label *' : label),
                  style: TextStyle(
                    fontSize: 16,
                    color: value != null ? Colors.black : Colors.grey[600],
                  ),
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

class _AddressSection extends StatefulWidget {
  final String title;
  final AddressType type;
  final Country? initialCountry;
  final Province? initialProvince;
  final Ward? initialWard;
  final Customer? initialCustomer;
  final Contact? initialContact;
  final ValueChanged<Country?> onCountryChanged;
  final ValueChanged<Province?> onProvinceChanged;
  final ValueChanged<Ward?> onWardChanged;
  final TextEditingController streetController;
  final TextEditingController fullAddress;
  final VoidCallback? onCopyPressed;
  final TextEditingController? shippingReceiverController;
  final TextEditingController? shippingPhoneController;
  final ValueChanged<Customer?>? onCustomerChanged;
  final ValueChanged<Contact?>? onBuyerChanged; // ✅ Thêm callback này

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
    this.initialCustomer,
    this.initialContact,
    this.shippingPhoneController,
    this.shippingReceiverController,
    this.onCustomerChanged,
    this.onBuyerChanged,
  });

  @override
  State<_AddressSection> createState() => _AddressSectionState();
}

class _AddressSectionState extends State<_AddressSection> {
  Country? _selectedCountry;

  Province? _selectedProvince;

  Ward? _selectedWard;

  Customer? _selectedCustomer;

  Contact? _selectedBuyer;

  @override
  void initState() {
    super.initState();

    // ✅ Khởi tạo từ initial values

    _selectedCountry = widget.initialCountry;

    _selectedProvince = widget.initialProvince;

    _selectedWard = widget.initialWard;

    _selectedCustomer = widget.initialCustomer;

    _selectedBuyer = widget.initialContact;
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
    if (widget.initialCustomer != oldWidget.initialCustomer) {
      _selectedCustomer = widget.initialCustomer;
    }

    if (widget.initialContact != oldWidget.initialContact) {
      _selectedBuyer = widget.initialContact;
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
                  if (widget.type == AddressType.billing) ...[
                    _buildSelectorField(
                      'Khách hàng (Hóa đơn)',

                      _selectedCustomer?.name,

                      () async {
                        final result = await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (_) => BlocProvider.value(
                                  value: BlocProvider.of<CustomerBloc>(context),

                                  child: const CustomerListScreen(
                                    isPickerMode: true,
                                  ),
                                ),
                          ),
                        );

                        if (result != null && result is Customer) {
                          setState(() => _selectedCustomer = result);
                          if (widget.onCustomerChanged != null) {
                            widget.onCustomerChanged!(
                              result,
                            ); // ✅ Cập nhật lên parent
                          }
                        }
                      },
                    ),

                    _buildSelectorField(
                      'Người mua hàng',
                      _selectedBuyer?.fullName,
                      () async {
                        final result = await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (_) => MultiBlocProvider(
                                  providers: [
                                    BlocProvider.value(
                                      value: BlocProvider.of<ContactBloc>(
                                        context,
                                      ),
                                    ),

                                    BlocProvider.value(
                                      value: BlocProvider.of<CustomerBloc>(
                                        context,
                                      ),
                                    ),

                                    BlocProvider.value(
                                      value: BlocProvider.of<LocationBloc>(
                                        context,
                                      ),
                                    ),

                                    BlocProvider.value(
                                      value: BlocProvider.of<AuthBloc>(context),
                                    ),
                                  ],

                                  child: const ContactListScreen(
                                    isPickerMode: true,
                                  ),
                                ),
                          ),
                        );

                        if (result != null && result is Contact) {
                          setState(() => _selectedBuyer = result);

                          if (widget.onBuyerChanged != null) {
                            widget.onBuyerChanged!(result);
                          }
                        }
                      },
                    ),
                  ],

                  if (widget.type == AddressType.shipping) ...[
                    _buildTextField(
                      label: 'Người nhận hàng',

                      controller: widget.shippingReceiverController!,
                    ),

                    _buildTextField(
                      label: 'Điện thoại',

                      controller: widget.shippingPhoneController!,

                      keyboardType: TextInputType.phone,
                    ),
                  ],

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

  Widget _buildSelectorField(
    String label,
    String? value,
    VoidCallback onTap, {
    bool isRequired = false,
  }) {
    return InkWell(
      onTap: onTap,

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
                value != null && value.isNotEmpty
                    ? value
                    : (isRequired ? '$label *' : label),
                style: TextStyle(
                  fontSize: 16,
                  color: value != null ? Colors.black : Colors.grey[600],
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
