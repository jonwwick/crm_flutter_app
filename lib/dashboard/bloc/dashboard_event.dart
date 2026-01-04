abstract class DashboardEvent {}

class FetchOverviewStats extends DashboardEvent {
  final DateTime? fromDate;
  final DateTime? toDate;

  FetchOverviewStats({this.fromDate, this.toDate});

  @override
  List<Object?> get props => [fromDate, toDate];
}

class FetchActivityStats extends DashboardEvent {
  final DateTime? fromDate;
  final DateTime? toDate;

  FetchActivityStats({this.fromDate, this.toDate});

  @override
  List<Object?> get props => [fromDate, toDate];
}

class FetchSalesTargetStats extends DashboardEvent {
  final DateTime? fromDate;
  final DateTime? toDate;

  FetchSalesTargetStats({this.fromDate, this.toDate});

  @override
  List<Object?> get props => [fromDate, toDate];
}

class FetchOrderReportStats extends DashboardEvent {
  final DateTime? fromDate;
  final DateTime? toDate;

  FetchOrderReportStats({this.fromDate, this.toDate});

  @override
  List<Object?> get props => [fromDate, toDate];
}

class FetchDashboardStats extends DashboardEvent {
  final DateTime? fromDate;
  final DateTime? toDate;

  FetchDashboardStats({this.fromDate, this.toDate});

  @override
  List<Object?> get props => [fromDate, toDate];
}

class FetchShipperStats extends DashboardEvent {}
