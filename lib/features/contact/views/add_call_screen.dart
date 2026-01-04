import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_event.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_state.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/lead/model/lead_model.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

// (Import các màn hình List/Picker của bạn)

class AddCallScreen extends StatefulWidget {
  // Các tham số Context (để prefill)
  final Customer? customer;
  final Contact? contact;
  final Lead? lead;
  final Opportunity? opportunity;

  const AddCallScreen({
    super.key,
    this.customer,
    this.contact,
    this.lead,
    this.opportunity,
  });

  @override
  State<AddCallScreen> createState() => _AddCallScreenState();
}

class _AddCallScreenState extends State<AddCallScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _callTime;
  String? _selectedStatus;

  Customer? _selectedCustomer;
  Lead? _selectedLead;
  Opportunity? _selectedOpportunity;
  Contact? _selectedContact;

  final List<String> _statuses = [
    'Đã lên lịch',
    'Đã thực hiện',
    'Không liên lạc được',
  ];

  @override
  void initState() {
    super.initState();
    _selectedStatus = 'Đã lên lịch';
    _callTime = DateTime.now();

    // Prefill logic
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
  }

  void _onSave() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập Tiêu đề'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final activityData = {
      'type': 'call', // <-- Quan trọng
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'status': _selectedStatus,
      'start_date': _callTime?.toIso8601String(), // Gán vào start_date
      'customerId': _selectedCustomer?.id,
      'leadId': _selectedLead?.id,
      'opportunityId': _selectedOpportunity?.id,
      'contactId': _selectedContact?.id,
    };

    activityData.removeWhere((key, value) => value == null);

    context.read<ActivityBloc>().add(AddActivity(activityData));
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
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy', style: TextStyle(color: Colors.black)),
          ),
          title: const Text(
            'Thêm Cuộc gọi',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildTextField(label: 'Tiêu đề *', controller: _titleController),
              _buildTextField(
                label: 'Mô tả',
                controller: _descriptionController,
                maxLines: 3,
              ),
              _buildDateField(
                label: 'Thời gian gọi *',
                value: _callTime,
                onDateSelected: (date) => setState(() => _callTime = date),
              ),
              _buildSingleSelectionField(
                label: 'Trạng thái *',
                value: _selectedStatus,
                options: _statuses,
                displayItem: (i) => i,
                onChange: (v) => setState(() => _selectedStatus = v),
              ),
              const Divider(height: 32),
              // (Các trường liên kết Customer, Lead... giữ nguyên logic hiển thị)
              if (widget.customer != null)
                _buildSelectorField(
                  'Khách hàng',
                  _selectedCustomer?.name,
                  () {},
                ),
              if (widget.lead != null)
                _buildSelectorField(
                  'KH tiềm năng',
                  _selectedLead?.fullName,
                  () {},
                ),
              // (Thêm các trường khác nếu cần)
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

  // --- CÁC HÀM HELPER WIDGET (Tái sử dụng) ---
  // (Copy _buildTextField, _buildSelectorField, _buildDateField,
  // _buildSingleSelectionField, và _SelectionSheet từ file AddTaskScreen)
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
