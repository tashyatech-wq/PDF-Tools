import 'package:flutter_test/flutter_test.dart';

import 'package:pdf_toolkit/main.dart';

void main() {
  testWidgets('App shows the splash, then the home page with all five tools', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PdfToolkitApp());

    // Splash screen first.
    expect(
      find.text(
        'Safe, secure PDF actions for documents that stay on your device.',
      ),
      findsOneWidget,
    );

    // Let the splash timer finish.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    for (final tool in const [
      'Scan PDF',
      'Merge PDFs',
      'Split PDF',
      'Compress PDF',
      'Unlock PDF',
    ]) {
      expect(find.text(tool), findsOneWidget);
    }

    // Bottom navigation.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    // Quiet privacy link stays reachable.
    expect(find.text('Privacy Policy'), findsOneWidget);
  });
}
