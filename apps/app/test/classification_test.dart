// Verifies the discovery classification model and the status filter logic
// (the same predicate the Discover screen and Filter sheet use).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:link_app/opportunity_model.dart';

Opportunity make({
  required String title,
  required String tag,
  required String website,
  String subtitle = 'Student opportunity',
  String startDate = '',
  String endDate = '',
}) {
  return Opportunity(
    logo: 'XX',
    title: title,
    subtitle: subtitle,
    tag: tag,
    meta: 'Online',
    accent: Colors.blue,
    focus: 'Focus',
    mode: 'Online',
    eligibility: 'Students; Global',
    website: website,
    startDate: startDate,
    endDate: endDate,
  );
}

// Mirrors the Discover screen / Filter sheet predicate.
List<Opportunity> applyStatus(List<Opportunity> src, String status) {
  if (status == 'All') return src;
  return src
      .where((i) => opportunityStatusLabel(classifyOpportunity(i)) == status)
      .toList();
}

void main() {
  final fixedUpcoming = make(
    title: 'Future Hack',
    tag: 'Hackathon',
    website: 'https://futurehack.org',
    startDate: '2030-01-01',
    endDate: '2030-01-03',
  );
  final pastDated = make(
    title: 'Last Year Comp',
    tag: 'Competition',
    website: 'https://lastyearcomp.org',
    startDate: '2020-01-01',
    endDate: '2020-01-02',
  );
  final alwaysOpen = make(
    title: 'Rolling Internship',
    tag: 'Internship',
    website: 'https://example-lab.org/apply',
    subtitle: 'Rolling year-round intake',
  );
  final tba = make(
    title: 'Some Event',
    tag: 'Competition',
    website: 'https://someevent.org',
  );
  final platformAggregator = make(
    title: 'Devpost Listings',
    tag: 'Hackathon',
    website: 'https://devpost.com/hackathons',
    startDate: '2030-05-01',
    endDate: '2030-05-02',
  );
  final platformCareers = make(
    title: 'Company Careers',
    tag: 'Internship',
    website: 'https://careers.example.com',
  );

  group('classifyOpportunity', () {
    test('upcoming dated -> fixedDeadline', () {
      expect(
        classifyOpportunity(fixedUpcoming),
        OpportunityStatus.fixedDeadline,
      );
    });
    test('past dated -> tba (recurring/closed)', () {
      expect(classifyOpportunity(pastDated), OpportunityStatus.tba);
    });
    test('rolling language -> alwaysOpen', () {
      expect(classifyOpportunity(alwaysOpen), OpportunityStatus.alwaysOpen);
    });
    test('no date, no platform -> tba', () {
      expect(classifyOpportunity(tba), OpportunityStatus.tba);
    });
    test('aggregator host -> explorePlatform even when dated', () {
      expect(
        classifyOpportunity(platformAggregator),
        OpportunityStatus.explorePlatform,
      );
    });
    test('career portal -> explorePlatform', () {
      expect(
        classifyOpportunity(platformCareers),
        OpportunityStatus.explorePlatform,
      );
    });
  });

  group('status labels match the filter/tab options exactly', () {
    const tabLabels = {
      'Fixed deadline',
      'Always open',
      'TBA',
      'Explore platform',
    };
    test('every status produces a label the UI offers', () {
      for (final s in OpportunityStatus.values) {
        expect(
          tabLabels.contains(opportunityStatusLabel(s)),
          isTrue,
          reason: 'Label "${opportunityStatusLabel(s)}" not in UI options',
        );
      }
    });
  });

  group('status filter predicate', () {
    final all = [
      fixedUpcoming,
      pastDated,
      alwaysOpen,
      tba,
      platformAggregator,
      platformCareers,
    ];

    test('All returns everything', () {
      expect(applyStatus(all, 'All').length, all.length);
    });
    test('Fixed deadline returns only the upcoming dated one', () {
      final r = applyStatus(all, 'Fixed deadline');
      expect(r, [fixedUpcoming]);
    });
    test('Explore platform returns both portal entries', () {
      final r = applyStatus(all, 'Explore platform');
      expect(r.toSet(), {platformAggregator, platformCareers});
    });
    test('Always open returns only the rolling entry', () {
      expect(applyStatus(all, 'Always open'), [alwaysOpen]);
    });
    test('TBA returns the undated and the past-dated entries', () {
      expect(applyStatus(all, 'TBA').toSet(), {tba, pastDated});
    });
  });
}
