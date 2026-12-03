# 021 Trading – Flutter Trading Application

A simulated stock trading application built using Flutter and Dart. The application provides live mock stock prices, watchlist management, simulated buy/sell orders, wallet balance management, portfolio tracking, and order history.

## Features

### 1. Market Overview
- Displays 10 Indian stocks.
- Continuously updating simulated stock prices.
- Shows Last Traded Price (LTP).
- Displays price change and percentage change.
- Green and red indicators for positive and negative movements.

### 2. Watchlist Management
- Create multiple watchlists.
- Rename and delete watchlists.
- Add and remove stocks.
- Reorder stocks using drag and drop.
- Persistent watchlists across app restarts.
- Live stock price updates.

### 3. Buy/Sell Trading
- Buy and sell stock orders.
- Live market price updates.
- Quantity validation.
- Wallet balance validation for buy orders.
- Holdings quantity validation for sell orders.
- Order execution using the latest available price.
- Order confirmation screen.

### 4. Portfolio / Holdings
- Displays currently held stocks.
- Shows quantity and average purchase price.
- Displays current market value.
- Calculates profit and loss.
- Tracks total invested amount and portfolio value.
- Live price and P&L updates.
- Persistent holdings.

### 5. Wallet and Order History
- Initial simulated wallet balance of ₹1,00,000.
- Automatic wallet updates after successful trades.
- Complete buy and sell order history.
- Persistent wallet balance and order history.

## Technology Stack

- Flutter
- Dart
- Provider – State Management
- SharedPreferences – Local Data Persistence
- Material Design 3

## Project Structure

```text
lib/
├── core/
├── models/
│   ├── stock.dart
│   ├── holding.dart
│   ├── order.dart
│   └── watchlist.dart
├── providers/
│   ├── market_provider.dart
│   ├── trading_provider.dart
│   └── watchlist_provider.dart
├── screens/
│   ├── buy_sell_ticket_screen.dart
│   ├── holdings_screen.dart
│   ├── order_history_screen.dart
│   └── watchlist_screen.dart
├── services/
├── widgets/
└── main.dart
```

## Supported Stocks

RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, AXISBANK.

## Getting Started

### Prerequisites
- Flutter SDK (stable channel)
- Dart SDK
- VS Code or Android Studio

### Installation

Clone the repository:

```bash
git clone https://github.com/Manoj7provab/021-trading-app.git
```

Navigate to the project:

```bash
cd 021-trading-app
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

To run in Chrome:

```bash
flutter run -d chrome
```

## Testing

Run static analysis:

```bash
flutter analyze
```

Run automated tests:

```bash
flutter test
```

## Market Data

This application uses a simulated market-data feed. Stock prices are generated locally and updated continuously. No real stock exchange or brokerage API is connected.

## Wallet Disclaimer

This is an educational trading simulation. All wallet balances, orders, and holdings are simulated. No real money or securities are involved.

## Author

Manoj Kumar Sahu

## License

This project was developed as part of a Flutter Developer assignment.
