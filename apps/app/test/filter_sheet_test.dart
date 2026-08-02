// Verifies the Filter sheet actually returns the chosen deadline status
// (the wiring that was previously missing, so the status filter did nothing).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:link_app/main.dart';

void main() {
  testWidgets('FilterSortPage returns the selected status on Apply', (
    tester,
  ) async {
    Map<String, String>? popped;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  popped = await Navigator.of(context)
                      .push<Map<String, String>>(
                        MaterialPageRoute(
                          builder: (_) => const FilterSortPage(
                            category: 'For you',
                            location: 'All areas',
                            cohort: 'All eligibility',
                            status: 'All',
                          ),
                        ),
                      );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Pick a deadline status, then apply (scroll each into view first — the
    // sheet is taller than the default test viewport).
    await tester.ensureVisible(find.text('Fixed deadline'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fixed deadline'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Apply filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();

    expect(popped, isNotNull);
    expect(popped!['status'], 'Fixed deadline');
  });
}
