import 'dart:io';

import 'package:crm_flutter_app/features/lead/model/lead_model.dart';
import 'package:equatable/equatable.dart';

abstract class LeadEvent extends Equatable {
  const LeadEvent();
  @override
  List<Object?> get props => [];
}

class FetchLeads extends LeadEvent {
  final String? searchTerm;
  final bool isLoadMore;
  const FetchLeads({this.searchTerm, this.isLoadMore = false});
  @override
  List<Object?> get props => [searchTerm, isLoadMore];
}

class CreateLead extends LeadEvent {
  final Map<String, dynamic> leadData;
  const CreateLead(this.leadData);
  @override
  List<Object> get props => [leadData];
}

class ConfirmImportLeads extends LeadEvent {
  final File file;
  const ConfirmImportLeads(this.file);
  @override
  List<Object> get props => [file];
}

class PreviewImportLeads extends LeadEvent {
  final File file;
  const PreviewImportLeads(this.file);
  @override
  List<Object> get props => [file];
}

class UpdateLead extends LeadEvent {
  final int leadId;
  final Map<String, dynamic> leadData;
  const UpdateLead(this.leadId, this.leadData);
  @override
  List<Object> get props => [leadId, leadData];
}

class FetchLeadDetail extends LeadEvent {
  final int leadId;

  const FetchLeadDetail(this.leadId);

  @override
  List<Object> get props => [leadId];
}

class DeleteLead extends LeadEvent {
  final int leadId;

  const DeleteLead(this.leadId);

  @override
  List<Object> get props => [leadId];
}
