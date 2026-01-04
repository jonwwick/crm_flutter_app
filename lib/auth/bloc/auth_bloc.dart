import 'package:crm_flutter_app/auth/bloc/auth_event.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<CheckAuthStatus>((event, emit) async {
      try {
        final token = await authRepository.getToken();
        final user = await authRepository.getCurrentUser(token!);

        if (token != null && token.isNotEmpty) {
          emit(AuthSuccess(token: token, user: user));
        } else {
          emit(AuthInitial());
        }
      } catch (e) {
        await authRepository.deleteToken();
        emit(AuthInitial());
      }
    });

    on<LoginButtonPressed>((event, emit) async {
      //Phát ra trạng thái login
      emit(AuthLoading());

      try {
        final token = await authRepository.login(event.email, event.password);
        // Nếu thành công
        await authRepository.persistToken(token);

        final user = await authRepository.getCurrentUser(token);

        emit(AuthSuccess(token: token, user: user));
      } catch (e) {
        emit(AuthFailure(error: e.toString()));
      }
    });

    on<RegisterButtonPressed>((event, emit) async {
      emit(AuthLoading());

      try {
        await authRepository.register(
          event.fullName,
          event.email,
          event.password,
        );
        emit(AuthSuccess_Register());
      } catch (e) {
        emit(AuthFailure(error: e.toString()));
      }
    });

    on<LogoutButtonPressed>((event, emit) async {
      await authRepository.deleteToken();
      emit(AuthInitial());
    });
  }
}
