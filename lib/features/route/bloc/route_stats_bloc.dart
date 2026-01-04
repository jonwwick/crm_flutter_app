import 'package:crm_flutter_app/features/route/bloc/route_stats_event.dart';
import 'package:crm_flutter_app/features/route/bloc/route_stats_state.dart';
import 'package:crm_flutter_app/features/route/repository/route_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RouteStatsBloc extends Bloc<RouteStatsEvent, RouteStatsState> {
  final RouteRepository routeRepository;

  RouteStatsBloc({required this.routeRepository}) : super(RouteStatsInitial()) {
    on<FetchRouteStats>(_onFetchStats);
  }

  Future<void> _onFetchStats(
    FetchRouteStats event,
    Emitter<RouteStatsState> emit,
  ) async {
    emit(RouteStatsLoading());
    try {
      final data = await routeRepository.getRouteStats();
      emit(
        RouteStatsLoaded(
          totalCustomers: data['totalCustomers'] ?? 0,
          visited: data['visited'] ?? 0,
          userRole: data['userRole'] ?? 'sale',
        ),
      );
    } catch (e) {
      emit(RouteStatsFailure(e.toString()));
    }
  }
}
