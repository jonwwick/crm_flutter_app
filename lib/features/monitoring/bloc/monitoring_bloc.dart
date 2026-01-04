import 'package:crm_flutter_app/features/monitoring/bloc/monitoring_event.dart';
import 'package:crm_flutter_app/features/monitoring/bloc/monitoring_state.dart';
import 'package:crm_flutter_app/features/monitoring/repository/monitoring_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MonitoringBloc extends Bloc<MonitoringEvent, MonitoringState> {
  final MonitoringRepository repository;

  MonitoringBloc({required this.repository}) : super(MonitoringInitial()) {
    on<FetchMonitoringList>((event, emit) async {
      emit(MonitoringLoading());
      try {
        final users = await repository.getMonitoringUsers();
        emit(MonitoringLoaded(users));
      } catch (e) {
        emit(MonitoringError(e.toString()));
      }
    });
  }
}
