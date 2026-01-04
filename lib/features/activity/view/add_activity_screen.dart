import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/auth/model/user_model.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_event.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_state.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/features/contact/views/list_contact_sreen.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/view/list_customer_sceen.dart';
import 'package:crm_flutter_app/features/lead/model/lead_model.dart';
import 'package:crm_flutter_app/features/lead/view/lead_list_screen.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/opportunity/view/opportunity_list_screen.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

// (Import các BLoC khác mà bạn cần cung cấp)
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';

class AddActivityScreen extends StatefulWidget {
  final String? activityType; // 'task', 'call', 'meeting'
  final Customer? customer;
  final Lead? lead;
  final Contact? contact;
  final Opportunity? opportunity;
  final Order? order;
  final bool showCustomerAndOpportunity;

  const AddActivityScreen({
    super.key,
    required this.activityType,
    this.customer,
    this.lead,
    this.opportunity,
    this.contact,
    this.showCustomerAndOpportunity = false,
    this.order,
  });

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Dữ liệu từ các bộ chọn (picker)
  Customer? _selectedCustomer;
  Lead? _selectedLead;
  Opportunity? _selectedOpportunity;
  UserModel? _selectedAssignee; // Người thực hiện
  Contact? _selectedContact; // Người liên quan
  Order? _selectedOrder;
  DateTime? _endDate;
  String? _selectedPriority;
  String? _selectedStatus;
  String? _selectedTaskType;
  final _phoneController = TextEditingController(); // Cho Cuộc gọi
  final _locationController = TextEditingController(); // Cho Lịch hẹn
  Duration _duration = Duration.zero;
  DateTime? _startDate; // Thay thế _endDate cho Call/Meeting

  bool _isAllDay = false; // Cho Lịch hẹn
  String? _callResult; // Cho Cuộc gọi
  String? _callType = 'Gọi đi'; // Gọi đi / Gọi đến

  // List kết quả cuộc gọi
  final List<String> _callResults = [
    'Thành công',
    'Không nghe máy',
    'Bận',
    'Sai số',
  ];
  final List<String> _callTypes = ['Gọi đi', 'Gọi đến'];

  bool _isExpanded = false;

  // Dữ liệu tĩnh cho các dropdown
  final List<String> _priorities = ['Không xác định', 'Thấp', 'Vừa', 'Cao'];
  final List<String> _statuses = [
    'Chưa bắt đầu',
    'Đang thực hiện',
    'Hoàn thành',
    'Hoãn',
  ];
  final List<String> _taskTypes = ['Gọi điện', 'Gửi Email', 'Họp', 'Khác'];

  @override
  void initState() {
    super.initState();
    // Gán giá trị mặc định
    _selectedPriority = 'Không xác định';
    _selectedStatus = 'Chưa bắt đầu';
    _startDate = DateTime.now();
    _endDate = DateTime.now().add(
      const Duration(hours: 1),
    ); // Mặc định 1 giờ sau
    _duration = _endDate!.difference(_startDate!);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthSuccess && authState.user != null) {
        setState(() {
          _selectedAssignee = authState.user;
        });
      }
    });

    if (widget.customer != null) {
      _selectedCustomer = widget.customer;
    }
    if (widget.contact != null) {
      _selectedContact = widget.contact;
    }
    if (widget.lead != null) {
      _selectedLead = widget.lead;
    }
    if (widget.opportunity != null) {
      _selectedOpportunity = widget.opportunity;
      // Tự động điền khách hàng từ Cơ hội bán hàng
      if (widget.opportunity!.customer != null) {
        _selectedCustomer = widget.opportunity!.customer;
      }
    }
    if (widget.order != null) {
      _selectedOrder = widget.order;
    }
    if (widget.contact?.phoneMobile != null) {
      _phoneController.text = widget.contact!.phoneMobile!;
    } else if (widget.customer?.phone != null) {
      _phoneController.text = widget.customer!.phone!;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _recalculateDuration() {
    if (_startDate != null && _endDate != null) {
      setState(() {
        _duration = _endDate!.difference(_startDate!);
        // Nếu duration âm (ngày kết thúc < bắt đầu), reset về 0
        if (_duration.isNegative) _duration = Duration.zero;
      });
    }
  }

  void _recalculateEndDateFromDuration(Duration newDuration) {
    if (_startDate != null) {
      setState(() {
        _duration = newDuration;
        _endDate = _startDate!.add(newDuration);
      });
    }
  }

  String _getScreenTitle() {
    switch (widget.activityType) {
      case 'task':
        return 'Thêm Nhiệm vụ';
      case 'call':
        return 'Thêm Cuộc gọi';
      case 'meeting':
        return 'Thêm Lịch hẹn';
      default:
        return 'Thêm Hoạt động';
    }
  }

  void _onSave() {
    // 1. Validation
    if (_titleController.text.trim().isEmpty) {
      _showError('Vui lòng nhập Tiêu đề');
      return;
    }
    if (_selectedPriority == null) {
      _showError('Vui lòng chọn Mức độ ưu tiên');
      return;
    }
    if (_selectedStatus == null) {
      _showError('Vui lòng chọn Trạng thái');
      return;
    }

    // 2. Thu thập dữ liệu
    // Lưu ý: Backend của bạn phải được cập nhật để nhận các ID này
    final activityData = {
      'type': widget.activityType,
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'status': _selectedStatus,
      'assigneeId': _selectedAssignee?.id, // Người thực hiện
      'customerId': _selectedCustomer?.id,
      'leadId': _selectedLead?.id,
      'contactId': _selectedContact?.id,
      'opportunityId': _selectedOpportunity?.id,
      'orderId': _selectedOrder?.id, // ✅ Thêm orderId
    };
    if (widget.activityType == 'task') {
      activityData['deadline'] =
          _endDate?.toIso8601String(); // Task chỉ cần deadline
      activityData['priority'] = _selectedPriority;
      activityData['taskType'] = _selectedTaskType;
    } else if (widget.activityType == 'call') {
      activityData['start_date'] = _startDate?.toIso8601String();

      // ✅ SỬA LẠI: Tách 2 dòng riêng biệt
      activityData['end_date'] = _endDate?.toIso8601String();
      activityData['duration'] = _duration.inSeconds;

      activityData['phone_number'] = _phoneController.text;
      activityData['call_result'] = _callResult;
      activityData['call_type'] = _callType;
    } else if (widget.activityType == 'meeting') {
      activityData['start_date'] = _startDate?.toIso8601String();
      activityData['end_date'] = _endDate?.toIso8601String();
      activityData['location'] = _locationController.text;
      activityData['is_all_day'] = _isAllDay;
    }

    // Xóa các key có giá trị null
    activityData.removeWhere((key, value) => value == null);

    print('📤 [AddActivity] Dữ liệu gửi lên: $activityData');

    // 3. Gửi Event (Giả định bạn có event AddActivity mới)
    // TODO: Cập nhật ActivityBloc để nhận event `AddActivity(activityData)`
    // context.read<ActivityBloc>().add(AddActivity(activityData));

    // Tạm thời, vì BLoC cũ đang dùng logic nested, tôi sẽ gọi nó với ownerId giả
    // Bạn BẮT BUỘC phải cập nhật BLoC và Repository để dùng logic mới
    context.read<ActivityBloc>().add(AddActivity(activityData));
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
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
    return BlocListener<ActivityBloc, ActivityState>(
      listener: (context, state) {
        if (state is ActivityCreationLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is ActivityCreationSuccess) {
          Navigator.of(context).pop(); // Tắt dialog
          Navigator.of(context).pop(true); // Quay về, báo thành công
        } else if (state is ActivityCreationFailure) {
          Navigator.of(context).pop(); // Tắt dialog
          _showError(state.error);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy', style: TextStyle(color: Colors.black)),
          ),
          title: Text(
            _getScreenTitle(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              _buildSectionHeader('THÔNG TIN NHIỆM VỤ'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Column(
                  children: [
                    _buildTextField(
                      label: 'Tiêu đề',
                      controller: _titleController,
                      isRequired: true,
                    ),
                    _buildTextField(
                      label: 'Mô tả',
                      controller: _descriptionController,
                    ),
                    if (widget.activityType == 'call')
                      _buildTextField(
                        label: 'Điện thoại',
                        controller: _phoneController,
                      ),

                    // --- Bộ chọn liên kết ---
                    ..._buildSourceFields(),
                    _buildSelectorField(
                      'Người thực hiện',
                      _selectedAssignee?.name,
                      () => _showAssigneePicker(),
                    ),
                    if (widget.activityType == 'task') _buildTaskFields(),
                    if (widget.activityType == 'call') _buildCallFields(),
                    if (widget.activityType == 'meeting') _buildMeetingFields(),
                  ],
                ),
              ),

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

  Widget _buildTaskFields() {
    return Column(
      children: [
        _buildDateField(
          label: 'Hạn hoàn thành',
          value: _endDate,
          onDateSelected: (d) => setState(() => _endDate = d),
          isRequired: true,
        ),
        _buildSingleSelectionField(
          label: 'Mức độ ưu tiên',
          value: _selectedPriority,
          options: _priorities,
          displayItem: (i) => i,
          onChange: (v) => setState(() => _selectedPriority = v),
        ),
        _buildSingleSelectionField(
          label: 'Trạng thái',
          value: _selectedStatus,
          options: _statuses,
          displayItem: (i) => i,
          onChange: (v) => setState(() => _selectedStatus = v),
        ),
        _buildSingleSelectionField(
          label: 'Loại nhiệm vụ',
          value: _selectedTaskType,
          options: _taskTypes,
          displayItem: (i) => i,
          onChange: (v) => setState(() => _selectedTaskType = v),
        ),
      ],
    );
  }

  // 2. CÁC TRƯỜNG CHO CUỘC GỌI (CALL) - Mới
  Widget _buildCallFields() {
    return Column(
      children: [
        // Ngày giờ bắt đầu & Kết thúc
        _buildDateField(
          label: 'Ngày bắt đầu',
          value: _startDate,
          onDateSelected: (d) => setState(() => _startDate = d),
          isRequired: true,
        ),

        _buildDurationPickerField(),

        // Có thể thêm trường tính thời gian gọi (Duration) nếu muốn, ở đây dùng ngày kết thúc
        _buildDateField(
          label: 'Ngày kết thúc',
          value: _endDate,
          onDateSelected: (d) => setState(() => _endDate = d),
          isRequired: true,
        ),

        _buildSingleSelectionField(
          label: 'Loại cuộc gọi',
          value: _callType,
          options: _callTypes,
          displayItem: (i) => i,
          onChange: (v) => setState(() => _callType = v),
          isRequired: true,
        ),
        _buildSingleSelectionField(
          label: 'Trạng thái',
          value: _selectedStatus,
          options: _statuses,
          displayItem: (i) => i,
          onChange: (v) => setState(() => _selectedStatus = v),
          isRequired: true,
        ),

        _buildSingleSelectionField(
          label: 'Kết quả gọi điện',
          value: _callResult,
          options: _callResults,
          displayItem: (i) => i,
          onChange: (v) => setState(() => _callResult = v),
        ),

        // Thông tin ghi âm (Placeholder UI)
        const SizedBox(height: 12),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "Thông tin ghi âm cuộc gọi",
            style: TextStyle(color: Colors.grey),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: const [
              Icon(Icons.mic, color: Colors.grey),
              SizedBox(width: 8),
              Text("Chưa có file ghi âm"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDurationPickerField() {
    // Format hiển thị: 00:30 (30 phút)
    String formatDuration(Duration d) {
      String twoDigits(int n) => n.toString().padLeft(2, "0");
      String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
      return "${twoDigits(d.inHours)}:$twoDigitMinutes";
    }

    return InkWell(
      onTap: () {
        // Hiển thị Time Picker dạng Cupertino hoặc Dialog tự chế
        showModalBottomSheet(
          context: context,
          builder: (BuildContext builder) {
            return SizedBox(
              height: 250, // Chiều cao
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.grey[200],
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Xong"),
                        ),
                      ],
                    ),
                  ),
                  // CupertinoTimerPicker (Chọn giờ/phút)
                  Expanded(
                    child: CupertinoTimerPicker(
                      mode: CupertinoTimerPickerMode.hm,
                      initialTimerDuration: _duration,
                      onTimerDurationChanged: (Duration changedTimer) {
                        _recalculateEndDateFromDuration(changedTimer);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: InputDecorator(
          decoration: const InputDecoration(
            labelText: 'Thời gian gọi *',
            border: UnderlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(vertical: 8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDuration(_duration),
                style: const TextStyle(fontSize: 16, color: Colors.black),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  // 3. CÁC TRƯỜNG CHO LỊCH HẸN (MEETING) - Mới
  Widget _buildMeetingFields() {
    return Column(
      children: [
        _buildTextField(label: 'Địa điểm', controller: _locationController),

        SwitchListTile(
          title: const Text("Cả ngày"),
          value: _isAllDay,
          onChanged: (v) => setState(() => _isAllDay = v),
          contentPadding: EdgeInsets.zero,
          activeColor: Colors.blue,
        ),

        _buildDateField(
          label: 'Ngày bắt đầu',
          value: _startDate,
          onDateSelected: (d) => setState(() => _startDate = d),
          isRequired: true,
        ),
        _buildDateField(
          label: 'Ngày kết thúc',
          value: _endDate,
          onDateSelected: (d) => setState(() => _endDate = d),
          isRequired: true,
        ),

        _buildSingleSelectionField(
          label: 'Trạng thái',
          value: _selectedStatus,
          options: _statuses,
          displayItem: (i) => i,
          onChange: (v) => setState(() => _selectedStatus = v),
          isRequired: true,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      color: Colors.grey[200],
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(top: 8, bottom: 8),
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
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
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

  // ✅ HÀM MỚI: Xây dựng fields dựa trên nguồn gốc
  List<Widget> _buildSourceFields() {
    if (widget.order != null) {
      return [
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
            setState(() => _selectedCustomer = result);
          }
        }),
        _buildSelectorField('Đơn hàng', _selectedOrder?.orderNumber, () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (_) => BlocProvider.value(
                    value: BlocProvider.of<OrderBloc>(context),
                    child: const CustomerListScreen(isPickerMode: true),
                  ),
            ),
          );
          if (result != null && result is Order) {
            setState(() => _selectedOrder = result);
          }
        }),
      ];
    }
    // 1. Từ ActivityListScreen → Hiển thị Khách hàng + Cơ hội bán hàng
    if (widget.showCustomerAndOpportunity) {
      return [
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
              _selectedLead = null;
              _selectedContact = null;
            });
          }
        }),
        _buildSelectorField(
          'Cơ hội bán hàng',
          _selectedOpportunity?.opportunityName,
          () async {
            final result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => BlocProvider.value(
                      value: BlocProvider.of<OpportunityBloc>(context),
                      child: const OpportunityListScreen(isPickerMode: true),
                    ),
              ),
            );
            if (result != null && result is Opportunity) {
              setState(() {
                _selectedOpportunity = result;
                _selectedCustomer = result.customer; // Tự động fill customer
                _selectedLead = null;
              });
            }
          },
        ),
      ];
    }

    // 2. Từ CustomerDetail → Hiển thị Khách hàng + Cơ hội bán hàng
    if (widget.customer != null) {
      return [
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
            setState(() => _selectedCustomer = result);
          }
        }),
        _buildSelectorField(
          'Cơ hội bán hàng',
          _selectedOpportunity?.opportunityName,
          () async {
            final result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => BlocProvider.value(
                      value: BlocProvider.of<OpportunityBloc>(context),
                      child: const OpportunityListScreen(isPickerMode: true),
                    ),
              ),
            );
            if (result != null && result is Opportunity) {
              setState(() => _selectedOpportunity = result);
            }
          },
        ),
      ];
    }

    // 3. Từ ContactDetail → Hiển thị Liên hệ + Khách hàng
    if (widget.contact != null) {
      return [
        _buildSelectorField('Liên hệ', _selectedContact?.fullName, () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (_) => BlocProvider.value(
                    value: BlocProvider.of<ContactBloc>(context),
                    child: const ContactListScreen(isPickerMode: true),
                  ),
            ),
          );
          if (result != null && result is Contact) {
            setState(() => _selectedContact = result);
          }
        }),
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
            setState(() => _selectedCustomer = result);
          }
        }),
      ];
    }

    // 4. Từ OpportunityDetail → Hiển thị Cơ hội bán hàng + Khách hàng (read-only)
    if (widget.opportunity != null) {
      return [
        _buildSelectorField(
          'Cơ hội bán hàng',
          _selectedOpportunity?.opportunityName,
          () async {
            final result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => BlocProvider.value(
                      value: BlocProvider.of<OpportunityBloc>(context),
                      child: const OpportunityListScreen(isPickerMode: true),
                    ),
              ),
            );
            if (result != null && result is Opportunity) {
              setState(() {
                _selectedOpportunity = result;
                _selectedCustomer = result.customer;
              });
            }
          },
        ),
        _buildSelectorField(
          'Khách hàng',
          _selectedCustomer?.name,
          () {}, // Read-only
        ),
      ];
    }

    // 5. Từ LeadDetail → Chỉ hiển thị KH tiềm năng
    if (widget.lead != null) {
      return [
        _buildSelectorField(
          'KH KH tiềm năng',
          _selectedLead?.fullName,
          () async {
            final result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => BlocProvider.value(
                      value: BlocProvider.of<LeadBloc>(context),
                      child: const LeadListScreen(isPickerMode: true),
                    ),
              ),
            );
            if (result != null && result is Lead) {
              setState(() => _selectedLead = result);
            }
          },
        ),
      ];
    }

    // 6. Mặc định: Không hiển thị gì
    return [];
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
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime?> onDateSelected,
    bool isRequired = false,
  }) {
    // Format hiển thị cả ngày và giờ
    String _formatDateTime(DateTime? date) {
      if (date == null) return '';
      return DateFormat('HH:mm dd/MM/yyyy').format(date);
    }

    return InkWell(
      onTap: () async {
        final DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2101),
        );
        if (pickedDate != null) {
          final TimeOfDay? pickedTime = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(value ?? DateTime.now()),
          );
          if (pickedTime != null) {
            final finalDateTime = DateTime(
              pickedDate.year,
              pickedDate.month,
              pickedDate.day,
              pickedTime.hour,
              pickedTime.minute,
            );
            onDateSelected(finalDateTime);
          }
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
              : _formatDateTime(value),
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
                    initialValue: value,
                    displayItem: displayItem,
                  ),
                ),
              ),
        );
        if (result != null) {
          onChange(result);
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
    );
  }
}

// =======================================================================
// WIDGET CON: _SelectionSheet (Copy từ file khác)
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
              leading: TextButton(
                onPressed: () => Navigator.of(context).pop(), // Nút Hủy
                child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
              ),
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
