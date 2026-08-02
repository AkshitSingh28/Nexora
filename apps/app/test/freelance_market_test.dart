// Unit tests for the freelance marketplace's pure helpers — the status
// formatting, service-status mapping, and skill-match scoring used across
// Find Work, services, requests and reviews.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:link_app/main.dart';
import 'package:link_app/theme/link_theme.dart';

void main() {
  group('prettyStatus', () {
    test('humanizes snake_case statuses', () {
      expect(prettyStatus('in_progress'), 'In Progress');
      expect(prettyStatus('completed'), 'Completed');
      expect(prettyStatus(''), 'Requested');
    });
  });

  group('serviceStatusDisplay', () {
    test('maps stored status to label', () {
      expect(serviceStatusDisplay('active').$1, 'Live');
      expect(serviceStatusDisplay('draft').$1, 'Draft');
    });
  });

  group('statusColor', () {
    test('same state maps to the same palette token on every surface', () {
      expect(statusColor('completed'), NexoraColors.success);
      expect(statusColor('accepted'), NexoraColors.success);
      expect(statusColor('offer'), NexoraColors.success);
      expect(statusColor('hired'), NexoraColors.success);
      expect(statusColor('declined'), NexoraColors.danger);
      expect(statusColor('cancelled'), NexoraColors.danger);
      expect(statusColor('rejected'), NexoraColors.danger);
      expect(statusColor('interview'), NexoraColors.warning);
      expect(statusColor('in_progress'), NexoraColors.warning);
      expect(statusColor('wishlist'), NexoraColors.cyan);
      expect(statusColor('applied'), NexoraColors.accent);
    });
  });

  group('FreelanceWorkItem.matchFor', () {
    FreelanceWorkItem item(List<String> skills) => FreelanceWorkItem(
      title: 'Gig',
      client: 'Client',
      body: '',
      budget: '',
      duration: '',
      deadline: '',
      category: 'Flutter',
      mode: 'Remote',
      icon: Icons.work_outline_rounded,
      color: const Color(0xFF000000),
      match: 0,
      skills: skills,
    );

    test('returns a higher score the more skills overlap', () {
      final partial = item(['Flutter', 'UI']).matchFor(['flutter']);
      final full = item(['Flutter', 'UI']).matchFor(['flutter', 'ui']);
      expect(partial, greaterThan(40));
      expect(full, greaterThan(partial));
      expect(full, lessThanOrEqualTo(99));
    });

    test('falls back to stored match when either side has no skills', () {
      expect(item(const []).matchFor(['flutter']), 0);
    });
  });
}
