import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trading_app/main.dart';
import 'package:trading_app/providers/market_provider.dart';
import 'package:trading_app/providers/watchlist_provider.dart';
import 'package:trading_app/providers/trading_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('021 Trading dashboard loads', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => MarketProvider(),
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

    await tester.pumpAndSettle();

    expect(find.text('021 TRADING'), findsOneWidget);
    expect(find.text('Market'), findsOneWidget);
    expect(find.text('Watchlist'), findsOneWidget);
  });
}