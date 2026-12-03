import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'watchlist.dart';

class WatchlistStorage {
  static const String _storageKey = '021_trading_watchlists';

  Future<List<Watchlist>> loadWatchlists() async {
    final prefs = await SharedPreferences.getInstance();

    final storedData = prefs.getString(_storageKey);

    if (storedData == null || storedData.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(storedData);

      return decoded
          .map(
            (item) => Watchlist.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } catch (error) {
      return [];
    }
  }

  Future<void> saveWatchlists(List<Watchlist> watchlists) async {
    final prefs = await SharedPreferences.getInstance();

    final encodedData = jsonEncode(
      watchlists.map((watchlist) => watchlist.toJson()).toList(),
    );

    await prefs.setString(_storageKey, encodedData);
  }
}