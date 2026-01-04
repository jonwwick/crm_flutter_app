import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_stage_group_model.dart';
import 'package:equatable/equatable.dart';

abstract class OpportunityState extends Equatable {
  const OpportunityState();
  @override
  List<Object> get props => [];
}

class OpportunityInitial extends OpportunityState {}

class OpportunityCreationLoading extends OpportunityState {}

class OpportunityCreationSuccess extends OpportunityState {
  final Opportunity opportunity;

  const OpportunityCreationSuccess(this.opportunity);

  @override
  List<Object> get props => [opportunity];
}

class OpportunityCreationFailure extends OpportunityState {
  final String error;
  const OpportunityCreationFailure(this.error);
  @override
  List<Object> get props => [error];
}

class OpportunityListLoading extends OpportunityState {}

class OpportunityListLoadSuccess extends OpportunityState {
  final int totalCount;
  final double totalAmount; // Backend gửi số, dùng double cho an toàn
  final List<OpportunityStageGroup> stages;

  const OpportunityListLoadSuccess({
    required this.totalCount,
    required this.totalAmount,
    required this.stages,
  });

  @override
  List<Object> get props => [totalCount, totalAmount, stages];
}

class OpportunityListLoadFailure extends OpportunityState {
  final String error;
  const OpportunityListLoadFailure(this.error);
  @override
  List<Object> get props => [error];
}

class OpportunityDetailLoading extends OpportunityState {}

class OpportunityDetailLoadSuccess extends OpportunityState {
  final Opportunity opportunity; // Trả về 1 Cơ hội bán hàng duy nhất
  const OpportunityDetailLoadSuccess(this.opportunity);
  @override
  List<Object> get props => [opportunity];
}

class OpportunityDetailLoadFailure extends OpportunityState {
  final String error;
  const OpportunityDetailLoadFailure(this.error);
  @override
  List<Object> get props => [error];
}

class OpportunityUpdateLoading extends OpportunityState {}

// Trả về Opportunity đã được cập nhật
class OpportunityUpdateSuccess extends OpportunityState {
  final Opportunity opportunity;
  const OpportunityUpdateSuccess(this.opportunity);
  @override
  List<Object> get props => [opportunity];
}

class OpportunityUpdateFailure extends OpportunityState {
  final String error;
  const OpportunityUpdateFailure(this.error);
  @override
  List<Object> get props => [error];
}

class OpportunityProductAddLoading extends OpportunityState {}

// (Chúng ta sẽ dùng chung OpportunityUpdateSuccess vì nó trả về 1 Opportunity)
class OpportunityProductAddSuccess extends OpportunityState {
  final Opportunity opportunity;
  const OpportunityProductAddSuccess(this.opportunity);
  @override
  List<Object> get props => [opportunity];
}

class OpportunityProductAddFailure extends OpportunityState {
  final String error;
  const OpportunityProductAddFailure(this.error);
  @override
  List<Object> get props => [error];
}

class OpportunityDeleteLoading extends OpportunityState {}

class OpportunityDeleteSuccess extends OpportunityState {}

class OpportunityDeleteFailure extends OpportunityState {
  final String error;
  const OpportunityDeleteFailure(this.error);
  @override
  List<Object> get props => [error];
}
