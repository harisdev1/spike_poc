import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../../features/auth/domain/entities/user.dart';

@lazySingleton
class SessionService {
  SessionService(this._storage);

  final FlutterSecureStorage _storage;
  static const _userKey = 'user_session';

  Future<void> saveUser(User user) async {
    final json = jsonEncode({
      'id': user.id,
      'email': user.email,
      'name': user.name,
      'token': user.token,
      'spikeToken': user.spikeToken,
      'userDetail': user.userDetail,
    });
    await _storage.write(key: _userKey, value: json);
  }

  Future<User?> getUser() async {
    final json = await _storage.read(key: _userKey);
    if (json == null) return null;

    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return User(
        id: map['id'] as String? ?? '',
        email: map['email'] as String? ?? '',
        name: map['name'] as String?,
        token: map['token'] as String? ?? '',
        spikeToken: map['spikeToken'] as String? ?? '',
        userDetail: map['userDetail'] as Map<String, dynamic>?,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _userKey);
  }

  Future<bool> hasSession() async {
    final user = await getUser();
    return user != null;
  }
}

