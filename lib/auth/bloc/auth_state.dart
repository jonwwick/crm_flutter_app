import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}

//Trạng thái ban đầu, chưa xác thực
class AuthInitial extends AuthState {}

//Trạng thái đang xử lý đăng nhập (để hiển thị loading)
class AuthLoading extends AuthState {}

//Trạng thái đã xác thực thành công
class AuthSuccess extends AuthState {
  final String token;
  final UserModel? user; // ✅ Thêm trường user

  const AuthSuccess({required this.token, this.user});

  @override
  List<Object> get props => [token];
}

//Trạng thái xác thực thất bại
class AuthFailure extends AuthState {
  final String error;

  const AuthFailure({required this.error});

  List<Object> get props => [error];
}

class AuthSuccess_Register extends AuthState {}
