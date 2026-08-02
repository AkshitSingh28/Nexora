part of 'main.dart';

// ===========================================================================
// The "Brain" — decision intelligence over the data Phase 1 generates.
//   * Career Trajectory Graph  (reads trajectories/{key})
//   * Odds Engine              (client-side, from trajectory + profile)
//   * Reverse Match            (project skills -> qualifying opportunities)
//   * Regret Minimizer         (which saved opportunity to chase this week)
// All read-only + client-side except the trajectory aggregate, which is built
// nightly by the buildTrajectories Cloud Function.
// ===========================================================================

const int kTrajectoryMinCohort = 8;

// Mirror of the server's trajectoryKey(): the normalized title|site identity
// with slashes mapped to "_" (Firestore doc ids cannot contain "/").
String trajectoryKey(Opportunity item) {
  final id = normalizedOpportunityIdentity(item).replaceAll('/', '_');
  return id.length > 400 ? id.substring(0, 400) : id;
}

class TrajectoryData {
  const TrajectoryData({
    required this.title,
    required this.applied,
    required this.offers,
    required this.offerRate,
    required this.nextSteps,
    required this.offerTopSkills,
  });

  final String title;
  final int applied;
  final int offers;
  final double offerRate;
  final List<({String title, int count})> nextSteps;
  final List<String> offerTopSkills;

  bool get hasCohort => applied >= kTrajectoryMinCohort;

  static TrajectoryData? fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) return null;
    final steps = ((data['nextSteps'] as List?) ?? const [])
        .whereType<Map>()
        .map(
          (e) => (
            title: (e['title'] ?? '').toString(),
            count: (e['count'] as num?)?.toInt() ?? 0,
          ),
        )
        .where((e) => e.title.isNotEmpty)
        .toList();
    return TrajectoryData(
      title: (data['title'] ?? '').toString(),
      applied: (data['applied'] as num?)?.toInt() ?? 0,
      offers: (data['offers'] as num?)?.toInt() ?? 0,
      offerRate: (data['offerRate'] as num?)?.toDouble() ?? 0,
      nextSteps: steps,
      offerTopSkills: ((data['offerTopSkills'] as List?) ?? const [])
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }
}

Future<TrajectoryData?> loadTrajectory(Opportunity item) async {
  try {
    final doc = await FirebaseFirestore.instance
        .collection('trajectories')
        .doc(trajectoryKey(item))
        .get();
    return TrajectoryData.fromDoc(doc);
  } catch (_) {
    return null;
  }
}

// --------------------------------------------------------------------------
// Odds Engine — a transparent, honest client-side estimate. No black box:
// we blend the opportunity's real base acceptance rate with how the student's
// profile compares to the offer cohort, and we always show the "why".
// --------------------------------------------------------------------------
enum OddsBand { strong, reach, longShot, unknown }

class OddsResult {
  const OddsResult({
    required this.band,
    required this.probability,
    required this.factors,
    required this.hasData,
  });

  final OddsBand band;
  final double probability;
  final List<String> factors;
  final bool hasData;

  String get label => switch (band) {
    OddsBand.strong => 'Strong match',
    OddsBand.reach => 'Reach',
    OddsBand.longShot => 'Long shot',
    OddsBand.unknown => 'Not enough data yet',
  };

  Color get color => switch (band) {
    OddsBand.strong => NexoraColors.success,
    OddsBand.reach => NexoraColors.warning,
    OddsBand.longShot => NexoraColors.danger,
    OddsBand.unknown => NexoraColors.muted,
  };
}

OddsResult computeOdds({
  required TrajectoryData? trajectory,
  required Map<String, dynamic> profile,
  required int credentialCount,
}) {
  if (trajectory == null || !trajectory.hasCohort) {
    return const OddsResult(
      band: OddsBand.unknown,
      probability: 0,
      factors: [],
      hasData: false,
    );
  }

  final skills = ((profile['skills'] as List?) ?? const [])
      .map((e) => e.toString().toLowerCase().trim())
      .where((e) => e.isNotEmpty)
      .toSet();
  final cohortSkills = trajectory.offerTopSkills
      .map((e) => e.toLowerCase().trim())
      .toList();
  final overlap = cohortSkills.isEmpty
      ? 0.5
      : cohortSkills.where(skills.contains).length / cohortSkills.length;
  final completeness = (profileGrowthScore(profile) / 100).clamp(0.0, 1.0);
  final credentialSignal = (credentialCount / 3).clamp(0.0, 1.0);
  final userSignal =
      0.5 * overlap + 0.3 * completeness + 0.2 * credentialSignal;

  final base = trajectory.offerRate;
  final probability = (base * (0.5 + userSignal)).clamp(0.02, 0.95);
  final band = probability >= 0.45
      ? OddsBand.strong
      : probability >= 0.2
      ? OddsBand.reach
      : OddsBand.longShot;

  final factors = <String>[
    'Base acceptance here ≈ ${(base * 100).round()}% '
        '(${trajectory.offers}/${trajectory.applied} students)',
  ];
  final missing = cohortSkills.where((s) => !skills.contains(s)).toList();
  if (missing.isNotEmpty) {
    factors.add('Offer-getters often had: ${missing.take(3).join(', ')}');
  }
  if (completeness < 0.8) {
    factors.add('A more complete profile would lift your odds');
  }
  if (credentialCount == 0) {
    factors.add('Verified proof of work strengthens your case');
  }

  return OddsResult(
    band: band,
    probability: probability.toDouble(),
    factors: factors,
    hasData: true,
  );
}

// Combined intelligence block for the opportunity detail page: the Odds panel
// plus the "students like you went on to…" trajectory strip.
class CarbonOpportunityIntelligence extends StatefulWidget {
  const CarbonOpportunityIntelligence({super.key, required this.item});

  final Opportunity item;

  @override
  State<CarbonOpportunityIntelligence> createState() =>
      _CarbonOpportunityIntelligenceState();
}

class _CarbonOpportunityIntelligenceState
    extends State<CarbonOpportunityIntelligence> {
  bool _loading = true;
  OddsResult? _odds;
  TrajectoryData? _trajectory;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        loadTrajectory(widget.item),
        currentUserDoc().get(),
        currentUserDoc().collection('credentials').get(),
      ]);
      final trajectory = results[0] as TrajectoryData?;
      final profile =
          (results[1] as DocumentSnapshot<Map<String, dynamic>>).data() ??
          const <String, dynamic>{};
      final credentialCount =
          (results[2] as QuerySnapshot<Map<String, dynamic>>).docs.length;
      final odds = computeOdds(
        trajectory: trajectory,
        profile: profile,
        credentialCount: credentialCount,
      );
      if (!mounted) return;
      setState(() {
        _trajectory = trajectory;
        _odds = odds;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 90,
        child: Center(
          child: SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    final odds = _odds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your odds',
          style: TextStyle(
            color: NexoraColors.text,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: NexoraSpace.sm),
        if (odds == null || !odds.hasData)
          _OddsColdStart()
        else
          _OddsCard(odds: odds),
        if (_trajectory != null && _trajectory!.nextSteps.isNotEmpty) ...[
          const SizedBox(height: 18),
          _TrajectoryStrip(steps: _trajectory!.nextSteps),
        ],
      ],
    );
  }
}

class _OddsColdStart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: NexoraColors.muted.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(NexoraRadius.control),
            ),
            child: const Icon(
              Icons.insights_rounded,
              color: NexoraColors.muted,
              size: 21,
            ),
          ),
          const SizedBox(width: NexoraSpace.smd),
          const Expanded(
            child: Text(
              'Not enough data yet. As more students track this opportunity, '
              "we'll show your real odds and what got others in.",
              style: TextStyle(
                color: NexoraColors.muted,
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OddsCard extends StatelessWidget {
  const _OddsCard({required this.odds});

  final OddsResult odds;

  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      accent: odds.color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: odds.color.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(NexoraRadius.pill),
                  border: Border.all(color: odds.color.withValues(alpha: .4)),
                ),
                child: Text(
                  odds.label,
                  style: TextStyle(
                    color: odds.color,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${(odds.probability * 100).round()}%',
                style: TextStyle(
                  color: odds.color,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: NexoraSpace.smd),
          for (final factor in odds.factors) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.circle, color: NexoraColors.muted, size: 5),
                ),
                const SizedBox(width: NexoraSpace.xs),
                Expanded(
                  child: Text(
                    factor,
                    style: const TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 13,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          const SizedBox(height: 2),
          Text(
            'An estimate from real outcomes — not a guarantee.',
            style: TextStyle(
              color: NexoraColors.muted.withValues(alpha: .7),
              fontSize: 11,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrajectoryStrip extends StatelessWidget {
  const _TrajectoryStrip({required this.steps});

  final List<({String title, int count})> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Students who did this also pursued',
          style: TextStyle(
            color: NexoraColors.text,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: NexoraSpace.sm),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final step in steps)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: NexoraColors.softBlue.withValues(alpha: .5),
                  borderRadius: BorderRadius.circular(NexoraRadius.pill),
                  border: Border.all(color: NexoraColors.line),
                ),
                child: Text(
                  step.title,
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ==========================================================================
// Reverse Match — "point at what you built, we'll find what it qualifies you
// for." Ranks opportunities by how well their text matches the given skills.
// ==========================================================================
int reverseMatchScore(Opportunity opp, List<String> skills) {
  if (skills.isEmpty) return 0;
  final haystack =
      '${opp.title} ${opp.subtitle} ${opp.tag} ${opp.focus} ${opp.mode} ${opp.eligibility}'
          .toLowerCase();
  var score = 0;
  for (final skill in skills) {
    final needle = skill.toLowerCase().trim();
    if (needle.length < 2) continue;
    if (haystack.contains(needle)) score += 3;
  }
  return score;
}

// Combine profile skills + every project's stack into one skill vector.
List<String> skillsFromProfile(Map<String, dynamic> profile) {
  final out = <String>{};
  for (final s in (profile['skills'] as List?) ?? const []) {
    final v = s.toString().trim();
    if (v.isNotEmpty) out.add(v);
  }
  for (final p in (profile['projects'] as List?) ?? const []) {
    if (p is Map) {
      final stack = (p['stack'] ?? '').toString();
      for (final part in stack.split(RegExp(r'[,/|]'))) {
        final v = part.trim();
        if (v.isNotEmpty) out.add(v);
      }
    }
  }
  return out.toList();
}

class ReverseMatchPage extends StatefulWidget {
  const ReverseMatchPage({super.key, required this.skills});

  final List<String> skills;

  @override
  State<ReverseMatchPage> createState() => _ReverseMatchPageState();
}

class _ReverseMatchPageState extends State<ReverseMatchPage> {
  bool _loading = true;
  List<Opportunity> _matches = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final all = await watchAllOpportunities().first;
      final scored =
          all
              .map((o) => (opp: o, score: reverseMatchScore(o, widget.skills)))
              .where((e) => e.score > 0)
              .toList()
            ..sort((a, b) => b.score.compareTo(a.score));
      if (!mounted) return;
      setState(() {
        _matches = scored.map((e) => e.opp).take(40).toList();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NexoraSubPageShell(
      title: 'Matches for your work',
      eyebrow: 'Reverse match',
      subtitle: widget.skills.isEmpty
          ? 'Add skills or a project to get matches.'
          : 'Opportunities that fit: ${widget.skills.take(6).join(', ')}',
      child: _body(),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.only(top: 40),
        child: Center(
          child: SizedBox.square(
            dimension: 26,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        ),
      );
    }
    if (_matches.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 20),
        child: NexoraStateCard(
          icon: Icons.travel_explore_rounded,
          title: 'No matches yet',
          body:
              'Add more skills or a project with a tech stack on your profile, '
              'and we\'ll surface opportunities you qualify for.',
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final opp in _matches)
          CarbonOpportunityMockCard.fromOpportunity(opp),
      ],
    );
  }
}

// Profile entry point: turns the student's skills + project stacks into a
// Reverse Match search.
class CarbonReverseMatchButton extends StatelessWidget {
  const CarbonReverseMatchButton({super.key, required this.profile});

  final Map<String, dynamic> profile;

  @override
  Widget build(BuildContext context) {
    final skills = skillsFromProfile(profile);
    return CarbonGlassCard(
      accent: NexoraColors.accent,
      onTap: () {
        if (skills.isEmpty) {
          showActionMessage(
            context,
            'Add skills or a project first to find matches.',
            kind: ActionMessageKind.info,
          );
          return;
        }
        openLinkPage(context, ReverseMatchPage(skills: skills));
      },
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: NexoraColors.accent.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(NexoraRadius.control),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: NexoraColors.accent,
              size: 21,
            ),
          ),
          const SizedBox(width: NexoraSpace.smd),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Find opportunities for your skills',
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: NexoraSpace.xxs),
                Text(
                  'Match your projects and stack to live opportunities',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_rounded,
            color: NexoraColors.accent,
            size: 20,
          ),
        ],
      ),
    );
  }
}

// ==========================================================================
// Regret Minimizer — of everything you've saved, which is worth your limited
// time this week? Scores each saved opportunity by deadline urgency and fit.
// ==========================================================================
class RegretPick {
  const RegretPick({
    required this.item,
    required this.score,
    required this.reason,
  });
  final Opportunity item;
  final double score;
  final String reason;
}

List<RegretPick> rankSavedOpportunities(
  List<Opportunity> saved,
  List<String> interests,
) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final picks = <RegretPick>[];
  for (final item in saved) {
    final match = recommendationScore(item, interests);
    DateTime? deadline;
    final end = opportunityDateWindow(item).endDate;
    if (end.isNotEmpty) deadline = DateTime.tryParse(end);

    double urgency;
    String reason;
    if (deadline != null) {
      final days = DateTime(
        deadline.year,
        deadline.month,
        deadline.day,
      ).difference(today).inDays;
      if (days < 0) {
        continue; // deadline passed — not worth chasing
      }
      urgency = (30 - days).clamp(0, 30).toDouble();
      reason = days == 0
          ? 'Deadline today'
          : days == 1
          ? 'Deadline tomorrow'
          : 'Deadline in $days days';
    } else {
      urgency = 6; // undated: mild baseline
      reason = 'Open now';
    }
    if (match > 0) {
      reason = '$reason · fits your interests';
    }
    final score = urgency + match * 2.0;
    picks.add(RegretPick(item: item, score: score, reason: reason));
  }
  picks.sort((a, b) => b.score.compareTo(a.score));
  return picks;
}

class CarbonRegretCard extends StatelessWidget {
  const CarbonRegretCard({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: watchUserDoc(),
      builder: (context, profileSnap) {
        final interests =
            ((profileSnap.data?.data()?['interests'] as List?) ?? const [])
                .map((e) => e.toString())
                .toList();
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: watchSavedOpportunities(),
          builder: (context, savedSnap) {
            if (savedSnap.connectionState == ConnectionState.waiting) {
              return const CarbonGlassCard(
                child: SizedBox(
                  height: 40,
                  child: Center(
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              );
            }
            final saved = (savedSnap.data?.docs ?? const [])
                .map(Opportunity.fromFirestore)
                .toList();
            if (saved.isEmpty) {
              return const CarbonGlassCard(
                child: Row(
                  children: [
                    Icon(
                      Icons.bookmark_border_rounded,
                      color: NexoraColors.muted,
                      size: 20,
                    ),
                    SizedBox(width: NexoraSpace.sm),
                    Expanded(
                      child: Text(
                        'Save opportunities from Discover and we\'ll help you '
                        'pick which to chase first.',
                        style: TextStyle(
                          color: NexoraColors.muted,
                          fontSize: 13,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            final picks = rankSavedOpportunities(
              saved,
              interests,
            ).take(3).toList();
            if (picks.isEmpty) {
              return const CarbonGlassCard(
                child: Text(
                  'Your saved opportunities have all passed their deadlines. '
                  'Discover fresh ones to keep momentum.',
                  style: TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }
            return CarbonGlassCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < picks.length; i++)
                    _RegretRow(
                      item: picks[i].item,
                      reason: picks[i].reason,
                      rank: i + 1,
                      last: i == picks.length - 1,
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _RegretRow extends StatelessWidget {
  const _RegretRow({
    required this.item,
    required this.reason,
    required this.rank,
    required this.last,
  });

  final Opportunity item;
  final String reason;
  final int rank;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openLinkPage(context, OpportunityDetailsPage(item: item)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: last ? Colors.transparent : NexoraColors.line,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: NexoraColors.accent.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: NexoraColors.accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: NexoraSpace.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    reason,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: NexoraColors.muted,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
