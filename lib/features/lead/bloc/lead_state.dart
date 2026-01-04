import 'dart:io';

import 'package:crm_flutter_app/features/lead/model/lead_model.dart';
import 'package:equatable/equatable.dart';

abstract class LeadState extends Equatable {
  const LeadState();
  @override
  List<Object?> get props => [];
}

class LeadInitial extends LeadState {}

class LeadLoading extends LeadState {}

class LeadLoadSuccess extends LeadState {
  final List<Lead> leads;
  final int totalCount;
  final int currentPage; // ✅ Thêm
  final bool hasReachedMax; // ✅ Thêm
  final bool isLoadingMore;

  const LeadLoadSuccess(
    this.leads,
    this.totalCount, {
    this.currentPage = 1,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  @override
  List<Object> get props => [
    leads,
    totalCount,
    currentPage,
    hasReachedMax,
    isLoadingMore,
  ];

  LeadLoadSuccess copyWith({
    List<Lead>? leads,
    int? totalCount,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return LeadLoadSuccess(
      leads ?? this.leads,
      totalCount ?? this.totalCount,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class LeadLoadFailure extends LeadState {
  final String error;
  const LeadLoadFailure(this.error);

  @override
  List<Object> get props => [error];
}

class LeadCreationLoading extends LeadState {}

class LeadCreationSuccess extends LeadState {
  final Lead newLead; // Có thể trả về Lead vừa tạo nếu cần
  const LeadCreationSuccess(this.newLead);
  @override
  List<Object> get props => [newLead];
}

class LeadCreationFailure extends LeadState {
  final String error;
  const LeadCreationFailure(this.error);
  @override
  List<Object> get props => [error];
}

class LeadImportLoading extends LeadState {}

//Lead Import
class LeadImportSuccess extends LeadState {
  final int successCount;
  const LeadImportSuccess(this.successCount);
  @override
  List<Object> get props => [successCount];
}

class LeadImportFailure extends LeadState {
  final String message;
  final List<dynamic>? errors; // Danh sách lỗi chi tiết từ backend
  final int? successCount;
  const LeadImportFailure(this.message, {this.errors, this.successCount});
  @override
  List<Object?> get props => [message, errors, successCount];
}

class LeadImportPreviewLoading extends LeadState {}

class LeadImpotPreviewSuccess extends LeadState {
  final List<dynamic> previewData;
  final String message;
  const LeadImpotPreviewSuccess(this.previewData, this.message);
  @override
  List<Object> get props => [previewData, message];
}

class LeadImportPreviewFailure extends LeadState {
  final String error;
  const LeadImportPreviewFailure(this.error);
  @override
  List<Object> get props => [error];
}

class LeadUpdateLoading extends LeadState {}

class LeadUpdateSuccess extends LeadState {
  final Lead updatedLead; // trả về server Lead đã cập nhật
  const LeadUpdateSuccess(this.updatedLead);
  @override
  List<Object> get props => [updatedLead];
}

class LeadUpdateFailure extends LeadState {
  final String error;
  const LeadUpdateFailure(this.error);
  @override
  List<Object> get props => [error];
}

class LeadDetailLoading extends LeadState {}

class LeadDetailLoadSuccess extends LeadState {
  final Lead lead;

  const LeadDetailLoadSuccess(this.lead);

  @override
  List<Object> get props => [lead];
}

class LeadDetailLoadFailure extends LeadState {
  final String error;

  const LeadDetailLoadFailure(this.error);

  @override
  List<Object> get props => [error];
}

class LeadDeleteLoading extends LeadState {
  @override
  List<Object> get props => [];
}

class LeadDeleteSuccess extends LeadState {
  final int deletedLeadId;

  const LeadDeleteSuccess(this.deletedLeadId);
  @override
  List<Object> get props => [deletedLeadId];
}

class LeadDeleteFailure extends LeadState {
  final String error;

  const LeadDeleteFailure(this.error);

  @override
  List<Object> get props => [error];
}
