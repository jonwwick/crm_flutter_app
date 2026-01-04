import 'package:flutter/material.dart';

class DashboardStatCard extends StatelessWidget {
  final String title;
  final String value;
  final List<Color> gradientColors; // Nhận vào danh sách màu để tạo Gradient

  const DashboardStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8.0),
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: gradientColors.last.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Hàng 1: Tiêu đề + Icon (i) ---
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.info_outline, color: Colors.white70, size: 20),
              ],
            ),
            const SizedBox(height: 16),

            // --- Hàng 2: Giá trị lớn + Badge tăng trưởng ---
            Row(
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),

                // // Badge nhỏ hiển thị tăng trưởng (Giả lập giống ảnh)
                // Container(
                //   padding: const EdgeInsets.symmetric(
                //     horizontal: 6,
                //     vertical: 2,
                //   ),
                //   decoration: BoxDecoration(
                //     color: Colors.white,
                //     borderRadius: BorderRadius.circular(4),
                //   ),
                //   child: Row(
                //     children: [
                //       const Icon(
                //         Icons.arrow_drop_up,
                //         color: Colors.green,
                //         size: 20,
                //       ),
                //       Text(
                //         "-",
                //         style: TextStyle(
                //           color: Colors.green[700],
                //           fontWeight: FontWeight.bold,
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
