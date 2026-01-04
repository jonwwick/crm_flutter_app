import 'package:crm_flutter_app/auth/model/user_model.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_event.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_state.dart';
import 'package:crm_flutter_app/features/activity/model/activity_model.dart';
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
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

// (Import các BLoC khác mà bạn cần cung cấp)
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';

class EditActivityScreen extends StatefulWidget {
  final Activity activity;

  const EditActivityScreen({super.key, required this.activity});

  @override
  State<EditActivityScreen> createState() => _EditActivityScreenState();
}

class _EditActivityScreenState extends State<EditActivityScreen> {
  // Controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _locationController = TextEditingController();
  final _phoneNumberController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  Duration _duration = Duration.zero;

  // Dữ liệu từ các bộ chọn (picker)
  Customer? _selectedCustomer;
  Lead? _selectedLead;
  Opportunity? _selectedOpportunity;
  UserModel? _selectedAssignee; // Người thực hiện
  Contact? _selectedContact; // Người liên quan
  String? _selectedPriority;
  String? _selectedStatus;
  String? _selectedTaskType;
  String? _selectedCallResult;
  String? _selectedCallType;
  bool _isAllDay = false;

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

  final List<String> _callResults = [
    'Thành công',
    'Không nghe máy',
    'Bận',
    'Sai số',
  ];
  final List<String> _callTypes = ['Gọi đi', 'Gọi đến'];
  String _activitySource =
      'customer'; // 'customer', 'contact', 'opportunity', 'lead'

  @override
  void initState() {
    super.initState();
    _prefillForm();
    _determineActivitySource();
  }

  void _determineActivitySource() {
    final activity = widget.activity;

    if (activity.opportunityId != null) {
      _activitySource = 'opportunity';
    } else if (activity.leadId != null) {
      _activitySource = 'lead';
    } else if (activity.contactId != null) {
      _activitySource = 'contact';
    } else if (activity.customerId != null) {
      _activitySource = 'customer';
    }

    print('📌 [EditActivity] Activity source: $_activitySource');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  void _prefillForm() {
    final activity = widget.activity;

    // 1. Map dữ liệu cơ bản
    _titleController.text = activity.title;
    _descriptionController.text = activity.description ?? '';
    _selectedCustomer = activity.customer;
    _selectedLead = activity.lead;
    _selectedOpportunity = activity.opportunity;
    _selectedContact = activity.contact;
    _selectedAssignee = activity.assignee;

    _startDate = activity.startDate;
    _endDate = activity.endDate;
    _selectedPriority = activity.priority;
    _selectedStatus = activity.status;
    _selectedTaskType = activity.taskType;

    // 2. Map dữ liệu mới (Giả sử model Activity đã có các trường này)
    //Lưu ý: Bạn cần update ActivityModel để có các getter này
    _locationController.text = activity.location ?? '';
    _phoneNumberController.text = activity.phoneNumber ?? '';
    _selectedCallResult = activity.callResult;
    _selectedCallType = activity.callType;
    _isAllDay = activity.isAllDay ?? false;

    // Nếu model chưa có, ta tạm để trống hoặc lấy từ map nếu activity là dynamic
    // Logic tính Duration cho Call
    if (activity.type == ActivityType.call &&
        _startDate != null &&
        _endDate != null) {
      _duration = _endDate!.difference(_startDate!);
      // Nếu DB lưu duration dạng int (giây), ưu tiên lấy từ đó:
      if (activity.duration > 0) {
        _duration = Duration(seconds: activity.duration);
      }
    }

    _isExpanded = true;
  }

  String _getScreenTitle() {
    switch (widget.activity.type) {
      case ActivityType.task:
        return 'Sửa Nhiệm vụ';
      case ActivityType.call:
        return 'Sửa Cuộc gọi';
      case ActivityType.meeting:
        return 'Sửa Lịch hẹn';
      default:
        return 'Sửa Hoạt động';
    }
  }

  void _onStartDateChanged(DateTime? newStart) {
    setState(() {
      _startDate = newStart;
      // Nếu là Call, giữ duration không đổi -> dời endDate
      if (widget.activity.type == ActivityType.call) {
        _endDate = _startDate!.add(_duration);
      }
      // Nếu là Meeting, check logic endDate < startDate
      else if (_endDate != null && _endDate!.isBefore(_startDate!)) {
        _endDate = _startDate!.add(const Duration(hours: 1));
      }
    });
  }

  void _onDurationChanged(Duration newDuration) {
    setState(() {
      _duration = newDuration;
      if (_startDate == null) {
        _startDate = DateTime.now();
      }
      _endDate = _startDate!.add(_duration);
    });
  }

  void _onSave() {
    if (_titleController.text.trim().isEmpty) {
      _showError('Vui lòng nhập Tiêu đề');
      return;
    }

    // Thu thập dữ liệu chung
    final Map<String, dynamic> activityData = {
      'type': widget.activity.type.name,
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'status': _selectedStatus,
      'priority': _selectedPriority,
      'start_date': _startDate?.toIso8601String(),
      'end_date': _endDate?.toIso8601String(),
      'assigneeId': _selectedAssignee?.id,
      'customerId': _selectedCustomer?.id,
      'leadId': _selectedLead?.id,
      'opportunityId': _selectedOpportunity?.id,
      'contactId': _selectedContact?.id,
    };

    // Thu thập dữ liệu riêng theo loại
    if (widget.activity.type == ActivityType.task) {
      activityData['taskType'] = _selectedTaskType;
      // Task thường dùng end_date làm deadline
      activityData['deadline'] = _endDate?.toIso8601String();
    } else if (widget.activity.type == ActivityType.call) {
      activityData['phone_number'] = _phoneNumberController.text.trim();
      activityData['call_result'] = _selectedCallResult;
      activityData['call_type'] = _selectedCallType;
      activityData['duration'] = _duration.inSeconds; // Lưu giây
    } else if (widget.activity.type == ActivityType.meeting) {
      activityData['location'] = _locationController.text.trim();
      activityData['is_all_day'] = _isAllDay;
    }

    activityData.removeWhere((key, value) => value == null);

    print('📤 [EditActivity] Update Data: $activityData');

    context.read<ActivityBloc>().add(
      UpdateActivity(activityId: widget.activity.id, data: activityData),
    );
  }

  void _onDelete() {
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Xác nhận xóa'),
            content: Text(
              'Bạn có chắc chắn muốn xóa "${widget.activity.title}"?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Hủy'),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  // TODO: Bạn cần tạo event/bloc cho DeleteActivity
                  // context.read<ActivityBloc>().add(DeleteActivity(widget.activity.id));
                },
                child: const Text('Xóa'),
              ),
            ],
          ),
    );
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
    return BlocListener<ActivityBloc, ActivityState>(
      listener: (context, state) {
        if (state is ActivityUpdateLoading) {
          // Giả định có DeleteLoading
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is ActivityUpdateSuccess) {
          Navigator.of(context).pop(); // Tắt dialog
          Navigator.of(context).pop(true); // Quay về, báo thành công
        } else if (state is ActivityUpdateFailure) {
          // Giả định có DeleteFailure
          Navigator.of(context).pop(); // Tắt dialog
          final error = (state is ActivityUpdateFailure) ? state.error : '';
          _showError(error);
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
          actions: [
            TextButton(
              onPressed: _onDelete, // Thêm nút xóa
              child: const Text(
                'Xóa',
                style: TextStyle(color: Colors.red, fontSize: 16),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 80),
          child: Column(
            children: [
              _buildSectionHeader('THÔNG TIN CHUNG'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Column(
                  children: [
                    _buildTextField(
                      label: 'Tiêu đề',
                      controller: _titleController,
                      isRequired: true,
                    ),

                    if (widget.activity.type == ActivityType.task)
                      ..._buildTaskFields(),
                    if (widget.activity.type == ActivityType.call)
                      ..._buildCallFields(),
                    if (widget.activity.type == ActivityType.meeting)
                      ..._buildMeetingFields(),

                    _buildTextField(
                      label: 'Mô tả',
                      controller: _descriptionController,
                    ),
                    ..._buildSourceFields(),
                    _buildSelectorField(
                      'Người thực hiện',
                      _selectedAssignee?.name,
                      () => _showAssigneePicker(),
                    ),
                    _buildSingleSelectionField<String>(
                      label: 'Mức độ ưu tiên',
                      value: _selectedPriority,
                      options: _priorities,
                      displayItem: (i) => i,
                      onChange: (v) => setState(() => _selectedPriority = v),
                      isRequired: true,
                    ),
                    _buildSingleSelectionField<String>(
                      label: 'Trạng thái',
                      value: _selectedStatus,
                      options: _statuses,
                      displayItem: (i) => i,
                      onChange: (v) => setState(() => _selectedStatus = v),
                      isRequired: true,
                    ),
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

  List<Widget> _buildTaskFields() {
    return [
      _buildSingleSelectionField<String>(
        label: 'Loại nhiệm vụ',
        value: _selectedTaskType,
        options: _taskTypes,
        displayItem: (i) => i,
        onChange: (v) => setState(() => _selectedTaskType = v),
      ),
      _buildDateField(
        label: 'Hạn hoàn thành',
        value: _endDate,
        onDateSelected: (date) => setState(() => _endDate = date),
        isRequired: true,
      ),
    ];
  }

  List<Widget> _buildCallFields() {
    return [
      _buildTextField(
        label: 'Số điện thoại',
        controller: _phoneNumberController,
      ),
      _buildDateField(
        label: 'Thời gian gọi', // Start Date
        value: _startDate,
        onDateSelected: _onStartDateChanged,
        isRequired: true,
      ),
      _buildDurationPickerField(), // Picker chọn thời lượng
      Row(
        children: [
          Expanded(
            child: _buildSingleSelectionField<String>(
              label: 'Kết quả',
              value: _selectedCallResult,
              options: _callResults,
              displayItem: (i) => i,
              onChange: (v) => setState(() => _selectedCallResult = v),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildSingleSelectionField<String>(
              label: 'Loại cuộc gọi',
              value: _selectedCallType,
              options: _callTypes,
              displayItem: (i) => i,
              onChange: (v) => setState(() => _selectedCallType = v),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildMeetingFields() {
    return [
      _buildTextField(label: 'Địa điểm', controller: _locationController),
      SwitchListTile(
        title: const Text('Cả ngày'),
        value: _isAllDay,
        onChanged: (val) => setState(() => _isAllDay = val),
        contentPadding: EdgeInsets.zero,
      ),
      Row(
        children: [
          Expanded(
            child: _buildDateField(
              label: 'Bắt đầu',
              value: _startDate,
              onDateSelected: _onStartDateChanged,
              isRequired: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildDateField(
              label: 'Kết thúc',
              value: _endDate,
              onDateSelected: (date) => setState(() => _endDate = date),
              isRequired: true,
            ),
          ),
        ],
      ),
    ];
  }

  // --- WIDGET CHỌN DURATION (NHƯ ĐÃ BÀN) ---
  Widget _buildDurationPickerField() {
    String formatDuration(Duration d) {
      String twoDigits(int n) => n.toString().padLeft(2, "0");
      String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
      return "${twoDigits(d.inHours)}:$twoDigitMinutes";
    }

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          builder: (BuildContext builder) {
            return SizedBox(
              height: 250,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.grey[200],
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Xong"),
                    ),
                  ),
                  Expanded(
                    child: CupertinoTimerPicker(
                      mode: CupertinoTimerPickerMode.hm,
                      initialTimerDuration: _duration,
                      onTimerDurationChanged: _onDurationChanged,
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
            labelText: 'Thời lượng (Giờ:Phút)',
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

  List<Widget> _buildSourceFields() {
    switch (_activitySource) {
      case 'customer':
        // Customer  Contact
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
                _selectedOpportunity = null;
              });
            }
          }),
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
        ];

      case 'contact':
        // Contact  Customer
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

      case 'opportunity':
        // Opportunity  Customer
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
                  _selectedCustomer = result.customer; // ✅ Tự động lấy customer
                  _selectedLead = null;
                });
              }
            },
          ),
          _buildSelectorField(
            'Khách hàng',
            _selectedCustomer?.name,
            null, // ✅ Không cho chọn (chỉ hiển thị)
          ),
        ];

      case 'lead':
        // Chỉ Lead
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
                setState(() {
                  _selectedLead = result;
                  _selectedCustomer = null;
                  _selectedOpportunity = null;
                });
              }
            },
          ),
        ];

      default:
        return [];
    }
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

  Widget _buildSelectorField(
    String label,
    String? value,
    VoidCallback? onTap, {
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
                    color:
                        (value != null || onTap == null)
                            ? Colors.black
                            : Colors.grey[600],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onTap != null) // Chỉ hiển thị mũi tên nếu có thể nhấn
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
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
