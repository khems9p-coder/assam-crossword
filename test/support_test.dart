import 'package:assamcrossword/screens/support_screen.dart';
import 'package:assamcrossword/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the support page explains the app stays free', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const SupportScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Support Assam Crossword'), findsOneWidget);
    expect(find.textContaining('completely free'), findsOneWidget);
    // Google Play is not running in tests, so no amounts can be offered.
    final Finder note = find.textContaining('installed from Google Play');
    await tester.scrollUntilVisible(note, 200);
    expect(note, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
