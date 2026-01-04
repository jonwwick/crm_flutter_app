import 'package:equatable/equatable.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardStatsLoadSuccess extends DashboardState {
  final Map<String, dynamic>? overviewStats; // Tổng quan
  final Map<String, dynamic>? activityStats; // Hoạt động
  final Map<String, dynamic>? salesTargetStats; // Mục tiêu doanh số
  final Map<String, dynamic>? orderReportStats; // Thống kê đơn hàng
  final Map<String, dynamic>? shipperStats;

  const DashboardStatsLoadSuccess({
    this.overviewStats,
    this.activityStats,
    this.salesTargetStats,
    this.orderReportStats,
    this.shipperStats,
  });

  @override
  List<Object> get props => [
    overviewStats ?? {},
    activityStats ?? {},
    salesTargetStats ?? {},
    orderReportStats ?? {},
    shipperStats ?? {},
  ];

  // ✅ copyWith để cập nhật từng phần
  DashboardStatsLoadSuccess copyWith({
    Map<String, dynamic>? overviewStats,
    Map<String, dynamic>? activityStats,
    Map<String, dynamic>? salesTargetStats,
    Map<String, dynamic>? orderReportStats,
    Map<String, dynamic>? shipperStats,
  }) {
    return DashboardStatsLoadSuccess(
      overviewStats: overviewStats ?? this.overviewStats,
      activityStats: activityStats ?? this.activityStats,
      salesTargetStats: salesTargetStats ?? this.salesTargetStats,
      orderReportStats: orderReportStats ?? this.orderReportStats,
      shipperStats: shipperStats ?? this.shipperStats,
    );
  }
}

class DashboardStatsLoadFailure extends DashboardState {}
