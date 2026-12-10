import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
    throw StateError(
      'Pass SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY when launching Trade.',
    );
  }

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  runApp(const TradeApp());
}

class TradeApp extends StatelessWidget {
  const TradeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trade',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF176B5B)),
      home: const TradeHome(),
    );
  }
}

class TradeHome extends StatefulWidget {
  const TradeHome({super.key});

  @override
  State<TradeHome> createState() => _TradeHomeState();
}

class _TradeHomeState extends State<TradeHome> {
  int _selectedIndex = 0;

  static const _titles = ['Listings', 'Matches', 'Proposals'];
  static const _messages = [
    'Listing and wish list features are pending.',
    'Trade matching is pending.',
    'Trade proposals are pending.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trade')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _titles[_selectedIndex],
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(_messages[_selectedIndex]),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Listings',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz),
            label: 'Matches',
          ),
          NavigationDestination(
            icon: Icon(Icons.handshake_outlined),
            label: 'Proposals',
          ),
        ],
      ),
    );
  }
}