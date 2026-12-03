import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import '../models/stock.dart';

class MarketProvider extends ChangeNotifier {
  static const int tickIntervalMs = 20;

  final Random _random = Random();
  Timer? _timer;
  int _tickIndex = 0;

  final Map<String, Stock> _stocks = {
    'RELIANCE': Stock(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries',
      previousClosePaise: 125000,
      pricePaise: 125000,
    ),
    'TCS': Stock(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services',
      previousClosePaise: 320000,
      pricePaise: 320000,
    ),
    'INFY': Stock(
      symbol: 'INFY',
      companyName: 'Infosys Limited',
      previousClosePaise: 150000,
      pricePaise: 150000,
    ),
    'HDFCBANK': Stock(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank',
      previousClosePaise: 180000,
      pricePaise: 180000,
    ),
    'ICICIBANK': Stock(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank',
      previousClosePaise: 135000,
      pricePaise: 135000,
    ),
    'SBIN': Stock(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      previousClosePaise: 85000,
      pricePaise: 85000,
    ),
    'ITC': Stock(
      symbol: 'ITC',
      companyName: 'ITC Limited',
      previousClosePaise: 45000,
      pricePaise: 45000,
    ),
    'LT': Stock(
      symbol: 'LT',
      companyName: 'Larsen & Toubro',
      previousClosePaise: 380000,
      pricePaise: 380000,
    ),
    'BHARTIARTL': Stock(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel',
      previousClosePaise: 165000,
      pricePaise: 165000,
    ),
    'AXISBANK': Stock(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank',
      previousClosePaise: 110000,
      pricePaise: 110000,
    ),
  };

  List<String> get symbols => _stocks.keys.toList();

  Stock getStock(String symbol) => _stocks[symbol]!;

  void startMarketFeed() {
    if (_timer != null) return;

    _timer = Timer.periodic(
      const Duration(milliseconds: tickIntervalMs),
      (_) {
        final symbol = symbols[_tickIndex % symbols.length];
        _tickIndex++;

        final stock = _stocks[symbol]!;

        // Simulate a price movement of 1–10 paise.
        final movement = _random.nextInt(10) + 1;
        final direction = _random.nextBool() ? 1 : -1;

        final newPrice = max(
  1,
  stock.pricePaise + (movement * direction),
).toInt();

        _stocks[symbol] = stock.copyWith(
          pricePaise: newPrice,
        );

        notifyListeners();
      },
    );
  }

  void stopMarketFeed() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    stopMarketFeed();
    super.dispose();
  }
}