import 'package:crm_flutter_app/features/monitoring/model/monitoring_user.dart';

abstract class MonitoringState {}

class MonitoringInitial extends MonitoringState {}

class MonitoringLoading extends MonitoringState {}

class MonitoringLoaded extends MonitoringState {
  final List<MonitoringUser> users;
  MonitoringLoaded(this.users);
}

class MonitoringError extends MonitoringState {
  final String message;
  MonitoringError(this.message);
}
