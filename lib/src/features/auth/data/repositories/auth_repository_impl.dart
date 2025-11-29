import 'package:injectable/injectable.dart';
import 'package:spike_poc/src/core/services/session_service.dart';

import '../../domain/entities/login_request.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource, this._sessionService);

  final AuthRemoteDataSource _remoteDataSource;
  final SessionService _sessionService;

  @override
  Future<User> login(LoginRequest request) async {
    final userModel = await _remoteDataSource.login(request);
    final user = User(
      id: userModel.id,
      email: userModel.email,
      name: userModel.name,
      token: userModel.token,
      spikeToken: userModel.spikeToken,
      userDetail: userModel.userDetail,
    );
    await _sessionService.saveUser(user);
    return user;
  }

  @override
  Future<void> logout() async {
    await _sessionService.clearSession();
  }
}
