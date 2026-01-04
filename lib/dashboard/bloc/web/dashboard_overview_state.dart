import 'package:equatable/equatable.dart';

abstract class DashboardOverviewState extends Equatable {
  @override
  List<Object> get props => [];
}

class DashboardOverviewLoading extends DashboardOverviewState {}

class DashboardOverviewLoaded extends DashboardOverviewState {
  final Map<String, dynamic> data; // Chứa dữ liệu từ API trả về

  DashboardOverviewLoaded(this.data);

  @override
  List<Object> get props => [data];
}

class DashboardOverviewError extends DashboardOverviewState {
  final String message;

  DashboardOverviewError(this.message);

  @override
  List<Object> get props => [message];
}
