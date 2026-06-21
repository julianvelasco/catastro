import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import 'auth_event.dart';
export 'auth_state.dart';
import 'auth_state.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../../../injection_container.dart' as di;

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;

  AuthBloc({required this.loginUseCase, required this.registerUseCase})
      : super(Unauthenticated()) {
    on<AppStarted>((event, emit) async {
      // En un inicio simple, no hay usuario autenticado
      emit(Unauthenticated());
    });
    on<LoggedIn>((event, emit) async {
      emit(AuthLoading());
      final result = await loginUseCase.call(event.email, event.password);
      result.fold((failure) => emit(Unauthenticated()),
          (user) => emit(Authenticated(user)));
    });
    on<LoggedOut>((event, emit) async {
      emit(Unauthenticated());
    });
  }
}
