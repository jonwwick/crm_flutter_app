import 'dart:math';

import 'package:crm_flutter_app/features/activity/bloc/activity_event.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_state.dart';
import 'package:crm_flutter_app/features/activity/repository/activity_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ActivityBloc extends Bloc<ActivityEvent, ActivityState> {
  final ActivityRepository activityRepository;
  ActivityBloc({required this.activityRepository}) : super(ActivityInitial()) {
    on<FetchActivities>(_onFetchActivities);
    on<AddActivity>(_onAddActivity);
    on<UpdateActivity>(_onUpdateActivity);
    on<FetchActivityDetail>(_onFetchActivityDetail);
    on<DeleteActivity>(_onDeleteActivity);
  }

  Future<void> _onDeleteActivity(
    DeleteActivity event,
    Emitter<ActivityState> emit,
  ) async {
    try {
      // 1. Gọi API xóa
      await activityRepository.deleteActivity(event.activityId);

      // 2. Reload lại danh sách hoạt động
      // Tùy vào đang ở màn hình nào mà gọi fetch lại tương ứng
      if (event.relatedEntityId != null) {
        if (event.entityType == 'customer') {
          add(FetchActivities(customerId: event.relatedEntityId));
        } else if (event.entityType == 'opportunity') {
          add(FetchActivities(opportunityId: event.relatedEntityId));
        } else if (event.entityType == 'lead') {
          add(FetchActivities(leadId: event.relatedEntityId));
        } else if (event.entityType == 'contact') {
          add(FetchActivities(contactId: event.relatedEntityId));
        } else if (event.entityType == 'order') {
          add(FetchActivities(orderId: event.relatedEntityId));
        }
      }
      // Bạn có thể emit state Success để hiện SnackBar nếu muốn
    } catch (e) {
      emit(ActivityLoadFailure(e.toString()));
    }
  }

  Future<void> _onFetchActivityDetail(
    FetchActivityDetail event,
    Emitter<ActivityState> emit,
  ) async {
    emit(ActivityDetailLoading());
    try {
      final activity = await activityRepository.fetchActivityDetail(
        event.activityId,
      );
      emit(ActivityDetailLoadSuccess(activity));
    } catch (e) {
      emit(ActivityDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onUpdateActivity(
    UpdateActivity event,
    Emitter<ActivityState> emit,
  ) async {
    // Không emit Loading để UI không bị giật
    try {
      // 1. Gọi API cập nhật
      final updatedActivity = await activityRepository.updateActivity(
        event.activityId,
        event.data,
      );

      // 2. Tải lại danh sách (dựa trên context đã gửi)
      if (event.customerId != null) {
        add(FetchActivities(customerId: event.customerId));
      } else if (event.leadId != null) {
        add(FetchActivities(leadId: event.leadId));
      } else if (event.contactId != null) {
        add(FetchActivities(contactId: event.contactId));
      } else if (event.opportunityId != null) {
        add(FetchActivities(opportunityId: event.opportunityId));
      }
      emit(ActivityUpdateSuccess(updatedActivity));
    } catch (e) {
      // Nếu thất bại, emit lỗi
      emit(ActivityLoadFailure(e.toString()));
    }
  }

  Future<void> _onFetchActivities(
    FetchActivities event,
    Emitter<ActivityState> emit,
  ) async {
    emit(ActivityLoading());
    try {
      final activities = await activityRepository.getActivities(
        customerId: event.customerId,
        leadId: event.leadId,
        opportunityId: event.opportunityId,
        contactId: event.contactId,
        orderId: event.orderId,
        type: event.type,
        fromDate: event.fromDate,
        toDate: event.toDate,
      );
      emit(ActivityLoadSuccess(activities: activities));
    } catch (e) {
      emit(ActivityLoadFailure(e.toString()));
    }
  }

  Future<void> _onAddActivity(
    AddActivity event,
    Emitter<ActivityState> emit,
  ) async {
    emit(ActivityCreationLoading());
    try {
      await activityRepository.createActivity(event.data);
      emit(ActivityCreationSuccess());

      // Tự động tải lại danh sách sau khi tạo thành công
      // Chúng ta cần biết 'owner' là ai để tải lại đúng danh sách
      // (Flutter không biết điều này, nên màn hình Detail sẽ phải tự gọi FetchActivities)
    } catch (e) {
      emit(ActivityCreationFailure(e.toString()));
    }
  }
}
