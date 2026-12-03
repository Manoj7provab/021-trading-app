class Holding {
  final String symbol;
  final int quantity;
  final int averagePricePaise;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.averagePricePaise,
  });

  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'quantity': quantity,
    'averagePricePaise': averagePricePaise,
  };

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String,
      quantity: json['quantity'] as int,
      averagePricePaise: json['averagePricePaise'] as int,
    );
  }
}