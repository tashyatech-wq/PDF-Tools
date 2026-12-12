import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_toolkit/widgets/order_files_screen.dart';

void main() {
  testWidgets('Set the order: pre-numbered, start over, tap to renumber', (
    tester,
  ) async {
    List<int>? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showOrderFilesScreen(
              context,
              names: ['a', 'b', 'c'],
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Pre-numbered 1,2,3 so Done is enabled.
    expect(find.text('Done'), findsOneWidget);

    await tester.tap(find.text('Start over'));
    await tester.pump();
    expect(find.text('Number 3 more files'), findsOneWidget);

    await tester.tap(find.text('c'));
    await tester.tap(find.text('a'));
    await tester.tap(find.text('b'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(result, [2, 0, 1]);
  });
}
