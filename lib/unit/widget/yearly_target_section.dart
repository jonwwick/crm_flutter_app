import 'package:crm_flutter_app/unit/view/yearly_stat_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/unit/repository/unit_repository.dart';
import 'package:crm_flutter_app/unit/widget/revenue_chart_widget.dart';

class YearlyTargetSection extends StatefulWidget {
  const YearlyTargetSection({super.key});

  @override
  State<YearlyTargetSection> createState() => _YearlyTargetSectionState();
}

class _YearlyTargetSectionState extends State<YearlyTargetSection> {
  // Biến lưu trạng thái
  List<Map<String, dynamic>> _units = [];
  int? _selectedUnitId;
  List<YearlyStatModel> _stats = [];
  bool _isLoading = true;
  int _currentYear = DateTime.now().year;

  late UnitRepository _unitRepo;

  @override
  void initState() {
    super.initState();
    _unitRepo = UnitRepository(
      authRepository: RepositoryProvider.of<AuthRepository>(context),
    );
    _loadInitialData();
  }

  // 1. Tải danh sách Unit
  Future<void> _loadInitialData() async {
    try {
      final units = await _unitRepo.fetchSimpleUnits();
      if (units.isNotEmpty) {
        setState(() {
          _units = units;
          _selectedUnitId = units[0]['id']; // Mặc định chọn đơn vị đầu tiên
        });
        // Sau khi có ID, tải dữ liệu biểu đồ ngay
        _loadChartData();
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // 2. Tải dữ liệu biểu đồ theo Unit ID đang chọn
  Future<void> _loadChartData() async {
    if (_selectedUnitId == null) return;

    setState(() => _isLoading = true);
    try {
      final stats = await _unitRepo.fetchYearlyStats(
        _selectedUnitId!,
        _currentYear,
      );
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        // Nếu lỗi hoặc chưa có data thì tạo data rỗng
        _stats = List.generate(
          12,
          (i) => YearlyStatModel(month: i + 1, target: 0, actual: 0),
        );
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- HEADER: Tiêu đề + Dropdown ---
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Tiến độ mục tiêu năm",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            // Dropdown chọn đơn vị
            if (_units.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: DropdownButton<int>(
                  value: _selectedUnitId,
                  underline: const SizedBox(), // Bỏ gạch chân mặc định
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.blue),
                  items:
                      _units.map((unit) {
                        return DropdownMenuItem<int>(
                          value: unit['id'],
                          child: Text(
                            unit['name'],
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        );
                      }).toList(),
                  onChanged: (val) {
                    if (val != null && val != _selectedUnitId) {
                      setState(() => _selectedUnitId = val);
                      _loadChartData(); // Reload biểu đồ khi chọn đơn vị khác
                    }
                  },
                ),
              ),
          ],
        ),

        const SizedBox(height: 15),

        // --- BODY: Biểu đồ ---
        _isLoading
            ? const SizedBox(
              height: 300,
              child: Center(child: CircularProgressIndicator()),
            )
            : RevenueChartWidget(year: _currentYear, stats: _stats),
      ],
    );
  }
}
