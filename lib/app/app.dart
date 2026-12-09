import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/market/market_bloc.dart';
import '../blocs/market/market_event.dart';
import '../blocs/market/market_state.dart';
import '../core/theme/app_theme.dart';
import '../repository/market_repository.dart';

class TradingApp extends StatelessWidget {
  final MarketRepository marketRepository;

  const TradingApp({super.key, required this.marketRepository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      lazy: false,
      create: (_) => MarketBloc(marketRepository)..add(const MarketStarted()),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: '021 Trading App',
        theme: AppTheme.darkTheme,
        home: const MarketTestScreen(),
      ),
    );
  }
}

class MarketTestScreen extends StatelessWidget {
  const MarketTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('021 Trading App')),
      body: BlocBuilder<MarketBloc, MarketState>(
        builder: (context, state) {
          final reliance = state.prices['RELIANCE'];

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Market Feed Status',
                  style: TextStyle(fontSize: 22),
                ),
                const SizedBox(height: 20),
                Text(
                  state.isRunning ? 'Running' : 'Stopped',
                  style: const TextStyle(color: Colors.green, fontSize: 18),
                ),
                const SizedBox(height: 30),
                const Text('RELIANCE LTP'),
                const SizedBox(height: 10),
                Text(
                  '₹${reliance?.price.toString() ?? '0.00'}',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text('Last updated: ${reliance?.timestamp.toString() ?? '-'}'),
                const SizedBox(height: 20),
                Text('Total stocks: ${state.prices.length}'),
              ],
            ),
          );
        },
      ),
    );
  }
}
