class Account {
  final String email;
  final String name;
  final DateTime createdAt;

  const Account({
    required this.email,
    required this.name,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'name': name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    email: json['email'] as String,
    name: json['name'] as String,
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
  );

  @override
  String toString() => 'Account(email: $email, name: $name)';
}
