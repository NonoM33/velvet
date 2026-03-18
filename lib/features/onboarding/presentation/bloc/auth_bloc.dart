import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:velvet/features/onboarding/domain/entities/user.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    // Simulate auth validation
    if (event.email.isEmpty || event.password.isEmpty) {
      emit(const AuthError(message: 'Identifiants invalides.'));
      return;
    }

    // Mock successful authentication
    final mockUser = User(
      id: const Uuid().v4(),
      firstName: 'Sophie',
      lastName: 'Martin',
      email: event.email,
      loyaltyPoints: 1250,
      loyaltyLevel: 'silver',
    );

    emit(AuthAuthenticated(user: mockUser));
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future<void>.delayed(const Duration(milliseconds: 1400));

    // Mock successful registration
    final newUser = User(
      id: const Uuid().v4(),
      firstName: event.firstName,
      lastName: event.lastName,
      email: event.email,
      loyaltyPoints: 0,
      loyaltyLevel: 'green',
    );

    emit(AuthAuthenticated(user: newUser));
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future<void>.delayed(const Duration(milliseconds: 400));
    emit(const AuthUnauthenticated());
  }
}
