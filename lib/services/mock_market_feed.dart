import 'dart:async';
import 'dart:math';

import 'package:decimal/decimal.dart';

import '../core/constant/app_constant.dart';
import '../models/price_tick.dart';

class MockMarketFeed {
  final Random _random = Random();

  final Map<String, int> _pricesInPaise = {};

  final StreamController<PriceTick> _controller =
      StreamController<PriceTick>.broadcast();

  Timer? _timer;

  Stream<PriceTick> get priceStream => _controller.stream;

  void start() {
    if (_timer != null) return;

    // Initialize all 10 stock prices.
    for (final stock in AppConstants.stocks) {
      _pricesInPaise.putIfAbsent(
        stock.symbol,
        () => _toPaise(stock.initialPrice),
      );
    }

    _timer = Timer.periodic(
      const Duration(milliseconds: AppConstants.tickIntervalMs),
      (_) {
        // Generate one tick for every stock.
        for (final stock in AppConstants.stocks) {
          _generateTick(stock.symbol);
        }
      },
    );
  }

  void _generateTick(String symbol) {
    final previousPaise = _pricesInPaise[symbol]!;

    // Random movement between -50 paise and +50 paise.
    int movement = _random.nextInt(101) - 50;

    // Avoid generating an unchanged price.
    if (movement == 0) movement = 1;

    final newPaise = max(1, previousPaise + movement);

    _pricesInPaise[symbol] = newPaise;

    final tick = PriceTick(
      symbol: symbol,
      price: _fromPaise(newPaise),
      previousPrice: _fromPaise(previousPaise),
      timestamp: DateTime.now(),
    );

    _controller.add(tick);
  }

  int _toPaise(Decimal price) {
    final parts = price.toString().split('.');

    final rupees = int.parse(parts[0]);

    final paise = parts.length > 1
        ? int.parse(parts[1].padRight(2, '0').substring(0, 2))
        : 0;

    return rupees * 100 + paise;
  }

  Decimal _fromPaise(int paise) {
    final rupees = paise ~/ 100;
    final remainingPaise = (paise % 100).toString().padLeft(2, '0');

    return Decimal.parse('$rupees.$remainingPaise');
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    stop();
    _controller.close();
  }
}
