import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/accounts.dart';

sealed class AuthEvent {}

class Submit extends AuthEvent {
  final String email, password;
  Submit(this.email, this.password);
}

class SignOut extends AuthEvent {}

sealed class AuthState {}

class Idle extends AuthState {}

class Busy extends AuthState {}

class Done extends AuthState {}

class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
}

abstract class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(Future<void> Function(AuthEvent) action) : super(Idle()) {
    on<AuthEvent>((event, emit) async {
      if (state is Busy) return;
      emit(Busy());
      try {
        await action(event);
        emit(Done());
      } on FirebaseAuthException catch (e) {
        emit(
          AuthFailure(switch (e.code) {
            'email-already-in-use' => 'Почта уже зарегистрирована',
            'weak-password' => 'Выберите более сложный пароль',
            'invalid-email' => 'Проверьте адрес почты',
            'invalid-credential' ||
            'wrong-password' ||
            'user-not-found' => 'Неверная почта или пароль',
            'too-many-requests' => 'Слишком много попыток. Попробуйте позже.',
            _ => 'Ошибка Firebase (${e.code})',
          }),
        );
      } on FormatException catch (e) {
        emit(AuthFailure(e.message));
      } catch (_) {
        emit(AuthFailure('Проверьте подключение к сети'));
      }
    });
  }
}

class LoginBloc extends AuthBloc {
  LoginBloc(Accounts accounts)
    : super((e) {
        final s = e as Submit;
        return accounts.login(s.email, s.password);
      });
}

class RegisterBloc extends AuthBloc {
  RegisterBloc(Accounts accounts)
    : super((e) {
        final s = e as Submit;
        return accounts.register(s.email, s.password);
      });
}

class LogoutBloc extends AuthBloc {
  LogoutBloc(Accounts accounts) : super((_) => accounts.logout());
}
