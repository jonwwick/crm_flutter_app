import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_event.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_state.dart';
import 'package:crm_flutter_app/features/activity/model/activity_model.dart';
import 'package:crm_flutter_app/features/activity/view/activity_detail_screen.dart';
import 'package:crm_flutter_app/features/activity/view/add_activity_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';

// (Import các BLoC khác mà AddActivityScreen cần)
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';

class ActivityListScreen extends StatefulWidget {
  final ActivityType? filterType;
  final bool isGrouped;
  final DateTime? fromDate;
  final DateTime? toDate;
  const ActivityListScreen({
    super.key,
    this.filterType,
    this.isGrouped = true,
    this.fromDate,
    this.toDate,
  });

  @override
  State<ActivityListScreen> createState() => _ActivityListScreenState();
}

class _ActivityListScreenState extends State<ActivityListScreen>
    with SingleTickerProviderStateMixin {
  String? _currentSearchTerm;
  final DateFormat _dateFormatter = DateFormat('dd/MM/yyyy');
  final DateFormat _dayOfWeekFormatter = DateFormat('EEEE', 'vi_VN');

  String _getScreenTitle() {
    switch (widget.filterType) {
      case ActivityType.task:
        return 'Tất cả Nhiệm vụ';
      case ActivityType.call:
        return 'Tất cả Cuộc gọi';
      case ActivityType.meeting:
        return 'Tất cả Lịch hẹn';
      default:
        return 'Tất cả Hoạt động';
    }
  }

  late TabController _tabController; // TabController mới
  bool _showTabs = false;

  @override
  void initState() {
    super.initState();
    _onRefresh(); // Tải dữ liệu lần đầu
    _showTabs = widget.filterType == null;
    _tabController = TabController(length: 4, vsync: this);
  }

  Future<void> _onRefresh() async {
    context.read<ActivityBloc>().add(
      FetchActivities(
        searchTerm: _currentSearchTerm,
        type: widget.filterType?.name, // Lọc theo loại
        fromDate: widget.fromDate,
        toDate: widget.toDate,
      ),
    );
  }

  void _onAddActivityPressed() {
    _navigateToAddActivity(widget.filterType?.name);
  }

  void _navigateToAddActivity(String? type) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => MultiBlocProvider(
              providers: [
                BlocProvider.value(
                  value: BlocProvider.of<ActivityBloc>(context),
                ),
                BlocProvider.value(
                  value: BlocProvider.of<CustomerBloc>(context),
                ),
                BlocProvider.value(value: BlocProvider.of<LeadBloc>(context)),
                BlocProvider.value(
                  value: BlocProvider.of<OpportunityBloc>(context),
                ),
                BlocProvider.value(
                  value: BlocProvider.of<ContactBloc>(context),
                ),
              ],
              child: AddActivityScreen(
                activityType: type,
                showCustomerAndOpportunity: true,
              ),
            ),
      ),
    );
    if (result == true && mounted) {
      _onRefresh();
    }
  }

  String _getRelatedName(Activity activity) {
    if (activity.customer != null) return activity.customer!.name;
    if (activity.lead != null) return activity.lead!.fullName;
    if (activity.opportunity != null)
      return activity.opportunity!.opportunityName;
    if (activity.contact != null) return activity.contact!.fullName;
    return activity.description ?? '...'; // Lấy mô tả nếu không có gì
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_getScreenTitle()),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.settings)),
        ],
        bottom:
            _showTabs
                ? TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  labelColor: Colors.blue,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Colors.blue,
                  tabs: [
                    Tab(text: 'Tất cả'),
                    Tab(text: 'Cuộc gọi'),
                    Tab(text: 'Lịch hẹn'),
                    Tab(text: 'Nhiệm vụ'),
                  ],
                )
                : null,
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: BlocListener<ActivityBloc, ActivityState>(
              listener: (context, state) {
                if (state is ActivityUpdateSuccess) {
                  _onRefresh();
                }
              },
              child: BlocBuilder<ActivityBloc, ActivityState>(
                builder: (context, state) {
                  if (state is ActivityLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is ActivityLoadFailure) {
                    return Center(child: Text('Lỗi: ${state.error}'));
                  }
                  if (state is ActivityLoadSuccess) {
                    if (widget.isGrouped == false) {
                      return _buildFlatActivityList(state.activities);
                    } else {
                      if (_showTabs) {
                        return TabBarView(
                          controller: _tabController,
                          children: [
                            _buildActivityList(state.activities), // Tất cả
                            _buildActivityList(
                              state.activities
                                  .where((a) => a.type == ActivityType.call)
                                  .toList(),
                            ),
                            _buildActivityList(
                              state.activities
                                  .where((a) => a.type == ActivityType.meeting)
                                  .toList(),
                            ),
                            _buildActivityList(
                              state.activities
                                  .where((a) => a.type == ActivityType.task)
                                  .toList(),
                            ),
                          ],
                        );
                      }
                    }
                    return _buildActivityList(state.activities);
                  }
                  return const Center(child: Text('Đang tải...'));
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onAddActivityPressed,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFlatActivityList(List<Activity> activities) {
    if (activities.isEmpty) {
      return const Center(child: Text('Không có dữ liệu'));
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.only(top: 8),
        itemCount: activities.length,
        separatorBuilder:
            (context, index) => const Divider(
              height: 1,
              thickness: 1,
              color: Color(0xFFEEEEEE),
            ),
        itemBuilder: (context, index) {
          final activity = activities[index];
          return _buildActivityTile(activity);
        },
      ),
    );
  }

  Widget _buildActivityList(List<Activity> activities) {
    if (activities.isEmpty) {
      return const Center(child: Text('Không có dữ liệu'));
    }

    // Gom nhóm theo Ngày (dựa trên endDate)
    final groupedActivities = groupBy<Activity, String>(activities, (activity) {
      if (activity.endDate == null) return 'Không có hạn';
      return _dateFormatter.format(activity.endDate!);
    });

    final sortedKeys =
        groupedActivities.keys.toList()..sort((a, b) {
          if (a == 'Không có hạn') return 1;
          if (b == 'Không có hạn') return -1;
          return _dateFormatter.parse(b).compareTo(_dateFormatter.parse(a));
        });

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tổng số: ${activities.length}',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(Icons.view_list_outlined, color: Colors.grey),
              ],
            ),
          ),
          ...sortedKeys.map((dateKey) {
            final activitiesInGroup = groupedActivities[dateKey]!;
            String title;
            if (dateKey == 'Không có hạn') {
              title = 'KHÔNG CÓ HẠN (${activitiesInGroup.length})';
            } else {
              final date = _dateFormatter.parse(dateKey);
              title =
                  '$dateKey (${activitiesInGroup.length})   ${_dayOfWeekFormatter.format(date)}';
            }

            return ExpansionTile(
              initiallyExpanded: true,
              title: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              children:
                  activitiesInGroup.map((activity) {
                    return _buildActivityTile(activity);
                  }).toList(),
            );
          }).toList(),
        ],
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
                setState(() {
                  _currentSearchTerm = value.isEmpty ? null : value;
                });
                _onRefresh();
              },
            ),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.filter_list)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.swap_vert)),
        ],
      ),
    );
  }

  Widget _buildActivityTile(Activity activity) {
    bool isCompleted = (activity.status == 'Hoàn thành');

    // Logic Icon
    IconData icon;
    Color iconColor = Colors.grey;
    switch (activity.type) {
      case ActivityType.task:
        icon =
            isCompleted
                ? Icons.check_box_outlined
                : Icons.check_box_outline_blank;
        iconColor = isCompleted ? Colors.green : Colors.blue;
        break;
      case ActivityType.call:
        icon = Icons.call_outlined;
        iconColor = isCompleted ? Colors.green : Colors.orange;
        break;
      case ActivityType.meeting:
        icon = Icons.calendar_today_outlined;
        iconColor = isCompleted ? Colors.green : Colors.purple;
        break;
      default:
        icon = Icons.notes;
    }

    return ListTile(
      leading: IconButton(
        icon: Icon(icon, color: iconColor),
        onPressed: () {
          // Chỉ cho phép toggle Nhiệm vụ (Task)
          if (activity.type == ActivityType.task) {
            final newStatus = isCompleted ? 'Chưa bắt đầu' : 'Hoàn thành';
            context.read<ActivityBloc>().add(
              UpdateActivity(
                activityId: activity.id,
                data: {'status': newStatus},
                // BLoC sẽ tự động tải lại toàn bộ danh sách khi thành công
              ),
            );
          }
        },
      ),
      title: Text(
        activity.title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(_getRelatedName(activity)),
      dense: true,
      onTap: () async {
        final result = await Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (_) => BlocProvider.value(
                  value: BlocProvider.of<ActivityBloc>(context),
                  child: ActivityDetailScreen(activity: activity),
                ),
          ),
        );
        if (result == true && mounted) {
          _onRefresh(); // Tải lại nếu có cập nhật từ màn hình chi tiết
        }
      },
    );
  }
}
