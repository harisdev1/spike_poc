import 'package:equatable/equatable.dart';

import '../../domain/entities/login_request.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested(this.request);

  final LoginRequest request;

  @override
  List<Object?> get props => [request];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthCheckSessionRequested extends AuthEvent {
  const AuthCheckSessionRequested();
}

