import 'package:equatable/equatable.dart';

abstract class DashboardOverviewEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchDashboardOverview extends DashboardOverviewEvent {
  final DateTime? fromDate;
  final DateTime? toDate;

  FetchDashboardOverview({this.fromDate, this.toDate});
}
