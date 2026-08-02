part of 'main.dart';

// ===========================================================================
// Phase 5 — Two-sided & viral.
//   * Recruiter Talent Search — browse students by skill, view their public
//     profile + verified proof, and message them (reuses public_profiles +
//     the existing threads messaging). A focused v1 of the recruiter side.
//   * Portfolio share — one tap to share your public Nexora profile URL.
// A dedicated recruiter shell / role verification is a later enhancement.
// ===========================================================================

const List<String> kTalentSkills = [
  'AI/ML',
  'Flutter',
  'React',
  'Python',
  'UI/UX',
  'Backend',
  'Data Science',
  'Cybersecurity',
  'Product',
  'Web3',
];

class CarbonTalentSearchCard extends StatelessWidget {
  const CarbonTalentSearchCard({super.key});

  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      onTap: () => openLinkPage(context, const TalentSearchPage()),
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
              Icons.groups_2_outlined,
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
                  'Hiring? Find talent',
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: NexoraSpace.xxs),
                Text(
                  'Search students by skill and message them',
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

class TalentSearchPage extends StatefulWidget {
  const TalentSearchPage({super.key});

  @override
  State<TalentSearchPage> createState() => _TalentSearchPageState();
}

class _TalentSearchPageState extends State<TalentSearchPage> {
  String? _skill;

  Query<Map<String, dynamic>> get _query {
    final base = FirebaseFirestore.instance.collection('public_profiles');
    if (_skill == null) {
      return base.orderBy('updatedAt', descending: true).limit(40);
    }
    return base.where('skills', arrayContains: _skill).limit(40);
  }

  @override
  Widget build(BuildContext context) {
    return NexoraSubPageShell(
      title: 'Find talent',
      eyebrow: 'Recruiter',
      subtitle:
          'Browse students by skill. Tap a profile to see their verified '
          'proof of work and start a conversation.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _skillChip(
                  'All',
                  _skill == null,
                  () => setState(() => _skill = null),
                ),
                for (final s in kTalentSkills)
                  _skillChip(s, _skill == s, () => setState(() => _skill = s)),
              ],
            ),
          ),
          const SizedBox(height: NexoraSpace.lg),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _query.snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.only(top: 30),
                  child: Center(
                    child: SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                  ),
                );
              }
              final docs = (snapshot.data?.docs ?? const [])
                  .where((d) => d.id != currentUid)
                  .toList();
              if (docs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: NexoraStateCard(
                    icon: Icons.person_search_rounded,
                    title: 'No profiles here yet',
                    body:
                        'Try another skill — students appear here as they build '
                        'out their public profiles.',
                  ),
                );
              }
              return Column(
                children: [
                  for (final d in docs)
                    _CandidateCard(uid: d.id, data: d.data()),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _skillChip(String label, bool active, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NexoraRadius.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? NexoraColors.accent.withValues(alpha: .2)
                : NexoraColors.softBlue.withValues(alpha: .5),
            borderRadius: BorderRadius.circular(NexoraRadius.pill),
            border: Border.all(
              color: active
                  ? NexoraColors.accent.withValues(alpha: .5)
                  : NexoraColors.line,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? NexoraColors.accent : NexoraColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({required this.uid, required this.data});

  final String uid;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final name = (data['displayName'] ?? 'Student').toString();
    final headline = (data['headline'] ?? '').toString();
    final skills = ((data['skills'] as List?) ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .take(5)
        .toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CarbonGlassCard(
        onTap: () => openLinkPage(
          context,
          FreelancerPublicProfilePage(uid: uid, fallbackName: name),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: NexoraColors.accent.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(NexoraRadius.control),
                  ),
                  child: Text(
                    initialsFromTitle(name),
                    style: const TextStyle(
                      color: NexoraColors.accent,
                      fontSize: 16,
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
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: NexoraColors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (headline.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          headline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: NexoraColors.muted,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Message',
                  icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: NexoraColors.accent,
                    size: 20,
                  ),
                  onPressed: () => openThreadWith(
                    context,
                    otherUid: uid,
                    otherName: name,
                    contextType: 'recruiter',
                  ),
                ),
              ],
            ),
            if (skills.isNotEmpty) ...[
              const SizedBox(height: NexoraSpace.sm),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final s in skills) CarbonBadge(label: s)],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// --------------------------- Portfolio share ------------------------------
class CarbonPortfolioShareCard extends StatelessWidget {
  const CarbonPortfolioShareCard({super.key});

  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      accent: NexoraColors.cyan,
      onTap: () async {
        await upsertPublicProfile();
        await Share.share(
          "Here's my Nexora profile — verified proof of what I've built and "
          'shipped: https://tonexora.com/u/$currentUid',
          subject: 'My Nexora profile',
        );
      },
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: NexoraColors.cyan.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(NexoraRadius.control),
            ),
            child: const Icon(
              Icons.ios_share_rounded,
              color: NexoraColors.cyan,
              size: 20,
            ),
          ),
          const SizedBox(width: NexoraSpace.smd),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Share your portfolio',
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: NexoraSpace.xxs),
                Text(
                  'A public page of your verified proof of work',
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
            color: NexoraColors.cyan,
            size: 20,
          ),
        ],
      ),
    );
  }
}
