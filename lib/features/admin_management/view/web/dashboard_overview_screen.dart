import 'package:crm_flutter_app/dashboard/bloc/web/dashboard_overview_bloc.dart';
import 'package:crm_flutter_app/dashboard/bloc/web/dashboard_overview_state.dart';
import 'package:crm_flutter_app/dashboard/bloc/web/dashboard_overviwe_event.dart';
import 'package:crm_flutter_app/unit/model/sales_target_table_model.dart';
import 'package:crm_flutter_app/unit/model/top_employee_model.dart';
import 'package:crm_flutter_app/unit/model/unit_revenue_model.dart';
import 'package:crm_flutter_app/unit/view/yearly_stat_model.dart';
import 'package:crm_flutter_app/unit/widget/revenue_chart_widget.dart';
import 'package:crm_flutter_app/unit/widget/sales_target_table_widget.dart';
import 'package:crm_flutter_app/unit/widget/top_employees_widget.dart';
import 'package:crm_flutter_app/unit/widget/unit_revenue_chart.dart';
import 'package:crm_flutter_app/unit/widget/yearly_target_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

// --- CÁC IMPORT CỦA BẠN (Giữ nguyên) ---
import '../widgets/dashboard_stat_card.dart';
import '../widgets/revenue_chart.dart'; // Biểu đồ tuần cũ của bạn

class DashboardOverviewScreen extends StatelessWidget {
  const DashboardOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    return BlocBuilder<DashboardOverviewBloc, DashboardOverviewState>(
      builder: (context, state) {
        if (state is DashboardOverviewLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is DashboardOverviewError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 40),
                const SizedBox(height: 10),
                Text("Lỗi: ${state.message}"),
                ElevatedButton(
                  onPressed: () {
                    context.read<DashboardOverviewBloc>().add(
                      FetchDashboardOverview(),
                    );
                  },
                  child: const Text("Thử lại"),
                ),
              ],
            ),
          );
        }

        if (state is DashboardOverviewLoaded) {
          final data = state.data;

          // --- 1. DỮ LIỆU CŨ CỦA BẠN ---
          final totalRevenue = data['totalRevenue'] ?? 0;
          final newOrders = data['newOrders'] ?? 0;
          final totalNetRevenue = data['totalNetRevenue'] ?? 0;
          final totalReceivable = data['totalReceivable'] ?? 0;
          final recentOrders = data['recentOrders'] as List<dynamic>? ?? [];
          final List<double> weeklyRevenue =
              (data['weeklyRevenue'] as List<dynamic>?)
                  ?.map((e) => (e as num).toDouble())
                  .toList() ??
              [];
          List<TopEmployeeModel> topEmployees = [];
          print("Dữ liệu Top Employees từ API: ${data['topEmployees']}");
          if (data['topEmployees'] != null && data['topEmployees'] is List) {
            try {
              topEmployees =
                  (data['topEmployees'] as List)
                      .map((e) => TopEmployeeModel.fromJson(e))
                      .toList();
            } catch (e) {
              print("Lỗi parse TopEmployees: $e"); // Xem lỗi đỏ ở đây nếu có
            }
          }
          List<UnitRevenueModel> unitRevenue = [];
          if (data['unitRevenue'] != null && data['unitRevenue'] is List) {
            unitRevenue =
                (data['unitRevenue'] as List)
                    .map((e) => UnitRevenueModel.fromJson(e))
                    .toList();
          }
          SalesTargetTableModel? salesTargetTable;
          if (data['salesTargetTable'] != null) {
            salesTargetTable = SalesTargetTableModel.fromJson(
              data['salesTargetTable'],
            );
          }

          // --- 2. DỮ LIỆU MỚI (MỤC TIÊU NĂM) ---
          // Nếu API chưa trả về 'yearlyStats', ta tạo dữ liệu giả để không lỗi UI
          List<YearlyStatModel> yearlyStats = [];
          if (data['yearlyStats'] != null) {
            yearlyStats =
                (data['yearlyStats'] as List)
                    .map((e) => YearlyStatModel.fromJson(e))
                    .toList();
          } else {
            // Dữ liệu mẫu rỗng (tất cả bằng 0)
            yearlyStats = List.generate(
              12,
              (index) =>
                  YearlyStatModel(month: index + 1, target: 0, actual: 0),
            );
          }
          final currentYear = DateTime.now().year;

          // --- GIAO DIỆN CHÍNH ---
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Tổng quan hệ thống",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: () {
                        context.read<DashboardOverviewBloc>().add(
                          FetchDashboardOverview(),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // --- HÀNG 1: 4 THẺ KPI (Của bạn) ---
                Row(
                  children: [
                    DashboardStatCard(
                      title: "Số lượng đơn hàng",
                      value: "$newOrders",
                      gradientColors: const [
                        Color(0xFF7F53F8),
                        Color(0xFF5E35B1),
                      ],
                    ),
                    DashboardStatCard(
                      title: "Giá trị đơn hàng",
                      value: currencyFormat
                          .format(totalRevenue)
                          .replaceAll('₫', ''),
                      gradientColors: const [
                        Color(0xFF5C8AF7),
                        Color(0xFF3B62F6),
                      ],
                    ),
                    DashboardStatCard(
                      title: "Thực thu đơn hàng",
                      value: currencyFormat
                          .format(totalNetRevenue)
                          .replaceAll('₫', ''),
                      gradientColors: const [
                        Color(0xFF00C9FF),
                        Color(0xFF009CFF),
                      ],
                    ),
                    DashboardStatCard(
                      title: "Còn phải thu đơn hàng",
                      value: currencyFormat
                          .format(totalReceivable)
                          .replaceAll('₫', ''),
                      gradientColors: const [
                        Color(0xFFFF9B62),
                        Color(0xFFFF6B21),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // --- HÀNG MỚI: BIỂU ĐỒ MỤC TIÊU NĂM (Thêm vào đây) ---
                const YearlyTargetSection(),

                const SizedBox(height: 30),

                // --- HÀNG 2 CŨ: BIỂU ĐỒ TUẦN & DANH SÁCH ĐƠN ---
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Biểu đồ Tuần (Của bạn)
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Doanh thu 7 ngày gần nhất",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 15),
                          RevenueChart(weeklyData: weeklyRevenue),
                          const SizedBox(height: 20),
                          if (salesTargetTable != null)
                            SalesTargetTableWidget(data: salesTargetTable),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),

                    // Danh sách đơn hàng mới (Của bạn)
                    Expanded(
                      flex: 1,
                      child: Column(
                        children: [
                          TopEmployeesWidget(employees: topEmployees),
                          const SizedBox(height: 20),
                          // 2. Doanh số theo đơn vị (MỚI THÊM)
                          UnitRevenueChart(data: unitRevenue),
                          const SizedBox(height: 20),
                          Container(
                            height: 400,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  spreadRadius: 2,
                                  blurRadius: 5,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Đơn hàng gần đây",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Expanded(
                                  child:
                                      recentOrders.isEmpty
                                          ? const Center(
                                            child: Text("Chưa có đơn hàng nào"),
                                          )
                                          : ListView.separated(
                                            itemCount: recentOrders.length,
                                            separatorBuilder:
                                                (ctx, index) => const Divider(),
                                            itemBuilder: (ctx, index) {
                                              final order = recentOrders[index];
                                              return ListTile(
                                                contentPadding: EdgeInsets.zero,
                                                leading: CircleAvatar(
                                                  backgroundColor:
                                                      Colors.blue[50],
                                                  child: const Icon(
                                                    Icons.person,
                                                    color: Colors.blue,
                                                  ),
                                                ),
                                                title: Text(
                                                  order['customerName'] ??
                                                      "Khách lẻ",
                                                ),
                                                subtitle: Text(
                                                  order['status'] ?? "Mới",
                                                ),
                                                trailing: Text(
                                                  _formatTime(
                                                    order['createdAt'],
                                                  ),
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Khoảng trống dưới cùng để scroll thoải mái
                const SizedBox(height: 50),
              ],
            ),
          );
        }
        return const SizedBox(); // State khởi tạo
      },
    );
  }

  String _formatTime(String? isoString) {
    if (isoString == null) return "";
    try {
      final date = DateTime.parse(isoString);
      return DateFormat('HH:mm dd/MM').format(date);
    } catch (e) {
      return "";
    }
  }
}
