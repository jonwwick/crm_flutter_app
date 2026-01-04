import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/features/contact/views/add_contact_screen.dart';
import 'package:crm_flutter_app/features/contact/views/contact_detail_screen.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';

import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_event.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_state.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/permission_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:collection/collection.dart'; // Import package collection

class ContactListScreen extends StatefulWidget {
  final bool isPickerMode;
  final bool allowMultipleSelection;
  const ContactListScreen({
    super.key,
    this.isPickerMode = false,
    this.allowMultipleSelection = false,
  });

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _currentSearchTerm;
  List<Contact> _selectedContacts = [];
  @override
  void initState() {
    super.initState();
    // Tải dữ liệu lần đầu
    _scrollController.addListener(_onScroll);
    context.read<ContactBloc>().add(const FetchContacts());
  }

  void _onScroll() {
    if (_isBottom) {
      // Lấy state hiện tại để biết đang ở trang nào
      final currentState = context.read<ContactBloc>().state;
      if (currentState is ContactLoadSuccess) {
        // Tính toán trang tiếp theo: (Tổng số hiện tại / limit) + 1
        final nextPage = (currentState.contacts.length / 20).ceil() + 1;

        // Gọi event load thêm (Cần xử lý logic nối list bên Bloc)
        context.read<ContactBloc>().add(FetchContacts(page: nextPage));
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    // Kích hoạt khi còn cách đáy 200px
    return currentScroll >= (maxScroll - 200);
  }

  // TODO: Triển khai logic import cho Contact
  Future<void> _pickAndImportFile() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chức năng import liên hệ chưa được triển khai.'),
      ),
    );
    // 1. Xin quyền (Permission)
    // 2. Gọi FilePicker.platform.pickFiles(...)
    // 3. Gửi event: context.read<ContactBloc>().add(PreviewImportContacts(file));
  }

  Future<void> _onRefresh() async {
    context.read<ContactBloc>().add(
      FetchContacts(searchTerm: _currentSearchTerm),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ContactBloc, ContactState>(
      listener: (context, state) {
        // TODO: Xử lý các listener cho việc import file (tương tự LeadListScreen)
        // if (state is ContactImportPreviewLoading) { ... }
        // if (state is ContactImportPreviewSuccess) { ... }
        // if (state is ContactImportPreviewFailure) { ... }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: widget.isPickerMode,
          title: Text(widget.isPickerMode ? 'Chọn Liên hệ' : 'Tất cả Liên hệ'),
          actions: [
            // ✅ Nút "Xong" khi chế độ multi-select
            if (widget.isPickerMode && widget.allowMultipleSelection)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(_selectedContacts);
                },
                child: Text(
                  'Xong (${_selectedContacts.length})',
                  style: const TextStyle(color: Colors.blue, fontSize: 16),
                ),
              )
            else if (!widget.isPickerMode) ...[
              IconButton(
                tooltip: 'Import từ file',
                onPressed: _pickAndImportFile,
                icon: const Icon(Icons.upload_file),
              ),
              IconButton(onPressed: () {}, icon: const Icon(Icons.settings)),
            ],
          ],
        ),
        body: Column(
          children: [
            _buildSearchBar(),
            Expanded(
              child: BlocBuilder<ContactBloc, ContactState>(
                builder: (context, state) {
                  if (state is ContactLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is ContactLoadFailure) {
                    return Center(child: Text('Lỗi: ${state.error}'));
                  }
                  if (state is ContactLoadSuccess) {
                    // Xử lý nhóm dữ liệu
                    final groupedContacts = groupBy<Contact, String>(
                      state.contacts,
                      (contact) {
                        if (contact.fullName.isEmpty) return '#';
                        return contact.fullName.substring(0, 1).toUpperCase();
                      },
                    );
                    final sortedKeys = groupedContacts.keys.toList()..sort();

                    return RefreshIndicator(
                      // Thêm RefreshIndicator
                      onRefresh: _onRefresh,
                      child: ListView(
                        controller: _scrollController,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 8.0,
                            ),
                            child: Text(
                              'Tổng số: ${state.totalCount}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ),
                          ...sortedKeys.map((key) {
                            final contactsInGroup = groupedContacts[key]!;
                            return ExpansionTile(
                              initiallyExpanded: true, // Mặc định mở
                              title: Text(
                                '$key (${contactsInGroup.length})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              children:
                                  contactsInGroup.map((contact) {
                                    return _buildContactTile(contact, key);
                                  }).toList(),
                            );
                          }).toList(),
                        ],
                      ),
                    );
                  }
                  // Trạng thái ban đầu (ContactInitial)
                  return const Center(child: Text('Không có dữ liệu liên hệ.'));
                },
              ),
            ),
          ],
        ),
        floatingActionButton:
            widget.isPickerMode
                ? null
                : WriteAccessOnly(
                  // ✅ THÊM WRAPPER
                  child: FloatingActionButton(
                    onPressed: () async {
                      // Điều hướng sang màn hình Thêm Liên hệ
                      // Cung cấp các BLoC cần thiết cho màn hình AddContactScreen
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
                                  // Thêm AuthBloc nếu cần
                                  BlocProvider.value(
                                    value: BlocProvider.of<AuthBloc>(context),
                                  ),
                                ],
                                child: AddContactScreen(),
                              ),
                        ),
                      );

                      if (result == true && mounted) {
                        context.read<ContactBloc>().add(FetchContacts());
                      }
                    },
                    child: const Icon(Icons.add),
                  ),
                ),
      ),
    );
  }

  Widget _buildContactTile(Contact contact, String key) {
    final isSelected = _selectedContacts.any((c) => c.id == contact.id);

    return ListTile(
      leading:
          widget.allowMultipleSelection
              ? Checkbox(
                value: isSelected,
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      if (!isSelected) {
                        _selectedContacts.add(contact);
                      }
                    } else {
                      _selectedContacts.removeWhere((c) => c.id == contact.id);
                    }
                  });
                },
              )
              : CircleAvatar(child: Text(key)),
      title: Text(contact.fullName),
      subtitle: Text(contact.position ?? 'Chưa có chức danh'),
      trailing:
          widget.allowMultipleSelection
              ? CircleAvatar(
                radius: 16,
                child: Text(key, style: const TextStyle(fontSize: 12)),
              )
              : null,
      onTap: () async {
        if (widget.isPickerMode) {
          if (widget.allowMultipleSelection) {
            // ✅ Toggle selection khi tap
            setState(() {
              if (isSelected) {
                _selectedContacts.removeWhere((c) => c.id == contact.id);
              } else {
                _selectedContacts.add(contact);
              }
            });
          } else {
            // ✅ Single selection - Pop ngay
            Navigator.of(context).pop(contact);
          }
        } else {
          // ✅ Navigate to detail
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ContactDetailScreen(contact: contact),
            ),
          );
          if (result == true && mounted) {
            context.read<ContactBloc>().add(const FetchContacts());
          }
        }
      },
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[200],
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: (value) {
                setState(() => _currentSearchTerm = value);
                // Gọi BLoC để tìm kiếm
                context.read<ContactBloc>().add(
                  FetchContacts(searchTerm: value),
                );
              },
            ),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.filter_list)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.swap_vert)),
        ],
      ),
    );
  }
}
