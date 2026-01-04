abstract class UnitEvent {}

class LoadUnits extends UnitEvent {}

class SelectUnit extends UnitEvent {
  final int id;
  SelectUnit(this.id);
}

class CreateUnitEvent extends UnitEvent {
  final String name;
  final String code;
  CreateUnitEvent(this.name, this.code);
}

class AddMemberEvent extends UnitEvent {
  final int unitId;
  final int userId;
  AddMemberEvent(this.unitId, this.userId);
}

class SetTargetEvent extends UnitEvent {
  final int unitId;
  final int month;
  final int year;
  final double amount;
  SetTargetEvent(this.unitId, this.month, this.year, this.amount);
}

class LoadUnitTargetsEvent extends UnitEvent {
  final int month;
  final int year;
  LoadUnitTargetsEvent(this.month, this.year);
}

class SaveBatchTargetsEvent extends UnitEvent {
  final int unitId;
  final int month;
  final int year;
  final double monthAmount;
  final double quarterAmount;
  final double yearAmount;

  SaveBatchTargetsEvent({
    required this.unitId,
    required this.month,
    required this.year,
    required this.monthAmount,
    required this.quarterAmount,
    required this.yearAmount,
  });
}

class LoadMemberTargetsEvent extends UnitEvent {
  final int unitId;
  final int month;
  final int year;
  LoadMemberTargetsEvent(this.unitId, this.month, this.year);
}

// Sự kiện lưu KPI cho 1 nhân viên
class SaveMemberTargetEvent extends UnitEvent {
  final int unitId;
  final int userId;
  final int month;
  final int year;
  final double monthAmount;
  final double quarterAmount;
  final double yearAmount;

  SaveMemberTargetEvent({
    required this.unitId,
    required this.userId,
    required this.month,
    required this.year,
    required this.monthAmount,
    required this.quarterAmount,
    required this.yearAmount,
  });
}

class LoadYearlyStatsEvent extends UnitEvent {
  final int unitId;
  final int year;
  LoadYearlyStatsEvent(this.unitId, this.year);
}
