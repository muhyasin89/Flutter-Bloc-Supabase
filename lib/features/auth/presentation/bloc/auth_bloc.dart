import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/auth/domain/usecases/check_auth_usease.dart';
import 'package:pacak/features/auth/domain/usecases/get_current_usecase.dart';
import 'package:pacak/features/auth/domain/usecases/login_usecase.dart';
import 'package:pacak/features/auth/domain/usecases/logout_usecase.dart';
import 'package:pacak/features/auth/presentation/bloc/auth_event.dart';
import 'package:pacak/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUsecase loginUsecase;
  final LogoutUsecase logoutUsecase;
  final GetCurrentUsecase getCurrentUsecase;
  final CheckAuthUsecase checkAuthUsecase;

  AuthBloc({
    required this.loginUsecase,
    required this.logoutUsecase,
    required this.getCurrentUsecase,
    required this.checkAuthUsecase,
  }) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
  }

  FutureOr<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await checkAuthUsecase(NoParams());

    await result.fold(
      (left) {
        emit(AuthUnauthenticated());
      },
      (right) async {
        if (right) {
          final userResult = await getCurrentUsecase(NoParams());

          userResult.fold(
            (l) {
              emit(AuthUnauthenticated());
            },
            (r) {
              if (r != null) {
                emit(AuthAuthenticated(userEntity: r));
              } else {
                emit(AuthUnauthenticated());
              }
            },
          );
        } else {
          emit(AuthUnauthenticated());
        }
      },
    );
  }

  FutureOr<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await loginUsecase(
      LoginParams(email: event.email, password: event.password),
    );

    result.fold(
      (l) {
        String message = 'Auth Error';

        if (l is InvalidCredentialFailure) {
          message = 'Wrong email or password';
        } else if (l is ServerFailure) {
          message = 'Server Failure';
        }

        emit(AuthError(message: message));
      },
      (r) {
        emit(AuthAuthenticated(userEntity: r));
      },
    );
  }

  FutureOr<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await logoutUsecase(NoParams());

    result.fold(
      (l) {
        emit(AuthError(message: 'Logout Error'));
      },
      (r) {
        emit(AuthUnauthenticated());
      },
    );
  }
}
