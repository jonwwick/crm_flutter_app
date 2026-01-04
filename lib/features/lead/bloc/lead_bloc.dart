import 'dart:io';

import 'package:crm_flutter_app/features/lead/bloc/ead_event.dart';
import 'package:crm_flutter_app/features/lead/model/lead_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_state.dart';
import 'package:crm_flutter_app/features/lead/repository/lead_repository.dart';

class LeadBloc extends Bloc<LeadEvent, LeadState> {
  final LeadRepository leadRepository;
  File? lastPreviewedFile;

  LeadBloc({required this.leadRepository}) : super(LeadInitial()) {
    on<FetchLeads>(_onFetchLeads);
    on<CreateLead>(_onCreateLead);
    on<ConfirmImportLeads>(_onConfirmImportLeads);
    on<UpdateLead>(_onUpdateLead);
    on<FetchLeadDetail>(_onFetchLeadDetail);
    on<DeleteLead>(_onDeleteLead);
    on<PreviewImportLeads>(_onPreviewImportLeads);
  }

  Future<void> _onPreviewImportLeads(
    PreviewImportLeads event,
    Emitter<LeadState> emit,
  ) async {
    lastPreviewedFile = event.file;
    emit(LeadImportLoading());
    try {
      final result = await leadRepository.previewLeads(event.file);

      if (result['preview'] != null && result['preview'] is List) {
        emit(
          LeadImpotPreviewSuccess(
            result['preview'] as List<dynamic>,
            result['message'] ?? 'Phân tích file thành công',
          ),
        );
      } else {
        throw Exception(result['message'] ?? 'Lỗi phân tích file');
      }
    } catch (e) {
      emit(
        LeadImportPreviewFailure(e.toString().replaceFirst("Exception: ", "")),
      );
    }
  }

  Future<void> _onDeleteLead(DeleteLead event, Emitter<LeadState> emit) async {
    try {
      emit(LeadDeleteLoading());
      await leadRepository.deleteLead(event.leadId);
      emit(LeadDeleteSuccess(event.leadId));
    } catch (e) {
      print('❌ [LeadBloc] Lỗi xóa lead: $e');
      emit(LeadDeleteFailure(e.toString()));
    }
  }

  Future<void> _onFetchLeadDetail(
    FetchLeadDetail event,
    Emitter<LeadState> emit,
  ) async {
    try {
      print('🔄 [LeadBloc] Bắt đầu fetch lead detail cho ID: ${event.leadId}');

      emit(LeadDetailLoading());
      final lead = await leadRepository.getLeadById(event.leadId);
      print('✅ [LeadBloc] Fetch thành công: ${lead.fullName}');

      emit(LeadDetailLoadSuccess(lead));
    } catch (e) {
      print('❌ [LeadBloc] Lỗi fetch lead detail: $e');
      emit(LeadDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onUpdateLead(UpdateLead event, Emitter<LeadState> emit) async {
    emit(LeadUpdateLoading());

    try {
      final updatedLead = await leadRepository.updateLead(
        event.leadId,
        event.leadData,
      );
      emit(LeadUpdateSuccess(updatedLead));
    } catch (e) {
      emit(LeadUpdateFailure(e.toString().replaceFirst("Exception: ", "")));
    }
  }

  Future<void> _onConfirmImportLeads(
    ConfirmImportLeads event,
    Emitter<LeadState> emit,
  ) async {
    emit(LeadImportLoading());
    try {
      final result = await leadRepository.confirmImportLeads(event.file);
      print(
        "--- Dữ liệu trả về từ Repository (Import): $result",
      ); // Giữ log này lại

      // Kiểm tra xem kết quả có lỗi không (dựa vào key 'errors' hoặc 'message')
      if (result['errors'] != null && (result['errors'] as List).isNotEmpty) {
        emit(
          LeadImportFailure(
            result['message'] ?? 'Import có lỗi.',
            errors: result['errors'],
            successCount:
                result['successfulImports'] ?? 0, // Lấy trực tiếp từ Map
          ),
        );
      } else if (result['message'] != null &&
          !(result['message'] as String).toLowerCase().contains('thành công')) {
        // Trường hợp lỗi chung không có 'errors'
        emit(
          LeadImportFailure(
            result['message'],
            errors: [],
            successCount: result['successfulImports'] ?? 0,
          ),
        );
      } else {
        emit(LeadImportSuccess(result['successfulImports'] ?? 0));
        add(const FetchLeads());
      }
    } catch (e) {
      // Bắt các lỗi khác từ Repository (ví dụ lỗi mạng ném ra)
      emit(LeadImportFailure(e.toString().replaceFirst("Exception: ", "")));
    }
  }

  Future<void> _onFetchLeads(FetchLeads event, Emitter<LeadState> emit) async {
    final currentState = state;

    // ✅ Nếu đang tải thêm
    if (event.isLoadMore && currentState is LeadLoadSuccess) {
      if (currentState.hasReachedMax) return;

      emit(currentState.copyWith(isLoadingMore: true));

      try {
        final nextPage = currentState.currentPage + 1;
        final result = await leadRepository.getLeads(
          page: nextPage,
          search: event.searchTerm,
        );

        final newLeads = result['leads'] as List<Lead>;
        final totalItems = result['totalItems'] as int;

        emit(
          LeadLoadSuccess(
            [...currentState.leads, ...newLeads],
            totalItems,
            currentPage: nextPage,
            hasReachedMax: newLeads.isEmpty,
          ),
        );
      } catch (e) {
        emit(LeadLoadFailure(e.toString()));
      }
      return;
    }

    // ✅ Tải lần đầu hoặc refresh
    emit(LeadLoading());
    try {
      final result = await leadRepository.getLeads(
        page: 1,
        search: event.searchTerm,
      );
      final leads = result['leads'] as List<Lead>;
      final totalItems = result['totalItems'] as int;

      emit(
        LeadLoadSuccess(
          leads,
          totalItems,
          currentPage: 1,
          hasReachedMax: leads.length >= totalItems,
        ),
      );
    } catch (e) {
      emit(LeadLoadFailure(e.toString()));
    }
  }

  // === HÀM XỬ LÝ TẠO LEAD ===
  Future<void> _onCreateLead(CreateLead event, Emitter<LeadState> emit) async {
    emit(LeadCreationLoading());
    try {
      final newLead = await leadRepository.createLead(event.leadData);
      emit(LeadCreationSuccess(newLead));
    } catch (e) {
      emit(
        LeadCreationFailure(e.toString().replaceFirst("Exception: ", "")),
      ); // Loại bỏ "Exception: "
    }
  }
}
