import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_app/main.dart';
import 'package:link_app/theme/link_theme.dart';

Widget _testApp(Widget child) {
  return MaterialApp(theme: NexoraTheme.dark, home: child);
}

class _TabStageHarness extends StatefulWidget {
  const _TabStageHarness();

  @override
  State<_TabStageHarness> createState() => _TabStageHarnessState();
}

class _TabStageHarnessState extends State<_TabStageHarness> {
  var index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NexoraTabStage(
        index: index,
        children: const [
          _PersistentCounter(),
          Center(child: Text('Second tab')),
        ],
      ),
      bottomNavigationBar: Row(
        children: [
          TextButton(
            onPressed: () => setState(() => index = 0),
            child: const Text('First'),
          ),
          TextButton(
            onPressed: () => setState(() => index = 1),
            child: const Text('Second'),
          ),
        ],
      ),
    );
  }
}

class _PersistentCounter extends StatefulWidget {
  const _PersistentCounter();

  @override
  State<_PersistentCounter> createState() => _PersistentCounterState();
}

class _PersistentCounterState extends State<_PersistentCounter> {
  var value = 0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FilledButton(
        onPressed: () => setState(() => value++),
        child: Text('Count $value'),
      ),
    );
  }
}

void main() {
  group('Nexora design system', () {
    test('uses Inter and the canonical type scale', () {
      final theme = NexoraTheme.dark;

      expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
      expect(NexoraType.caption, 11);
      expect(NexoraType.body, 13);
      expect(NexoraType.section, 15);
      expect(NexoraType.title, 18);
      expect(NexoraType.hero, 24);
      expect(NexoraMetrics.minTouchTarget, 48);
    });

    test('provider status only matches the requested auth provider', () {
      expect(
        includesAuthenticationProvider(['password'], 'google.com'),
        isFalse,
      );
      expect(
        includesAuthenticationProvider([
          'password',
          'google.com',
        ], 'google.com'),
        isTrue,
      );
    });

    test('greeting follows the current time of day', () {
      expect(carbonGreeting(DateTime(2026, 1, 1, 9)), 'Good morning');
      expect(carbonGreeting(DateTime(2026, 1, 1, 14)), 'Good afternoon');
      expect(carbonGreeting(DateTime(2026, 1, 1, 20)), 'Good evening');
    });
  });

  testWidgets('tab stage preserves state while switching tabs', (tester) async {
    await tester.pumpWidget(_testApp(const _TabStageHarness()));

    await tester.tap(find.text('Count 0'));
    await tester.pump();
    expect(find.text('Count 1'), findsOneWidget);

    await tester.tap(find.text('Second'));
    await tester.pump();
    expect(find.text('Second tab'), findsOneWidget);

    await tester.tap(find.text('First'));
    await tester.pump();
    expect(find.text('Count 1'), findsOneWidget);
  });

  testWidgets('subpage header remains usable at 320px and 1.3 text scale', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 800);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      _testApp(
        NexoraSubPageShell(
          title: 'New opportunity',
          subtitle: 'Add the information people need to make a decision.',
          trailing: TextButton(onPressed: () {}, child: const Text('Save')),
          child: const NexoraCard(child: Text('Responsive content')),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('New opportunity'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(
      tester.getSize(find.byTooltip('Back')).height,
      greaterThanOrEqualTo(NexoraMetrics.minTouchTarget),
    );
    expect(
      tester.getSize(find.byType(TextButton)).height,
      greaterThanOrEqualTo(NexoraMetrics.minTouchTarget),
    );
  });

  testWidgets('freelance actions remain side by side on a standard phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      _testApp(
        const Scaffold(
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: NexoraSpace.page),
            child: Align(
              alignment: Alignment.topCenter,
              child: CarbonFreelanceActions(),
            ),
          ),
        ),
      ),
    );

    final findWork = tester.getRect(
      find.byKey(const ValueKey('freelance-find-work')),
    );
    final createService = tester.getRect(
      find.byKey(const ValueKey('freelance-create-service')),
    );
    expect(tester.takeException(), isNull);
    expect(findWork.top, closeTo(createService.top, .1));
    expect(findWork.right, lessThan(createService.left));
  });

  testWidgets('shared fields show inline validation', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      _testApp(
        Scaffold(
          body: Form(
            key: formKey,
            child: NexoraField(
              label: 'Title',
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Title is required'
                  : null,
            ),
          ),
        ),
      ),
    );

    expect(formKey.currentState?.validate(), isFalse);
    await tester.pump();
    expect(find.text('Title is required'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Design internship');
    expect(formKey.currentState?.validate(), isTrue);
    await tester.pump();
    expect(find.text('Title is required'), findsNothing);
  });

  testWidgets('state feedback exposes retry and invokes it', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      _testApp(
        Scaffold(
          body: NexoraStateCard(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load opportunities',
            body: 'Check your connection and try again.',
            actionLabel: 'Retry',
            onAction: () => retries++,
          ),
        ),
      ),
    );

    expect(find.text('Could not load opportunities'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets(
    'bottom navigation labels all destinations and reports selection',
    (tester) async {
      var selected = -1;
      await tester.pumpWidget(
        _testApp(
          Scaffold(
            bottomNavigationBar: LinkBottomNav(
              index: 0,
              onChanged: (value) => selected = value,
            ),
          ),
        ),
      );

      for (final label in [
        'Home',
        'Discover',
        'Freelance',
        'Track',
        'Profile',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'Home' &&
              widget.properties.selected == true,
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Track'));
      expect(selected, 3);
    },
  );

  test('known fabricated and legacy-facing claims stay removed', () {
    final source = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .map((file) => file.readAsStringSync())
        .join('\n');

    for (final claim in [
      'deadline in 2 days',
      '3 unread',
      'Chandigarh, India',
      'PROFILE OS',
      'NEXORA COMMAND',
      'SETTINGS CORE',
      'Service drafts will open soon.',
      'More matched briefs are coming.',
    ]) {
      expect(
        source,
        isNot(contains(claim)),
        reason: 'Found stale claim: $claim',
      );
    }
  });
}
