import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/stock.dart';
import '../models/order.dart';
import '../providers/market_provider.dart';
import '../providers/trading_provider.dart';

class BuySellTicketScreen extends StatefulWidget {
  final String symbol;

  const BuySellTicketScreen({
    super.key,
    required this.symbol,
  });

  @override
  State<BuySellTicketScreen> createState() =>
      _BuySellTicketScreenState();
}

class _BuySellTicketScreenState
    extends State<BuySellTicketScreen> {
  final TextEditingController _quantityController =
      TextEditingController();

  String _side = 'BUY';
  String? _error;
  bool _submitting = false;

  String formatMoney(int paise) {
    return '₹${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}';
  }

  int get quantity =>
      int.tryParse(_quantityController.text.trim()) ?? 0;

  Future<void> _submitOrder() async {
    if (quantity <= 0) {
      setState(() {
        _error = 'Enter a valid quantity greater than zero.';
      });
      return;
    }

    setState(() {
      _error = null;
      _submitting = true;
    });

    try {
      final result = await context.read<TradingProvider>().placeOrder(
        symbol: widget.symbol,
        side: _side,
        quantity: quantity,
      );

      if (!mounted) return;

      if (!result.isSuccess) {
        setState(() {
          _error = result.error;
          _submitting = false;
        });
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(
            order: result.order!,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = 'Unable to place order. Please try again.';
        _submitting = false;
      });
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trading = context.watch<TradingProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Place Order'),
      ),
      body: SafeArea(
        child: Selector<MarketProvider, Stock>(
          selector: (_, market) =>
              market.getStock(widget.symbol),
          builder: (context, stock, _) {
            final qty = quantity;
            final orderValue = stock.pricePaise * qty;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stock.symbol,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    stock.companyName,
                    style: const TextStyle(
                      color: Colors.white60,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF151F30),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'LIVE MARKET PRICE',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          formatMoney(stock.pricePaise),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Price updates automatically',
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'ORDER TYPE',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _sideButton('BUY'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _sideButton('SELL'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'QUANTITY',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  TextField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    onChanged: (_) {
                      setState(() {
                        _error = null;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Enter quantity',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF151F30),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        _summaryRow(
                          'Available Balance',
                          formatMoney(trading.balancePaise),
                        ),
                        const SizedBox(height: 15),
                        _summaryRow(
                          'Price',
                          formatMoney(stock.pricePaise),
                        ),
                        const SizedBox(height: 15),
                        _summaryRow(
                          'Quantity',
                          qty.toString(),
                        ),
                        const Divider(height: 28),
                        _summaryRow(
                          'Order Value',
                          formatMoney(orderValue),
                          bold: true,
                        ),
                      ],
                    ),
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 15),
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                      ),
                    ),
                  ],

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: trading.isLoaded && !_submitting
                          ? _submitOrder
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: _side == 'BUY'
                            ? Colors.green
                            : Colors.red,
                      ),
                      child: Text(
                        _submitting
                            ? 'Processing...'
                            : 'CONFIRM $_side ORDER',
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _sideButton(String side) {
    final selected = _side == side;

    return FilledButton(
      onPressed: () {
        setState(() {
          _side = side;
          _error = null;
        });
      },
      style: FilledButton.styleFrom(
        backgroundColor: selected
            ? (side == 'BUY' ? Colors.green : Colors.red)
            : const Color(0xFF263449),
      ),
      child: Text(side),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            fontSize: bold ? 18 : 14,
          ),
        ),
      ],
    );
  }
}

class OrderConfirmationScreen extends StatelessWidget {
  final Order order;

  const OrderConfirmationScreen({
    super.key,
    required this.order,
  });

  String formatMoney(int paise) {
    return '₹${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
  

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmation'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle,
                color: Colors.greenAccent,
                size: 75,
              ),
              const SizedBox(height: 18),
              const Text(
                'Order Executed Successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              Text('${order.side} ${order.symbol}'),
              const SizedBox(height: 10),
              Text('Quantity: ${order.quantity}'),
              const SizedBox(height: 10),
              Text(
                'Execution Price: ${formatMoney(order.executionPricePaise)}',
              ),
              const SizedBox(height: 10),
              Text(
                'Total: ${formatMoney(order.totalPaise)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              FilledButton(
                onPressed: () {
                  Navigator.popUntil(
                    context,
                    (route) => route.isFirst,
                  );
                },
                child: const Text('Back to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}