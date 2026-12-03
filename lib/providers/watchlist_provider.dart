import 'package:flutter/foundation.dart';

import '../models/watchlist.dart';
import '../models/watchlist_storage.dart';

class WatchlistProvider extends ChangeNotifier {
  final WatchlistStorage _storage = WatchlistStorage();

  List<Watchlist> _watchlists = [];
  bool _isLoading = true;

  List<Watchlist> get watchlists => List.unmodifiable(_watchlists);
  bool get isLoading => _isLoading;

  Future<void> loadWatchlists() async {
    _isLoading = true;
    notifyListeners();

    try {
      _watchlists = await _storage.loadWatchlists();

      if (_watchlists.isEmpty) {
        _watchlists = [
          Watchlist(
            id: 'default',
            name: 'My Watchlist',
            symbols: ['RELIANCE', 'TCS', 'INFY'],
          ),
        ];

        await _save();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createWatchlist(String name) async {
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) return;

    _watchlists.add(
      Watchlist(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmedName,
      ),
    );

    await _saveAndNotify();
  }

  Future<void> renameWatchlist(String id, String newName) async {
    final trimmedName = newName.trim();

    if (trimmedName.isEmpty) return;

    final index = _watchlists.indexWhere((item) => item.id == id);

    if (index == -1) return;

    _watchlists[index].name = trimmedName;

    await _saveAndNotify();
  }

  Future<void> deleteWatchlist(String id) async {
    _watchlists.removeWhere((item) => item.id == id);

    await _saveAndNotify();
  }

  Future<void> addStock(String watchlistId, String symbol) async {
    final index = _watchlists.indexWhere(
      (item) => item.id == watchlistId,
    );

    if (index == -1) return;

    final watchlist = _watchlists[index];

    if (watchlist.symbols.contains(symbol)) return;

    watchlist.symbols.add(symbol);

    await _saveAndNotify();
  }

  Future<void> removeStock(
    String watchlistId,
    String symbol,
  ) async {
    final index = _watchlists.indexWhere(
      (item) => item.id == watchlistId,
    );

    if (index == -1) return;

    _watchlists[index].symbols.remove(symbol);

    await _saveAndNotify();
  }

  Future<void> reorderStocks(
    String watchlistId,
    int oldIndex,
    int newIndex,
  ) async {
    final index = _watchlists.indexWhere(
      (item) => item.id == watchlistId,
    );

    if (index == -1) return;

    final symbols = _watchlists[index].symbols;

    if (oldIndex < 0 ||
        oldIndex >= symbols.length ||
        newIndex < 0 ||
        newIndex > symbols.length) {
      return;
    }


    final symbol = symbols.removeAt(oldIndex);
    symbols.insert(newIndex, symbol);

    await _saveAndNotify();
  }

  Future<void> _save() async {
    await _storage.saveWatchlists(_watchlists);
  }

  Future<void> _saveAndNotify() async {
    await _save();
    notifyListeners();
  }
}