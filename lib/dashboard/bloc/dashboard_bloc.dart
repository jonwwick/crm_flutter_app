import 'package:crm_flutter_app/dashboard/bloc/dashboard_event.dart';
import 'package:crm_flutter_app/dashboard/bloc/dashboard_state.dart';
import 'package:crm_flutter_app/dashboard/repository/dashboard_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository dashboardRepository;

  DashboardBloc({required this.dashboardRepository})
    : super(DashboardInitial()) {
    on<FetchOverviewStats>(_onFetchOverviewStats);
    on<FetchActivityStats>(_onFetchActivityStats);
    on<FetchSalesTargetStats>(_onFetchSalesTargetStats);
    on<FetchOrderReportStats>(_onFetchOrderReportStats);
    on<FetchDashboardStats>(_onFetchDashboardStats);
    on<FetchShipperStats>(_onFetchShipperStats);
  }

  Future<void> _onFetchShipperStats(
    FetchShipperStats event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final stats =
          await dashboardRepository
              .getShipperStats(); // Cần viết hàm này trong repo

      if (state is DashboardStatsLoadSuccess) {
        final currentState = state as DashboardStatsLoadSuccess;
        emit(currentState.copyWith(shipperStats: stats));
      } else {
        emit(DashboardStatsLoadSuccess(shipperStats: stats));
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _onFetchDashboardStats(
    FetchDashboardStats event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      emit(DashboardLoading());

      print('🔄 [BLOC] Fetching All Dashboard Stats...');

      // ✅ Khởi tạo state ban đầu với empty maps
      emit(
        const DashboardStatsLoadSuccess(
          overviewStats: {},
          activityStats: {},
          salesTargetStats: {},
          orderReportStats: {},
        ),
      );

      // ✅ Fetch từng phần riêng lẻ song song
      await Future.wait([
        _fetchOverviewStats(emit, null, null),
        _fetchActivityStats(emit, null, null),
        _fetchSalesTargetStats(emit, null, null),
        _fetchOrderReportStats(emit, null, null),
      ]);
    } catch (e) {
      emit(DashboardStatsLoadFailure());
    }
  }

  // ✅ Helper methods để tái sử dụng
  Future<void> _fetchOverviewStats(
    Emitter<DashboardState> emit,
    DateTime? fromDate,
    DateTime? toDate,
  ) async {
    try {
      final stats = await dashboardRepository.getOverviewStats(
        fromDate: fromDate,
        toDate: toDate,
      );

      if (state is DashboardStatsLoadSuccess) {
        final currentState = state as DashboardStatsLoadSuccess;
        emit(currentState.copyWith(overviewStats: stats));
      } else {
        emit(DashboardStatsLoadSuccess(overviewStats: stats));
      }
    } catch (e) {
      print('❌ Error loading overview stats: $e');
    }
  }

  Future<void> _fetchActivityStats(
    Emitter<DashboardState> emit,
    DateTime? fromDate,
    DateTime? toDate,
  ) async {
    try {
      final stats = await dashboardRepository.getActivityStats(
        fromDate: fromDate,
        toDate: toDate,
      );

      if (state is DashboardStatsLoadSuccess) {
        final currentState = state as DashboardStatsLoadSuccess;
        emit(currentState.copyWith(activityStats: stats));
      } else {
        emit(DashboardStatsLoadSuccess(activityStats: stats));
      }
    } catch (e) {
      print('❌ Error loading activity stats: $e');
    }
  }

  Future<void> _fetchSalesTargetStats(
    Emitter<DashboardState> emit,
    DateTime? fromDate,
    DateTime? toDate,
  ) async {
    try {
      // ✅ Xác định type dựa trên khoảng thời gian
      String type = 'month'; // default

      if (fromDate != null && toDate != null) {
        final diff = toDate.difference(fromDate).inDays;

        if (diff >= 80 && diff <= 100) {
          type = 'quarter'; // ~90 ngày = 1 quý
        } else if (diff >= 350) {
          type = 'year'; // ~365 ngày = 1 năm
        }
      }

      final stats = await dashboardRepository.getSalesTargetStats(
        fromDate: fromDate,
        toDate: toDate,
        type: type, // ✅ Truyền type vào
      );

      if (state is DashboardStatsLoadSuccess) {
        final currentState = state as DashboardStatsLoadSuccess;
        emit(currentState.copyWith(salesTargetStats: stats));
      } else {
        emit(DashboardStatsLoadSuccess(salesTargetStats: stats));
      }
    } catch (e) {
      print('❌ Error loading sales target stats: $e');
    }
  }

  Future<void> _fetchOrderReportStats(
    Emitter<DashboardState> emit,
    DateTime? fromDate,
    DateTime? toDate,
  ) async {
    try {
      final stats = await dashboardRepository.getOrderReportStats(
        fromDate: fromDate,
        toDate: toDate,
      );

      if (state is DashboardStatsLoadSuccess) {
        final currentState = state as DashboardStatsLoadSuccess;
        emit(currentState.copyWith(orderReportStats: stats));
      } else {
        emit(DashboardStatsLoadSuccess(orderReportStats: stats));
      }
    } catch (e) {
      print('❌ Error loading order report stats: $e');
    }
  }

  // ✅ Sử dụng lại trong các event riêng lẻ
  Future<void> _onFetchOverviewStats(
    FetchOverviewStats event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchOverviewStats(emit, event.fromDate, event.toDate);
  }

  Future<void> _onFetchActivityStats(
    FetchActivityStats event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchActivityStats(emit, event.fromDate, event.toDate);
  }

  Future<void> _onFetchSalesTargetStats(
    FetchSalesTargetStats event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchSalesTargetStats(emit, event.fromDate, event.toDate);
  }

  Future<void> _onFetchOrderReportStats(
    FetchOrderReportStats event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchOrderReportStats(emit, event.fromDate, event.toDate);
  }
}
