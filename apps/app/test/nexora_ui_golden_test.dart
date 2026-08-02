import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_app/main.dart';
import 'package:link_app/theme/link_theme.dart';

const _tabLabels = ['Home', 'Discover', 'Freelance', 'Track', 'Profile'];
const _tabTitles = [
  'Your next step',
  'Find opportunities',
  'Offer your skills',
  'Track your progress',
  'Build your profile',
];
const _tabIcons = [
  Icons.auto_awesome_rounded,
  Icons.explore_rounded,
  Icons.payments_rounded,
  Icons.timeline_rounded,
  Icons.person_rounded,
];

Future<void> _loadInterForGoldens() async {
  final loader = FontLoader('Inter');
  for (final asset in [
    'assets/fonts/Inter-Regular.otf',
    'assets/fonts/Inter-Medium.otf',
    'assets/fonts/Inter-SemiBold.otf',
    'assets/fonts/Inter-Bold.otf',
    'assets/fonts/Inter-ExtraBold.otf',
    'assets/fonts/Inter-Black.otf',
  ]) {
    loader.addFont(rootBundle.load(asset));
  }
  await loader.load();
}

void _configureSurface(WidgetTester tester, Size size, double textScale) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Widget _goldenApp(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: NexoraTheme.dark,
    home: RepaintBoundary(key: const ValueKey('golden'), child: child),
  );
}

class _MainTabGoldenFixture extends StatelessWidget {
  const _MainTabGoldenFixture({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NexoraColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: CarbonAppBackground()),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                NexoraSpace.page,
                NexoraSpace.sm,
                NexoraSpace.page,
                NexoraSpace.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const NexoraTopBar(),
                  const SizedBox(height: NexoraSpace.xl),
                  Text(
                    _tabTitles[index],
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontSize: NexoraType.hero,
                      height: 1.08,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.sm),
                  const Text(
                    'Clear information, consistent actions and live account data.',
                    style: TextStyle(
                      color: NexoraColors.muted,
                      fontSize: NexoraType.body,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.xl),
                  NexoraCard(
                    accent: NexoraColors.accent,
                    radius: NexoraRadius.feature,
                    padding: const EdgeInsets.all(NexoraSpace.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _tabIcons[index],
                          color: NexoraColors.accent,
                          size: 32,
                        ),
                        const SizedBox(height: NexoraSpace.md),
                        Text(
                          _tabLabels[index],
                          style: const TextStyle(
                            color: NexoraColors.text,
                            fontSize: NexoraType.title,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: NexoraSpace.sm),
                        const Text(
                          'The Carbon surface, spacing, type and interaction language remain uniform across every destination.',
                          style: TextStyle(
                            color: NexoraColors.muted,
                            fontSize: NexoraType.body,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: NexoraSpace.lg),
                        FilledButton.icon(
                          onPressed: null,
                          icon: Icon(Icons.arrow_forward_rounded),
                          label: Text('Primary action'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.xl),
                  const CarbonSectionHeader(title: 'Current status'),
                  const SizedBox(height: NexoraSpace.md),
                  const NexoraStateCard(
                    icon: Icons.inbox_outlined,
                    title: 'Nothing needs attention',
                    body: 'New account activity will appear here.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: LinkBottomNav(index: index, onChanged: (_) {}),
    );
  }
}

class _SubpageFormGoldenFixture extends StatelessWidget {
  const _SubpageFormGoldenFixture();

  @override
  Widget build(BuildContext context) {
    return NexoraSubPageShell(
      title: 'New opportunity',
      eyebrow: 'Opportunity details',
      subtitle: 'Add the information people need to make a decision.',
      trailing: TextButton(onPressed: () {}, child: const Text('Save')),
      child: Form(
        child: Column(
          children: const [
            NexoraField(label: 'Title', hint: 'Opportunity title'),
            SizedBox(height: NexoraSpace.md),
            NexoraField(
              label: 'Description',
              hint: 'What should applicants know?',
              maxLines: 4,
            ),
            SizedBox(height: NexoraSpace.lg),
            NexoraStateCard(
              icon: Icons.info_outline_rounded,
              title: 'Review before publishing',
              body: 'Required fields and validation messages appear inline.',
            ),
          ],
        ),
      ),
    );
  }
}

class _FreelanceActionsGoldenFixture extends StatelessWidget {
  const _FreelanceActionsGoldenFixture();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NexoraColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: CarbonAppBackground()),
          const SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                NexoraSpace.page,
                NexoraSpace.xs,
                NexoraSpace.page,
                NexoraSpace.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NexoraTopBar(),
                  SizedBox(height: NexoraSpace.lg),
                  Text(
                    'What would you like to do?',
                    style: TextStyle(
                      color: NexoraColors.text,
                      fontSize: NexoraType.section,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: NexoraSpace.sm),
                  CarbonFreelanceActions(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadInterForGoldens);

  final surfaces = <(String, Size, double)>[
    ('360x800_1_0', const Size(360, 800), 1),
    ('360x800_1_3', const Size(360, 800), 1.3),
    ('412x915_1_0', const Size(412, 915), 1),
    ('412x915_1_3', const Size(412, 915), 1.3),
  ];

  for (final (surfaceName, size, textScale) in surfaces) {
    for (var tab = 0; tab < _tabLabels.length; tab++) {
      testWidgets('${_tabLabels[tab]} tab chrome at $surfaceName', (
        tester,
      ) async {
        _configureSurface(tester, size, textScale);
        await tester.pumpWidget(_goldenApp(_MainTabGoldenFixture(index: tab)));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(const ValueKey('golden')),
          matchesGoldenFile(
            'goldens/main_${_tabLabels[tab].toLowerCase()}_$surfaceName.png',
          ),
        );
      });
    }

    testWidgets('subpage form shell at $surfaceName', (tester) async {
      _configureSurface(tester, size, textScale);
      await tester.pumpWidget(_goldenApp(const _SubpageFormGoldenFixture()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('golden')),
        matchesGoldenFile('goldens/subpage_form_$surfaceName.png'),
      );
    });

    testWidgets('freelance actions at $surfaceName', (tester) async {
      _configureSurface(tester, size, textScale);
      await tester.pumpWidget(
        _goldenApp(const _FreelanceActionsGoldenFixture()),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('golden')),
        matchesGoldenFile('goldens/freelance_actions_$surfaceName.png'),
      );
    });
  }
}
