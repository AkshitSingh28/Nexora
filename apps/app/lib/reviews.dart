part of 'main.dart';

// ---------------------------------------------------------------------------
// Opportunity Reviews — "Glassdoor for student opportunities". Students who
// actually engaged with an opportunity (tracked it to Applied or beyond) can
// rate and review it. Reviews are one-per-user; the aggregate is computed
// server-side (aggregateOpportunityReviews) and mirrored onto the opportunity.
// ---------------------------------------------------------------------------

const List<String> kReviewTags = [
  'Beginner-friendly',
  'Well organised',
  'Prize paid',
  'Great mentors',
  'Would recommend',
  'Competitive',
  'Time-consuming',
  'Legit',
];

const Set<String> _engagedStages = {
  'Applied',
  'Shortlisted',
  'Interview',
  'Offer',
  'Rejected',
};

DocumentReference<Map<String, dynamic>> opportunityReviewSummaryRef(
  String oppKey,
) => FirebaseFirestore.instance.collection('opportunity_reviews').doc(oppKey);

CollectionReference<Map<String, dynamic>> opportunityReviewsRef(
  String oppKey,
) => opportunityReviewSummaryRef(oppKey).collection('reviews');

// A student may review only an opportunity they have genuinely engaged with —
// i.e. they moved a matching application past "Saved" in their own tracker.
Future<bool> userHasEngagedApplication(String title) async {
  if (currentUid == 'signed-out-user') return false;
  final normalized = title.trim().toLowerCase();
  if (normalized.isEmpty) return false;
  try {
    final snap = await applicationsCollection().get();
    for (final doc in snap.docs) {
      final data = doc.data();
      final docTitle = (data['title'] ?? '').toString().trim().toLowerCase();
      final status = (data['status'] ?? '').toString();
      if (docTitle == normalized && _engagedStages.contains(status)) {
        return true;
      }
    }
  } catch (_) {}
  return false;
}

Future<void> submitOpportunityReview({
  required String oppKey,
  required String title,
  required int stars,
  required String text,
  required List<String> tags,
  required bool verified,
}) async {
  final ref = opportunityReviewsRef(oppKey).doc(currentUid);
  final existing = await ref.get();
  final payload = <String, dynamic>{
    'stars': stars,
    'text': cleanText(text, maxLength: 1000),
    'tags': tags.take(8).toList(),
    'verified': verified,
    'title': cleanText(title, maxLength: 160),
    'updatedAt': FieldValue.serverTimestamp(),
  };
  // Only stamp createdAt on first write so edits keep the original date.
  if (!existing.exists) {
    payload['createdAt'] = FieldValue.serverTimestamp();
  }
  await ref.set(payload, SetOptions(merge: true));
}

// Compact star + average, used on cards and the detail header.
class OpportunityRatingChip extends StatelessWidget {
  const OpportunityRatingChip({
    super.key,
    required this.avg,
    required this.count,
    this.compact = false,
  });

  final double avg;
  final int count;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 9, vertical: 4),
      decoration: BoxDecoration(
        color: NexoraColors.gold.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(NexoraRadius.pill),
        border: Border.all(color: NexoraColors.gold.withValues(alpha: .30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: NexoraColors.gold, size: 14),
          const SizedBox(width: NexoraSpace.xxs),
          Text(
            avg.toStringAsFixed(1),
            style: const TextStyle(
              color: NexoraColors.gold,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: NexoraSpace.xxs),
            Text(
              '($count)',
              style: TextStyle(
                color: NexoraColors.gold.withValues(alpha: .8),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// A static row of 5 stars filled to [value].
class _StarRow extends StatelessWidget {
  const _StarRow({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
            color: NexoraColors.gold,
            size: 16,
          ),
      ],
    );
  }
}

class CarbonReviewsSection extends StatefulWidget {
  const CarbonReviewsSection({super.key, required this.item});

  final Opportunity item;

  @override
  State<CarbonReviewsSection> createState() => _CarbonReviewsSectionState();
}

class _CarbonReviewsSectionState extends State<CarbonReviewsSection> {
  bool _canReview = false;
  bool _checkedGate = false;

  String get _oppKey => opportunityKey(widget.item);

  @override
  void initState() {
    super.initState();
    _checkGate();
  }

  Future<void> _checkGate() async {
    final can = await userHasEngagedApplication(widget.item.title);
    if (!mounted) return;
    setState(() {
      _canReview = can;
      _checkedGate = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: sharedAppStream(
        'opportunity_reviews/$_oppKey',
        () => opportunityReviewsRef(
          _oppKey,
        ).orderBy('updatedAt', descending: true).snapshots(),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const LoadingList(count: 1);
        }
        final docs = snapshot.data?.docs ?? const [];
        var sum = 0;
        var count = 0;
        for (final doc in docs) {
          final stars = (doc.data()['stars'] as num?)?.toInt() ?? 0;
          if (stars >= 1 && stars <= 5) {
            sum += stars;
            count += 1;
          }
        }
        final avg = count > 0 ? sum / count : 0.0;
        final alreadyReviewed = docs.any((d) => d.id == currentUid);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Community reviews',
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (count > 0) OpportunityRatingChip(avg: avg, count: count),
              ],
            ),
            const SizedBox(height: NexoraSpace.xxs),
            Text(
              count == 0
                  ? 'No reviews yet — be the first to share your experience.'
                  : '$count ${count == 1 ? 'review' : 'reviews'} from students who took part',
              style: const TextStyle(
                color: NexoraColors.muted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: NexoraSpace.smd),
            _writeAction(alreadyReviewed),
            if (docs.isNotEmpty) ...[
              const SizedBox(height: NexoraSpace.md),
              for (final doc in docs)
                _ReviewTile(data: doc.data(), reviewerId: doc.id),
            ],
          ],
        );
      },
    );
  }

  Widget _writeAction(bool alreadyReviewed) {
    if (!_checkedGate) {
      return const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    if (!_canReview && !alreadyReviewed) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: NexoraColors.softBlue.withValues(alpha: .5),
          borderRadius: BorderRadius.circular(NexoraRadius.control),
          border: Border.all(color: NexoraColors.line),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.lock_outline_rounded,
              color: NexoraColors.muted,
              size: 16,
            ),
            SizedBox(width: NexoraSpace.xs),
            Expanded(
              child: Text(
                'Add this to your tracker and mark it Applied to leave a verified review.',
                style: TextStyle(
                  color: NexoraColors.muted,
                  fontSize: 12,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: () => _openReviewSheet(),
      icon: Icon(
        alreadyReviewed ? Icons.edit_rounded : Icons.rate_review_outlined,
        size: 18,
      ),
      label: Text(alreadyReviewed ? 'Edit your review' : 'Write a review'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
        foregroundColor: NexoraColors.accent,
        side: BorderSide(color: NexoraColors.accent.withValues(alpha: .5)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NexoraRadius.control),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
    );
  }

  Future<void> _openReviewSheet() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) =>
          _ReviewSheet(item: widget.item, verified: _canReview),
    );
    if (saved == true && mounted) {
      showActionMessage(context, 'Thanks — your review is live.');
    }
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.data, required this.reviewerId});

  final Map<String, dynamic> data;
  final String reviewerId;

  @override
  Widget build(BuildContext context) {
    final stars = (data['stars'] as num?)?.toInt() ?? 0;
    final text = (data['text'] ?? '').toString();
    final verified = data['verified'] == true;
    final tags = ((data['tags'] as List?) ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    final isMine = reviewerId == currentUid;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: NexoraColors.softBlue.withValues(alpha: .4),
        borderRadius: BorderRadius.circular(NexoraRadius.control),
        border: Border.all(color: NexoraColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _StarRow(value: stars),
              const Spacer(),
              if (isMine)
                const Text(
                  'You',
                  style: TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                )
              else if (verified)
                Row(
                  children: const [
                    Icon(
                      Icons.verified_rounded,
                      color: NexoraColors.success,
                      size: 13,
                    ),
                    SizedBox(width: NexoraSpace.xxs),
                    Text(
                      'Verified',
                      style: TextStyle(
                        color: NexoraColors.success,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (text.trim().isNotEmpty) ...[
            const SizedBox(height: NexoraSpace.xs),
            Text(
              text,
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (tags.isNotEmpty) ...[
            const SizedBox(height: NexoraSpace.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final tag in tags) CarbonBadge(label: tag)],
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.item, required this.verified});

  final Opportunity item;
  final bool verified;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  int _stars = 0;
  final TextEditingController _text = TextEditingController();
  final Set<String> _tags = {};
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_stars < 1) {
      showActionMessage(
        context,
        'Tap a star rating first.',
        kind: ActionMessageKind.warning,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await submitOpportunityReview(
        oppKey: opportunityKey(widget.item),
        title: widget.item.title,
        stars: _stars,
        text: _text.text,
        tags: _tags.toList(),
        verified: widget.verified,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        showSaveError(context, error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
        decoration: const BoxDecoration(
          color: Color(0xFF0A0F16),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(NexoraRadius.floating),
          ),
          border: Border(top: BorderSide(color: NexoraColors.line)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: NexoraColors.line,
                  borderRadius: BorderRadius.circular(NexoraRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: NexoraSpace.lg),
            Text(
              'Review ${widget.item.title}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: NexoraSpace.md),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      onPressed: () => setState(() => _stars = i),
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        i <= _stars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: NexoraColors.gold,
                        size: 34,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _text,
              maxLines: 4,
              maxLength: 1000,
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText:
                    'How was it? Was it worth your time, well-run, beginner-friendly?',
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
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in kReviewTags)
                  _TagChip(
                    label: tag,
                    selected: _tags.contains(tag),
                    onTap: () => setState(() {
                      if (_tags.contains(tag)) {
                        _tags.remove(tag);
                      } else if (_tags.length < 8) {
                        _tags.add(tag);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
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
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Post review'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NexoraRadius.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? NexoraColors.accent.withValues(alpha: .18)
              : NexoraColors.softBlue.withValues(alpha: .5),
          borderRadius: BorderRadius.circular(NexoraRadius.pill),
          border: Border.all(
            color: selected
                ? NexoraColors.accent.withValues(alpha: .5)
                : NexoraColors.line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? NexoraColors.accent : NexoraColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
