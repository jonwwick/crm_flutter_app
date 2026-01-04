import 'package:crm_flutter_app/features/admin_management/bloc/user_management_event.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_state.dart';
import 'package:crm_flutter_app/features/admin_management/repository/user_management_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserManagementBloc extends Bloc<UserEvent, UserState> {
  final UserManagementRepository repository;

  UserManagementBloc({required this.repository}) : super(UserLoading()) {
    on<LoadUsersEvent>((event, emit) async {
      emit(UserLoading());
      try {
        final users = await repository.fetchUsers();
        emit(UserLoaded(users));
      } catch (e) {
        emit(UserError(e.toString()));
      }
    });

    on<UpdateUserEvent>((event, emit) async {
      try {
        await repository.updateUser(
          event.userId,
          event.newRole,
          event.newStatus,
        );
        // Sau khi update thành công, load lại danh sách để UI cập nhật
        add(LoadUsersEvent());
      } catch (e) {
        emit(UserError("Cập nhật thất bại: $e"));
      }
    });
  }
}
