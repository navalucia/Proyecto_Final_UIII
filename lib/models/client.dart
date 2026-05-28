class Client {
  final String id;
  final String name;
  final String phone;

  Client({
    required this.id,
    required this.name,
    required this.phone,
  });

  factory Client.fromMap(String id, Map<String, dynamic> map) => Client(
    id: id,
    name: map['name'] ?? '',
    phone: map['phone'] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'phone': phone,
  };
}
