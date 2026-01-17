class Currency {
  final int id;
  final String code;
  final String symbol;
  final String name;
  final bool isDefault;

  Currency({
    required this.id,
    required this.code,
    required this.symbol,
    required this.name,
    this.isDefault = false,
  });

  factory Currency.fromJson(Map<String, dynamic> json) {
    return Currency(
      id: json['id'] ?? 0,
      code: json['code'] ?? 'INR',
      symbol: json['symbol'] ?? '₹',
      name: json['name'] ?? 'Indian Rupee',
      isDefault: json['is_default'] == true || json['isDefault'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'symbol': symbol,
      'name': name,
      'isDefault': isDefault,
    };
  }
}
