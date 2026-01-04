import 'package:crm_flutter_app/features/opportunity/model/opportunity_stage_group_model.dart';
import 'package:crm_flutter_app/features/opportunity/repositories/opportunity_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'opportunity_event.dart';
import 'opportunity_state.dart';

class OpportunityBloc extends Bloc<OpportunityEvent, OpportunityState> {
  final OpportunityRepository opportunityRepository;

  OpportunityBloc({required this.opportunityRepository})
    : super(OpportunityInitial()) {
    on<CreateOpportunity>(_onCreateOpportunity);
    on<FetchOpportunities>(_onFetchOpportunities);
    on<FetchOpportunityDetail>(_onFetchOpportunityDetail);
    on<UpdateOpportunity>(_onUpdateOpportunity);
    on<AddProductToOpportunity>(_onAddProductToOpportunity);
    on<UpdateProductInOpportunity>(_onUpdateProductInOpportunity);
    on<RemoveProductFromOpportunity>(_onRemoveProductFromOpportunity);
    on<AddListProductsToOpportunity>(_onAddListProductsToOpportunity);
    on<DeleteOpportunity>(_onDeleteOpportunity);
    on<LinkOrdersToOpportunity>(_onLinkOrdersToOpportunity);
    on<LinkContactsToOpportunity>(_onLinkContactsToOpportunity);
    on<UnlinkOrderFromOpportunity>(_onUnlinkOrderFromOpportunity);
    on<UnlinkContactFromOpportunity>(_onUnlinkContactFromOpportunity);
  }

  Future<void> _onUnlinkOrderFromOpportunity(
    UnlinkOrderFromOpportunity event,
    Emitter<OpportunityState> emit,
  ) async {
    try {
      await opportunityRepository.unlinkOrder(event.orderId);
      // Reload lại chi tiết cơ hội
      add(FetchOpportunityDetail(event.opportunityId));
    } catch (e) {
      emit(
        OpportunityDetailLoadFailure(e.toString()),
      ); // Hoặc tạo state lỗi riêng
    }
  }

  Future<void> _onUnlinkContactFromOpportunity(
    UnlinkContactFromOpportunity event,
    Emitter<OpportunityState> emit,
  ) async {
    try {
      await opportunityRepository.unlinkContact(
        event.opportunityId,
        event.contactId,
      );
      add(FetchOpportunityDetail(event.opportunityId));
    } catch (e) {
      emit(OpportunityDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onLinkContactsToOpportunity(
    LinkContactsToOpportunity event,
    Emitter<OpportunityState> emit,
  ) async {
    try {
      // Gọi repo (sẽ tạo ở bước 4)
      await opportunityRepository.linkContactsToOpportunity(
        event.opportunityId,
        event.contactIds,
      );

      // Reload lại chi tiết để cập nhật danh sách
      add(FetchOpportunityDetail(event.opportunityId));
    } catch (e) {
      emit(OpportunityDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onLinkOrdersToOpportunity(
    LinkOrdersToOpportunity event,
    Emitter<OpportunityState> emit,
  ) async {
    try {
      // Gọi hàm repository (sẽ tạo ở bước 3)
      await opportunityRepository.linkOrdersToOpportunity(
        event.opportunityId,
        event.orderIds,
      );

      // Reload lại chi tiết để cập nhật danh sách đơn hàng
      add(FetchOpportunityDetail(event.opportunityId));

      // (Optional) Emit state success để hiện snackbar nếu muốn
    } catch (e) {
      // Dùng chung state failure hoặc tạo riêng
      emit(OpportunityDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onAddListProductsToOpportunity(
    AddListProductsToOpportunity event,
    Emitter<OpportunityState> emit,
  ) async {
    // Bạn có thể tạo state riêng OpportunityProductAdding nếu muốn
    // Ở đây dùng lại state loading chung hoặc tạo mới tùy bạn
    emit(OpportunityCreationLoading());

    try {
      // Cách 1: Gọi song song (Nhanh hơn, nhưng cần backend chịu tải tốt)
      // Chạy tất cả các request cùng lúc
      await Future.wait(
        event.productsData.map((data) {
          // Gọi hàm repo thêm 1 sản phẩm (giữ nguyên logic repo cũ)
          return opportunityRepository.addProductToOpportunity(
            event.opportunityId,
            data,
          );
        }),
      );

      // Sau khi thêm xong tất cả, lấy lại dữ liệu chi tiết mới nhất
      final updatedOpportunity = await opportunityRepository
          .fetchOpportunityDetail(event.opportunityId);

      // Emit Success ĐÚNG 1 LẦN
      emit(OpportunityProductAddSuccess(updatedOpportunity));
    } catch (e) {
      emit(OpportunityUpdateFailure(e.toString()));
    }
  }

  Future<void> _onUpdateProductInOpportunity(
    UpdateProductInOpportunity event,
    Emitter<OpportunityState> emit,
  ) async {
    emit(OpportunityUpdateLoading());
    try {
      final updatedOpportunity = await opportunityRepository
          .updateProductInOpportunity(
            event.opportunityId,
            event.productId,
            event.data,
          );
      emit(OpportunityUpdateSuccess(updatedOpportunity));
    } catch (e) {
      emit(OpportunityUpdateFailure(e.toString()));
    }
  }

  Future<void> _onRemoveProductFromOpportunity(
    RemoveProductFromOpportunity event,
    Emitter<OpportunityState> emit,
  ) async {
    emit(OpportunityUpdateLoading()); // Dùng chung state
    try {
      final updatedOpportunity = await opportunityRepository
          .removeProductFromOpportunity(event.opportunityId, event.junctionId);
      emit(OpportunityUpdateSuccess(updatedOpportunity));
    } catch (e) {
      emit(OpportunityUpdateFailure(e.toString()));
    }
  }

  Future<void> _onAddProductToOpportunity(
    AddProductToOpportunity event,
    Emitter<OpportunityState> emit,
  ) async {
    try {
      final updatedOpportunity = await opportunityRepository
          .addProductToOpportunity(event.opportunityId, event.data);
      // Gửi state Success KÈM THEO data mới
      emit(OpportunityUpdateSuccess(updatedOpportunity));
    } catch (e) {
      emit(OpportunityUpdateFailure(e.toString()));
    }
  }

  Future<void> _onUpdateOpportunity(
    UpdateOpportunity event,
    Emitter<OpportunityState> emit,
  ) async {
    emit(OpportunityUpdateLoading());
    try {
      final updatedOpportunity = await opportunityRepository.updateOpportunity(
        event.id,
        event.data,
      );
      // Gửi state Success KÈM THEO data mới
      emit(OpportunityUpdateSuccess(updatedOpportunity));
    } catch (e) {
      emit(OpportunityUpdateFailure(e.toString()));
    }
  }

  Future<void> _onFetchOpportunityDetail(
    FetchOpportunityDetail event,
    Emitter<OpportunityState> emit,
  ) async {
    emit(OpportunityDetailLoading());
    try {
      final opportunity = await opportunityRepository.fetchOpportunityDetail(
        event.id,
      );
      emit(OpportunityDetailLoadSuccess(opportunity));
    } catch (e) {
      emit(OpportunityDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onFetchOpportunities(
    FetchOpportunities event,
    Emitter<OpportunityState> emit,
  ) async {
    // Chỉ emit Loading nếu là lần đầu hoặc refresh (để tránh đè dialog)
    if (event.isRefreshing || state is OpportunityInitial) {
      emit(OpportunityListLoading());
    }

    try {
      final result = await opportunityRepository.fetchOpportunities(
        searchTerm: event.searchTerm,
        customerId: event.customerId,
        leadId: event.leadId,
        fromDate: event.fromDate,
        toDate: event.toDate,
        stage: event.stage,
      );

      final List<OpportunityStageGroup> stages = result['stages'];
      double calculatedTotalAmount = 0.0;

      // Parse số tiền (amount) một cách an toàn
      for (final group in stages) {
        // Lặp qua từng Cơ hội bán hàng (opportunity) trong nhóm đó
        for (final opp in group.opportunities) {
          // Lặp qua từng hàng hóa (product) trong Cơ hội bán hàng đó
          if (opp.products.isNotEmpty) {
            for (final product in opp.products) {
              // Cộng totalAmount của hàng hóa (đã bao gồm thuế, CK, số lượng)
              calculatedTotalAmount += (product.totalAmount ?? 0);
            }
          } else {
            // (DỰ PHÒNG): Nếu Cơ hội bán hàng không có hàng hóa, cộng `amount` của chính Cơ hội bán hàng đó
            calculatedTotalAmount += (opp.amount ?? 0);
          }
        }
      }
      emit(
        OpportunityListLoadSuccess(
          stages: result['stages'],
          totalCount: result['totalCount'],
          totalAmount: calculatedTotalAmount,
        ),
      );
    } catch (e) {
      emit(OpportunityListLoadFailure(e.toString()));
    }
  }

  Future<void> _onCreateOpportunity(
    CreateOpportunity event,
    Emitter<OpportunityState> emit,
  ) async {
    emit(OpportunityCreationLoading());
    try {
      final newOpportunity = await opportunityRepository.createOpportunity(
        event.opportunityData,
      );
      emit(OpportunityCreationSuccess(newOpportunity));
    } catch (e) {
      emit(OpportunityCreationFailure(e.toString()));
    }
  }

  Future<void> _onDeleteOpportunity(
    DeleteOpportunity event,
    Emitter<OpportunityState> emit,
  ) async {
    emit(OpportunityDeleteLoading());
    try {
      await opportunityRepository.deleteOpportunity(event.id);
      emit(OpportunityDeleteSuccess());
    } catch (e) {
      emit(OpportunityDeleteFailure(e.toString()));
    }
  }
}
