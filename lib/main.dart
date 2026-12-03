import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/stock.dart';
import 'providers/market_provider.dart';
import 'providers/watchlist_provider.dart';
import 'providers/trading_provider.dart';
import 'screens/holdings_screen.dart';
import 'screens/order_history_screen.dart';

import 'screens/watchlist_screen.dart';
import 'screens/buy_sell_ticket_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => MarketProvider()..startMarketFeed(),
        ),
        ChangeNotifierProvider(
          create: (_) => WatchlistProvider()..loadWatchlists(),
        ),
        ChangeNotifierProvider(
          create: (context) => TradingProvider(
            marketProvider: context.read<MarketProvider>(),
          )..loadTradingData(),
        ),
      ],
      child: const TradingApp(),
    ),
  );
}

class TradingApp extends StatelessWidget {
  const TradingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '021 Trading',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1220),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3B82F6),
          surface: Color(0xFF151F30),
        ),
        useMaterial3: true,
      ),
      home: const AppShell(),
    );
  }
}

// --------------------------------------------------
// APP NAVIGATION
// --------------------------------------------------

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    MarketScreen(),
    WatchlistScreen(),
    HoldingsScreen(),
    OrderHistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        height: 65,
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'Market',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            label: 'Watchlist',
          ),
          NavigationDestination(
    icon: Icon(Icons.account_balance_wallet_outlined),
    label: 'Holdings',
  ),
   NavigationDestination(
    icon: Icon(Icons.receipt_long),
    label: 'Orders',
  ),
        ],
      ),
    );
  }
}



class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  String formatPrice(int paise) {
    return '₹${(paise / 100).toStringAsFixed(2)}';
  }

  void openTradingTicket(
    BuildContext context,
    String symbol,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BuySellTicketScreen(
          symbol: symbol,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final symbols = context.read<MarketProvider>().symbols;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF111B2B),
        title: const Row(
          children: [
            Icon(
              Icons.show_chart,
              color: Color(0xFF3B82F6),
            ),
            SizedBox(width: 10),
            Text(
              '021 TRADING',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        actions: const [
          Icon(Icons.notifications_none),
          SizedBox(width: 20),
          CircleAvatar(
            radius: 17,
            backgroundColor: Color(0xFF263A56),
            child: Text('M'),
          ),
          SizedBox(width: 16),
        ],
      ),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // MARKET HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                14,
                16,
                6,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MARKET OVERVIEW',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Indian Markets',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // WALLET BALANCE CARD
            Consumer<TradingProvider>(
              builder: (context, trading, child) {
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 5,
                  ),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF151F30),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet,
                            color: Colors.greenAccent,
                            size: 19,
                          ),
                          SizedBox(width: 9),
                          Text(
                            'MY WALLET BALANCE',
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 22,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 4),

                      Text(
                        trading.isLoaded
                            ? formatPrice(trading.balancePaise)
                            : 'Loading...',
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          color: Colors.greenAccent,
                        ),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        'Available Trading Balance',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // MARKET FEED STATUS
            Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 4,
              ),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF151F30),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.circle,
                    color: Color(0xFF22C55E),
                    size: 10,
                  ),
                  SizedBox(width: 9),
                  Text(
                    'MARKET FEED LIVE',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  Spacer(),
                  Text(
                    '10 STOCKS',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // STOCK TABLE HEADER
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text('STOCK'),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'LTP',
                      textAlign: TextAlign.right,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'CHANGE',
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            const Divider(
              color: Color(0xFF263449),
            ),

            // STOCK LIST
            Expanded(
              child: ListView.separated(
                itemCount: symbols.length,

                separatorBuilder: (_, _) => const Divider(
                  height: 1,
                  color: Color(0xFF202C3E),
                ),

                itemBuilder: (context, index) {
                  final symbol = symbols[index];

                  return Selector<MarketProvider, Stock>(
                    selector: (_, provider) =>
                        provider.getStock(symbol),

                    builder: (context, stock, child) {
                      return InkWell(
                        onTap: () {
                          openTradingTicket(
                            context,
                            stock.symbol,
                          );
                        },

                        child: StockRow(
                          stock: stock,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StockRow extends StatelessWidget {
  final Stock stock;

  const StockRow({
    super.key,
    required this.stock,
  });

  String formatPrice(int paise) {
    return '₹${(paise / 100).toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final positive = stock.isPositive;

    final movementColor = positive
        ? const Color(0xFF22C55E)
        : const Color(0xFFEF4444);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 10,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stock.symbol,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stock.companyName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              formatPrice(stock.pricePaise),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${positive ? '+' : ''}'
                  '${formatPrice(stock.changePaise)}',
                  style: TextStyle(
                    color: movementColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  '${positive ? '+' : ''}'
                  '${stock.changePercent.toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: movementColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}