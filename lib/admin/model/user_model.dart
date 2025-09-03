/// user_id : "Qb3wO0Jgd4fkHhOJUQxI6Twj4ZU2"
/// created_at : "2025-08-27T19:50:25.439335+00:00"
/// phone : "01018872983"
/// user_name : "Youssef Esmail "
/// email : "youssefemail19@gmail.com"
/// last_login : "2025-08-27T22:50:23.983234+00:00"
/// is_admin : false

class UserModel {
  UserModel({
    String? userId,
    String? createdAt,
    String? phone,
    String? userName,
    String? email,
    String? lastLogin,
    bool? isAdmin,
  }) {
    _userId = userId;
    _createdAt = createdAt;
    _phone = phone;
    _userName = userName;
    _email = email;
    _lastLogin = lastLogin;
    _isAdmin = isAdmin;
  }

  UserModel.fromJson(dynamic json) {
    _userId = json['user_id'];
    _createdAt = json['created_at'];
    _phone = json['phone'];
    _userName = json['user_name'];
    _email = json['email'];
    _lastLogin = json['last_login'];
    _isAdmin = json['is_admin'];
  }

  String? _userId;
  String? _createdAt;
  String? _phone;
  String? _userName;
  String? _email;
  String? _lastLogin;
  bool? _isAdmin;

  UserModel copyWith({
    String? userId,
    String? createdAt,
    String? phone,
    String? userName,
    String? email,
    String? lastLogin,
    bool? isAdmin,
  }) =>
      UserModel(
        userId: userId ?? _userId,
        createdAt: createdAt ?? _createdAt,
        phone: phone ?? _phone,
        userName: userName ?? _userName,
        email: email ?? _email,
        lastLogin: lastLogin ?? _lastLogin,
        isAdmin: isAdmin ?? _isAdmin,
      );

  String? get userId => _userId;

  String? get createdAt => _createdAt;

  String? get phone => _phone;

  String? get userName => _userName;

  String? get email => _email;

  String? get lastLogin => _lastLogin;

  bool? get isAdmin => _isAdmin;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['user_id'] = _userId;
    map['created_at'] = _createdAt;
    map['phone'] = _phone;
    map['user_name'] = _userName;
    map['email'] = _email;
    map['last_login'] = _lastLogin;
    map['is_admin'] = _isAdmin;
    return map;
  }
}
