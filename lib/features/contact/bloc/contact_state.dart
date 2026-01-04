import 'package:equatable/equatable.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';

abstract class ContactState extends Equatable {
  const ContactState();
  @override
  List<Object> get props => [];
}

class ContactInitial extends ContactState {}

// === Trạng thái tải danh sách ===
class ContactLoading extends ContactState {}

class ContactLoadSuccess extends ContactState {
  final List<Contact> contacts;
  final int totalCount;

  const ContactLoadSuccess({required this.contacts, required this.totalCount});

  @override
  List<Object> get props => [contacts, totalCount];
}

class ContactLoadFailure extends ContactState {
  final String error;
  const ContactLoadFailure(this.error);
  @override
  List<Object> get props => [error];
}

// === Trạng thái tải chi tiết ===
class ContactDetailLoading extends ContactState {}

class ContactDetailLoadSuccess extends ContactState {
  final Contact contact;
  const ContactDetailLoadSuccess(this.contact);
  @override
  List<Object> get props => [contact];
}

class ContactDetailLoadFailure extends ContactState {
  final String error;
  const ContactDetailLoadFailure(this.error);
  @override
  List<Object> get props => [error];
}

// === Trạng thái Cập nhật ===
class ContactUpdateLoading extends ContactState {}

class ContactUpdateSuccess extends ContactState {}

class ContactUpdateFailure extends ContactState {
  final String error;
  const ContactUpdateFailure(this.error);
  @override
  List<Object> get props => [error];
}

// === Trạng thái Xóa ===
class ContactDeleteLoading extends ContactState {}

class ContactDeleteSuccess extends ContactState {}

class ContactDeleteFailure extends ContactState {
  final String error;
  const ContactDeleteFailure(this.error);
  @override
  List<Object> get props => [error];
}

class ContactCreationLoading extends ContactState {}

class ContactCreationSuccess extends ContactState {
  final Contact contact;

  const ContactCreationSuccess(this.contact);

  @override
  List<Object> get props => [contact];
}

class ContactCreationFailure extends ContactState {
  final String error;
  const ContactCreationFailure(this.error);
  @override
  List<Object> get props => [error];
}

class ContactRoleUpdateLoading extends ContactState {}

class ContactRoleUpdateSuccess
    extends ContactState {} // Sẽ trigger reload Customer

class ContactRoleUpdateFailure extends ContactState {
  final String error;
  const ContactRoleUpdateFailure(this.error);
  @override
  List<Object> get props => [error];
}

// (Bạn có thể thêm các trạng thái cho Import nếu cần, tương tự LeadState)
