import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_event.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_state.dart';
import 'package:crm_flutter_app/features/activity/model/activity_model.dart';
import 'package:crm_flutter_app/features/activity/view/edit_activity_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

// (Import các màn hình Detail khác nếu cần)
// import 'package:crm_flutter_app/features/contact/views/contact_detail_screen.dart';
// import 'package:crm_flutter_app/features/lead/view/lead_detail_screen.dart';

class ActivityDetailScreen extends StatefulWidget {
  final Activity activity; // Nhận hoạt động tóm tắt từ list
  const ActivityDetailScreen({super.key, required this.activity});

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Activity currentActivity;
  bool _hasUpdated = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    currentActivity = widget.activity; // Dữ liệu ban đầu

    // Tải dữ liệu chi tiết đầy đủ (với các object liên kết)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ActivityBloc>().add(
          FetchActivityDetail(currentActivity.id),
        );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _getScreenTitle() {
    switch (currentActivity.type) {
      case ActivityType.task:
        return 'Chi tiết Nhiệm vụ';
      case ActivityType.call:
        return 'Chi tiết Cuộc gọi';
      case ActivityType.meeting:
        return 'Chi tiết Lịch hẹn';
      default:
        return 'Chi tiết Hoạt động';
    }
  }

  // --- HÀM XỬ LÝ CHECKBOX ---
  void _onToggleStatus(bool isCompleted) {
    final newStatus = isCompleted ? 'Hoàn thành' : 'Chưa bắt đầu';

    // Gửi event update
    context.read<ActivityBloc>().add(
      UpdateActivity(
        activityId: currentActivity.id,
        data: {'status': newStatus},
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ActivityBloc, ActivityState>(
      listener: (context, state) {
        // Tắt dialog loading (nếu có)
        if (state is ActivityDetailLoadSuccess ||
            state is ActivityDetailLoadFailure ||
            state is ActivityUpdateSuccess ||
            state is ActivityUpdateFailure) {
          final modalRoute = ModalRoute.of(context);
          if (modalRoute != null && modalRoute.isCurrent == false) {
            Navigator.of(context).pop();
          }
        }

        // Cập nhật UI khi tải hoặc update thành công
        if (state is ActivityDetailLoadSuccess) {
          setState(() => currentActivity = state.activity);
        } else if (state is ActivityUpdateSuccess) {
          setState(() {
            currentActivity = state.activity;
            _hasUpdated = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cập nhật trạng thái thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        // Xử lý lỗi
        else if (state is ActivityDetailLoadFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        } else if (state is ActivityUpdateFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(true),
          ),
          title: Text(
            _getScreenTitle(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            TextButton(
              child: const Text(
                'Sửa',
                style: TextStyle(color: Colors.blue, fontSize: 16),
              ),
              onPressed: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (_) => BlocProvider.value(
                          value: BlocProvider.of<ActivityBloc>(context),
                          child: EditActivityScreen(activity: currentActivity),
                        ),
                  ),
                );
                if (result == true && mounted) {
                  context.read<ActivityBloc>().add(
                    FetchActivityDetail(currentActivity.id),
                  );
                }
              },
            ),
          ],
        ),
        body: BlocBuilder<ActivityBloc, ActivityState>(
          builder: (context, state) {
            if (state is ActivityDetailLoading && currentActivity == null) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: [
                _buildHeader(),
                _buildLinks(),
                _buildTabBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildRelatedTab(),
                      _buildDetailsTab(),
                      _buildExchangeTab(),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        bottomNavigationBar: _buildBottomActionBar(),
      ),
    );
  }

  // Header với Checkbox
  Widget _buildHeader() {
    final bool isCompleted = currentActivity.status == 'Hoàn thành';
    final formatter = DateFormat('HH:mm dd/MM/yyyy');

    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox
          if (currentActivity.type ==
              ActivityType.task) // Chỉ hiển thị checkbox cho Task
            Checkbox(
              value: isCompleted,
              onChanged: (bool? newValue) {
                if (newValue != null) {
                  _onToggleStatus(newValue);
                }
              },
              activeColor: Colors.green,
            ),
          if (currentActivity.type !=
              ActivityType.task) // Hiển thị icon cho Call/Meeting
            Icon(
              currentActivity.type == ActivityType.call
                  ? Icons.call
                  : Icons.calendar_today,
              color: Colors.blue,
              size: 28,
            ),

          const SizedBox(width: 16),
          // Thông tin
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentActivity.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${currentActivity.endDate != null ? formatter.format(currentActivity.endDate!) : 'Chưa có hạn'} • ${currentActivity.priority ?? 'Không xác định'}',
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Liên kết (Liên hệ, Khách hàng)
  Widget _buildLinks() {
    // Backend mới của bạn gửi về Customer, Lead, Opp, Contact
    // Chúng ta cần hiển thị chúng

    String ownerName = '';
    String ownerLabel = 'Liên quan đến';
    VoidCallback? onOwnerTap;

    if (currentActivity.customer != null) {
      ownerName = currentActivity.customer!.name;
      ownerLabel = 'Khách hàng';
      onOwnerTap = () {
        /* TODO: Navigate to CustomerDetail */
      };
    } else if (currentActivity.lead != null) {
      ownerName = currentActivity.lead!.fullName;
      ownerLabel = 'KH tiềm năng';
      onOwnerTap = () {
        /* TODO: Navigate to LeadDetail */
      };
    } else if (currentActivity.opportunity != null) {
      ownerName = currentActivity.opportunity!.opportunityName;
      ownerLabel = 'Cơ hội bán hàng';
      onOwnerTap = () {
        /* TODO: Navigate to OpportunityDetail */
      };
    } else if (currentActivity.order != null) {
      ownerName = currentActivity.order!.orderNumber ?? '';
      ownerLabel = 'Đơn hàng';
      onOwnerTap = () {
        /* TODO: Navigate to OpportunityDetail */
      };
    }

    return Column(
      children: [
        if (currentActivity.order != null) ...[
          // Hiển thị Đơn hàng
          ListTile(
            title: const Text('Đơn hàng', style: TextStyle(fontSize: 14)),
            subtitle: Text(
              currentActivity.order!.orderNumber ?? 'Chưa có mã đơn hàng',
              style: const TextStyle(fontSize: 16, color: Colors.blue),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: Colors.grey,
            ),
            onTap: () {
              // TODO: Navigate to OrderDetail
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(
              //     builder: (_) => OrderDetailScreen(order: currentActivity.order!),
              //   ),
              // );
            },
          ),
        ],
        if (currentActivity.contact != null &&
            currentActivity.opportunity == null) ...[
          ListTile(
            title: const Text('Liên hệ', style: TextStyle(fontSize: 14)),
            subtitle: Text(
              currentActivity.contact?.fullName ?? 'Chưa có',
              style: const TextStyle(fontSize: 16, color: Colors.blue),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: Colors.grey,
            ),
            onTap: () {
              // TODO: Navigate to ContactDetail
            },
          ),
        ],
        if (currentActivity.opportunity != null) ...[
          ListTile(
            title: const Text(
              'Cơ hội bán hàng',
              style: TextStyle(fontSize: 14),
            ),
            subtitle: Text(
              currentActivity.opportunity!.opportunityName,
              style: const TextStyle(fontSize: 16, color: Colors.blue),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: Colors.grey,
            ),
            onTap: () {
              // TODO: Navigate to OpportunityDetail
            },
          ),
        ],
        if (currentActivity.customer != null) ...[
          ListTile(
            title: const Text('Khách hàng', style: TextStyle(fontSize: 14)),
            subtitle: Text(
              currentActivity.customer!.name,
              style: const TextStyle(fontSize: 16, color: Colors.blue),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: Colors.grey,
            ),
            onTap: onOwnerTap,
          ),
        ] else if (currentActivity.lead != null) ...[
          ListTile(
            title: const Text(
              'KH KH tiềm năng',
              style: TextStyle(fontSize: 14),
            ),
            subtitle: Text(
              currentActivity.lead!.fullName,
              style: const TextStyle(fontSize: 16, color: Colors.blue),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: Colors.grey,
            ),
            onTap: onOwnerTap,
          ),
        ],
      ],
    );
  }

  // TabBar
  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.blue,
        unselectedLabelColor: Colors.black54,
        indicatorColor: Colors.blue,
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'Liên quan'),
          Tab(text: 'Chi tiết'),
          Tab(text: 'Trao đổi'),
        ],
      ),
    );
  }

  // Tab "Chi tiết"
  Widget _buildDetailsTab() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildSectionHeader(
          currentActivity.type == ActivityType.call
              ? 'THÔNG TIN CUỘC GỌI'
              : currentActivity.type == ActivityType.meeting
              ? 'THÔNG TIN LỊCH HẸN'
              : 'THÔNG TIN NHIỆM VỤ',
        ),
        _buildDetailItem('Tiêu đề', currentActivity.title),
        _buildDetailTextItem('Mô tả', currentActivity.description ?? '---'),

        if (currentActivity.type == ActivityType.call) ...[
          _buildDetailItem('Điện thoại', currentActivity.phoneNumber ?? '---'),
          _buildDetailItem(
            'Ngày bắt đầu',
            _formatDateTime(currentActivity.startDate),
          ),
          _buildDetailItem(
            'Thời gian gọi',
            currentActivity
                .formattedDuration, // Model tự lo việc tính toán và format
          ),
          _buildDetailItem(
            'Ngày kết thúc',
            _formatDateTime(currentActivity.endDate),
          ),
          _buildDetailItem('Loại cuộc gọi', currentActivity.callType ?? '---'),
          _buildDetailItem(
            'Kết quả gọi điện',
            currentActivity.callResult ?? '---',
          ),
          // TODO: Thêm player nghe file ghi âm nếu có audioUrl
        ] else if (currentActivity.type == ActivityType.meeting) ...[
          _buildDetailItem('Địa điểm', currentActivity.location ?? '---'),
          _buildDetailItem(
            'Cả ngày',
            (currentActivity.isAllDay ?? false) ? 'Có' : 'Không',
          ),
          _buildDetailItem(
            'Ngày bắt đầu',
            _formatDateTime(currentActivity.startDate),
          ),
          _buildDetailItem(
            'Ngày kết thúc',
            _formatDateTime(currentActivity.endDate),
          ),
        ] else ...[
          // Task Fields
          _buildDetailItem(
            'Hạn hoàn thành',
            _formatDateTime(currentActivity.deadline),
          ),
          _buildDetailItem('Mức độ ưu tiên', currentActivity.priority ?? '---'),
          _buildDetailItem('Loại nhiệm vụ', currentActivity.taskType ?? '---'),
        ],

        // --- 3. LIÊN KẾT (Chung) ---
        const SizedBox(height: 16),
        _buildSectionHeader('THÔNG TIN LIÊN KẾT'),
        _buildDetailItem(
          'Người thực hiện',
          currentActivity.assignee?.name ?? '---',
        ),
        _buildDetailItem('Liên hệ', currentActivity.contact?.fullName ?? '---'),
        _buildDetailItem('Khách hàng', currentActivity.customer?.name ?? '---'),
        _buildDetailItem(
          'Cơ hội bán hàng',
          currentActivity.opportunity?.opportunityName ?? '---',
        ),
        _buildDetailItem('Người tạo', currentActivity.creator?.name ?? '---'),
        _buildDetailItem('Trạng thái', currentActivity.status ?? '---'),
      ],
    );
  }

  String _formatDateTime(DateTime? date) {
    if (date == null) return '---';
    return DateFormat('HH:mm dd/MM/yyyy').format(date);
  }

  // Helper tính thời gian gọi
  String _calculateDuration(DateTime? start, DateTime? end) {
    if (start == null || end == null) return '00:00';
    final duration = end.difference(start);
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  // (Các tab và bottom bar còn lại)
  Widget _buildRelatedTab() => const Center(child: Text("Liên quan"));
  Widget _buildExchangeTab() => const Center(child: Text("Trao đổi"));
  Widget _buildBottomActionBar() => const SizedBox(height: 60);

  // --- Widget Helpers (Copy từ CustomerDetailScreen) ---
  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      color: Colors.grey[200],
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[700],
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String? value) {
    final displayValue =
        (value == null || value.isEmpty || value == '---') ? '---' : value;

    // Chỉ hiển thị item nếu đang ở chế độ mở rộng HOẶC item có giá trị
    if (displayValue == '---') {
      return const SizedBox.shrink(); // Ẩn trường này
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
          child: Text(
            displayValue,
            style: const TextStyle(fontSize: 16, color: Colors.black),
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
      ],
    );
  }

  Widget _buildDetailTextItem(String label, String? value) {
    // Dùng cho Mô tả
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
          child: Text(
            value ?? '---',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
              height: 1.4,
            ),
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
      ],
    );
  }
}
