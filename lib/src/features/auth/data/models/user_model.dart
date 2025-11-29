import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    super.name,
    required super.token,
    required super.spikeToken,
    super.userDetail,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Expected response structure:
    // {
    //   "status": true,
    //   "code": 200,
    //   "data": {
    //     "token": "<jwt>",
    //     "spikeToken": "<spike-token>",
    //     "userDetail": { ... }
    //   },
    //   "message": "Login successful."
    // }
    final data = json['data'] as Map<String, dynamic>? ?? json;
    
    final userDetail = data['userDetail'] as Map<String, dynamic>?;
    final userId = userDetail?['id']?.toString() ?? 
                   userDetail?['_id']?.toString() ?? 
                   data['userId']?.toString() ?? 
                   '';
    final email = userDetail?['email']?.toString() ?? 
                  data['email']?.toString() ?? 
                  '';
    final name = userDetail?['name']?.toString() ?? 
                 userDetail?['fullName']?.toString() ?? 
                 userDetail?['username']?.toString();

    return UserModel(
      id: userId,
      email: email,
      name: name,
      token: data['token']?.toString() ?? '',
      spikeToken: data['spikeToken']?.toString() ?? '',
      userDetail: userDetail,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        if (name != null) 'name': name,
        'token': token,
        'spikeToken': spikeToken,
        if (userDetail != null) 'userDetail': userDetail,
      };
}
