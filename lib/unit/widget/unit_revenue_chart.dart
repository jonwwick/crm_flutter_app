import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/unit_revenue_model.dart';

class UnitRevenueChart extends StatefulWidget {
  final List<UnitRevenueModel> data;

  const UnitRevenueChart({super.key, required this.data});

  @override
  State<UnitRevenueChart> createState() => _UnitRevenueChartState();
}

class _UnitRevenueChartState extends State<UnitRevenueChart> {
  // Biến lưu vị trí cột đang được chạm/hover
  int? touchedIndex;

  @override
  Widget build(BuildContext context) {
    // 1. XỬ LÝ DỮ LIỆU: Chuyển đổi sang đơn vị "Triệu"
    final List<UnitRevenueModel> scaledData =
        widget.data.map((e) {
          double val = e.revenue;
          if (val > 100000) {
            val = val / 1000000;
          }
          return UnitRevenueModel(name: e.name, revenue: val);
        }).toList();

    // 2. TÍNH TOÁN MAX Y & INTERVAL
    double maxY = 0;
    for (var item in scaledData) {
      if (item.revenue > maxY) maxY = item.revenue;
    }

    // Làm tròn maxY
    if (maxY > 0) {
      maxY = (maxY / 5).ceil() * 5.0;
      maxY += maxY * 0.2; // Tăng thêm 20% chiều cao
    } else {
      maxY = 10;
    }

    // Tính khoảng cách chia trục (đảm bảo chia thành 5 khoảng)
    double interval = maxY / 5;
    if (interval == 0) interval = 1;

    return Container(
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
            "Doanh số theo đơn vị",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          scaledData.isEmpty
              ? const Center(child: Text("Chưa có dữ liệu"))
              : SizedBox(
                height: 250,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: maxY,

                    // --- XỬ LÝ TƯƠNG TÁC CHẠM/HOVER ---
                    barTouchData: BarTouchData(
                      enabled: true,
                      // Khi chạm vào cột, cập nhật touchedIndex
                      touchCallback: (FlTouchEvent event, barTouchResponse) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              barTouchResponse == null ||
                              barTouchResponse.spot == null) {
                            touchedIndex = -1;
                            return;
                          }
                          touchedIndex =
                              barTouchResponse.spot!.touchedBarGroupIndex;
                        });
                      },

                      touchTooltipData: BarTouchTooltipData(
                        // Đổi màu nền: Nếu đang hover thì màu Trắng, ko thì Trong suốt
                        tooltipBgColor:
                            (touchedIndex != null && touchedIndex != -1)
                                ? Colors.white
                                : Colors.transparent,

                        // Đổi viền: Nếu đang hover thì viền Xanh, ko thì ko viền
                        tooltipBorder:
                            (touchedIndex != null && touchedIndex != -1)
                                ? const BorderSide(color: Colors.blue, width: 1)
                                : BorderSide.none,

                        tooltipPadding: const EdgeInsets.all(8),
                        tooltipMargin: 8,

                        // Nội dung Tooltip
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          String unitName = scaledData[group.x.toInt()].name;
                          String valueStr = NumberFormat.decimalPattern(
                            'vi',
                          ).format(rod.toY);

                          // TRƯỜNG HỢP 1: Đang Hover -> Hiển thị chi tiết (Có tên + Doanh số)
                          if (touchedIndex == group.x) {
                            return BarTooltipItem(
                              '$unitName\n',
                              const TextStyle(
                                color: Colors.black, // Tên màu đen đậm
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Doanh số: $valueStr triệu',
                                  style: const TextStyle(
                                    color: Colors.black, // Chữ thường
                                    fontWeight: FontWeight.normal,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            );
                          }

                          // TRƯỜNG HỢP 2: Không hover -> Chỉ hiển thị con số
                          return BarTooltipItem(
                            valueStr,
                            const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          );
                        },
                      ),
                    ),

                    // --- CẤU HÌNH TRỤC ---
                    titlesData: FlTitlesData(
                      show: true,
                      // Trục dưới (Tên đơn vị)
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            int index = value.toInt();
                            if (index < 0 || index >= scaledData.length)
                              return const SizedBox();

                            String text = scaledData[index].name;
                            if (text.length > 10)
                              text = "${text.substring(0, 8)}...";

                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Transform.rotate(
                                angle: -0.5,
                                child: Text(
                                  text,
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ),
                            );
                          },
                          reservedSize: 60,
                        ),
                      ),
                      // Trục trái (0, 5, 10...)
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          interval: interval,
                          getTitlesWidget: (value, meta) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Text(
                                NumberFormat.compact(
                                  locale: 'en',
                                ).format(value),
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.right,
                              ),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),

                    borderData: FlBorderData(show: false),

                    // --- LƯỚI KẺ NGANG & DÒNG KẺ 0 ---
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: interval,
                      getDrawingHorizontalLine: (value) {
                        // 🔥 Dòng kẻ tại giá trị 0 sẽ đậm hơn (màu đen nhạt)
                        if (value == 0) {
                          return FlLine(color: Colors.black26, strokeWidth: 1);
                        }
                        // Các dòng kẻ khác mờ hơn
                        return FlLine(
                          color: Colors.grey.withOpacity(0.2),
                          strokeWidth: 1,
                        );
                      },
                    ),

                    // --- DỮ LIỆU CỘT ---
                    barGroups:
                        scaledData.asMap().entries.map((e) {
                          int index = e.key;
                          UnitRevenueModel item = e.value;
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: item.revenue,
                                color: const Color(0xFF4285F4),
                                width: 40,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(4),
                                  topRight: Radius.circular(4),
                                ),
                              ),
                            ],
                            // 🔥 QUAN TRỌNG:
                            // Nếu đang hover (touchedIndex != -1): Chỉ hiện tooltip của cột đang chạm
                            // Nếu không hover (touchedIndex == -1): Hiện tất cả các số
                            showingTooltipIndicators:
                                (touchedIndex != null && touchedIndex != -1)
                                    ? (touchedIndex == index ? [0] : [])
                                    : [0],
                          );
                        }).toList(),
                  ),
                ),
              ),

          const SizedBox(height: 10),
          const Center(
            child: Text(
              "Đơn vị tính: triệu (VNĐ)",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
