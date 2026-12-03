class Order {
  final String id;
  final String symbol;
  final String side;
  final int quantity;
  final int executionPricePaise;
  final int totalPaise;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
    required this.totalPaise,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side,
    'quantity': quantity,
    'executionPricePaise': executionPricePaise,
    'totalPaise': totalPaise,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: json['side'] as String,
      quantity: json['quantity'] as int,
      executionPricePaise: json['executionPricePaise'] as int,
      totalPaise: json['totalPaise'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}