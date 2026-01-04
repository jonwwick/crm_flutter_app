import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crm_flutter_app/features/contact/repository/contact_repository.dart';
import 'contact_event.dart';
import 'contact_state.dart';

class ContactBloc extends Bloc<ContactEvent, ContactState> {
  final ContactRepository contactRepository;

  ContactBloc({required this.contactRepository}) : super(ContactInitial()) {
    // Đăng ký các handler
    on<FetchContacts>(_onFetchContacts);
    on<FetchContactDetail>(_onFetchContactDetail);
    on<UpdateContact>(_onUpdateContact);
    on<DeleteContact>(_onDeleteContact);
    on<CreateContact>(_onCreateContact);
    on<UpdateContactRoles>(_onUpdateContactRoles);
    on<LinkOrdersToContact>(_onLinkOrdersToContact);
    on<LinkOpportunitiesToContact>(_onLinkOpportunitiesToContact);
    on<UnlinkOrderFromContact>(_onUnlinkOrderFromContact);
    on<UnlinkOpportunityFromContact>(_onUnlinkOpportunityFromContact);
  }

  Future<void> _onUnlinkOrderFromContact(
    UnlinkOrderFromContact event,
    Emitter<ContactState> emit,
  ) async {
    try {
      await contactRepository.unlinkOrder(event.orderId);
      // Reload lại chi tiết contact
      add(FetchContactDetail(event.contactId));
    } catch (e) {
      emit(ContactDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onUnlinkOpportunityFromContact(
    UnlinkOpportunityFromContact event,
    Emitter<ContactState> emit,
  ) async {
    try {
      await contactRepository.unlinkOpportunity(
        event.contactId,
        event.opportunityId,
      );
      add(FetchContactDetail(event.contactId));
    } catch (e) {
      emit(ContactDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onLinkOpportunitiesToContact(
    LinkOpportunitiesToContact event,
    Emitter<ContactState> emit,
  ) async {
    try {
      // Gọi hàm repository (sẽ tạo ở bước 4)
      await contactRepository.linkOpportunitiesToContact(
        event.contactId,
        event.opportunityIds,
      );

      // Reload lại chi tiết contact để cập nhật danh sách
      add(FetchContactDetail(event.contactId));

      // (Optional) Có thể emit state thông báo thành công tạm thời nếu muốn
    } catch (e) {
      emit(ContactDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onLinkOrdersToContact(
    LinkOrdersToContact event,
    Emitter<ContactState> emit,
  ) async {
    try {
      await contactRepository.linkOrdersToContact(
        event.contactId,
        event.orderIds,
      );
      // Sau khi link xong, reload lại chi tiết contact để cập nhật list đơn hàng
      add(FetchContactDetail(event.contactId));
      // Có thể emit state success để hiện thông báo
    } catch (e) {
      emit(ContactDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onUpdateContactRoles(
    UpdateContactRoles event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactRoleUpdateLoading()); // Có thể dùng chung ContactUpdateLoading
    try {
      await contactRepository.updateContactRoles(event.contactId, event.roles);
      emit(ContactRoleUpdateSuccess());
    } catch (e) {
      emit(ContactRoleUpdateFailure(e.toString()));
    }
  }

  // --- Handlers ---
  Future<void> _onCreateContact(
    CreateContact event,
    Emitter<ContactState> emit,
  ) async {
    print('🔵 [ContactBloc] _onCreateContact called'); // ✅ THÊM LOG
    emit(ContactCreationLoading());
    try {
      final createdContact = await contactRepository.createContact(event.data);

      emit(ContactCreationSuccess(createdContact));
    } catch (e) {
      print('❌ [ContactBloc] Error: $e'); // ✅ THÊM LOG
      emit(ContactCreationFailure(e.toString()));
    }
  }

  Future<void> _onFetchContacts(
    FetchContacts event,
    Emitter<ContactState> emit,
  ) async {
    try {
      if (event.page == 1) emit(ContactLoading());

      final result = await contactRepository.fetchContacts(
        page: event.page,
        limit: event.limit,
        searchTerm: event.searchTerm,
      );
      List<Contact> newContacts = result['contacts'];

      if (state is ContactLoadSuccess && event.page > 1) {
        final currentContacts = (state as ContactLoadSuccess).contacts;
        newContacts = [...currentContacts, ...newContacts];
      }

      emit(
        ContactLoadSuccess(
          contacts: newContacts,
          totalCount: result['totalItems'],
        ),
      );
    } catch (e) {
      emit(ContactLoadFailure(e.toString()));
    }
  }

  Future<void> _onFetchContactDetail(
    FetchContactDetail event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactDetailLoading());
    try {
      // Giả định bạn sẽ thêm hàm fetchContactDetail vào repository
      final contact = await contactRepository.fetchContactDetail(event.id);
      emit(ContactDetailLoadSuccess(contact));
    } catch (e) {
      emit(ContactDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onUpdateContact(
    UpdateContact event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactUpdateLoading());
    try {
      // Giả định bạn sẽ thêm hàm updateContact vào repository
      await contactRepository.updateContact(event.id, event.data);
      emit(ContactUpdateSuccess());
    } catch (e) {
      emit(ContactUpdateFailure(e.toString()));
    }
  }

  Future<void> _onDeleteContact(
    DeleteContact event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactDeleteLoading());
    try {
      // Giả định bạn sẽ thêm hàm deleteContact vào repository
      await contactRepository.deleteContact(event.id);
      emit(ContactDeleteSuccess());
    } catch (e) {
      emit(ContactDeleteFailure(e.toString()));
    }
  }
}
