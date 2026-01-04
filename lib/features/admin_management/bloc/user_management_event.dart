abstract class UserEvent {}

class LoadUsersEvent extends UserEvent {}

class UpdateUserEvent extends UserEvent {
  final int userId;
  final String newRole;
  final String newStatus;
  UpdateUserEvent(this.userId, this.newRole, this.newStatus);
}
