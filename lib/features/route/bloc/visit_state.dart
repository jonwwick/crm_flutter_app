import 'package:crm_flutter_app/features/route/model/visit_model.dart';

abstract class VisitState {}

class VisitInitial extends VisitState {}

class VisitLoading extends VisitState {}

class VisitFailure extends VisitState {
  final String error;
  VisitFailure(this.error);
}

class VisitCheckInSuccess extends VisitState {
  final int visitId; // Quan trọng: Cần ID để check-out
  VisitCheckInSuccess(this.visitId);
}

class VisitCheckOutSuccess extends VisitState {}

class VisitedListLoading extends VisitState {}

class VisitedListLoaded extends VisitState {
  final List<Visit> visits;
  final DateTime date; // Để lưu lại ngày đang xem

  VisitedListLoaded({required this.visits, required this.date});

  @override
  List<Object> get props => [visits, date];
}

class VisitedListFailure extends VisitState {
  final String error;
  VisitedListFailure(this.error);
}
