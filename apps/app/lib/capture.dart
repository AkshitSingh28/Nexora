part of 'main.dart';

// ===========================================================================
// Phase 4 — Moat & Capture.
//   * Skill Market Index  — "Bloomberg for student skills" (reads skill_index)
//   * Share-to-Nexora     — paste a link/text, AI parses it into a tracked
//                           opportunity (native share-sheet + OCR are a
//                           follow-up; this is the in-app ingest path).
// ===========================================================================

// --------------------------- Skill Market Index ---------------------------
class CarbonSkillMarketCard extends StatelessWidget {
  const CarbonSkillMarketCard({super.key});

  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      accent: NexoraColors.teal,
      onTap: () => openLinkPage(context, const SkillMarketPage()),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: NexoraColors.teal.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(NexoraRadius.control),
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              color: NexoraColors.teal,
              size: 21,
            ),
          ),
          const SizedBox(width: NexoraSpace.smd),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Skill Market Index',
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: NexoraSpace.xxs),
                Text(
                  'What the market is hiring for right now',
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
            color: NexoraColors.teal,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class SkillMarketPage extends StatelessWidget {
  const SkillMarketPage({super.key});

  @override
  Widget build(BuildContext context) {
    return NexoraSubPageShell(
      title: 'Skill Market Index',
      eyebrow: 'Live demand',
      subtitle:
          'Demand across live opportunities and gigs — decide what to learn '
          'next from real data, not vibes.',
      child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: sharedAppStream(
          'skill_index',
          () => FirebaseFirestore.instance
              .collection('skill_index')
              .doc('current')
              .snapshots(),
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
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
          final skills =
              ((snapshot.data?.data()?['skills'] as List?) ?? const [])
                  .whereType<Map>()
                  .map(
                    (e) => (
                      name: (e['name'] ?? '').toString(),
                      count: (e['count'] as num?)?.toInt() ?? 0,
                      prev: (e['prev'] as num?)?.toInt() ?? 0,
                    ),
                  )
                  .where((e) => e.name.isNotEmpty && e.count > 0)
                  .toList();
          if (skills.isEmpty) {
            return const Padding(
              padding: EdgeInsets.only(top: 20),
              child: NexoraStateCard(
                icon: Icons.query_stats_rounded,
                title: 'Index is warming up',
                body:
                    'The weekly market scan has not produced data yet. Check '
                    'back soon to see which skills are trending.',
              ),
            );
          }
          final maxCount = skills.first.count;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final s in skills)
                _SkillBar(
                  name: s.name,
                  count: s.count,
                  prev: s.prev,
                  fraction: maxCount == 0 ? 0 : s.count / maxCount,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SkillBar extends StatelessWidget {
  const _SkillBar({
    required this.name,
    required this.count,
    required this.prev,
    required this.fraction,
  });

  final String name;
  final int count;
  final int prev;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final delta = count - prev;
    final (Color trendColor, IconData trendIcon, String trendText) = prev == 0
        ? (NexoraColors.teal, Icons.fiber_new_rounded, 'new')
        : delta > 0
        ? (NexoraColors.success, Icons.arrow_upward_rounded, '+$delta')
        : delta < 0
        ? (NexoraColors.danger, Icons.arrow_downward_rounded, '$delta')
        : (NexoraColors.muted, Icons.remove_rounded, '0');

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(trendIcon, color: trendColor, size: 13),
              const SizedBox(width: NexoraSpace.xxs),
              Text(
                trendText,
                style: TextStyle(
                  color: trendColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: NexoraSpace.sm),
              Text(
                '$count',
                style: const TextStyle(
                  color: NexoraColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(NexoraRadius.pill),
            child: Stack(
              children: [
                Container(height: 8, color: NexoraColors.line),
                FractionallySizedBox(
                  widthFactor: fraction.clamp(0.02, 1.0),
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          NexoraColors.accent,
                          NexoraColors.teal.withValues(alpha: .8),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------- Share-to-Nexora ------------------------------
class IngestPage extends StatefulWidget {
  const IngestPage({super.key});

  @override
  State<IngestPage> createState() => _IngestPageState();
}

class _IngestPageState extends State<IngestPage> {
  final TextEditingController _input = TextEditingController();
  bool _busy = false;
  Map<String, dynamic>? _parsed;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _parse() async {
    if (_input.text.trim().isEmpty || _busy) return;
    if (!await currentUserIsAdmin()) {
      if (mounted) showUpgradeToProSheet(context);
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      final data = await callAiFunction('ingestOpportunity', {
        'text': _input.text.trim(),
      });
      final parsed = data['parsed'];
      if (parsed is Map) {
        setState(() => _parsed = parsed.cast<String, dynamic>());
      } else if (mounted) {
        showActionMessage(
          context,
          "That didn't look like an opportunity. Try a clearer link or text.",
          kind: ActionMessageKind.info,
        );
      }
    } on AiLimitException {
      if (mounted) {
        showActionMessage(
          context,
          "You've hit today's limit.",
          kind: ActionMessageKind.warning,
        );
      }
    } catch (_) {
      if (mounted) {
        showActionMessage(
          context,
          'Could not parse right now.',
          kind: ActionMessageKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Opportunity _toOpportunity(Map<String, dynamic> p) {
    final tag = (p['category'] ?? 'Opportunity').toString();
    return Opportunity(
      logo: initialsFromTitle(p['title']),
      title: (p['title'] ?? '').toString(),
      subtitle: (p['organizer'] ?? 'Shared with Nexora').toString(),
      tag: tag,
      meta: 'Shared',
      accent: accentForTag(tag),
      focus: (p['summary'] ?? '').toString(),
      mode: 'Varies',
      eligibility: 'Check official rules',
      website: (p['website'] ?? '').toString(),
      endDate: (p['deadline'] ?? '').toString(),
    );
  }

  Future<void> _save() async {
    final parsed = _parsed;
    if (parsed == null) return;
    setState(() => _busy = true);
    try {
      final opp = _toOpportunity(parsed);
      await saveOpportunity(opp);
      await recordUserEvent('ingest', action: 'saved', title: opp.title);
      if (mounted) {
        Navigator.of(context).pop();
        showActionMessage(context, 'Saved to your shortlist.');
      }
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        showSaveError(context, error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return NexoraSubPageShell(
      title: 'Add an opportunity',
      eyebrow: 'Share to Nexora',
      subtitle:
          'Paste a link or the text of any opportunity — a WhatsApp forward, a '
          'poster caption, an email — and we\'ll turn it into a tracked card.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _input,
            maxLines: 5,
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: 'Paste a link or opportunity text…',
              hintStyle: const TextStyle(
                color: NexoraColors.muted,
                fontSize: 13,
              ),
              filled: true,
              fillColor: NexoraColors.softBlue.withValues(alpha: .5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(NexoraRadius.control),
                borderSide: const BorderSide(color: NexoraColors.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(NexoraRadius.control),
                borderSide: const BorderSide(color: NexoraColors.line),
              ),
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
          if (_parsed != null) _preview(_parsed!),
          const SizedBox(height: NexoraSpace.smd),
          ElevatedButton.icon(
            onPressed: _busy
                ? null
                : _parsed == null
                ? _parse
                : _save,
            icon: _busy
                ? const SizedBox.shrink()
                : Icon(
                    _parsed == null
                        ? Icons.auto_awesome_rounded
                        : Icons.bookmark_added_rounded,
                    size: 18,
                  ),
            label: _busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(_parsed == null ? 'Parse with AI' : 'Save to tracker'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              backgroundColor: NexoraColors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          if (_parsed != null) ...[
            const SizedBox(height: NexoraSpace.xs),
            Center(
              child: TextButton(
                onPressed: _busy ? null : () => setState(() => _parsed = null),
                child: const Text('Edit text'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _preview(Map<String, dynamic> p) {
    final title = (p['title'] ?? '').toString();
    final organizer = (p['organizer'] ?? '').toString();
    final category = (p['category'] ?? '').toString();
    final deadline = (p['deadline'] ?? '').toString();
    final website = (p['website'] ?? '').toString();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NexoraColors.softBlue.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(NexoraRadius.feature),
        border: Border.all(color: NexoraColors.accent.withValues(alpha: .35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (organizer.isNotEmpty) ...[
            const SizedBox(height: NexoraSpace.xxs),
            Text(
              organizer,
              style: const TextStyle(
                color: NexoraColors.muted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: NexoraSpace.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (category.isNotEmpty) CarbonBadge(label: category),
              if (deadline.isNotEmpty) CarbonBadge(label: 'Due $deadline'),
              if (website.isNotEmpty) const CarbonBadge(label: 'Link found'),
            ],
          ),
        ],
      ),
    );
  }
}
