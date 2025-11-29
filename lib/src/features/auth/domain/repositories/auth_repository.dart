import '../entities/login_request.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<User> login(LoginRequest request);

  Future<void> logout();
}
