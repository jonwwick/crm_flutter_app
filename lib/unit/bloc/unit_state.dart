import 'package:crm_flutter_app/dashboard/repository/member_target.dart';
import 'package:crm_flutter_app/unit/model/unit_model.dart';
import 'package:crm_flutter_app/unit/model/unit_target_model.dart';
import 'package:crm_flutter_app/unit/view/yearly_stat_model.dart';

abstract class UnitState {}

class UnitLoading extends UnitState {}

class UnitListLoaded extends UnitState {
  final List<UnitModel> units;
  final UnitModel? selectedUnit; // Unit đang được chọn xem chi tiết
  UnitListLoaded(this.units, {this.selectedUnit});
}

class UnitError extends UnitState {
  final String message;
  UnitError(this.message);
}

class UnitTargetsLoaded extends UnitState {
  final List<UnitTargetModel> targets;
  final int month;
  final int year;
  UnitTargetsLoaded(this.targets, this.month, this.year);
}

class MemberTargetsLoaded extends UnitState {
  final List<MemberTargetModel> members;
  final int unitId;
  final int month;
  final int year;

  MemberTargetsLoaded({
    required this.members,
    required this.unitId,
    required this.month,
    required this.year,
  });
}

class YearlyStatsLoaded extends UnitState {
  final List<YearlyStatModel> stats;
  final int year;
  YearlyStatsLoaded(this.stats, this.year);
}
