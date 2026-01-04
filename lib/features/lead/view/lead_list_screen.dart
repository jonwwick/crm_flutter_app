import 'dart:io';

import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/lead/bloc/ead_event.dart';
import 'package:crm_flutter_app/features/lead/view/add_lead_screen.dart';
import 'package:crm_flutter_app/features/lead/view/lead_detail_screen.dart';
import 'package:crm_flutter_app/features/lead/view/lead_import_preview_screen.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:collection/collection.dart'; // Import package collection
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_state.dart';
import 'package:crm_flutter_app/features/lead/model/lead_model.dart';
import 'package:permission_handler/permission_handler.dart';

class LeadListScreen extends StatefulWidget {
  final bool isPickerMode;
  const LeadListScreen({super.key, this.isPickerMode = false});

  @override
  State<LeadListScreen> createState() => _LeadListScreenState();
}

class _LeadListScreenState extends State<LeadListScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _currentSearchTerm;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ✅ Reload danh sách mỗi khi quay về màn hình này
    if (ModalRoute.of(context)?.isCurrent == true) {
      context.read<LeadBloc>().add(const FetchLeads());
    }
  }

  @override
  void initState() {
    super.initState();
    // Tải dữ liệu lần đầu khi màn hình được mở
    context.read<LeadBloc>().add(FetchLeads());
    _scrollController.addListener(_onScroll); // ✅ Thêm listener
  }

  void _onScroll() {
    if (_isBottom) {
      final state = context.read<LeadBloc>().state;
      if (state is LeadLoadSuccess && !state.hasReachedMax) {
        context.read<LeadBloc>().add(
          FetchLeads(searchTerm: _currentSearchTerm, isLoadMore: true),
        );
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return maxScroll > 0 && currentScroll >= (maxScroll - 200);
  }

  // === HÀM XỬ LÝ CHỌN VÀ UPLOAD FILE ===
  Future<void> _pickAndImportFile() async {
    // 3. Pick File (Only if permission granted)
    try {
      // Add try-catch for picking errors
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'csv'],
      );

      if (result != null && result.files.single.path != null) {
        File file = File(result.files.single.path!);
        context.read<LeadBloc>().add(PreviewImportLeads(file));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đã hủy chọn file.')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi khi chọn file: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LeadBloc, LeadState>(
      listener: (context, state) async {
        final navigator = Navigator.of(context);
        if (state is LeadDeleteSuccess) {
          print('✅ [LeadList] Lead deleted, fetching list');
          context.read<LeadBloc>().add(const FetchLeads());
        }
        // 1. HIỆN DIALOG KHI BẮT ĐẦU PHÂN TÍCH FILE
        if (state is LeadImportPreviewLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Dialog(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Đang phân tích file...'),
                      ],
                    ),
                  ),
                ),
          );
        }

        // 2. KHI PHÂN TÍCH XONG (THÀNH CÔNG HOẶC THẤT BẠI) -> ĐÓNG DIALOG
        // Gộp chung logic đóng dialog vào một chỗ cho gọn
        if (state is LeadImpotPreviewSuccess ||
            state is LeadImportPreviewFailure) {
          // Kiểm tra xem có dialog nào đang hiển thị không rồi mới đóng
          if (ModalRoute.of(context)?.isCurrent == false) {
            navigator.pop();
          }
        }

        // 3. XỬ LÝ ĐIỀU HƯỚNG SAU KHI PHÂN TÍCH XONG
        if (state is LeadImpotPreviewSuccess) {
          final result = await navigator.push(
            MaterialPageRoute(
              builder:
                  (_) => LeadImportPreviewScreen(
                    fileToImport: context.read<LeadBloc>().lastPreviewedFile!,
                    previewData: state.previewData,
                  ),
            ),
          );

          // NẾU MÀN HÌNH PREVIEW TRẢ VỀ `true` -> TẢI LẠI DANH SÁCH
          if (context.mounted && (result == true || result == null)) {
            print(
              '✅ [ListScreen] Nhận được tín hiệu thành công! Tải lại danh sách.',
            );
            context.read<LeadBloc>().add(const FetchLeads());
          }
        } else if (state is LeadImportPreviewFailure) {
          showDialog(
            context: context,
            builder:
                (context) => AlertDialog(
                  title: const Text('Lỗi phân tích file'),
                  content: Text(state.error),
                  actions: [
                    TextButton(
                      onPressed: () => navigator.pop(),
                      child: const Text('Đóng'),
                    ),
                  ],
                ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: widget.isPickerMode,
          title: Text(
            widget.isPickerMode ? 'Chọn KH tiềm năng' : 'Tất cả KH tiềm năng',
          ),
          actions: [
            if (!widget.isPickerMode) ...[
              IconButton(
                tooltip: 'Import từ file',
                onPressed: _pickAndImportFile, // Gọi hàm chọn file
                icon: const Icon(Icons.upload_file),
              ),
              // IconButton(onPressed: () {}, icon: const Icon(Icons.map_outlined)),
              IconButton(onPressed: () {}, icon: const Icon(Icons.settings)),
            ],
          ],
        ),
        body: Column(
          children: [
            _buildSearchBar(),
            Expanded(
              child: BlocBuilder<LeadBloc, LeadState>(
                builder: (context, state) {
                  if (state is LeadLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is LeadLoadFailure) {
                    return Center(child: Text('Lỗi: ${state.error}'));
                  }
                  if (state is LeadLoadSuccess) {
                    // Xử lý nhóm dữ liệu
                    final groupedLeads = groupBy<Lead, String>(state.leads, (
                      lead,
                    ) {
                      if (lead.fullName.isEmpty) {
                        return '#';
                      }
                      return lead.fullName.substring(0, 1).toUpperCase();
                    });
                    final sortedKeys = groupedLeads.keys.toList()..sort();

                    return ListView(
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
                          final leadsInGroup = groupedLeads[key]!;
                          return ExpansionTile(
                            initiallyExpanded: true, // Mặc định mở
                            title: Text(
                              '$key (${leadsInGroup.length})',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            children:
                                leadsInGroup.map((lead) {
                                  return ListTile(
                                    leading: CircleAvatar(child: Text(key)),
                                    subtitle: Text(
                                      (lead.organization != null)
                                          ? lead.organization!
                                          : '',
                                    ),
                                    title: Text(lead.fullName),
                                    onTap: () async {
                                      if (widget.isPickerMode) {
                                        // ✅ Picker mode: Pop lead về màn hình trước
                                        Navigator.of(context).pop(lead);
                                      } else {
                                        final result = await Navigator.of(
                                          context,
                                        ).push(
                                          MaterialPageRoute(
                                            builder:
                                                (_) => MultiBlocProvider(
                                                  providers: [
                                                    BlocProvider.value(
                                                      value: BlocProvider.of<
                                                        LeadBloc
                                                      >(context),
                                                    ),
                                                    // --- THÊM CÁC BLOC CẦN THIẾT ---
                                                    BlocProvider.value(
                                                      value: BlocProvider.of<
                                                        CustomerBloc
                                                      >(context),
                                                    ),
                                                    BlocProvider.value(
                                                      value: BlocProvider.of<
                                                        LocationBloc
                                                      >(context),
                                                    ),
                                                    BlocProvider.value(
                                                      value: BlocProvider.of<
                                                        OpportunityBloc
                                                      >(context),
                                                    ),
                                                    BlocProvider.value(
                                                      value: BlocProvider.of<
                                                        ActivityBloc
                                                      >(context),
                                                    ),
                                                  ],
                                                  child: LeadDetailScreen(
                                                    lead: lead,
                                                  ),
                                                ),
                                          ),
                                        );

                                        print(
                                          '🔙 Quay về từ Lead Detail với result: $result',
                                        );

                                        if (result == true && mounted) {
                                          print(
                                            '✅ Fetch lại danh sách leads...',
                                          );
                                          context.read<LeadBloc>().add(
                                            const FetchLeads(),
                                          );
                                        }
                                      }
                                    },
                                  );
                                }).toList(),
                          );
                        }).toList(),
                        if (state.isLoadingMore)
                          const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                      ],
                    );
                  }
                  return const Center(child: Text('Không có dữ liệu'));
                },
              ),
            ),
          ],
        ),
        floatingActionButton:
            widget.isPickerMode
                ? null // ✅ Ẩn FAB khi picker mode
                : FloatingActionButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        settings: const RouteSettings(name: '/lead_list'),
                        builder:
                            (_) => MultiBlocProvider(
                              providers: [
                                BlocProvider.value(
                                  value: BlocProvider.of<LeadBloc>(
                                    context,
                                  ), // Cung cấp LeadBloc đã có
                                ),
                                BlocProvider.value(
                                  value: BlocProvider.of<CustomerBloc>(
                                    context,
                                  ), // Cung cấp CustomerBloc để lấy sector/industry
                                ),
                                BlocProvider.value(
                                  value: BlocProvider.of<LocationBloc>(
                                    context,
                                  ), // Cung cấp LocationBloc
                                ),
                              ],
                              child: const AddLeadScreen(),
                            ),
                      ),
                    );
                  },
                  child: const Icon(Icons.add),
                ),
      ),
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
                _currentSearchTerm = value; // ✅ Lưu search term
                context.read<LeadBloc>().add(FetchLeads(searchTerm: value));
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
