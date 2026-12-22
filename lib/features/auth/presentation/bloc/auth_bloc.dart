import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/auth/domain/entity/user_entity.dart';
import 'package:pacak/features/auth/domain/usecases/check_auth_usease.dart';
import 'package:pacak/features/auth/domain/usecases/get_current_usecase.dart';
import 'package:pacak/features/auth/domain/usecases/google_login_usecase.dart';
import 'package:pacak/features/auth/domain/usecases/login_usecase.dart';
import 'package:pacak/features/auth/domain/usecases/logout_usecase.dart';
import 'package:pacak/features/auth/presentation/bloc/auth_event.dart';
import 'package:pacak/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUsecase loginUsecase;
  final GoogleLoginUsecase googleLoginUsecase;
  final LogoutUsecase logoutUsecase;
  final GetCurrentUsecase getCurrentUsecase;
  final CheckAuthUsecase checkAuthUsecase;

  AuthBloc({
    required this.loginUsecase,
    required this.googleLoginUsecase,
    required this.logoutUsecase,
    required this.getCurrentUsecase,
    required this.checkAuthUsecase,
  }) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthGoogleLoginRequested>(_onAuthGoogleLoginRequested);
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
    _emitAuthResult(result, emit);
  }

  FutureOr<void> _onAuthGoogleLoginRequested(
    AuthGoogleLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await googleLoginUsecase(NoParams());
    _emitAuthResult(result, emit);
  }

  void _emitAuthResult(
    Either<Failure, UserEntity> result,
    Emitter<AuthState> emit,
  ) {
    result.fold(
      (failure) {
        if (failure is AuthCancelledFailure) {
          emit(AuthUnauthenticated());
          return;
        }

        String message = failure.message;
        if (failure is InvalidCredentialFailure) {
          message = 'Wrong email or password';
        } else if (failure is ServerFailure && failure.message.isEmpty) {
          message = 'Server Failure';
        }

        emit(AuthError(message: message));
      },
      (user) {
        emit(AuthAuthenticated(userEntity: user));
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
