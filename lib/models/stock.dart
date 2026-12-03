class Stock {
  final String symbol;
  final String companyName;
  final int previousClosePaise;
  final int pricePaise;

  const Stock({
    required this.symbol,
    required this.companyName,
    required this.previousClosePaise,
    required this.pricePaise,
  });

  int get changePaise => pricePaise - previousClosePaise;

  double get changePercent =>
      (changePaise / previousClosePaise) * 100;

  bool get isPositive => changePaise >= 0;

  Stock copyWith({int? pricePaise}) {
    return Stock(
      symbol: symbol,
      companyName: companyName,
      previousClosePaise: previousClosePaise,
      pricePaise: pricePaise ?? this.pricePaise,
    );
  }
}