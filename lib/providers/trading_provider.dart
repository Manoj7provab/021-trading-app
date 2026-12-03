import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/holding.dart';
import '../models/order.dart';
import 'market_provider.dart';

class TradeResult {
  final Order? order;
  final String? error;

  const TradeResult.success(this.order) : error = null;

  const TradeResult.failure(this.error) : order = null;

  bool get isSuccess => order != null;
}

class TradingProvider extends ChangeNotifier {
  final MarketProvider marketProvider;

  TradingProvider({required this.marketProvider});

  static const String _walletKey = 'trading_wallet';
  static const String _holdingsKey = 'trading_holdings';
  static const String _ordersKey = 'trading_orders';

  // ₹1,00,000 = 10,000,000 paise.
  static const int initialBalancePaise = 10000000;

  int _balancePaise = initialBalancePaise;

  final Map<String, Holding> _holdings = {};
  final List<Order> _orders = [];

  bool _isLoaded = false;

  int get balancePaise => _balancePaise;

  bool get isLoaded => _isLoaded;

  List<Holding> get holdings =>
      List.unmodifiable(_holdings.values);

  List<Order> get orders =>
      List.unmodifiable(_orders);

  Holding? getHolding(String symbol) => _holdings[symbol];

  Future<void> loadTradingData() async {
    final prefs = await SharedPreferences.getInstance();

    _balancePaise =
        prefs.getInt(_walletKey) ?? initialBalancePaise;

    _holdings.clear();
    _orders.clear();

    final holdingsJson = prefs.getString(_holdingsKey);
    final ordersJson = prefs.getString(_ordersKey);

    if (holdingsJson != null) {
      final List<dynamic> data = jsonDecode(holdingsJson);

      for (final item in data) {
        final holding = Holding.fromJson(
          Map<String, dynamic>.from(item),
        );

        _holdings[holding.symbol] = holding;
      }
    }

    if (ordersJson != null) {
      final List<dynamic> data = jsonDecode(ordersJson);

      for (final item in data) {
        _orders.add(
          Order.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _saveTradingData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_walletKey, _balancePaise);

    await prefs.setString(
      _holdingsKey,
      jsonEncode(
        _holdings.values.map((item) => item.toJson()).toList(),
      ),
    );

    await prefs.setString(
      _ordersKey,
      jsonEncode(
        _orders.map((item) => item.toJson()).toList(),
      ),
    );
  }

  Future<TradeResult> placeOrder({
    required String symbol,
    required String side,
    required int quantity,
  }) async {
    if (!_isLoaded) {
      return const TradeResult.failure(
        'Trading data is still loading.',
      );
    }

    if (quantity <= 0) {
      return const TradeResult.failure(
        'Quantity must be greater than zero.',
      );
    }

    if (side != 'BUY' && side != 'SELL') {
      return const TradeResult.failure(
        'Invalid order type.',
      );
    }

    if (!marketProvider.symbols.contains(symbol)) {
      return const TradeResult.failure(
        'Invalid stock symbol.',
      );
    }

    // Always fetch the latest price at submission time.
    final stock = marketProvider.getStock(symbol);
    final int executionPrice = stock.pricePaise;

    final int totalPaise = executionPrice * quantity;

    if (side == 'BUY') {
      if (totalPaise > _balancePaise) {
        return const TradeResult.failure(
          'Insufficient wallet balance.',
        );
      }
    } else {
      final holding = _holdings[symbol];

      if (holding == null || quantity > holding.quantity) {
        return const TradeResult.failure(
          'Insufficient stock quantity.',
        );
      }
    }

    final order = Order(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      symbol: symbol,
      side: side,
      quantity: quantity,
      executionPricePaise: executionPrice,
      totalPaise: totalPaise,
      createdAt: DateTime.now(),
    );

    if (side == 'BUY') {
      _balancePaise -= totalPaise;

      final existing = _holdings[symbol];

      if (existing == null) {
        _holdings[symbol] = Holding(
          symbol: symbol,
          quantity: quantity,
          averagePricePaise: executionPrice,
        );
      } else {
        final newQuantity = existing.quantity + quantity;

        final newAveragePrice =
            ((existing.averagePricePaise * existing.quantity) +
                    totalPaise) ~/
                newQuantity;

        _holdings[symbol] = Holding(
          symbol: symbol,
          quantity: newQuantity,
          averagePricePaise: newAveragePrice,
        );
      }
    } else {
      _balancePaise += totalPaise;

      final existing = _holdings[symbol]!;

      final remainingQuantity = existing.quantity - quantity;

      if (remainingQuantity == 0) {
        _holdings.remove(symbol);
      } else {
        _holdings[symbol] = Holding(
          symbol: symbol,
          quantity: remainingQuantity,
          averagePricePaise: existing.averagePricePaise,
        );
      }
    }

    _orders.insert(0, order);

    await _saveTradingData();

    notifyListeners();

    return TradeResult.success(order);
  }
}