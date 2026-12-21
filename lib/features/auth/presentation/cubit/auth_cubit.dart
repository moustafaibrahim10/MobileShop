import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/authenticated_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/logout.dart';
import '../../domain/usecases/register_manager_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final RegisterManagerUseCase registerManagerUseCase;
  final AuthRepository authRepository;

  AuthCubit({
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.getCurrentUserUseCase,
    required this.registerManagerUseCase,
    required this.authRepository,
  }) : super(AuthInitial());

  Future<void> checkAuthStatus() async {
    emit(AuthLoading());
    try {
      final cachedUser = await getCurrentUserUseCase();
      if (cachedUser == null) {
        emit(Unauthenticated());
        return;
      }
      try {
        final profileUser = await authRepository.getProfile();
        _emitUserStatusState(profileUser);
      } catch (_) {
        _emitUserStatusState(cachedUser);
      }
    } catch (_) {
      await logoutUseCase();
      emit(Unauthenticated());
    }
  }

  Future<void> login({required String username, required String password}) async {
    emit(AuthLoading());
    try {
      final user = await loginUseCase(username: username, password: password);
      _emitUserStatusState(user);
    } catch (e) {
      if (e is Failure) {
        emit(AuthError(e.message));
      } else {
        emit(AuthError(e.toString().replaceAll('Exception: ', '')));
      }
    }
  }

  Future<void> registerManager({
    required String fullName,
    required String username,
    required String password,
    required String shopName,
  }) async {
    emit(AuthLoading());
    try {
      final user = await registerManagerUseCase(
        fullName: fullName,
        username: username,
        password: password,
        shopName: shopName,
      );
      _emitUserStatusState(user);
    } catch (e) {
      if (e is Failure) {
        emit(AuthError(e.message));
      } else {
        emit(AuthError(e.toString().replaceAll('Exception: ', '')));
      }
    }
  }

  void _emitUserStatusState(AuthenticatedUser user) {
    switch (user.status) {
      case UserStatus.active:
        emit(Authenticated(user));
        break;
      case UserStatus.pending:
        emit(AuthPendingApproval(user));
        break;
      case UserStatus.rejected:
        emit(AuthRejected(user));
        break;
      case UserStatus.suspended:
        emit(AuthSuspended(user));
        break;
    }
  }

  Future<void> logout() async {
    emit(AuthLoading());
    try {
      await logoutUseCase();
      emit(Unauthenticated());
    } catch (_) {
      emit(Unauthenticated());
    }
  }

  void forceUnauthenticated() {
    emit(Unauthenticated());
  }
}
