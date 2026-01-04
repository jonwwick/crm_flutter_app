abstract class RouteStatsState {}

class RouteStatsInitial extends RouteStatsState {}

class RouteStatsLoading extends RouteStatsState {}

class RouteStatsLoaded extends RouteStatsState {
  final int totalCustomers;
  final int visited;
  final String userRole;

  RouteStatsLoaded({
    required this.totalCustomers,
    required this.visited,
    required this.userRole,
  });
}

class RouteStatsFailure extends RouteStatsState {
  final String error;
  RouteStatsFailure(this.error);
}
