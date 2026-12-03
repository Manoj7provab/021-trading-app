import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/stock.dart';
import '../providers/market_provider.dart';
import '../providers/watchlist_provider.dart';
import 'buy_sell_ticket_screen.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  String? selectedWatchlistId;

  Future<String?> _showNameDialog(
    String title, {
    String initialName = '',
  }) async {
    final controller = TextEditingController(text: initialName);

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Watchlist name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                Navigator.pop(dialogContext, name);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();
    return result;
  }

  Future<void> _createWatchlist() async {
    final name = await _showNameDialog('Create Watchlist');

    if (!mounted || name == null) return;

    final provider = context.read<WatchlistProvider>();
    await provider.createWatchlist(name);

    if (!mounted) return;

    setState(() {
      selectedWatchlistId = provider.watchlists.last.id;
    });
  }

  Future<void> _renameWatchlist(String id, String oldName) async {
    final name = await _showNameDialog(
      'Rename Watchlist',
      initialName: oldName,
    );

    if (name == null || !mounted) return;

    await context.read<WatchlistProvider>().renameWatchlist(id, name);
  }

  Future<void> _deleteWatchlist(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Watchlist?'),
        content: const Text(
          'Are you sure you want to delete this watchlist?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await context.read<WatchlistProvider>().deleteWatchlist(id);

    if (!mounted) return;

    setState(() {
      if (selectedWatchlistId == id) {
        selectedWatchlistId = null;
      }
    });
  }

  Future<void> _addStock(String watchlistId) async {
    final market = context.read<MarketProvider>();
    final watchlist = context.read<WatchlistProvider>();

    final availableSymbols = market.symbols
        .where(
          (symbol) => !watchlist.watchlists
              .firstWhere((item) => item.id == watchlistId)
              .symbols
              .contains(symbol),
        )
        .toList();

    final selectedSymbol = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Stock'),
        content: SizedBox(
          width: 350,
          height: 350,
          child: availableSymbols.isEmpty
              ? const Center(
                  child: Text('All available stocks are already added.'),
                )
              : ListView.builder(
                  itemCount: availableSymbols.length,
                  itemBuilder: (context, index) {
                    final symbol = availableSymbols[index];
                    final stock = market.getStock(symbol);

                    return ListTile(
                      title: Text(stock.symbol),
                      subtitle: Text(stock.companyName),
                      trailing: const Icon(Icons.add_circle_outline),
                      onTap: () => Navigator.pop(dialogContext, symbol),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );

    if (selectedSymbol == null || !mounted) return;

    await context
        .read<WatchlistProvider>()
        .addStock(watchlistId, selectedSymbol);
  }

  String _formatPrice(int paise) {
    return '₹${(paise / 100).toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WatchlistProvider>();

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final watchlists = provider.watchlists;

    if (watchlists.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bookmark_border, size: 55),
            const SizedBox(height: 12),
            const Text('No watchlists yet'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _createWatchlist,
              icon: const Icon(Icons.add),
              label: const Text('Create Watchlist'),
            ),
          ],
        ),
      );
    }

    final selected = watchlists.any(
      (item) => item.id == selectedWatchlistId,
    )
        ? watchlists.firstWhere(
            (item) => item.id == selectedWatchlistId,
          )
        : watchlists.first;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'MY WATCHLISTS',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Create Watchlist',
                onPressed: _createWatchlist,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: selected.id,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Select Watchlist',
                  ),
                  items: watchlists.map((item) {
                    return DropdownMenuItem(
                      value: item.id,
                      child: Text(item.name),
                    );
                  }).toList(),
                  onChanged: (id) {
                    setState(() {
                      selectedWatchlistId = id;
                    });
                  },
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Watchlist options',
                onSelected: (action) {
                  if (action == 'rename') {
                    _renameWatchlist(selected.id, selected.name);
                  } else if (action == 'delete') {
                    _deleteWatchlist(selected.id);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'rename',
                    child: Text('Rename'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${selected.symbols.length} STOCKS',
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                ),
              ),
              FilledButton.icon(
                onPressed: () => _addStock(selected.id),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Stock'),
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (selected.symbols.isEmpty)
            const Expanded(
              child: Center(
                child: Text('No stocks yet. Add your first stock.'),
              ),
            )
          else
            Expanded(
              child: ReorderableListView.builder(
                itemCount: selected.symbols.length,
                onReorderItem: (oldIndex, newIndex) {
  context.read<WatchlistProvider>().reorderStocks(
    selected.id,
    oldIndex,
    newIndex,
  );
},
                itemBuilder: (context, index) {
                  final symbol = selected.symbols[index];

                  return Card(
                    key: ValueKey(symbol),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      onTap: () {
                       Navigator.push(
                       context,
                        MaterialPageRoute(
        builder: (_) => BuySellTicketScreen(
          symbol: symbol,
        ),
      ),
    );
  },
                      title: Text(
                        symbol,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Selector<MarketProvider, Stock>(
                        selector: (_, market) => market.getStock(symbol),
                        builder: (_, stock, _) {
                          final color = stock.isPositive
                              ? Colors.greenAccent
                              : Colors.redAccent;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(stock.companyName),
                              const SizedBox(height: 5),
                              Text(
                                '${_formatPrice(stock.pricePaise)}  '
                                '${stock.isPositive ? '+' : ''}'
                                '${stock.changePercent.toStringAsFixed(2)}%',
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Remove stock',
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                            onPressed: () {
                              context
                                  .read<WatchlistProvider>()
                                  .removeStock(selected.id, symbol);
                            },
                          ),
                          ReorderableDragStartListener(
                            index: index,
                            child: const Icon(Icons.drag_handle),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}