import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Để format tiền tệ tooltip nếu cần

class RevenueChart extends StatelessWidget {
  // 1. Nhận dữ liệu từ bên ngoài
  final List<double> weeklyData;

  // Mặc định nếu không truyền thì hiện list 0 để không lỗi
  const RevenueChart({
    super.key,
    this.weeklyData = const [0, 0, 0, 0, 0, 0, 0],
  });

  @override
  Widget build(BuildContext context) {
    // Tìm giá trị lớn nhất để set chiều cao biểu đồ cho đẹp
    double maxY = weeklyData.reduce((curr, next) => curr > next ? curr : next);
    if (maxY == 0) maxY = 1000000; // Tránh lỗi chia cho 0, set mặc định 1 triệu
    maxY = maxY * 1.2; // Tăng thêm 20% khoảng trống bên trên

    return Container(
      padding: const EdgeInsets.all(24),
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
            "Biểu đồ doanh thu (Tuần này)",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          SizedBox(
            height: 300,
            child: BarChart(
              BarChartData(
                maxY: maxY, // Set chiều cao tối đa động
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: false,
                    ), // Ẩn số bên trái cho đỡ rối
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
                        if (value.toInt() >= 0 && value.toInt() < days.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              days[value.toInt()],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                // 2. Map dữ liệu thật vào cột
                barGroups: List.generate(weeklyData.length, (index) {
                  return _makeGroupData(index, weeklyData[index]);
                }),
                // Thêm tooltip khi hover chuột vào cột
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        NumberFormat.currency(
                          locale: 'vi_VN',
                          symbol: 'đ',
                        ).format(rod.toY),
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: Colors.blue,
          width: 20, // Tăng độ rộng cột chút cho đẹp
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: y == 0 ? 1 : null, // Hiển thị nền mờ nếu cần
            color: Colors.grey[100],
          ),
        ),
      ],
    );
  }
}
