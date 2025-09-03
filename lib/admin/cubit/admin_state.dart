part of 'admin_cubit.dart';

@immutable
sealed class AdminState {}

final class AdminInitial extends AdminState {}

class AdminLoading extends AdminState {}

class AdminLoaded extends AdminState {
  final List<UserModel> users;

  AdminLoaded(this.users);
}

class AdminError extends AdminState {
  final String message;

  AdminError(this.message);
}

final class ProfileDeletingLoading extends AdminState {}

final class ProfileDeletingSuccess extends AdminState {}

final class ProfileDeletingFailure extends AdminState {
  final String message;

  ProfileDeletingFailure(this.message);
}
