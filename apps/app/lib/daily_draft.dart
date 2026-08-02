part of 'main.dart';

// ---------------------------------------------------------------------------
// Daily Draft — a fresh, swipeable deck of ~7 opportunities each day.
// Swiping right saves, left skips; the centre button adds to the tracker and
// opens the official page. Every action is logged to `events` so later
// personalization has real preference signal to learn from.
// ---------------------------------------------------------------------------

const int kDailyDraftSize = 7;
const double _kSwipeThreshold = 120;

String dailyDraftDateKey([DateTime? now]) {
  final value = now ?? DateTime.now();
  return '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}

// Deterministic per day: interest-ranked, with a date-seeded shuffle so that
// same-score items rotate day to day. Already-saved / excluded ids are dropped.
List<Opportunity> buildDailyDeck(
  List<Opportunity> all,
  List<String> interests,
  Set<String> excludeKeys,
  String dateSeed, {
  int size = kDailyDraftSize,
}) {
  final pool = [
    for (final o in all)
      if (!excludeKeys.contains(opportunityKey(o)) &&
          hasLaunchSafeOfficialLink(o))
        o,
  ];
  final seed = dateSeed.codeUnits.fold<int>(
    7,
    (acc, unit) => (acc * 31 + unit) & 0x7fffffff,
  );
  pool.shuffle(math.Random(seed));
  pool.sort(
    (a, b) => recommendationScore(
      b,
      interests,
    ).compareTo(recommendationScore(a, interests)),
  );
  return pool.take(size).toList();
}

enum _DraftAction { skip, save, apply }

// ---------------------------------------------------------------------------
// Home entry card
// ---------------------------------------------------------------------------
class CarbonDailyDraftCard extends StatelessWidget {
  const CarbonDailyDraftCard({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: sharedAppStream(
        'daily_draft/$currentUid/${dailyDraftDateKey()}',
        () => dailyDraftCollection().doc(dailyDraftDateKey()).snapshots(),
      ),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        final started = data != null;
        final deckSize = (data?['deckSize'] as num?)?.toInt() ?? 0;
        final seenCount = (data?['seenCount'] as num?)?.toInt() ?? 0;
        final remaining = (deckSize - seenCount).clamp(0, deckSize);
        final done = started && deckSize > 0 && remaining == 0;

        final String subtitle;
        if (!started) {
          subtitle = 'A fresh set of picks is waiting';
        } else if (done) {
          subtitle = 'All done — a new draft lands tomorrow';
        } else {
          subtitle = '$remaining of $deckSize left today';
        }

        return CarbonGlassCard(
          onTap: () => openLinkPage(context, const DailyDraftPage()),
          accent: done ? null : NexoraColors.accent,
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      NexoraColors.accent.withValues(alpha: .32),
                      NexoraColors.accentStrong.withValues(alpha: .14),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: NexoraColors.accent.withValues(alpha: .30),
                  ),
                ),
                child: Icon(
                  done ? Icons.check_rounded : Icons.style_outlined,
                  color: done ? NexoraColors.success : NexoraColors.accent,
                  size: 24,
                ),
              ),
              const SizedBox(width: NexoraSpace.smd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Today's Draft",
                      style: TextStyle(
                        color: NexoraColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.xxs),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: NexoraSpace.xs),
              Icon(
                Icons.arrow_forward_rounded,
                color: done ? NexoraColors.muted : NexoraColors.accent,
                size: 20,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// The swipe deck page
// ---------------------------------------------------------------------------
class DailyDraftPage extends StatefulWidget {
  const DailyDraftPage({super.key});

  @override
  State<DailyDraftPage> createState() => _DailyDraftPageState();
}

class _DailyDraftPageState extends State<DailyDraftPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fling;
  final String _docId = dailyDraftDateKey();

  Offset _drag = Offset.zero;
  Offset _dragBegin = Offset.zero;
  Offset _dragTarget = Offset.zero;
  VoidCallback? _onFlingDone;

  bool _loading = true;
  bool _busy = false;
  String? _error;
  List<Opportunity> _deck = const [];
  int _pos = 0;
  int _deckSize = 0;

  @override
  void initState() {
    super.initState();
    _fling =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 240),
          )
          ..addListener(() {
            setState(() {
              _drag = Offset.lerp(_dragBegin, _dragTarget, _fling.value)!;
            });
          })
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              final done = _onFlingDone;
              _onFlingDone = null;
              done?.call();
            }
          });
    _load();
  }

  @override
  void dispose() {
    _fling.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        watchAllOpportunities().first,
        currentUserDoc().get(),
        savedCollection().get(),
        dailyDraftCollection().doc(_docId).get(),
      ]);
      final all = results[0] as List<Opportunity>;
      final profile =
          (results[1] as DocumentSnapshot<Map<String, dynamic>>).data() ?? {};
      final savedDocs =
          (results[2] as QuerySnapshot<Map<String, dynamic>>).docs;
      final draftDoc = results[3] as DocumentSnapshot<Map<String, dynamic>>;

      final interests = ((profile['interests'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList();
      final savedKeys = savedDocs.map((d) => d.id).toSet();
      final draftData = draftDoc.data();
      final seen = ((draftData?['seen'] as List?) ?? const [])
          .map((e) => e.toString())
          .toSet();

      List<Opportunity> deck;
      int deckSize;
      if (draftData != null && draftData['deck'] is List) {
        // Resume today's persisted deck order.
        final byKey = {for (final o in all) opportunityKey(o): o};
        final order = (draftData['deck'] as List).map((e) => e.toString());
        deck = [
          for (final key in order)
            if (byKey[key] != null) byKey[key]!,
        ];
        deckSize = (draftData['deckSize'] as num?)?.toInt() ?? deck.length;
      } else {
        deck = buildDailyDeck(all, interests, savedKeys, _docId);
        deckSize = deck.length;
        await dailyDraftCollection().doc(_docId).set({
          'date': _docId,
          'deck': deck.map(opportunityKey).toList(),
          'deckSize': deckSize,
          'seen': <String>[],
          'seenCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      final remaining = [
        for (final o in deck)
          if (!seen.contains(opportunityKey(o)) &&
              !savedKeys.contains(opportunityKey(o)))
            o,
      ];

      if (!mounted) return;
      setState(() {
        _deck = remaining;
        _deckSize = deckSize;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error =
            'We could not load your draft. Check your connection and try again.';
        _loading = false;
      });
    }
  }

  void _animateTo(Offset target, VoidCallback onDone) {
    _dragBegin = _drag;
    _dragTarget = target;
    _onFlingDone = onDone;
    _fling
      ..reset()
      ..forward();
  }

  void _trigger(_DraftAction action) {
    if (_busy || _pos >= _deck.length || _fling.isAnimating) return;
    HapticFeedback.lightImpact();
    _busy = true;
    final item = _deck[_pos];
    final target = switch (action) {
      _DraftAction.skip => const Offset(-560, -60),
      _DraftAction.save => const Offset(560, -60),
      _DraftAction.apply => const Offset(0, 760),
    };
    _animateTo(target, () => _commit(item, action));
  }

  Future<void> _commit(Opportunity item, _DraftAction action) async {
    // Land the next card centred. We deliberately do NOT reset the controller
    // here — reset() would fire the tick listener with the just-completed
    // begin/target and snap the new top card off-screen. The next _animateTo()
    // resets it safely after re-seeding begin/target.
    if (mounted) {
      setState(() {
        _pos++;
        _drag = Offset.zero;
      });
    }
    _busy = false;

    // Persist the swipe + fire side effects (all best-effort).
    unawaited(_persistSeen(item));
    switch (action) {
      case _DraftAction.skip:
        unawaited(
          recordUserEvent(
            'swipe',
            action: 'skip',
            opportunityId: opportunityKey(item),
            title: item.title,
            tag: item.tag,
          ),
        );
        break;
      case _DraftAction.save:
        try {
          await saveOpportunity(item);
        } catch (_) {}
        unawaited(
          recordUserEvent(
            'swipe',
            action: 'save',
            opportunityId: opportunityKey(item),
            title: item.title,
            tag: item.tag,
          ),
        );
        if (mounted) {
          showActionMessage(context, 'Saved to your shortlist');
        }
        break;
      case _DraftAction.apply:
        try {
          await addApplicationFromOpportunity(item);
        } catch (_) {}
        unawaited(
          recordUserEvent(
            'swipe',
            action: 'apply',
            opportunityId: opportunityKey(item),
            title: item.title,
            tag: item.tag,
          ),
        );
        if (mounted) {
          await openOfficialLink(context, item.website);
        }
        break;
    }
  }

  Future<void> _persistSeen(Opportunity item) async {
    try {
      await dailyDraftCollection().doc(_docId).set({
        'seen': FieldValue.arrayUnion([opportunityKey(item)]),
        'seenCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_busy || _fling.isAnimating) return;
    setState(() => _drag += details.delta);
  }

  void _onPanEnd(DragEndDetails details) {
    if (_busy || _fling.isAnimating) return;
    if (_drag.dx > _kSwipeThreshold) {
      _trigger(_DraftAction.save);
    } else if (_drag.dx < -_kSwipeThreshold) {
      _trigger(_DraftAction.skip);
    } else {
      _busy = true;
      _animateTo(Offset.zero, () {
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return NexoraFixedPageShell(
      title: "Today's Draft",
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          NexoraSpace.page,
          NexoraSpace.sm,
          NexoraSpace.page,
          NexoraSpace.xl,
        ),
        child: _body(),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(
        child: SizedBox.square(
          dimension: 30,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      );
    }
    if (_error != null) {
      return Center(
        child: NexoraStateCard(
          icon: Icons.wifi_off_rounded,
          title: 'Something went wrong',
          body: _error!,
          actionLabel: 'Retry',
          onAction: () {
            setState(() {
              _loading = true;
              _error = null;
            });
            _load();
          },
        ),
      );
    }
    if (_deck.isEmpty) {
      return Center(
        child: NexoraStateCard(
          icon: Icons.inbox_outlined,
          title: 'No fresh picks right now',
          body:
              "You've gone through everything we have for today. New opportunities land often — check back soon.",
          actionLabel: 'Back',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }
    if (_pos >= _deck.length) {
      return Center(
        child: NexoraStateCard(
          icon: Icons.check_circle_outline_rounded,
          title: "You're all caught up",
          body:
              "That's today's draft done. A fresh set of picks lands tomorrow — come back to keep your streak going.",
          actionLabel: 'Done',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }

    final swiped = _deckSize - _deck.length + _pos;
    return Column(
      children: [
        _ProgressBar(current: swiped, total: _deckSize),
        const SizedBox(height: NexoraSpace.md),
        Expanded(child: _cardStack()),
        const SizedBox(height: NexoraSpace.md),
        _actions(),
      ],
    );
  }

  Widget _cardStack() {
    final hasNext = _pos + 1 < _deck.length;
    return Stack(
      children: [
        if (hasNext)
          Positioned.fill(
            child: Transform.scale(
              scale: .95,
              child: Opacity(
                opacity: .55,
                child: _DraftCard(item: _deck[_pos + 1]),
              ),
            ),
          ),
        Positioned.fill(
          child: GestureDetector(
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
            child: Transform.translate(
              offset: _drag,
              child: Transform.rotate(
                angle: _drag.dx / 1400,
                child: _DraftCard(item: _deck[_pos], dragDx: _drag.dx),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _actions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _RoundAction(
          icon: Icons.close_rounded,
          color: NexoraColors.danger,
          tooltip: 'Skip',
          onTap: () => _trigger(_DraftAction.skip),
        ),
        _RoundAction(
          icon: Icons.send_rounded,
          color: NexoraColors.accent,
          large: true,
          tooltip: 'Apply & open',
          onTap: () => _trigger(_DraftAction.apply),
        ),
        _RoundAction(
          icon: Icons.bookmark_added_rounded,
          color: NexoraColors.success,
          tooltip: 'Save',
          onTap: () => _trigger(_DraftAction.save),
        ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final safeTotal = total <= 0 ? 1 : total;
    final value = (current / safeTotal).clamp(0.0, 1.0);
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(NexoraRadius.pill),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: NexoraColors.line,
              valueColor: const AlwaysStoppedAnimation(NexoraColors.accent),
            ),
          ),
        ),
        const SizedBox(width: NexoraSpace.smd),
        Text(
          '${current.clamp(0, total)}/$total',
          style: const TextStyle(
            color: NexoraColors.muted,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.color,
    required this.onTap,
    required this.tooltip,
    this.large = false,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String tooltip;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final size = large ? 66.0 : 56.0;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: .14),
              border: Border.all(color: color.withValues(alpha: .40)),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: .14),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(icon, color: color, size: large ? 30 : 25),
          ),
        ),
      ),
    );
  }
}

class _DraftCard extends StatelessWidget {
  const _DraftCard({required this.item, this.dragDx = 0});

  final Opportunity item;
  final double dragDx;

  @override
  Widget build(BuildContext context) {
    final logoUrl = websiteLogoUrl(item.website);
    final deadline = carbonDeadlineSummary(item);
    final saveOpacity = (dragDx / _kSwipeThreshold).clamp(0.0, 1.0);
    final skipOpacity = (-dragDx / _kSwipeThreshold).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF111722), Color(0xFF0B111A), Color(0xFF070A0F)],
        ),
        borderRadius: BorderRadius.circular(NexoraRadius.floating),
        border: Border.all(color: item.accent.withValues(alpha: .30)),
        boxShadow: [
          BoxShadow(
            color: item.accent.withValues(alpha: .12),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _logo(logoUrl),
                  const SizedBox(width: NexoraSpace.smd),
                  Expanded(child: _tagChip()),
                ],
              ),
              const SizedBox(height: NexoraSpace.xl),
              Text(
                item.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: NexoraColors.text,
                  fontSize: 23,
                  height: 1.12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.4,
                ),
              ),
              const SizedBox(height: NexoraSpace.sm),
              Text(
                item.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: NexoraColors.muted,
                  fontSize: 14,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: NexoraSpace.lg),
              _infoRow(Icons.event_outlined, deadline),
              const SizedBox(height: NexoraSpace.xs),
              _infoRow(Icons.public_rounded, item.mode),
              const Spacer(),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.swipe_rounded,
                    color: NexoraColors.muted,
                    size: 16,
                  ),
                  SizedBox(width: NexoraSpace.xs),
                  Text(
                    'Swipe right to save · left to skip',
                    style: TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 4,
            left: 2,
            child: _stamp('SAVE', NexoraColors.success, saveOpacity),
          ),
          Positioned(
            top: 4,
            right: 2,
            child: _stamp('SKIP', NexoraColors.danger, skipOpacity),
          ),
        ],
      ),
    );
  }

  Widget _logo(String logoUrl) {
    return Container(
      width: 52,
      height: 52,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: item.accent.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: item.accent.withValues(alpha: .28)),
      ),
      child: logoUrl.isEmpty
          ? _initials()
          : Image.network(
              logoUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _initials(),
            ),
    );
  }

  Widget _initials() {
    return Center(
      child: Text(
        item.logo,
        style: TextStyle(
          color: item.accent,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _tagChip() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: item.accent.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(NexoraRadius.pill),
          border: Border.all(color: item.accent.withValues(alpha: .30)),
        ),
        child: Text(
          item.tag.toUpperCase(),
          style: TextStyle(
            color: item.accent,
            fontSize: 11,
            letterSpacing: .8,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: NexoraColors.muted, size: 16),
        const SizedBox(width: NexoraSpace.xs),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: NexoraColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _stamp(String label, Color color, double opacity) {
    return Opacity(
      opacity: opacity,
      child: Transform.rotate(
        angle: label == 'SAVE' ? -.22 : .22,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color, width: 3),
            color: color.withValues(alpha: .10),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 20,
              letterSpacing: 2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
