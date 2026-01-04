import 'package:crm_flutter_app/dashboard/bloc/web/dashboard_overview_state.dart';
import 'package:crm_flutter_app/dashboard/bloc/web/dashboard_overviwe_event.dart';
import 'package:crm_flutter_app/dashboard/repository/dashboard_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DashboardOverviewBloc
    extends Bloc<DashboardOverviewEvent, DashboardOverviewState> {
  final DashboardRepository dashboardRepository;

  DashboardOverviewBloc({required this.dashboardRepository})
    : super(DashboardOverviewLoading()) {
    on<FetchDashboardOverview>((event, emit) async {
      emit(DashboardOverviewLoading());
      try {
        // Gọi API lấy số liệu tổng quan
        // Lưu ý: Bạn có thể gọi song song nhiều API bằng Future.wait nếu cần lấy cả chart riêng
        final data = await dashboardRepository.getWebDashboardStats(
          fromDate: event.fromDate,
          toDate: event.toDate,
        );

        emit(DashboardOverviewLoaded(data));
      } catch (e) {
        emit(DashboardOverviewError(e.toString()));
      }
    });
  }
}
