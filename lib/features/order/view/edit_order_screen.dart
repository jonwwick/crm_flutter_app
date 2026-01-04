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
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/opportunity/view/opportunity_list_screen.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_event.dart';
import 'package:crm_flutter_app/features/order/bloc/order_state.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:crm_flutter_app/features/order/view/add_order_screen.dart';
import 'package:crm_flutter_app/features/order/view/edit_order_product_screen.dart';
import 'package:crm_flutter_app/features/order/view/order_discount_screen.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:crm_flutter_app/features/product/view/stock_lookup_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_event.dart';
import 'package:crm_flutter_app/location/bloc/location_state.dart';
import 'package:crm_flutter_app/location/models/address_model.dart';
import 'package:crm_flutter_app/location/models/country_model.dart';
import 'package:crm_flutter_app/location/models/province_model.dart';
import 'package:crm_flutter_app/location/models/ward_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class EditOrderScreen extends StatefulWidget {
  final Order order;
  const EditOrderScreen({super.key, required this.order});

  @override
  State<EditOrderScreen> createState() => _EditOrderScreenState();
}

class _EditOrderScreenState extends State<EditOrderScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Dùng list Products từ Model thay vì OrderItem local, vì ta sẽ thao tác Live
  List<Product> _products = [];
  late Order currentOrder;
  bool _isExpanded = false;

  // Controllers
  final _orderNumberController = TextEditingController();
  final _orderAmountController = TextEditingController();
  final _liquidationAmountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _debtDaysController = TextEditingController();
  final _shippingReceiverController = TextEditingController();
  final _shippingPhoneController = TextEditingController();
  final _billingStreetController = TextEditingController();
  final _shippingStreetController = TextEditingController();
  final _fullAdressShippingController = TextEditingController();
  final _fullAdressBillingController = TextEditingController();
  final _netRevenueController = TextEditingController();
  final _projectedExpensesController = TextEditingController();
  final _salesExplanationControler = TextEditingController();

  // Selection State
  late DateTime _orderDate;
  late DateTime _paymentDueDate;
  DateTime? _deliveryDate;
  DateTime? _expirationDateController;
  DateTime? _postingDateController;

  Customer? _selectedCustomer;
  Contact? _selectedContact;
  Contact? _selectedBuyer;
  Opportunity? _selectedOpp;
  Customer? _selectedBillingCustomer;
  UserModel? _selectedAssignee;

  // Financials
  double _orderDiscount = 0;
  double _orderDiscountRate = 0;
  String _orderTaxRate = '0%';
  double _orderTaxAmount = 0;

  String? _selectedOrderType;
  String? _selectedStatus;
  String? _selectedSalesStatus;
  String? _selectedDeliveryStatus;
  String? _selectedPaymentStatus;

  bool _isInvoiced = false;
  bool _isShared = false;
  bool _syncPrice = false;

  // Addresses
  Country? _selectedBillingCountry;
  Province? _selectedBillingProvince;
  Ward? _selectedBillingWard;

  Country? _selectedShippingCountry;
  Province? _selectedShippingProvince;
  Ward? _selectedShippingWard;

  String? _initialBillingCountryName;
  String? _initialBillingProvinceName;
  String? _initialBillingWardName;
  String? _initialShippingCountryName;
  String? _initialShippingProvinceName;
  String? _initialShippingWardName;

  // ✅ Cờ để kiểm tra đã prefill xong chưa
  bool _hasPrefilledObjects = false;
  bool _didFetchInitialBillingProvinces = false;
  bool _didFetchInitialBillingWards = false;
  bool _didFetchInitialShippingProvinces = false;
  bool _didFetchInitialShippingWards = false;

  // Static Lists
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
    'Giao thành công',
  ];
  final List<String> _paymentStatuses = [
    'Chưa thanh toán',
    'Thanh toán một phần',
    'Đã thanh toán',
  ];

  final _currencyFormatter = NumberFormat.decimalPattern('vi_VN');

  @override
  void initState() {
    super.initState();
    context.read<LocationBloc>().add(FetchCountries());
    _tabController = TabController(length: 2, vsync: this);
    currentOrder = widget.order;
    _prefillForm(); // <-- Điền dữ liệu

    _billingStreetController.addListener(
      () => _updateFullAddress(AddressType.billing),
    );
    _shippingStreetController.addListener(
      () => _updateFullAddress(AddressType.shipping),
    );
    _netRevenueController.addListener(_formatNetRevenue);
    _projectedExpensesController.addListener(_formatProjectedExpenses);
  }

  void _prefillForm() {
    final o = widget.order;

    // ✅ 1. THÔNG TIN Cơ BẢN
    _orderNumberController.text = o.orderNumber ?? '';
    _orderDate = o.orderDate ?? DateTime.now();
    _selectedCustomer = o.customer;
    _selectedBillingCustomer = o.customerBilling ?? o.customer;
    _selectedContact = o.contact;
    _selectedBuyer = o.buyer;
    _selectedOpp = o.opportunity;

    // ✅ 2. TÀI CHÍNH
    final formatter = NumberFormat('#,##0', 'vi_VN');
    _orderAmountController.text =
        o.totalAmount != null ? formatter.format(o.totalAmount) : '';
    _liquidationAmountController.text =
        o.liquidationAmount != null
            ? formatter.format(o.liquidationAmount)
            : '';

    _descriptionController.text = o.description ?? '';
    _salesExplanationControler.text = o.salesExplanation ?? '';

    _orderDiscount = o.orderDiscount ?? 0;
    _orderDiscountRate = o.orderDiscountRate ?? 0;
    _orderTaxRate = o.orderTaxRate ?? '0%';
    _orderTaxAmount = o.orderTax ?? 0;

    // ✅ 3. LOẠI VÀ TRẠNG THÁI
    _selectedOrderType = o.orderType;
    _selectedStatus = o.status;
    _selectedSalesStatus = o.salesStatus;
    _selectedDeliveryStatus = o.deliveryStatus;
    _selectedPaymentStatus = o.paymentStatus;

    // ✅ 4. THỜI GIAN
    _paymentDueDate = o.paymentDueDate ?? DateTime.now();
    _deliveryDate = o.deliveryDate;
    _postingDateController = o.postingDate;
    _expirationDateController = o.expirationDate;
    _debtDaysController.text = o.debtDuration?.toString() ?? '0';

    // ✅ 5. TÀI CHÍNH BỔ SUNG
    _netRevenueController.text = o.netRevenue ?? '';
    _projectedExpensesController.text = o.projectedExpenses ?? '';

    // ✅ 6. CÁC CỜ (FLAGS)
    _isInvoiced = o.isInvoiced ?? false;
    _isShared = o.isShared ?? false;
    _syncPrice = o.syncPriceAfterDiscount ?? false;

    // ✅ 7. THÔNG TIN GIAO HÀNG
    _shippingReceiverController.text = o.shippingReceiver ?? '';
    _shippingPhoneController.text = o.shippingPhone ?? '';

    // ✅ 8. ĐỊA CHỈ HÓA ĐƠN (BILLING)
    Address? billingAddr;
    try {
      billingAddr = o.addresses.firstWhere((a) => a.type == 'billing');
    } catch (e) {
      billingAddr = null;
    }

    if (billingAddr != null) {
      _billingStreetController.text = billingAddr.street ?? '';
      _fullAdressBillingController.text = billingAddr.fullAddress ?? '';

      // ✅ Lưu tên để prefill sau khi load xong LocationBloc
      _initialBillingCountryName = billingAddr.country;
      _initialBillingProvinceName = billingAddr.province;
      _initialBillingWardName = billingAddr.ward;
    }

    // ✅ 9. ĐỊA CHỈ GIAO HÀNG (SHIPPING)
    Address? shippingAddr;
    try {
      shippingAddr = o.addresses.firstWhere((a) => a.type == 'shipping');
    } catch (e) {
      shippingAddr = null;
    }

    if (shippingAddr != null) {
      _shippingStreetController.text = shippingAddr.street ?? '';
      _fullAdressShippingController.text = shippingAddr.fullAddress ?? '';

      // ✅ Lưu tên để prefill sau khi load xong LocationBloc
      _initialShippingCountryName = shippingAddr.country;
      _initialShippingProvinceName = shippingAddr.province;
      _initialShippingWardName = shippingAddr.ward;
    }
    if (o.assignee != null) {
      _selectedAssignee = o.assignee;
    }

    // ✅ 10. DANH SÁCH SẢN PHẨM
    _products = List.from(o.products);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _netRevenueController.removeListener(_formatNetRevenue);
    _projectedExpensesController.removeListener(_formatProjectedExpenses);
    // Dispose all controllers...
    _orderNumberController.dispose();
    _orderAmountController.dispose();
    _fullAdressBillingController.dispose();
    _fullAdressShippingController.dispose();
    // ... (Dispose các controller khác)
    super.dispose();
  }

  void _formatNetRevenue() {
    final text = _netRevenueController.text
        .replaceAll('.', '')
        .replaceAll(',', '');
    if (text.isEmpty) return;

    final value = double.tryParse(text);
    if (value == null) return;

    final formatter = NumberFormat('#,##0', 'vi_VN');
    final formatted = formatter.format(value);

    if (formatted != _netRevenueController.text) {
      _netRevenueController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  void _formatProjectedExpenses() {
    final text = _projectedExpensesController.text
        .replaceAll('.', '')
        .replaceAll(',', '');
    if (text.isEmpty) return;

    final value = double.tryParse(text);
    if (value == null) return;

    final formatter = NumberFormat('#,##0', 'vi_VN');
    final formatted = formatter.format(value);

    if (formatted != _projectedExpensesController.text) {
      _projectedExpensesController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  // Copy logic update address từ AddOrderScreen
  void _updateFullAddress(AddressType type) {
    List<String?> parts = [];
    if (type == AddressType.billing) {
      parts = [
        _billingStreetController.text,
        _selectedBillingWard?.name,
        _selectedBillingProvince?.name,
        _selectedBillingCountry?.commonName,
      ];
      _fullAdressBillingController.text = parts
          .where((p) => p != null && p.isNotEmpty)
          .join(', ');
    } else {
      parts = [
        _shippingStreetController.text,
        _selectedShippingWard?.name,
        _selectedShippingProvince?.name,
        _selectedShippingCountry?.commonName,
      ];
      _fullAdressShippingController.text = parts
          .where((p) => p != null && p.isNotEmpty)
          .join(', ');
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

  // --- LOGIC LƯU (UPDATE) ---
  void _onSave() {
    if (_selectedStatus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn Tình trạng'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ 2. Tính toán các giá trị tài chính
    final subTotal = _calculateSubTotal();
    final orderDiscount = _calculateOrderDiscount();
    final orderTax = _calculateOrderTax();
    final totalAmount = _calculateTotalAmount();

    // ✅ 3. Chuẩn bị dữ liệu đầy đủ
    final orderData = {
      // === THÔNG TIN CƠ BẢN ===
      'orderNumber': _orderNumberController.text,
      'orderDate': _orderDate.toIso8601String(),

      // === KHÓA NGOẠI ===
      'customerId': _selectedCustomer?.id,
      'customerBillingId': _selectedBillingCustomer?.id,
      'contactId': _selectedContact?.id,
      'buyerId': _selectedBuyer?.id,
      'opportunityId': _selectedOpp?.id,
      // userId và assigneeId thường không cho phép sửa từ client

      // === TÀI CHÍNH ===
      'subTotal': subTotal, // ✅ Thiếu trong code cũ
      'totalAmount': totalAmount,
      'liquidationAmount':
          double.tryParse(
            _liquidationAmountController.text
                .replaceAll('.', '')
                .replaceAll(',', ''),
          ) ??
          0,
      'orderDiscount': orderDiscount,
      'orderDiscountRate': _orderDiscountRate,
      'orderTax': orderTax,
      'orderTaxRate': _orderTaxRate,
      'salesExplanation': _salesExplanationControler.text,

      // === THÔNG TIN BỔ SUNG ===
      'description': _descriptionController.text,
      'orderType': _selectedOrderType,
      'debtDuration': int.tryParse(_debtDaysController.text) ?? 0,

      // === CÁC MỐC THỜI GIAN ===
      'paymentDueDate': _paymentDueDate.toIso8601String(),
      'deliveryDate': _deliveryDate?.toIso8601String(),
      'postingDate': _postingDateController?.toIso8601String(),
      'expirationDate': _expirationDateController?.toIso8601String(),

      // === TRẠNG THÁI ===
      'status': _selectedStatus,
      'salesStatus': _selectedSalesStatus,
      'deliveryStatus': _selectedDeliveryStatus,
      'paymentStatus': _selectedPaymentStatus,

      // === TÀI CHÍNH BỔ SUNG ===
      'netRevenue': _netRevenueController.text
          .replaceAll('.', '')
          .replaceAll(',', ''),
      'projectedExpenses': _projectedExpensesController.text
          .replaceAll('.', '')
          .replaceAll(',', ''),

      // === CÁC CỜ ===
      'isInvoiced': _isInvoiced,
      'isShared': _isShared,
      'syncPriceAfterDiscount': _syncPrice,
      'assigneeId': _selectedAssignee?.id,

      // === THÔNG TIN GIAO HÀNG ===
      'shippingReceiver': _shippingReceiverController.text,
      'shippingPhone': _shippingPhoneController.text,

      // === ĐỊA CHỈ (Polymorphic) ===
      'billingAddress':
          _selectedBillingCountry != null
              ? {
                'country': _selectedBillingCountry!.commonName,
                'province': _selectedBillingProvince?.name,
                'ward': _selectedBillingWard?.name,
                'street': _billingStreetController.text,
                'full_address': _fullAdressBillingController.text,
              }
              : null,

      'shippingAddress':
          _selectedShippingCountry != null
              ? {
                'country': _selectedShippingCountry!.commonName,
                'province': _selectedShippingProvince?.name,
                'ward': _selectedShippingWard?.name,
                'street': _shippingStreetController.text,
                'full_address': _fullAdressShippingController.text,
              }
              : null,
    };

    // ✅ 4. Gửi event cập nhật
    context.read<OrderBloc>().add(UpdateOrder(widget.order.id, orderData));
  }

  double _calculateTaxAmount() {
    double subtotal = _calculateSubTotal() - _orderDiscount;
    double taxPercent = 0;
    if (_orderTaxRate.contains('%')) {
      taxPercent = double.tryParse(_orderTaxRate.replaceAll('%', '')) ?? 0;
    }
    return subtotal * (taxPercent / 100);
  }

  double _calculateSubTotal() {
    double total = 0;
    for (var p in _products) {
      final qty = p.quantity ?? 0;
      final price = p.unitPrice ?? 0;
      total += qty * price; // ✅ Thành tiền = số lượng × đơn giá
    }
    return total;
  }

  // ✅ 2. Tính tổng chiết khấu sản phẩm
  double _calculateTotalProductDiscount() {
    return _products.fold(0.0, (sum, item) => sum + (item.discount ?? 0));
  }

  // ✅ 3. Tính tổng thuế sản phẩm
  double _calculateTotalProductTax() {
    return _products.fold(0.0, (sum, item) => sum + (item.taxAmount ?? 0));
  }

  // ✅ 4. Tính chiết khấu đơn hàng (dựa trên subtotal)
  double _calculateOrderDiscount() {
    final subTotal = _calculateSubTotal();
    return (subTotal * _orderDiscountRate) / 100;
  }

  // ✅ 5. Parse tax rate từ String sang double
  double _parseTaxRate(String? taxRateStr) {
    if (taxRateStr == null || taxRateStr.isEmpty) return 0;
    final cleaned = taxRateStr.replaceAll('%', '').trim();
    return double.tryParse(cleaned) ?? 0;
  }

  // ✅ 6. Tính thuế đơn hàng (dựa trên chiết khấu đơn hàng)
  double _calculateOrderTax() {
    final orderDiscount = _calculateOrderDiscount();
    final orderTaxRate = _parseTaxRate(_orderTaxRate);
    return (orderDiscount * orderTaxRate) / 100;
  }

  // ✅ 7. Tính tổng tiền cuối cùng theo công thức ĐÚNG
  double _calculateTotalAmount() {
    final subTotal = _calculateSubTotal();
    final totalProductDiscount = _calculateTotalProductDiscount();
    final orderDiscount = _calculateOrderDiscount();
    final totalProductTax = _calculateTotalProductTax();
    final orderTax = _calculateOrderTax();

    // ✅ Công thức đúng:
    // Tổng = (Tổng hàng hóa - Chiết khấu sản phẩm - Chiết khấu đơn hàng) + (Thuế sản phẩm - Thuế đơn hàng)
    final totalAmount =
        (subTotal - totalProductDiscount - orderDiscount) +
        (totalProductTax - orderTax);

    // ✅ Cập nhật giá trị _orderTaxAmount để sử dụng ở nơi khác
    _orderTaxAmount = orderTax;

    return totalAmount;
  }

  void _updateOrderAmounts() {
    final formatter = NumberFormat.decimalPattern('vi_VN');
    final totalAmount = _calculateTotalAmount();

    setState(() {
      _orderAmountController.text = formatter.format(totalAmount);
      _liquidationAmountController.text = formatter.format(totalAmount);
    });
  }

  void _updateSelectionsFromState(LocationState locationState) {
    if (_hasPrefilledObjects) return;
    if (locationState.status != LocationStatus.loaded) return;

    bool needsSetState = false;
    final countries = locationState.countries;

    // ✅ XỬ LÝ BILLING ADDRESS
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

    // ✅ XỬ LÝ SHIPPING ADDRESS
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
        print('Không tìm thấy shipping country: $_initialShippingCountryName');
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

    // ✅ Kiểm tra xem đã prefill xong chưa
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
        BlocListener<OrderBloc, OrderState>(
          listener: (context, state) {
            if (state is OrderUpdateLoading) {
              // ✅ Chỉ hiện loading cho thao tác sửa chính (Save), không phải add product
              if (!state.isProductUpdate) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder:
                      (_) => const Center(child: CircularProgressIndicator()),
                );
              }
            } else if (state is OrderUpdateSuccess) {
              // ✅ Phân biệt giữa Save toàn bộ vs Add/Edit Product
              if (state.isProductUpdate) {
                // Thao tác với product thành công -> Chỉ dismiss dialog nếu có

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cập nhật hàng hóa thành công!'),
                    backgroundColor: Colors.green,
                  ),
                );

                // ❌ KHÔNG pop màn hình Edit ở đây
              } else {
                // Save toàn bộ đơn hàng -> Đóng màn hình Edit
                Navigator.of(context).pop(); // Đóng loading dialog
                Navigator.of(context).pop(true); // Đóng màn hình Edit

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cập nhật đơn hàng thành công!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            } else if (state is OrderDetailSuccess) {
              // ✅ Cập nhật UI sau khi reload từ API
              setState(() {
                _products = state.order.products;
                currentOrder = state.order;
              });
            } else if (state is OrderFailure) {
              if (Navigator.canPop(context)) {
                Navigator.of(context).pop(); // Đóng dialog loading
              }

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Lỗi: ${state.error}'),
                  backgroundColor: Colors.red,
                ),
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
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            'Sửa đơn hàng',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Hủy',
              style: TextStyle(color: Colors.black, fontSize: 16),
            ),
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
              TextButton(
                onPressed: () => setState(() => _isExpanded = !_isExpanded),
                child: Text(
                  _isExpanded
                      ? 'Hiển thị thông tin rút gọn'
                      : 'Hiển thị đầy đủ thông tin trống',
                  style: const TextStyle(color: Colors.blue),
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

  // --- TAB HÀNG HÓA (LIVE MODE) ---
  Widget _buildGoodsTab() {
    // ✅ 1. Tính toán từ danh sách sản phẩm hiện tại
    double subTotal = 0;
    double totalProductDiscount = 0;
    double totalProductTax = 0;
    int totalQuantity = 0;

    for (var p in _products) {
      final qty = p.quantity ?? 0;
      final price = p.unitPrice ?? 0;

      subTotal += qty * price; // Thành tiền = số lượng × đơn giá
      totalProductDiscount += p.discount ?? 0;
      totalProductTax += p.taxAmount ?? 0;
      totalQuantity += qty;
    }

    // ✅ 2. Parse tax rate
    double parseTaxRate(String? taxRateStr) {
      if (taxRateStr == null || taxRateStr.isEmpty) return 0;
      final cleaned = taxRateStr.replaceAll('%', '').trim();
      return double.tryParse(cleaned) ?? 0;
    }

    // ✅ 3. Chiết khấu và thuế đơn hàng
    final orderDiscountRate = _orderDiscountRate;
    final orderDiscount = (subTotal * orderDiscountRate) / 100;

    final orderTaxRate = parseTaxRate(_orderTaxRate);
    final orderTax = (orderDiscount * orderTaxRate) / 100;

    // ✅ 4. Tính tổng tiền đúng
    final totalAmount =
        (subTotal - totalProductDiscount - orderDiscount) +
        (totalProductTax - orderTax);

    final formatter = NumberFormat('#,##0.##', 'vi_VN');

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.blue[50],
            padding: const EdgeInsets.all(12),
            child: const Text(
              'THÔNG TIN HÀNG HÓA',
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
          ),

          // ✅ Danh sách hàng hóa
          if (_products.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: Text('Chưa có hàng hóa')),
            ),

          ..._products.map((p) => _buildProductTile(p)),

          // ✅ Nút thêm hàng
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

              // ✅ StockLookupScreen trả về List<Map<String, dynamic>>
              if (selectedProducts != null && selectedProducts is List) {
                final List<Map<String, dynamic>> productsData =
                    List<Map<String, dynamic>>.from(selectedProducts);

                if (productsData.isEmpty) return;

                // ✅ Gọi API thêm nhiều sản phẩm cùng lúc
                context.read<OrderBloc>().add(
                  AddListProductsToOrder(currentOrder.id, productsData),
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Đang thêm ${productsData.length} sản phẩm...',
                    ),
                    backgroundColor: Colors.blue,
                  ),
                );
              }
            },
          ),

          const Divider(thickness: 8, color: Color(0xFFF5F5F5)),

          // ✅ Chiết khấu đơn hàng (hiển thị đúng giá trị)
          _buildOrderDiscountField(
            label: 'Chiết khấu đơn hàng',
            discount: orderDiscount, // ✅ Tính từ subtotal
            discountRate: orderDiscountRate,
            taxRate: _orderTaxRate,
            onTap: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (_) => OrderDiscountScreen(
                        currentTaxRate: _orderTaxRate,
                        currentDiscount: orderDiscount,
                        currentDiscountRate: orderDiscountRate,
                        curruntTaxAmount: orderTax,
                        orderAmount: subTotal, // ✅ Truyền subtotal
                      ),
                ),
              );

              if (result != null) {
                final newDiscountRate = result['discountRate'] ?? 0.0;
                final newTaxRate = result['taxRate'] ?? '0%';

                // ✅ Tính lại theo công thức đúng
                final newOrderDiscount = (subTotal * newDiscountRate) / 100;
                final newOrderTaxRate = parseTaxRate(newTaxRate);
                final newOrderTax = (newOrderDiscount * newOrderTaxRate) / 100;

                final newTotalAmount =
                    (subTotal - totalProductDiscount - newOrderDiscount) +
                    (totalProductTax - newOrderTax);

                setState(() {
                  _orderDiscount = newOrderDiscount;
                  _orderDiscountRate = newDiscountRate;
                  _orderTaxRate = newTaxRate;
                  _orderTaxAmount = newOrderTax;

                  // ✅ Cập nhật currentOrder để UI hiển thị đúng
                  currentOrder = currentOrder.copyWith(
                    orderDiscount: newOrderDiscount,
                    orderDiscountRate: newDiscountRate,
                    orderTaxRate: newTaxRate,
                    orderTax: newOrderTax,
                    totalAmount: newTotalAmount,
                  );
                });

                // ✅ Gọi API cập nhật
                context.read<OrderBloc>().add(
                  UpdateOrder(currentOrder.id, {
                    'orderDiscount': newOrderDiscount,
                    'orderDiscountRate': newDiscountRate,
                    'orderTaxRate': newTaxRate,
                    'orderTax': newOrderTax,
                    'totalAmount': newTotalAmount,
                  }),
                );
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

          // ✅ Bảng tổng
          _buildSectionHeader('TỔNG'),
          _buildSummaryItem('Số lượng', '$totalQuantity'),
          _buildSummaryItem('Thành tiền', formatter.format(subTotal)),
          _buildSummaryItem(
            'Tiền chiết khấu sản phẩm',
            '-${formatter.format(totalProductDiscount)}',
          ),
          _buildSummaryItem(
            'Tiền chiết khấu đơn hàng',
            '-${formatter.format(orderDiscount)}',
          ),
          _buildSummaryItem(
            'Tiền thuế sản phẩm',
            formatter.format(totalProductTax),
          ),
          _buildSummaryItem('Tiền thuế đơn hàng', formatter.format(orderTax)),
          const Divider(thickness: 2),
          _buildSummaryItem(
            'Tổng tiền',
            formatter.format(totalAmount),
            isBold: true,
          ),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  // --- TAB CHI TIẾT ---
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
            }
          }),

          _buildSelectorField('Liên hệ', _selectedContact?.fullName, () async {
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
              setState(() => _selectedContact = result);
            }
          }),

          // 2. THÔNG TIN CHI TIẾT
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
          ),

          if (_isExpanded)
            _buildTextField(
              label: 'Giá trị thanh lý',
              controller: _liquidationAmountController,
              keyboardType: TextInputType.number,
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

          // 4. THÔNG TIN ĐỊA CHỈ (chỉ hiển thị khi expanded)
          if (_isExpanded) ...[
            _AddressSection(
              title: 'THÔNG TIN HÓA ĐƠN',
              type: AddressType.billing,
              initialCustomer: _selectedBillingCustomer,
              onCustomerChanged: (customer) {
                setState(() => _selectedBillingCustomer = customer);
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

          // 5. THÔNG TIN MÔ TẢ
          if (_isExpanded) ...[
            _buildSectionHeader('THÔNG TIN MÔ TẢ'),
            _buildTextField(
              label: 'Mô tả',
              controller: _descriptionController,
              maxLines: 3,
            ),
          ],

          // 6. THÔNG TIN HỆ THỐNG
          if (_isExpanded) ...[
            _buildSectionHeader('THÔNG TIN HỆ THỐNG'),
            _buildSelectorField(
              'Chủ sở hữu',
              currentOrder.creator?.name ?? 'N/A',
              () {},
            ),
            _buildSelectorField(
              'Người thực hiện',
              _selectedAssignee?.name,
              () => _showAssigneePicker(),
            ),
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

  Widget _buildProductTile(Product p) {
    final quantity = p.quantity ?? 0;
    final unitPrice = p.unitPrice ?? 0;
    final discount = p.discount ?? 0;
    final discountRate = p.discountRate ?? 0;
    final taxAmount = p.taxAmount ?? 0;
    final total = p.totalAmount ?? 0;
    final subtotal = quantity * unitPrice;

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: IconButton(
          icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
          onPressed: () {
            if (p.junctionId == null) return;

            showDialog(
              context: context,
              builder:
                  (ctx) => AlertDialog(
                    title: const Text('Xác nhận xóa'),
                    content: Text(
                      'Bạn có chắc muốn xóa "${p.name}" khỏi đơn hàng?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Hủy'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          context.read<OrderBloc>().add(
                            RemoveOrderProduct(currentOrder.id, p.junctionId!),
                          );
                        },
                        child: const Text(
                          'Xóa',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
            );
          },
        ),
        title: Text(
          p.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '$quantity x ${_currencyFormatter.format(unitPrice)} = ${_currencyFormatter.format(subtotal)}',
            ),
            if (discount > 0) ...[
              const SizedBox(height: 2),
              Text(
                'Tiền chiết khấu: ${_currencyFormatter.format(discount)} (${discountRate.toStringAsFixed(0)}%)',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
            if (taxAmount > 0) ...[
              const SizedBox(height: 2),
              Text(
                'Tiền thuế: ${_currencyFormatter.format(taxAmount)}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _currencyFormatter.format(total),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
        onTap: () async {
          final orderItem = OrderItem(
            product: p,
            quantity: quantity,
            unitPrice: unitPrice,
            discount: discount,
            discountRate: discountRate,
            taxRate: p.taxRate ?? '0%',
            taxAmount: taxAmount,
            totalAmount: total,
          );

          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (_) => EditOrderProductScreen(
                    orderItem: orderItem,
                    index: _products.indexOf(p),
                    orderId: currentOrder.id,
                  ),
            ),
          );

          if (result == true && mounted) {
            context.read<OrderBloc>().add(FetchOrderDetail(currentOrder.id));
          }
        },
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
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),

      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        maxLines: maxLines,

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
