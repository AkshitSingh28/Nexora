import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'theme/link_theme.dart';

String cleanOptionalHttpsUrl(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '';
  if (trimmed.startsWith('http://')) return '';
  final repaired = trimmed
      .replaceFirst(RegExp(r'^https:/+(?!/)'), 'https://')
      .replaceFirst(RegExp(r'^https//'), 'https://')
      .replaceFirst(RegExp(r'^https:'), 'https://')
      .replaceFirst(RegExp(r'^https/'), 'https://')
      .replaceFirst(RegExp(r'^www\.'), 'https://www.');
  final withScheme = repaired.startsWith('https://')
      ? repaired
      : 'https://$repaired';
  final uri = Uri.tryParse(withScheme);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      !uri.host.contains('.')) {
    return '';
  }
  return uri.toString();
}

class Opportunity {
  const Opportunity({
    this.id = '',
    required this.logo,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.meta,
    required this.accent,
    required this.focus,
    required this.mode,
    required this.eligibility,
    required this.website,
    this.startDate = '',
    this.endDate = '',
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.source = '',
    this.sourceType = '',
    this.campusEventId = '',
    this.hostedByNexora = false,
    this.registrationType = '',
    this.registrationDeadline = '',
  });

  final String id;
  final String logo;
  final String title;
  final String subtitle;
  final String tag;
  final String meta;
  final Color accent;
  final String focus;
  final String mode;
  final String eligibility;
  final String website;
  final String startDate;
  final String endDate;
  // Community rating (aggregated server-side into the opportunity doc by the
  // aggregateOpportunityReviews Cloud Function). 0 count = no reviews yet.
  final double ratingAvg;
  final int ratingCount;
  // Sourcing-pipeline origin ('adzuna' | 'jooble' | ...). Empty for curated
  // static entries and manually added docs — used to scope the strict
  // internship gate to auto-sourced rows only.
  final String source;
  final String sourceType;
  final String campusEventId;
  final bool hostedByNexora;
  final String registrationType;
  final String registrationDeadline;

  bool get isCampusEvent =>
      sourceType == 'campus_event' ||
      hostedByNexora ||
      campusEventId.isNotEmpty;

  factory Opportunity.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final tag = (data['tag'] ?? data['category'] ?? 'Opportunity').toString();
    return Opportunity(
      id: doc.id,
      logo: (data['logo'] ?? initialsFromTitle(data['title'])).toString(),
      title: (data['title'] ?? 'Untitled opportunity').toString(),
      subtitle: (data['subtitle'] ?? data['focus'] ?? 'Student opportunity')
          .toString(),
      tag: tag,
      meta: (data['meta'] ?? data['mode'] ?? 'Verify').toString(),
      accent: accentForTag(tag),
      focus: (data['focus'] ?? 'Student opportunity').toString(),
      mode: (data['mode'] ?? 'Varies').toString(),
      eligibility: (data['eligibility'] ?? 'Check official rules').toString(),
      website: (data['website'] ?? data['officialUrl'] ?? 'Official page')
          .toString(),
      startDate: (data['startDate'] ?? data['eventDate'] ?? '').toString(),
      endDate: (data['endDate'] ?? data['deadline'] ?? '').toString(),
      ratingAvg: (data['ratingAvg'] as num?)?.toDouble() ?? 0,
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      source: (data['source'] ?? '').toString(),
      sourceType: (data['sourceType'] ?? '').toString(),
      campusEventId: (data['campusEventId'] ?? '').toString(),
      hostedByNexora: data['hostedByNexora'] == true,
      registrationType: (data['registrationType'] ?? '').toString(),
      registrationDeadline: (data['deadline'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toFirestore() {
    final safeWebsite = cleanOptionalHttpsUrl(website);
    final dateWindow = opportunityDateWindow(this);
    return {
      'logo': logo,
      'title': title,
      'subtitle': subtitle,
      'tag': tag,
      'category': tag,
      'meta': meta,
      'focus': focus,
      'mode': mode,
      'eligibility': eligibility,
      'website': safeWebsite,
      'officialUrl': safeWebsite,
      'startDate': dateWindow.startDate,
      'endDate': dateWindow.endDate,
      'eventDate': dateWindow.startDate,
      'deadline': dateWindow.endDate,
      'status': 'approved',
      'updatedAt': FieldValue.serverTimestamp(),
      if (source.isNotEmpty) 'source': source,
      if (sourceType.isNotEmpty) 'sourceType': sourceType,
      if (campusEventId.isNotEmpty) 'campusEventId': campusEventId,
      if (hostedByNexora) 'hostedByNexora': true,
      if (registrationType.isNotEmpty) 'registrationType': registrationType,
      if (registrationDeadline.isNotEmpty) 'deadline': registrationDeadline,
    };
  }
}

class OpportunityDateWindow {
  const OpportunityDateWindow({required this.startDate, required this.endDate});

  final String startDate;
  final String endDate;
}

OpportunityDateWindow opportunityDateWindow(Opportunity item) {
  final explicitStart = item.startDate.trim();
  final explicitEnd = item.endDate.trim();
  if (explicitStart.isNotEmpty && explicitEnd.isNotEmpty) {
    return OpportunityDateWindow(
      startDate: explicitStart,
      endDate: explicitEnd,
    );
  }

  final override = opportunityDateOverrides[opportunityDateKey(item)];
  if (override != null) return override;

  return const OpportunityDateWindow(startDate: '', endDate: '');
}

String formatIsoDate(DateTime value) {
  return '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}

String opportunityDateRange(Opportunity item) {
  final window = opportunityDateWindow(item);
  if (window.startDate.isEmpty || window.endDate.isEmpty) {
    return 'Dates to be announced';
  }
  return '${window.startDate} to ${window.endDate}';
}

String opportunityDateKey(Opportunity item) {
  final site = item.website
      .trim()
      .toLowerCase()
      .replaceFirst(RegExp(r'^https?://'), '')
      .replaceFirst(RegExp(r'^www\.'), '')
      .replaceAll(RegExp(r'/$'), '');
  return '${item.title.trim().toLowerCase()}|$site';
}

// Generated by tools/update-opportunity-dates.mjs. Keep markers intact.
const opportunityDateOverrides = <String, OpportunityDateWindow>{
  // DATE_OVERRIDES_START
  'abu robocon|app7.rthk.hk/special/aburobocon2026': OpportunityDateWindow(
    startDate: '2026-08-22',
    endDate: '2026-08-25',
  ),
  'angelhack global|angelhack.com': OpportunityDateWindow(
    startDate: '2026-07-12',
    endDate: '2026-07-12',
  ),
  'atcoder contests|atcoder.jp/contests': OpportunityDateWindow(
    startDate: '2026-07-11',
    endDate: '2026-07-18',
  ),
  'atcoder|atcoder.jp': OpportunityDateWindow(
    startDate: '2026-06-21',
    endDate: '2026-07-18',
  ),
  'breakthrough junior challenge|breakthroughjuniorchallenge.org':
      OpportunityDateWindow(startDate: '2026-09-15', endDate: '2026-09-15'),
  'drdo internship / student training|drdo.gov.in/drdo/en':
      OpportunityDateWindow(startDate: '2026-07-04', endDate: '2027-05-01'),
  'first robotics competition|firstinspires.org/robotics/frc':
      OpportunityDateWindow(startDate: '2027-01-09', endDate: '2027-01-09'),
  'global hack week|ghw.mlh.io': OpportunityDateWindow(
    startDate: '2026-07-10',
    endDate: '2026-08-13',
  ),
  'hackillinois|hackillinois.org': OpportunityDateWindow(
    startDate: '2027-03-01',
    endDate: '2027-05-31',
  ),
  'hackohi/o|hack.osu.edu': OpportunityDateWindow(
    startDate: '2026-10-24',
    endDate: '2026-11-15',
  ),
  'iiser kolkata summer research|iiserkol.ac.in': OpportunityDateWindow(
    startDate: '2026-06-21',
    endDate: '2026-11-19',
  ),
  'iit kanpur surge|surge.iitk.ac.in': OpportunityDateWindow(
    startDate: '2026-07-10',
    endDate: '2026-07-10',
  ),
  'iit mandi himshikhar|cce.iitmandi.ac.in': OpportunityDateWindow(
    startDate: '2026-07-23',
    endDate: '2026-07-23',
  ),
  'isro internships|isro.gov.in': OpportunityDateWindow(
    startDate: '2026-07-06',
    endDate: '2026-07-10',
  ),
  'john locke essay competition|johnlockeinstitute.com/essay-competition':
      OpportunityDateWindow(startDate: '2026-06-21', endDate: '2026-06-21'),
  'mit msrp|oge.mit.edu/msrp': OpportunityDateWindow(
    startDate: '2026-08-08',
    endDate: '2026-08-08',
  ),
  'new york times student contests|nytimes.com/spotlight/learning-contests':
      OpportunityDateWindow(startDate: '2026-08-14', endDate: '2026-08-14'),
  'nwhacks|nwhacks.io': OpportunityDateWindow(
    startDate: '2027-01-23',
    endDate: '2027-01-24',
  ),
  'outreachy|outreachy.org': OpportunityDateWindow(
    startDate: '2026-08-17',
    endDate: '2026-08-17',
  ),
  'points of light|pointsoflight.org/blog': OpportunityDateWindow(
    startDate: '2026-06-22',
    endDate: '2026-06-25',
  ),
  'samsung solve for tomorrow|samsung.com/in/solvefortomorrow':
      OpportunityDateWindow(startDate: '2026-06-30', endDate: '2026-06-30'),
  'shellhacks|shellhacks.net': OpportunityDateWindow(
    startDate: '2026-09-25',
    endDate: '2026-09-27',
  ),
  'simons summer research program|stonybrook.edu/commcms/simons':
      OpportunityDateWindow(startDate: '2026-08-07', endDate: '2026-08-07'),
  'sony world photography awards - student|worldphoto.org/student-competition':
      OpportunityDateWindow(startDate: '2026-11-27', endDate: '2026-11-27'),
  'stanford pre-collegiate programs|summerinstitutes.spcs.stanford.edu':
      OpportunityDateWindow(startDate: '2026-07-17', endDate: '2026-07-17'),
  'taproot foundation|taprootfoundation.org': OpportunityDateWindow(
    startDate: '2026-06-23',
    endDate: '2026-06-24',
  ),
  'tcs internship programs|tcs.com/careers/india/internship':
      OpportunityDateWindow(startDate: '2026-07-19', endDate: '2026-07-20'),
  'undp|undp.org/united-states/internships': OpportunityDateWindow(
    startDate: '2026-12-15',
    endDate: '2026-12-15',
  ),
  'vivo ignite challenge|vivoignite.com': OpportunityDateWindow(
    startDate: '2026-06-23',
    endDate: '2026-06-23',
  ),
  'wharton global high school investment|globalyouth.wharton.upenn.edu/online-programs':
      OpportunityDateWindow(startDate: '2026-07-01', endDate: '2026-08-07'),
  'wharton global youth|globalyouth.wharton.upenn.edu/online-programs':
      OpportunityDateWindow(startDate: '2026-07-01', endDate: '2026-08-07'),
  'world food prize|worldfoodprize.org': OpportunityDateWindow(
    startDate: '2026-10-20',
    endDate: '2026-10-22',
  ),
  'worldskills competitions|worldskills.org/what/competitions':
      OpportunityDateWindow(startDate: '2026-09-27', endDate: '2028-11-20'),
  // DATE_OVERRIDES_END
};

const outdatedOpportunityKeys = <String>{
  // OUTDATED_OPPORTUNITIES_START
  '5g innovation hackathon|eservices.dot.gov.in/5ghackathon',
  'ethglobal hackathons|ethglobal.com/events',
  'ethglobal online|ethglobal.com/events',
  'ey case study / challenge programs|ey.com/en_in/services/ey-faas-learning-solutions/ey-case-study-challenge-season-3',
  'ey students|ey.com/en_in/services/ey-faas-learning-solutions/ey-case-study-challenge-season-3',
  'first tech challenge|firstinspires.org/robotics/ftc',
  'girlscript summer of code|gssoc.girlscript.tech',
  'hackcu|hackcu.org',
  'hkimo|globalolympiadsacademy.com/hkimo-3',
  'iit mandi summer internship|academics.iitmandi.ac.in/internships',
  'international young physicists tournament (iypt)|iypt.org',
  'kenthackit|kenthackit.co.uk',
  'kpmg careers|kpmg.com/gr/en/careers/search-and-apply/internships/summer-internship-program-2026.html',
  'kpmg students|kpmg.com/gr/en/careers/search-and-apply/internships/summer-internship-program-2026.html',
  'science academies srfp|webjapps.ias.ac.in/fellowship2026/index.html',
  'thinkswiss research scholarships|swissnex.org/india/thinkswiss',
  'tifr hyderabad vsrp|tifrh.res.in/academics/vsrp',
  'tifr mathematics vsrp|mathweb.tifr.res.in/vsrp.html',
  'xprize|xprize.org',
  // OUTDATED_OPPORTUNITIES_END
};

Color accentForTag(String tag) {
  if (tag == 'Internship') return NexoraColors.gold;
  if (tag == 'Competition') return NexoraColors.teal;
  if (tag == 'Volunteer Service') return NexoraColors.teal;
  return NexoraColors.cyan;
}

String initialsFromTitle(dynamic value) {
  final title = (value ?? 'Nexora').toString();
  final words = RegExp(
    r'[A-Za-z0-9]+',
  ).allMatches(title).map((match) => match.group(0)!).toList();
  if (words.isEmpty) return 'LK';
  if (words.length == 1) {
    return words.first
        .substring(0, math.min(2, words.first.length))
        .toUpperCase();
  }
  return '${words[0][0]}${words[1][0]}'.toUpperCase();
}

String websiteLogoUrl(String raw) {
  final value = raw.trim();
  if (value.isEmpty ||
      value.toLowerCase().contains('official page') ||
      value.contains('...') ||
      value.contains(' ')) {
    return '';
  }

  Uri uri;
  try {
    uri = value.startsWith('http://') || value.startsWith('https://')
        ? Uri.parse(value)
        : Uri.parse('https://$value');
  } catch (_) {
    return '';
  }

  var host = uri.host.toLowerCase().trim();
  if (host.isEmpty || !host.contains('.')) return '';
  if (host.startsWith('www.')) host = host.substring(4);

  return Uri.https('www.google.com', '/s2/favicons', {
    'domain': host,
    'sz': '128',
  }).toString();
}

const onboardingInterestOptions = [
  'AI/ML',
  'Flutter',
  'UI/UX',
  'Backend',
  'Cybersecurity',
  'Product',
  'Data Science',
  'Web3',
];

const areaFilterOptions = [
  'All areas',
  'Remote / Virtual',
  'India',
  'USA',
  'Global',
];

const eligibilityFilterOptions = [
  'All eligibility',
  'Age 16-18',
  'Age 18-24',
  'Undergrad',
  'Postgrad',
  'Open to all',
];

String opportunityArea(Opportunity item) {
  final text =
      '${item.title} ${item.subtitle} ${item.focus} ${item.mode} ${item.meta} ${item.eligibility} ${item.website}'
          .toLowerCase();
  if (text.contains('remote') ||
      text.contains('online') ||
      text.contains('virtual')) {
    return 'Remote / Virtual';
  }
  if (text.contains('india') ||
      text.contains('.in') ||
      text.contains('aicte') ||
      text.contains('smart india')) {
    return 'India';
  }
  if (text.contains('usa') ||
      text.contains('united states') ||
      text.contains('san francisco') ||
      text.contains('new york') ||
      text.contains('mountain view')) {
    return 'USA';
  }
  if (text.contains('global') ||
      text.contains('worldwide') ||
      text.contains('international')) {
    return 'Global';
  }
  return 'Global';
}

bool matchesOpportunityArea(Opportunity item, String area) {
  if (area == 'All areas') return true;
  final text =
      '${item.title} ${item.subtitle} ${item.focus} ${item.mode} ${item.meta} ${item.eligibility} ${item.website}'
          .toLowerCase();
  if (area == 'Remote / Virtual') {
    return text.contains('remote') ||
        text.contains('online') ||
        text.contains('virtual');
  }
  return opportunityArea(item) == area;
}

bool matchesOpportunityEligibility(Opportunity item, String eligibility) {
  if (eligibility == 'All eligibility') return true;
  final text =
      '${item.title} ${item.subtitle} ${item.focus} ${item.mode} ${item.meta} ${item.eligibility}'
          .toLowerCase();
  if (eligibility == 'Age 16-18') {
    return text.contains('16-18') ||
        text.contains('16+') ||
        text.contains('high school') ||
        text.contains('school students') ||
        text.contains('school/college');
  }
  if (eligibility == 'Age 18-24') {
    return text.contains('18-24') ||
        text.contains('18+') ||
        text.contains('college') ||
        text.contains('university') ||
        text.contains('students');
  }
  if (eligibility == 'Undergrad') {
    return text.contains('undergrad') ||
        text.contains('undergraduate') ||
        text.contains('ug') ||
        text.contains('college') ||
        text.contains('university');
  }
  if (eligibility == 'Postgrad') {
    return text.contains('postgrad') ||
        text.contains('postgraduate') ||
        text.contains('pg') ||
        text.contains('research') ||
        text.contains('masters') ||
        text.contains('phd');
  }
  if (eligibility == 'Open to all') {
    return text.contains('open globally') ||
        text.contains('open to learners') ||
        text.contains('builders') ||
        text.contains('eligibility varies') ||
        text.contains('check event rules') ||
        text.contains('check each');
  }
  return true;
}

int recommendationScore(Opportunity item, List<String> interests) {
  if (interests.isEmpty) return 0;
  final haystack =
      '${item.title} ${item.subtitle} ${item.tag} ${item.focus} ${item.mode} ${item.eligibility}'
          .toLowerCase();
  var score = 0;
  for (final interest in interests) {
    final normalized = interest.toLowerCase();
    final terms = switch (normalized) {
      'ai/ml' => ['ai', 'ml', 'machine learning', 'artificial intelligence'],
      'ui/ux' => ['ui', 'ux', 'design', 'product design'],
      'data science' => ['data', 'analytics', 'analyst', 'science'],
      'web3' => ['web3', 'blockchain', 'eth', 'crypto'],
      _ => [normalized],
    };
    if (terms.any(haystack.contains)) score += 3;
  }
  if (item.tag == 'Internship' &&
      interests.any(
        (value) =>
            ['Backend', 'Flutter', 'AI/ML', 'Data Science'].contains(value),
      )) {
    score += 1;
  }
  if (item.tag == 'Hackathon' &&
      interests.any(
        (value) =>
            ['AI/ML', 'Flutter', 'Web3', 'Cybersecurity'].contains(value),
      )) {
    score += 1;
  }
  return score;
}

List<Opportunity> sortByRecommendations(
  List<Opportunity> items,
  List<String> interests,
) {
  final scored = [...items];
  scored.sort((a, b) {
    final scoreCompare = recommendationScore(
      b,
      interests,
    ).compareTo(recommendationScore(a, interests));
    if (scoreCompare != 0) return scoreCompare;
    return a.title.compareTo(b.title);
  });
  return scored;
}

CollectionReference<Map<String, dynamic>> get opportunitiesCollection =>
    FirebaseFirestore.instance.collection('opportunities');

CollectionReference<Map<String, dynamic>> get adminsCollection =>
    FirebaseFirestore.instance.collection('admins');

Uri officialUri(String raw) {
  final value = raw.trim();
  if (value.startsWith('http://') || value.startsWith('https://')) {
    return Uri.parse(value);
  }
  return Uri.parse('https://$value');
}

bool hasLaunchSafeOfficialLink(Opportunity item) {
  final value = item.website.trim().toLowerCase();
  if (value.isEmpty) return false;
  if (value.contains('official page to verify')) return false;
  if (value.contains('...')) return false;
  if (value.contains(' ')) return false;
  final uri = officialUri(item.website);
  return uri.scheme == 'https' && uri.host.isNotEmpty && uri.host.contains('.');
}

// True only when the opportunity carries a concrete start AND end date.
// Discovery requires this so undated "Dates to be announced" cards never
// surface in the feed — we only show events the user can actually act on.
bool hasDatedWindow(Opportunity item) {
  final window = opportunityDateWindow(item);
  return window.startDate.isNotEmpty && window.endDate.isNotEmpty;
}

bool hasExpiredDateWindow(Opportunity item) {
  final parsed = DateTime.tryParse(opportunityDateWindow(item).endDate);
  if (parsed == null) return false;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return parsed.isBefore(today);
}

// ---------------------------------------------------------------------------
// Discovery classification model.
// Every safe opportunity is shown and sorted into one of four status buckets
// instead of being hidden when it lacks a date:
//   * fixedDeadline   - has a concrete upcoming date window
//   * alwaysOpen      - rolling / year-round intake
//   * tba             - no date announced, or a past recurring edition
//   * explorePlatform - a portal/career page that opens into many listings
// ---------------------------------------------------------------------------
enum OpportunityStatus { fixedDeadline, alwaysOpen, tba, explorePlatform }

// Aggregators, company career portals, and govt/NGO/job portals: one link
// opens into many opportunities, so these are platforms rather than events.
const platformHostNeedles = <String>[
  'devpost.com',
  'unstop.com',
  'devfolio.co',
  'mlh.io',
  'mlh.com',
  'hackerearth.com',
  'lablab.ai',
  'angelhack.com',
  'dev.events',
  'internshala.com',
  'kaggle.com',
  'codechef.com',
  'atcoder.jp',
  'topcoder.com',
  'hackerrank.com',
  'codeforces.com',
  'leetcode.com',
  'linkedin.com',
  'indeed.com',
  'naukri.com',
  'simplyhired.com',
];
const platformPathNeedles = <String>[
  '/careers',
  '/career',
  '/jobs',
  '/students',
  '/university',
  '/internships',
  '/internship-programme',
  '/hackathons',
  '/competitions',
  '/contests',
  '/challenges',
  '/opportunities',
  '/seasons',
];

bool isExplorePlatform(Opportunity item) {
  final lower = item.website.trim().toLowerCase();
  if (lower.isEmpty) return false;
  if (lower.contains('careers.') || lower.contains('jobs.')) return true;
  if (platformHostNeedles.any(lower.contains)) return true;
  return platformPathNeedles.any(lower.contains);
}

bool isAlwaysOpen(Opportunity item) {
  final text =
      '${item.subtitle} ${item.focus} ${item.eligibility} ${item.meta} ${item.mode}'
          .toLowerCase();
  return text.contains('rolling') ||
      text.contains('year-round') ||
      text.contains('year round') ||
      text.contains('throughout the year') ||
      text.contains('always open') ||
      text.contains('ongoing') ||
      text.contains('anytime') ||
      text.contains('open all year');
}

OpportunityStatus classifyOpportunity(Opportunity item) {
  // Platform first: a portal opens into many opportunities, so it stays an
  // Explore Platform even if it happens to advertise a single date.
  if (isExplorePlatform(item)) return OpportunityStatus.explorePlatform;
  if (hasDatedWindow(item)) {
    // Dated but the window already passed -> recurring/closed -> TBA.
    return hasExpiredDateWindow(item)
        ? OpportunityStatus.tba
        : OpportunityStatus.fixedDeadline;
  }
  if (isAlwaysOpen(item)) return OpportunityStatus.alwaysOpen;
  return OpportunityStatus.tba;
}

String opportunityStatusLabel(OpportunityStatus status) => switch (status) {
  OpportunityStatus.fixedDeadline => 'Fixed deadline',
  OpportunityStatus.alwaysOpen => 'Always open',
  OpportunityStatus.tba => 'TBA',
  OpportunityStatus.explorePlatform => 'Explore platform',
};

// Relaxed gate for backend-sourced (Firestore) opportunities. The sourcing
// pipeline (link_app/functions) already quality-gates every row — English-only,
// https-only, deduped, freshness-swept — so the app only re-checks genuine
// launch safety: a real https link it can actually open. The stricter
// hasLaunchReadySource below (host allowlist, excluded titles, year filter)
// still guards the built-in static seed list, which has no server-side gate.
bool hasLaunchSafeSource(Opportunity item) => hasLaunchSafeOfficialLink(item);

bool hasLaunchReadySource(Opportunity item) {
  if (!hasLaunchSafeOfficialLink(item)) return false;
  if (outdatedOpportunityKeys.contains(opportunityDateKey(item))) return false;
  // No date gate: undated/past entries are no longer hidden here. Discovery
  // shows every safe entry and classifyOpportunity sorts it into a bucket
  // (Fixed deadline / Always open / TBA / Explore platform).
  const reviewerExcludedTitles = {
    'AWS DeepRacer Student League',
    'AtCoder',
    'CFA Institute',
    'Codeforces',
    'FIRST Tech Challenge',
    'HackerRank',
    'ICPC (ACM ICPC)',
    'Microsoft Students',
    'NSS',
    'Topcoder',
    'UNDP',
    'WHO',
    'Wharton Global Youth',
    'Goi Peace Foundation Essay Contest',
  };
  if (reviewerExcludedTitles.contains(item.title)) return false;
  final text =
      '${item.title} ${item.subtitle} ${item.meta} ${item.focus} ${item.eligibility}'
          .toLowerCase();
  if (RegExp(r'\b20(1[0-9]|2[0-5])\b').hasMatch(text)) return false;

  final host = officialUri(item.website).host.toLowerCase();
  final path = officialUri(item.website).path.toLowerCase();
  final source = '$host$path';

  // Curation policy: hackathons must come from an allowlisted host — the space
  // is spam-prone with throwaway domains, so we trust only known organizers and
  // reputable aggregators. Every other category passes on the launch-safe https
  // link already validated above.
  if (item.tag == 'Hackathon') {
    return [
      'events.mlh.io/events',
      'ghw.mlh.io',
      'spaceappschallenge.org',
      'sih.gov.in',
      'ethglobal.com/events',
      'encode.club/hackathons',
      'solana.com/hackathon',
      'devpost.com/hackathons',
      'hackerearth.com/challenges/hackathon',
      'aicrowd.com/challenges',
      'zindi.africa/competitions',
      'lablab.ai',
      'iquhack.mit.edu',
      'hackcbs.tech',
      'hackindia.xyz',
      'techfest.org',
      'shaastra.org',
      'pragyan.org',
      'eservices.dot.gov.in/5ghackathon',
      'ethindia.co',
      'unstop.com/hackathons',
      'mlh.io/seasons',
      'angelhack.com',
      // Reputable hackathon aggregators / verified event hosts (web-sourced).
      'dev.events',
      'devpost.com',
      'showerhacks.org',
    ].any(source.contains);
  }

  // Internships, competitions, research programs, volunteer services and any
  // other category are accepted on the launch-safe https link validated above —
  // company career pages and program portals are legitimate and far too
  // numerous to maintain an allowlist for.
  return true;
}
