import 'package:crm_flutter_app/unit/view/yearly_stat_model.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:ui';

class RevenueChartWidget extends StatelessWidget {
  final List<YearlyStatModel> stats;
  final int year;

  const RevenueChartWidget({
    super.key,
    required this.stats,
    required this.year,
  });

  @override
  Widget build(BuildContext context) {
    // Tìm giá trị lớn nhất để chia tỉ lệ trục Y
    double maxY = 0;
    for (var s in stats) {
      if (s.target > maxY) maxY = s.target;
      if (s.actual > maxY) maxY = s.actual;
    }
    // Tăng thêm 20% cho đỉnh biểu đồ thoáng
    maxY = maxY * 1.2;
    if (maxY == 0) maxY = 1000000; // Mặc định nếu chưa có số liệu

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Mục tiêu doanh số theo thời gian",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            Text(
              "$year",
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),

            const Center(
              child: Text(
                "Đơn vị tính: triệu (VNĐ)",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 20),

            // --- VÙNG VẼ BIỂU ĐỒ ---
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false, // Chỉ vẽ dòng kẻ ngang giống hình
                    horizontalInterval: maxY / 5, // Chia 5 dòng kẻ
                    getDrawingHorizontalLine:
                        (value) =>
                            FlLine(color: Colors.grey.shade200, strokeWidth: 1),
                  ),
                  titlesData: FlTitlesData(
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
                          int index = value.toInt();
                          if (index >= 1 && index <= 12) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                "$index",
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                        interval: 1,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          // Chia cho 1 triệu để hiển thị gọn (VD: 1.000.000 -> 1)
                          if (value == 0)
                            return const Text(
                              "0",
                              style: TextStyle(fontSize: 10),
                            );
                          return Text(
                            "${(value / 1000000).toStringAsFixed(0)}",
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false), // Bỏ khung viền
                  minX: 1,
                  maxX: 12,
                  minY: 0,
                  maxY: maxY,
                  lineBarsData: [
                    // --- ĐƯỜNG MỤC TIÊU (Màu Xanh Lá - Vuông) ---
                    LineChartBarData(
                      spots:
                          stats
                              .map((e) => FlSpot(e.month.toDouble(), e.target))
                              .toList(),
                      isCurved: true,
                      preventCurveOverShooting: true,
                      color: const Color(0xFF2ECC71), // Xanh lá giống hình
                      barWidth: 2,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          // Vẽ hình Vuông cho mục tiêu
                          return FlDotSquarePainter(
                            size: 6,
                            color: const Color(0xFF2ECC71),
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                    ),
                    // --- ĐƯỜNG THỰC ĐẠT (Màu Xanh Dương - Tròn/Thoi) ---
                    LineChartBarData(
                      spots:
                          stats
                              .map((e) => FlSpot(e.month.toDouble(), e.actual))
                              .toList(),
                      isCurved: true,
                      preventCurveOverShooting: true,
                      color: const Color(0xFF3498DB), // Xanh dương giống hình
                      barWidth: 2,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          // Vẽ hình Thoi (Diamond) cho thực đạt
                          return FlDotDiamondPainter(
                            size: 6,
                            color: const Color(0xFF3498DB),
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                    ),
                  ],
                  // Tooltip khi di chuột/chạm vào
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          final val = NumberFormat.decimalPattern().format(
                            spot.y,
                          );
                          return LineTooltipItem(
                            "${spot.barIndex == 0 ? 'Mục tiêu' : 'Thực đạt'}: $val đ",
                            const TextStyle(color: Colors.white),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- CHÚ THÍCH (Legend) ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(
                  const Color(0xFF2ECC71),
                  "Mục tiêu",
                  true,
                ), // Vuông
                const SizedBox(width: 20),
                _buildLegendItem(
                  const Color(0xFF3498DB),
                  "Đã thực hiện",
                  false,
                ), // Thoi
              ],
            ),

            const SizedBox(height: 10),
            Center(
              child: Text(
                "Số liệu tính đến: ${DateFormat('HH:mm').format(DateTime.now())}  Tải lại",
                style: TextStyle(fontSize: 12, color: Colors.blue[700]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text, bool isSquare) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape:
                isSquare
                    ? BoxShape.rectangle
                    : BoxShape
                        .circle, // Giả lập thoi bằng tròn hoặc xoay container
            borderRadius: isSquare ? BorderRadius.circular(2) : null,
          ),
          child:
              isSquare
                  ? null
                  : Transform.rotate(
                    angle: 0.785,
                    child: Container(color: color),
                  ), // Xoay 45 độ cho hình thoi
        ),
        const SizedBox(width: 4),
        Container(width: 20, height: 2, color: color), // Đường kẻ nối
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class FlDotDiamondPainter extends FlDotPainter {
  final double size;
  final Color color;
  final Color strokeColor;
  final double strokeWidth;

  FlDotDiamondPainter({
    required this.size,
    required this.color,
    this.strokeColor = Colors.transparent,
    this.strokeWidth = 0.0,
  });

  @override
  void draw(Canvas canvas, FlSpot spot, Offset offsetInCanvas) {
    final path = Path();
    final halfSize = size / 2;

    path.moveTo(offsetInCanvas.dx, offsetInCanvas.dy - halfSize); // Đỉnh trên
    path.lineTo(offsetInCanvas.dx + halfSize, offsetInCanvas.dy); // Đỉnh phải
    path.lineTo(offsetInCanvas.dx, offsetInCanvas.dy + halfSize); // Đỉnh dưới
    path.lineTo(offsetInCanvas.dx - halfSize, offsetInCanvas.dy); // Đỉnh trái
    path.close();

    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);

    if (strokeWidth > 0 && strokeColor != Colors.transparent) {
      final borderPaint =
          Paint()
            ..color = strokeColor
            ..strokeWidth = strokeWidth
            ..style = PaintingStyle.stroke;

      canvas.drawPath(path, borderPaint);
    }
  }

  @override
  Size getSize(FlSpot spot) {
    return Size(size, size);
  }

  // --- 1. SỬA LỖI: Thêm getter mainColor ---
  @override
  Color get mainColor => color;

  // --- 2. SỬA LỖI: Thêm hàm lerp (Animation) ---
  @override
  FlDotPainter lerp(FlDotPainter a, FlDotPainter b, double t) {
    if (a is! FlDotDiamondPainter || b is! FlDotDiamondPainter) {
      return b;
    }
    return FlDotDiamondPainter(
      size: lerpDouble(a.size, b.size, t) ?? b.size,
      color: Color.lerp(a.color, b.color, t) ?? b.color,
      strokeColor: Color.lerp(a.strokeColor, b.strokeColor, t) ?? b.strokeColor,
      strokeWidth: lerpDouble(a.strokeWidth, b.strokeWidth, t) ?? b.strokeWidth,
    );
  }

  @override
  List<Object?> get props => [size, color, strokeColor, strokeWidth];
}
