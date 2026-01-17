class Person {
  final int id;
  final String name;
  final String? email;
  final String? phone;

  Person({required this.id, required this.name, this.email, this.phone});

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      email: json['email'],
      phone: json['phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'phone': phone};
  }
}
