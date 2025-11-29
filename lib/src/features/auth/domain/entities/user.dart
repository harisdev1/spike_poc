import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.email,
    this.name,
    required this.token,
    required this.spikeToken,
    this.userDetail,
  });

  final String id;
  final String email;
  final String? name;
  final String token; // JWT token
  final String spikeToken; // Used for nutrition API calls
  final Map<String, dynamic>? userDetail; // Additional user details from API

  @override
  List<Object?> get props => [id, email, name, token, spikeToken, userDetail];
}

