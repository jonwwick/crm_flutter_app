import 'package:crm_flutter_app/features/activity/model/activity_model.dart';
import 'package:equatable/equatable.dart';

abstract class ActivityState extends Equatable {
  const ActivityState();
  @override
  List<Object> get props => [];
}

class ActivityInitial extends ActivityState {}

class ActivityLoading extends ActivityState {}

class ActivityLoadSuccess extends ActivityState {
  final List<Activity> activities;

  const ActivityLoadSuccess({this.activities = const []});

  @override
  List<Object> get props => [activities];
}

class ActivityLoadFailure extends ActivityState {
  final String error;
  const ActivityLoadFailure(this.error);
  @override
  List<Object> get props => [error];
}

class ActivityCreationLoading extends ActivityState {}

class ActivityCreationSuccess extends ActivityState {}

class ActivityCreationFailure extends ActivityState {
  final String error;
  const ActivityCreationFailure(this.error);
  @override
  List<Object> get props => [error];
}

class ActivityDetailLoading extends ActivityState {}

class ActivityDetailLoadSuccess extends ActivityState {
  final Activity activity;
  const ActivityDetailLoadSuccess(this.activity);
  @override
  List<Object> get props => [activity];
}

class ActivityDetailLoadFailure extends ActivityState {
  final String error;
  const ActivityDetailLoadFailure(this.error);
  @override
  List<Object> get props => [error];
}

class ActivityUpdateLoading extends ActivityState {}

class ActivityUpdateSuccess extends ActivityState {
  final Activity activity; // Trả về data mới
  const ActivityUpdateSuccess(this.activity);
  @override
  List<Object> get props => [activity];
}

class ActivityUpdateFailure extends ActivityState {
  final String error;
  const ActivityUpdateFailure(this.error);
  @override
  List<Object> get props => [error];
}
