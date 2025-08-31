class Category {
  final int? id;
  final String username;
  final String name;
  final String type; // 'expense' or 'income'

  Category({
    this.id,
    required this.username,
    required this.name,
    required this.type,  // Make it required to avoid nulls
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'username': username,
        'name': name,
        'type': type,
      };

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      username: map['username'] as String,
      name: map['name'] as String,
      type: map['type'] as String,  // Read type from DB
    );
  }
}
