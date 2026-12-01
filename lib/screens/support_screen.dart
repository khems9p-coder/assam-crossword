import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:material_ui/material_ui.dart';

import '../services/support_service.dart';
import '../theme/app_theme.dart';

/// Optional, one-time support for the developer, through Google Play.
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  StreamSubscription<SupportEvent>? _events;

  static const Map<String, String> _labels = {
    'support_19': 'A cup of tea',
    'support_49': 'A snack',
    'support_99': 'A meal',
  };

  static const Map<String, IconData> _icons = {
    'support_19': Icons.emoji_food_beverage_rounded,
    'support_49': Icons.cookie_rounded,
    'support_99': Icons.restaurant_rounded,
  };

  @override
  void initState() {
    super.initState();
    _events = SupportService.instance.events.listen(_onEvent);
    SupportService.instance.load();
  }

  @override
  void dispose() {
    _events?.cancel();
    super.dispose();
  }

  void _onEvent(SupportEvent event) {
    if (!mounted) {
      return;
    }
    switch (event) {
      case SupportEvent.thanks:
        showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            icon: Icon(Icons.favorite_rounded, color: AppColors.gold, size: 48),
            title: const Text('Thank you!'),
            content: const Text(
              'Your support means a lot and helps keep Assam Crossword '
              'free for every aspirant preparing for their exams.'
              '\n\n– KBX Studios',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      case SupportEvent.pending:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Your payment is being processed by Google Play. '
              'Thank you for your patience.',
            ),
          ),
        );
      case SupportEvent.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "The payment didn't go through. No money was taken. "
              'Please try again later.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Support the developer')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: SupportService.instance,
          builder: (context, _) {
            final SupportService support = SupportService.instance;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(
                          Icons.favorite_rounded,
                          color: AppColors.gold,
                          size: 48,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Support Assam Crossword',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.forestGreen,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Assam Crossword was made to help job aspirants '
                          'preparing for APSC, ADRE, SSC, banking, police and '
                          'other competitive exams. Preparing for these exams '
                          'is a long and often difficult journey, and good '
                          'study help should not depend on money. That is why '
                          'this app is, and always will be, completely free: '
                          'no ads, no locked topics and no paid features.\n\n'
                          'The app is built and updated in spare time, with '
                          'new questions and topics added regularly. If it '
                          'has helped you in your preparation and you would '
                          'like to support this work, you can make a small, '
                          'one-time contribution. It is entirely optional and '
                          'does not change anything in the app.\n\n'
                          'Best wishes for your exams!\n– KBX Studios',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (support.status == SupportStatus.loading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (support.status == SupportStatus.unavailable)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Support options are available in the Assam '
                        'Crossword app installed from Google Play. '
                        'Thank you for thinking of it!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.grey),
                      ),
                    ),
                  )
                else
                  for (final ProductDetails product in support.products)
                    Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        leading: Icon(
                          _icons[product.id] ?? Icons.favorite_rounded,
                          color: AppColors.forestGreen,
                          size: 32,
                        ),
                        title: Text(
                          _labels[product.id] ?? 'Support',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(product.price),
                        trailing: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(96, 44),
                          ),
                          onPressed: () => support.buy(product),
                          child: const Text('Support'),
                        ),
                      ),
                    ),
                const SizedBox(height: 16),
                Text(
                  'Payments are handled securely by Google Play. Supporting '
                  'is a one-time payment, not a subscription, and it does not '
                  'unlock anything: the whole app stays free for everyone.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.grey),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
