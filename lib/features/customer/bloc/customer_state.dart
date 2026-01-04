import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/models/industry_model.dart';
import 'package:crm_flutter_app/features/customer/models/sector_model.dart';
import 'package:equatable/equatable.dart';

abstract class CustomerState extends Equatable {
  const CustomerState();
  @override
  List<Object> get props => [];
}

class CustomerInitial extends CustomerState {}

class CustomerCreationLoading extends CustomerState {}

class CustomerCreationSuccess extends CustomerState {
  final Customer customer;
  const CustomerCreationSuccess(this.customer);
  @override
  List<Object> get props => [customer];
}

class CustomerCreationFailure extends CustomerState {
  final String error;
  const CustomerCreationFailure(this.error);
  @override
  List<Object> get props => [error];
}

// Trạng thái đang tải dữ liệu cho form (lĩnh vực, ngành nghề...)
class CustomerFormLoading extends CustomerState {}

class CustomerFormLoadSuccess extends CustomerState {
  final List<Sector> sectors;
  final List<Industry> industries;

  const CustomerFormLoadSuccess({
    this.sectors = const [],
    this.industries = const [],
  });

  CustomerFormLoadSuccess copyWith({
    List<Sector>? sectors,
    List<Industry>? industries,
  }) {
    return CustomerFormLoadSuccess(
      sectors: sectors ?? this.sectors,
      industries: industries ?? this.industries,
    );
  }

  @override
  List<Object> get props => [sectors, industries];
}

class CustomerFormLoadFailure extends CustomerState {
  final String error;
  const CustomerFormLoadFailure(this.error);
  @override
  List<Object> get props => [error];
}

class CustomerLoading extends CustomerState {}

class CustomerLoadSuccess extends CustomerState {
  final List<Customer> customers;
  final int totalCount;
  final int page; // Trang hiện tại đã tải
  final bool hasReachedMax; // Cờ báo đã tải hết dữ liệu

  const CustomerLoadSuccess({
    this.customers = const [],
    this.totalCount = 0,
    this.page = 1,
    this.hasReachedMax = false,
  });

  // copyWith giúp tạo state mới dựa trên state cũ
  CustomerLoadSuccess copyWith({
    List<Customer>? customers,
    int? totalCount,
    int? page,
    bool? hasReachedMax,
  }) {
    return CustomerLoadSuccess(
      customers: customers ?? this.customers,
      totalCount: totalCount ?? this.totalCount,
      page: page ?? this.page,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object> get props => [customers, totalCount, page, hasReachedMax];
}

class CustomerLoadFailure extends CustomerState {
  final String error;

  const CustomerLoadFailure(this.error);

  @override
  List<Object> get props => [error];
}

// === THÊM STATE CHO UPDATE ===
class CustomerUpdateLoading extends CustomerState {}

class CustomerUpdateSuccess extends CustomerState {
  final Customer updatedCustomer; // Trả về KH đã cập nhật
  const CustomerUpdateSuccess(this.updatedCustomer);
  @override
  List<Object> get props => [updatedCustomer];
}

class CustomerUpdateFailure extends CustomerState {
  final String error;
  const CustomerUpdateFailure(this.error);
  @override
  List<Object> get props => [error];
}

// === THÊM STATE CHO DELETE ===
class CustomerDeleteLoading extends CustomerState {}

class CustomerDeleteSuccess extends CustomerState {}

class CustomerDeleteFailure extends CustomerState {
  final String error;
  const CustomerDeleteFailure(this.error);
  @override
  List<Object> get props => [error];
}

// --- CÁC STATE MỚI CHO VIỆC TẢI/CẬP NHẬT CHI TIẾT ---
class CustomerDetailLoading extends CustomerState {}

class CustomerDetailLoadSuccess extends CustomerState {
  final Customer customer;
  const CustomerDetailLoadSuccess(this.customer);
  @override
  List<Object> get props => [customer];
}

class CustomerDetailLoadFailure extends CustomerState {
  final String error;
  const CustomerDetailLoadFailure(this.error);
  @override
  List<Object> get props => [error];
}
