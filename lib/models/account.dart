class Account {
  final String username;
  final String password;
  final String firstName;
  final String lastName;

  Account({
    required this.username,
    required this.password,
    required this.firstName,
    required this.lastName,
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'password': password,
      'first_name': firstName,
      'last_name': lastName,
    };
  }

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      username: map['username'] as String,
      password: map['password'] as String,
      firstName: map['first_name'] as String,
      lastName: map['last_name'] as String,
    );
  }
}

