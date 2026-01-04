import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_event.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_state.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/models/sector_model.dart';
import 'package:crm_flutter_app/features/customer/repositories/customer_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Định nghĩa số lượng item mỗi trang
const int _customerLimit = 20; // Bạn có thể đổi số này

class CustomerBloc extends Bloc<CustomerEvent, CustomerState> {
  final CustomerRepository customerRepository;
  CustomerBloc({required this.customerRepository}) : super(CustomerInitial()) {
    on<CreateCustomer>(_onCreateCustomer);
    on<FetchSectors>(_onFetchSectors);
    on<FetchIndustries>(_onFetchIndustries);
    on<FetchCustomers>(_onFetchCustomers, transformer: droppable());
    on<ResetCustomers>(_onResetCustomers);
    on<UpdateCustomer>(_onUpdateCustomer);
    on<DeleteCustomer>(_onDeleteCustomer);
    on<FetchCustomerDetail>(_onFetchCustomerDetail);
    on<LinkContactsToCustomer>(_onLinkContactsToCustomer);
    on<LinkOpportunitiesToCustomer>(_onLinkOpportunitiesToCustomer);
    on<LinkOrdersToCustomer>(_onLinkOrdersToCustomer);
    on<UnlinkOrderFromCustomer>(_onUnlinkOrderFromCustomer);
    on<UnlinkOpportunityFromCustomer>(_onUnlinkOpportunityFromCustomer);
    on<UnlinkContactFromCustomer>(_onUnlinkContactFromCustomer);
  }

  Future<void> _onUnlinkOrderFromCustomer(
    UnlinkOrderFromCustomer event,
    Emitter<CustomerState> emit,
  ) async {
    try {
      // Gọi Repo để gỡ
      await customerRepository.unlinkOrder(event.orderId);

      // Reload lại chi tiết khách hàng để cập nhật danh sách & số liệu
      add(FetchCustomerDetail(event.customerId));

      // (Optional) Có thể emit state thông báo
    } catch (e) {
      emit(CustomerUpdateFailure(e.toString())); // Hoặc tạo state lỗi riêng
    }
  }

  Future<void> _onUnlinkOpportunityFromCustomer(
    UnlinkOpportunityFromCustomer event,
    Emitter<CustomerState> emit,
  ) async {
    try {
      await customerRepository.unlinkOpportunity(event.opportunityId);
      add(FetchCustomerDetail(event.customerId));
    } catch (e) {
      emit(CustomerUpdateFailure(e.toString()));
    }
  }

  Future<void> _onUnlinkContactFromCustomer(
    UnlinkContactFromCustomer event,
    Emitter<CustomerState> emit,
  ) async {
    try {
      await customerRepository.unlinkContact(event.contactId);
      add(FetchCustomerDetail(event.customerId));
    } catch (e) {
      emit(CustomerUpdateFailure(e.toString()));
    }
  }

  Future<void> _onLinkOrdersToCustomer(
    LinkOrdersToCustomer event,
    Emitter<CustomerState> emit,
  ) async {
    try {
      // Gọi repo (sẽ tạo ở bước 3)
      await customerRepository.linkOrdersToCustomer(
        event.customerId,
        event.orderIds,
      );

      // Reload lại chi tiết Customer để cập nhật danh sách đơn hàng và KPI
      add(FetchCustomerDetail(event.customerId));
    } catch (e) {
      emit(CustomerDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onLinkOpportunitiesToCustomer(
    LinkOpportunitiesToCustomer event,
    Emitter<CustomerState> emit,
  ) async {
    try {
      // Gọi repo (sẽ tạo ở bước 4)
      await customerRepository.linkOpportunitiesToCustomer(
        event.customerId,
        event.opportunityIds,
      );

      // Reload lại chi tiết Customer để cập nhật danh sách
      add(FetchCustomerDetail(event.customerId));
    } catch (e) {
      emit(CustomerDetailLoadFailure(e.toString())); // Hoặc tạo state lỗi riêng
    }
  }

  Future<void> _onLinkContactsToCustomer(
    LinkContactsToCustomer event,
    Emitter<CustomerState> emit,
  ) async {
    try {
      // Gọi hàm repository (sẽ tạo ở bước 3)
      await customerRepository.linkContactsToCustomer(
        event.customerId,
        event.contactIds,
      );

      // Reload lại chi tiết Customer để cập nhật danh sách liên hệ
      add(FetchCustomerDetail(event.customerId));

      // (Optional) Emit một state thông báo nếu cần, nhưng thường FetchDetail sẽ emit DetailLoadSuccess
    } catch (e) {
      emit(CustomerDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onFetchCustomerDetail(
    FetchCustomerDetail event,
    Emitter<CustomerState> emit,
  ) async {
    emit(CustomerDetailLoading());
    try {
      final customer = await customerRepository.fetchCustomerDetail(event.id);
      emit(CustomerDetailLoadSuccess(customer));
    } catch (e) {
      emit(CustomerDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onUpdateCustomer(
    UpdateCustomer event,
    Emitter<CustomerState> emit,
  ) async {
    emit(CustomerUpdateLoading());
    try {
      final updatedCustomer = await customerRepository.updateCustomer(
        event.customerId,
        event.customerData,
      );
      emit(CustomerUpdateSuccess(updatedCustomer));
    } catch (e) {
      emit(CustomerUpdateFailure(e.toString().replaceFirst("Exception: ", "")));
    }
  }

  // === HÀM XỬ LÝ DELETE ===
  Future<void> _onDeleteCustomer(
    DeleteCustomer event,
    Emitter<CustomerState> emit,
  ) async {
    emit(CustomerDeleteLoading());
    try {
      await customerRepository.deleteCustomer(event.customerId);
      emit(CustomerDeleteSuccess());
    } catch (e) {
      emit(CustomerDeleteFailure(e.toString().replaceFirst("Exception: ", "")));
    }
  }

  void _onResetCustomers(ResetCustomers event, Emitter<CustomerState> emit) {
    emit(CustomerInitial());
  }

  Future<void> _onFetchCustomers(
    FetchCustomers event,
    Emitter<CustomerState> emit,
  ) async {
    final currentState = state;

    // Tải lần đầu hoặc "Làm mới" (Pull-to-refresh)
    if (event.isRefreshing || currentState is! CustomerLoadSuccess) {
      emit(CustomerLoading()); // Hiển thị vòng quay loading toàn màn hình
      try {
        final result = await customerRepository.getCustomers(
          page: 1,
          limit: _customerLimit,
          search: event.searchTerm,
          fromDate: event.fromDate,
          toDate: event.toDate,
          hasOrders: event.hasOrders,
        );
        final customers = result['customers'] as List<Customer>;
        final totalItems = result['totalItems'] as int;

        emit(
          CustomerLoadSuccess(
            customers: customers,
            totalCount: totalItems,
            page: 1,

            // Kiểm tra xem đã tải hết ngay từ trang đầu tiên chưa
            hasReachedMax: customers.length >= totalItems,
          ),
        );
      } catch (e) {
        emit(CustomerLoadFailure(e.toString().replaceFirst("Exception: ", "")));
      }
      return;
    }

    // Tải thêm (Cuộn vô hạn)
    // Chỉ tải thêm nếu state hiện tại là Success và chưa tải hết
    if (currentState is CustomerLoadSuccess && !currentState.hasReachedMax) {
      try {
        final nextPage = currentState.page + 1;
        final result = await customerRepository.getCustomers(
          page: nextPage,
          limit: _customerLimit,
          search: event.searchTerm,
        );
        final newCustomers = result['customers'] as List<Customer>;
        final totalItems = result['totalItems'] as int;

        emit(
          currentState.copyWith(
            // Nối danh sách mới vào danh sách cũ
            customers: List.of(currentState.customers)..addAll(newCustomers),
            totalCount: totalItems,
            page: nextPage,
            // Kiểm tra xem đã tải hết dữ liệu chưa
            hasReachedMax:
                (currentState.customers.length + newCustomers.length) >=
                totalItems,
          ),
        );
      } catch (e) {
        // Nếu tải thêm thất bại, không làm gì cả (vẫn giữ state cũ)
        // Bạn có thể emit một state lỗi nhỏ ở đây nếu muốn
        print("Lỗi khi tải thêm khách hàng: $e");
      }
    }
  }

  Future<void> _onCreateCustomer(
    CreateCustomer event,
    Emitter<CustomerState> emit,
  ) async {
    emit(CustomerCreationLoading());
    try {
      final newCustomer = await customerRepository.createCustomer(
        event.customerData,
      );
      emit(CustomerCreationSuccess(newCustomer));
    } catch (e) {
      emit(CustomerCreationFailure(e.toString()));
    }
  }

  Future<void> _onFetchSectors(
    FetchSectors event,
    Emitter<CustomerState> emit,
  ) async {
    emit(CustomerFormLoading());
    try {
      final sectors = await customerRepository.getSectors();
      emit(CustomerFormLoadSuccess(sectors: sectors));
    } catch (e) {
      emit(CustomerFormLoadFailure(e.toString()));
    }
  }

  Future<void> _onFetchIndustries(
    FetchIndustries event,
    Emitter<CustomerState> emit,
  ) async {
    try {
      List<Sector> currentSectors = [];
      if (state is CustomerFormLoadSuccess) {
        currentSectors = (state as CustomerFormLoadSuccess).sectors;
      }
      final industries = await customerRepository.getIndustriesBySector(
        event.sectorId,
      );
      emit(
        CustomerFormLoadSuccess(
          sectors: currentSectors,
          industries: industries,
        ),
      );
    } catch (e) {
      emit(CustomerFormLoadFailure(e.toString()));
    }
  }
}
