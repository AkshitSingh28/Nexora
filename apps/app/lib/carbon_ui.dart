part of 'main.dart';

class CarbonCanvas {
  static const pageLeft = 16.0;
  static const pageTop = 8.0;
  static const pageRight = 16.0;
  static const pageBottom = 24.0;
  static const topBarHeight = NexoraMetrics.topBarHeight;
  static const topBarButton = NexoraMetrics.minTouchTarget;
  static const logoSize = 24.0;
  static const gapXs = 8.0;
  static const gapSm = 8.0;
  static const gapMd = 10.0;
  static const gapLg = 12.0;
  static const gapXl = 16.0;
  static const cardRadius = NexoraRadius.control;
  static const searchRadius = 12.0;
  static const discoverSearchHeight = NexoraMetrics.minTouchTarget;
  static const discoverChipHeight = NexoraMetrics.minTouchTarget;
  static const discoverCardHeight = 154.0;
  static const discoverLogoSize = 40.0;
  static const discoverActionSize = NexoraMetrics.minTouchTarget;
  static const freelanceActionHeight = 164.0;
  static const freelanceActionIcon = 44.0;
  static const freelanceArrowSize = 32.0;
  static const freelanceTaskHeight = 64.0;
  static const freelanceServiceHeight = 80.0;
  static const trackGridAspect = .94;
  static const trackGridGap = 8.0;
  static const trackStatIcon = 25.0;
  static const trackPriorityRowV = 11.0;
  static const trackPipelineHeight = 124.0;
  static const profileAvatar = 68.0;
  static const profileStrengthHeight = 142.0;
  static const profileRingSize = 72.0;
  static const profileLinkedHeight = 132.0;
  static const profileAccountIcon = 38.0;
  static const profileProjectHeight = 96.0;
  static const cardPadding = 12.0;
  static const cardBorderAlpha = .085;
  static const accentBorderAlpha = .28;
  static const navHeight = 86.0;
  static const navTopPadding = 8.0;
  static const navBottomPadding = 18.0;
  static const navItemHeight = 52.0;
  static const navIcon = 19.0;
}

class CarbonAppBackground extends StatelessWidget {
  const CarbonAppBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-.95, .2),
          radius: 1.05,
          colors: [
            Color(0xFF06245E),
            Color(0xFF031127),
            Color(0xFF02050A),
            Color(0xFF02050A),
          ],
          stops: [0, .36, .72, 1],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: .025),
              Colors.transparent,
              Colors.black.withValues(alpha: .34),
            ],
          ),
        ),
      ),
    );
  }
}

List<Opportunity> carbonFallbackOpportunities({int count = 3}) {
  final ready = launchReadyOpportunities;
  if (ready.isEmpty) return const [];
  return ready.take(count).toList();
}

List<Opportunity> carbonFeaturedFrom(
  List<Opportunity>? items, {
  int count = 3,
}) {
  // Fall back to the dated, upcoming slice (never the raw catalog).
  final source = (items == null || items.isEmpty)
      ? launchReadyOpportunities
      : items;
  if (source.isEmpty) return const [];
  return source.take(count).toList();
}

int carbonCountApplications(
  List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  List<String> statuses,
) {
  final targets = statuses.map((item) => item.toLowerCase()).toSet();
  return docs.where((doc) {
    final value = (doc.data()['status'] ?? 'Wishlist')
        .toString()
        .trim()
        .toLowerCase();
    return targets.contains(value);
  }).length;
}

const carbonPipelineStatuses = [
  'Needs review',
  'Saved',
  'Applied',
  'Screening',
  'Interview',
  'Offer',
  'Rejected',
  'Completed',
];

List<String> carbonStatusesForFilter(String filter) {
  return switch (filter) {
    'Saved' => ['Saved', 'Wishlist'],
    'Applied' => ['Applied'],
    'Interview' => ['Interview', 'Shortlisted', 'Screening'],
    'Offer' => ['Offer'],
    'Rejected' => ['Rejected'],
    'Completed' => ['Completed', 'Won'],
    _ => carbonPipelineStatuses,
  };
}

/// Single source of truth for status → color across the opportunity tracker,
/// freelance market and campus flows. Every value comes from the Nexora
/// palette so the same state reads as the same color on every screen:
/// saved cyan → applied blue → in-flight amber → positive green / negative red.
Color statusColor(String status) {
  return switch (status.toLowerCase()) {
    'saved' || 'wishlist' => NexoraColors.cyan,
    'needs review' ||
    'review' ||
    'pending_review' ||
    'screening' ||
    'shortlisted' ||
    'interview' ||
    'in_progress' => NexoraColors.warning,
    'offer' ||
    'won' ||
    'hired' ||
    'accepted' ||
    'completed' => NexoraColors.success,
    'rejected' || 'declined' || 'cancelled' => NexoraColors.danger,
    _ => NexoraColors.accent,
  };
}

IconData statusIcon(String status) {
  return switch (status.toLowerCase()) {
    'needs review' || 'review' || 'pending_review' => Icons.rate_review_rounded,
    'saved' || 'wishlist' => Icons.work_outline_rounded,
    'applied' => Icons.send_rounded,
    'screening' || 'shortlisted' => Icons.fact_check_outlined,
    'interview' => Icons.access_time_rounded,
    'in_progress' => Icons.autorenew_rounded,
    'offer' || 'won' || 'hired' || 'accepted' => Icons.description_outlined,
    'completed' => Icons.check_circle_outline_rounded,
    'rejected' || 'declined' || 'cancelled' => Icons.close_rounded,
    _ => Icons.timeline_rounded,
  };
}

String carbonDisplayName(Map<String, dynamic> data) {
  final name = (data['displayName'] ?? currentUserName).toString().trim();
  return name.isEmpty ? 'Student Builder' : name;
}

String carbonFirstName(Map<String, dynamic> data) {
  final name = carbonDisplayName(data);
  return name.split(RegExp(r'\s+')).first;
}

String carbonGreeting([DateTime? value]) {
  final hour = (value ?? DateTime.now()).hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

Opportunity? carbonNextOpportunity(Iterable<Opportunity> source) {
  final today = DateTime.now();
  final startOfToday = DateTime(today.year, today.month, today.day);
  final dated =
      source.where((item) {
        final end = DateTime.tryParse(opportunityDateWindow(item).endDate);
        return end != null && !end.isBefore(startOfToday);
      }).toList()..sort((a, b) {
        final aDate = DateTime.parse(opportunityDateWindow(a).endDate);
        final bDate = DateTime.parse(opportunityDateWindow(b).endDate);
        return aDate.compareTo(bDate);
      });
  return dated.isEmpty ? null : dated.first;
}

String carbonDeadlineSummary(Opportunity item) {
  final end = DateTime.tryParse(opportunityDateWindow(item).endDate);
  if (end == null) return 'View opportunity details';
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final deadline = DateTime(end.year, end.month, end.day);
  final days = deadline.difference(today).inDays;
  if (days == 0) return 'Deadline today';
  if (days == 1) return 'Deadline tomorrow';
  if (days < 14) return 'Deadline in $days days';
  return 'Deadline ${end.day}/${end.month}/${end.year}';
}

class CarbonPage extends StatelessWidget {
  const CarbonPage({
    super.key,
    required this.children,
    this.scrollController,
    this.onRefresh,
  });

  final List<Widget> children;
  final ScrollController? scrollController;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final scrollView = SingleChildScrollView(
      controller: scrollController,
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        CarbonCanvas.pageLeft,
        CarbonCanvas.pageTop,
        CarbonCanvas.pageRight,
        CarbonCanvas.pageBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const NexoraTopBar(),
          const SizedBox(height: CarbonCanvas.gapLg),
          ...children,
        ],
      ),
    );
    return SizedBox.expand(
      child: onRefresh == null
          ? scrollView
          : RefreshIndicator(
              onRefresh: onRefresh!,
              color: NexoraColors.accent,
              backgroundColor: NexoraColors.surfaceStrong,
              child: scrollView,
            ),
    );
  }
}

class CarbonHomeScreen extends StatelessWidget {
  const CarbonHomeScreen({
    super.key,
    required this.onOpenDiscover,
    required this.onOpenFreelance,
    required this.onOpenTrack,
    required this.onOpenProfile,
  });

  final ValueChanged<String> onOpenDiscover;
  final VoidCallback onOpenFreelance;
  final VoidCallback onOpenTrack;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: RefreshIndicator(
        onRefresh: nexoraPullRefresh,
        color: NexoraColors.accent,
        backgroundColor: NexoraColors.surfaceStrong,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            NexoraSpace.page,
            NexoraSpace.sm,
            NexoraSpace.page,
            CarbonCanvas.pageBottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CarbonHomeHeader(onOpenProfile: onOpenProfile),
              const SizedBox(height: NexoraSpace.lg),
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: watchUserDoc(),
                builder: (context, snapshot) {
                  final firstName = carbonFirstName(
                    snapshot.data?.data() ?? {},
                  );
                  return Text(
                    '${carbonGreeting()}, $firstName',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontSize: 22,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.4,
                    ),
                  );
                },
              ),
              const SizedBox(height: NexoraSpace.xs),
              const Text(
                'Discover opportunities, build projects,\ntrack progress and grow your future.',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: NexoraColors.muted,
                  fontSize: 13,
                  height: 1.3,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: NexoraSpace.md),
              CarbonHomeSearch(
                onTap: () => onOpenDiscover('For you'),
                onFilterTap: () => openLinkPage(
                  context,
                  const FilterSortPage(
                    category: 'All',
                    location: 'All',
                    cohort: 'All',
                  ),
                ),
              ),
              const SizedBox(height: NexoraSpace.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    CarbonHomeChip(
                      icon: Icons.grid_view_rounded,
                      label: 'All',
                      active: true,
                      onTap: () => onOpenDiscover('For you'),
                    ),
                    CarbonHomeChip(
                      icon: Icons.business_center_outlined,
                      label: 'Internships',
                      onTap: () => onOpenDiscover('Internships'),
                    ),
                    CarbonHomeChip(
                      icon: Icons.code_rounded,
                      label: 'Hackathons',
                      onTap: () => onOpenDiscover('Hackathons'),
                    ),
                    CarbonHomeChip(
                      icon: Icons.folder_outlined,
                      label: 'Projects',
                      onTap: () =>
                          openLinkPage(context, const PortfolioProjectsPage()),
                    ),
                    CarbonHomeChip(
                      icon: Icons.send_rounded,
                      label: 'Post',
                      onTap: () => openLinkPage(
                        context,
                        const PostOpportunityTypePage(),
                      ),
                    ),
                    CarbonHomeChip(
                      icon: Icons.add_photo_alternate_outlined,
                      label: 'Capture',
                      onTap: () => openLinkPage(context, const IngestPage()),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: NexoraSpace.smd),
              const CarbonDailyDraftCard(),
              const SizedBox(height: NexoraSpace.smd),
              const CampusEventsHomeTile(),
              const SizedBox(height: NexoraSpace.lg),
              CarbonSectionHeader(
                title: 'Featured Opportunities',
                onTap: () => onOpenDiscover('For you'),
              ),
              const SizedBox(height: NexoraSpace.smd),
              SizedBox(
                height: 250,
                child: StreamBuilder<List<Opportunity>>(
                  stream: watchAllOpportunities(),
                  builder: (context, snapshot) {
                    final featured = carbonFeaturedFrom(snapshot.data);
                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: featured.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: NexoraSpace.smd),
                      itemBuilder: (context, index) {
                        return CarbonHomeOpportunityCard.fromOpportunity(
                          item: featured[index],
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: NexoraSpace.lg),
              const CarbonCopilotCard(),
              const SizedBox(height: NexoraSpace.lg),
              CarbonSectionHeader(title: 'Tracker', onTap: onOpenTrack),
              const SizedBox(height: NexoraSpace.smd),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: watchSavedOpportunities(),
                builder: (context, savedSnapshot) {
                  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: watchApplications(),
                    builder: (context, applicationSnapshot) {
                      final applicationDocs =
                          applicationSnapshot.data?.docs ?? [];
                      // '—' while the first snapshot is in flight: a real zero
                      // and "not loaded yet" must never look the same.
                      final cards = [
                        CarbonHomeTrackerCard(
                          icon: Icons.bookmark_border_rounded,
                          value: savedSnapshot.hasData
                              ? '${savedSnapshot.data?.docs.length ?? 0}'
                              : '—',
                          label: 'Saved',
                          delta: 'live shortlist',
                          onTap: () => openLinkPage(
                            context,
                            const SavedOpportunitiesPage(),
                          ),
                        ),
                        CarbonHomeTrackerCard(
                          icon: Icons.send_rounded,
                          value: applicationSnapshot.hasData
                              ? '${carbonCountApplications(applicationDocs, ['Applied'])}'
                              : '—',
                          label: 'Applied',
                          delta: applicationSnapshot.hasData
                              ? '${applicationDocs.length} tracked'
                              : 'loading',
                          onTap: onOpenTrack,
                        ),
                      ];
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth < 300) {
                            return Column(
                              children: [
                                cards[0],
                                const SizedBox(height: NexoraSpace.smd),
                                cards[1],
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: cards[0]),
                              const SizedBox(width: NexoraSpace.md),
                              Expanded(child: cards[1]),
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: NexoraSpace.md),
              CarbonBoostProfileCard(onTap: onOpenProfile),
            ],
          ),
        ),
      ),
    );
  }
}

class CarbonHomeHeader extends StatelessWidget {
  const CarbonHomeHeader({super.key, required this.onOpenProfile});

  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return const NexoraTopBar();
  }
}

class CarbonHomeSearch extends StatelessWidget {
  const CarbonHomeSearch({
    super.key,
    required this.onTap,
    required this.onFilterTap,
  });

  final VoidCallback onTap;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF101722).withValues(alpha: .88),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: .12)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .18),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(
              Icons.search_rounded,
              color: NexoraColors.muted,
              size: 22,
            ),
            const SizedBox(width: NexoraSpace.sm),
            const Expanded(
              child: Text(
                'Search opportunities',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: NexoraColors.muted,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              onPressed: onFilterTap,
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.tune_rounded,
                color: NexoraColors.accent,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CarbonHomeChip extends StatelessWidget {
  const CarbonHomeChip({
    super.key,
    required this.icon,
    required this.label,
    this.active = false,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NexoraRadius.pill),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: NexoraMetrics.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: active
                ? NexoraColors.accent.withValues(alpha: .22)
                : const Color(0xFF101722).withValues(alpha: .82),
            borderRadius: BorderRadius.circular(NexoraRadius.pill),
            border: Border.all(
              color: active
                  ? NexoraColors.accent
                  : Colors.white.withValues(alpha: .10),
            ),
            boxShadow: [
              if (active)
                BoxShadow(
                  color: NexoraColors.accent.withValues(alpha: .35),
                  blurRadius: 18,
                ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: active ? NexoraColors.accent : NexoraColors.muted,
                size: 16,
              ),
              const SizedBox(width: NexoraSpace.xs),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: active ? NexoraColors.text : NexoraColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CarbonHomeOpportunityCard extends StatelessWidget {
  const CarbonHomeOpportunityCard({
    super.key,
    required this.item,
    required this.label,
    required this.title,
    required this.body,
    required this.meta1,
    required this.meta2,
  });

  factory CarbonHomeOpportunityCard.fromOpportunity({
    required Opportunity item,
  }) {
    final tag = item.tag.trim().isEmpty ? 'OPPORTUNITY' : item.tag.trim();
    final mode = item.mode.trim().isEmpty ? item.meta : item.mode;
    final meta = item.meta.trim().isEmpty ? 'Open' : item.meta;
    return CarbonHomeOpportunityCard(
      item: item,
      label: tag.toUpperCase(),
      title: item.title,
      body: item.focus.trim().isEmpty ? item.subtitle : item.focus,
      meta1: mode,
      meta2: meta,
    );
  }

  final Opportunity item;
  final String label;
  final String title;
  final String body;
  final String meta1;
  final String meta2;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: CarbonGlassCard(
        accent: NexoraColors.accent,
        padding: const EdgeInsets.all(14),
        onTap: () => openLinkPage(context, OpportunityDetailsPage(item: item)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.accent,
                      fontSize: 11,
                      letterSpacing: .4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                CarbonRoundButton(
                  icon: Icons.bookmark_border_rounded,
                  size: 31,
                  onTap: () async {
                    await saveOpportunity(item);
                    if (context.mounted) {
                      showActionMessage(context, 'Saved to your shortlist.');
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: NexoraSpace.md),
            CarbonLogoBox(
              label: item.logo,
              color: NexoraColors.accent,
              website: item.website,
            ),
            const SizedBox(height: NexoraSpace.lg),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 15,
                height: 1.24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: NexoraSpace.xs),
            Text(
              body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: NexoraColors.muted,
                fontSize: 12,
                height: 1.3,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                CarbonMiniPill(label: meta1, active: true),
                const SizedBox(width: 6),
                CarbonMiniPill(label: meta2),
                const SizedBox(width: NexoraSpace.xs),
                CarbonRoundButton(
                  icon: Icons.arrow_forward_rounded,
                  size: 36,
                  onTap: () =>
                      openLinkPage(context, OpportunityDetailsPage(item: item)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

IconData iconForOpportunityTag(String tag) {
  final normalized = tag.toLowerCase();
  if (normalized.contains('intern')) return Icons.layers_rounded;
  if (normalized.contains('competition')) return Icons.emoji_events_rounded;
  if (normalized.contains('research')) return Icons.science_rounded;
  if (normalized.contains('volunteer')) return Icons.handshake_rounded;
  if (normalized.contains('project')) return Icons.folder_outlined;
  if (normalized.contains('service')) return Icons.business_center_outlined;
  return Icons.landscape_rounded;
}

class CarbonMiniPill extends StatelessWidget {
  const CarbonMiniPill({super.key, required this.label, this.active = false});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active
              ? NexoraColors.accent.withValues(alpha: .18)
              : Colors.white.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(NexoraRadius.pill),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: active ? NexoraColors.accent : NexoraColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class CarbonHomeTrackerCard extends StatelessWidget {
  const CarbonHomeTrackerCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.delta,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final String delta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      onTap: onTap,
      height: 108,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: NexoraColors.accent.withValues(alpha: .18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: NexoraColors.accent, size: 24),
          ),
          const SizedBox(width: NexoraSpace.md),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: NexoraSpace.xs),
                Text(
                  '▲ $delta',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: NexoraColors.cyan,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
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

class CarbonBoostProfileCard extends StatelessWidget {
  const CarbonBoostProfileCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final icon = Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: NexoraColors.accent.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(NexoraRadius.feature),
              border: Border.all(
                color: NexoraColors.accent.withValues(alpha: .20),
              ),
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              color: NexoraColors.accent,
              size: 32,
            ),
          );
          final copy = const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Boost your profile',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: NexoraColors.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Complete your profile to get better opportunities and matches.',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: NexoraColors.muted,
                  fontSize: 14,
                  height: 1.28,
                ),
              ),
            ],
          );
          final button = ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: NexoraColors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(104, 50),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const FittedBox(child: Text('Improve Now')),
          );

          if (constraints.maxWidth < 330) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    icon,
                    const SizedBox(width: NexoraSpace.md),
                    Expanded(child: copy),
                  ],
                ),
                const SizedBox(height: NexoraSpace.md),
                SizedBox(width: double.infinity, child: button),
              ],
            );
          }

          return Row(
            children: [
              icon,
              const SizedBox(width: 18),
              Expanded(child: copy),
              const SizedBox(width: NexoraSpace.sm),
              Flexible(flex: 0, child: button),
            ],
          );
        },
      ),
    );
  }
}

class CarbonTopBar extends StatelessWidget {
  const CarbonTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const NexoraTopBar();
  }
}

class CarbonGlassCard extends StatelessWidget {
  const CarbonGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(CarbonCanvas.cardPadding),
    this.onTap,
    this.accent,
    this.height,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? accent;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      constraints: height == null ? null : BoxConstraints(minHeight: height!),
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF111722), Color(0xFF0B111A), Color(0xFF070A0F)],
        ),
        borderRadius: BorderRadius.circular(CarbonCanvas.cardRadius),
        border: Border.all(
          color: (accent ?? Colors.white).withValues(
            alpha: accent == null
                ? CarbonCanvas.cardBorderAlpha
                : CarbonCanvas.accentBorderAlpha,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: (accent ?? NexoraColors.accentStrong).withValues(alpha: .08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) {
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(CarbonCanvas.cardRadius),
        child: card,
      );
    }
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(CarbonCanvas.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CarbonCanvas.cardRadius),
        child: card,
      ),
    );
  }
}

class CarbonSectionHeader extends StatelessWidget {
  const CarbonSectionHeader({
    super.key,
    required this.title,
    this.action = 'View all',
    this.onTap,
  });

  final String title;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (action != null)
          NexoraPressable(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Text(
              action!,
              style: const TextStyle(
                color: NexoraColors.accent,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class CarbonSearchBar extends StatelessWidget {
  const CarbonSearchBar({
    super.key,
    this.onTap,
    this.onFilterTap,
    this.controller,
    this.onChanged,
    this.hint = 'Search opportunities',
  });

  final VoidCallback? onTap;
  final VoidCallback? onFilterTap;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final editable = controller != null || onChanged != null;
    final content = Container(
      height: CarbonCanvas.discoverSearchHeight,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF10151E),
        borderRadius: BorderRadius.circular(CarbonCanvas.searchRadius),
        border: Border.all(color: Colors.white.withValues(alpha: .08)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: NexoraColors.muted, size: 20),
          const SizedBox(width: CarbonCanvas.gapSm),
          Expanded(
            child: editable
                ? TextField(
                    controller: controller,
                    onChanged: onChanged,
                    cursorColor: NexoraColors.accent,
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: hint,
                      hintStyle: const TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : Text(
                    hint,
                    style: const TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          InkWell(
            onTap: onFilterTap,
            borderRadius: BorderRadius.circular(NexoraRadius.control),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(
                Icons.tune_rounded,
                color: onFilterTap == null
                    ? NexoraColors.muted
                    : NexoraColors.accent,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );

    if (editable) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(CarbonCanvas.searchRadius),
      child: content,
    );
  }
}

class CarbonChip extends StatelessWidget {
  const CarbonChip({
    super.key,
    required this.label,
    this.active = false,
    this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NexoraRadius.pill),
      child: Container(
        height: CarbonCanvas.discoverChipHeight,
        margin: const EdgeInsets.only(right: CarbonCanvas.gapXs),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? NexoraColors.accent : const Color(0xFF111722),
          borderRadius: BorderRadius.circular(NexoraRadius.pill),
          border: Border.all(
            color: active
                ? NexoraColors.accentStrong
                : Colors.white.withValues(alpha: .08),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: NexoraColors.text,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class CarbonDiscoverScreen extends StatefulWidget {
  const CarbonDiscoverScreen({super.key, this.initialFilter = 'All'});

  final String initialFilter;

  @override
  State<CarbonDiscoverScreen> createState() => _CarbonDiscoverScreenState();
}

class _CarbonDiscoverScreenState extends State<CarbonDiscoverScreen> {
  late String selectedFilter;
  String selectedLocation = 'All areas';
  String selectedCohort = 'All eligibility';
  String selectedStatus = 'All';
  static const _pageSize = 30;
  int _visibleCount = _pageSize;
  final searchController = TextEditingController();
  final _scrollController = ScrollController();
  GlobalKey? _firstNewOpportunityKey;
  int? _firstNewOpportunityIndex;

  @override
  void initState() {
    super.initState();
    selectedFilter = widget.initialFilter == 'For you'
        ? 'All'
        : widget.initialFilter;
  }

  @override
  void didUpdateWidget(covariant CarbonDiscoverScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilter != widget.initialFilter) {
      selectedFilter = widget.initialFilter == 'For you'
          ? 'All'
          : widget.initialFilter;
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void showMoreOpportunities() {
    final firstNewIndex = _visibleCount;
    final fallbackOffset = _scrollController.hasClients
        ? _scrollController.offset
        : null;
    final nextKey = GlobalKey();
    setState(() {
      _firstNewOpportunityKey = nextKey;
      _firstNewOpportunityIndex = firstNewIndex;
      _visibleCount += _pageSize;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetContext = nextKey.currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          alignment: .12,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
        return;
      }
      if (fallbackOffset == null || !_scrollController.hasClients) return;
      final target = fallbackOffset.clamp(
        _scrollController.position.minScrollExtent,
        _scrollController.position.maxScrollExtent,
      );
      _scrollController.jumpTo(target.toDouble());
    });
  }

  void resetPaginationAnchor() {
    _visibleCount = _pageSize;
    _firstNewOpportunityKey = null;
    _firstNewOpportunityIndex = null;
  }

  List<Opportunity> filteredOpportunities(List<Opportunity> source) {
    final query = searchController.text.trim().toLowerCase();
    return source.where((item) {
      final tag = item.tag.toLowerCase();
      final searchable = [
        item.title,
        item.subtitle,
        item.tag,
        item.meta,
        item.focus,
        item.mode,
        item.eligibility,
        item.website,
      ].join(' ').toLowerCase();
      final categoryMatch =
          selectedFilter == 'All' ||
          selectedFilter == 'For you' ||
          (selectedFilter == 'Internships' && tag.contains('intern')) ||
          (selectedFilter == 'Hackathons' && tag.contains('hackathon')) ||
          (selectedFilter == 'Competitions' && tag.contains('competition')) ||
          (selectedFilter == 'Volunteer Services' &&
              tag.contains('volunteer')) ||
          ((selectedFilter == 'Research' ||
                  selectedFilter == 'Research Programs') &&
              tag.contains('research'));
      final locationMatch = matchesOpportunityArea(item, selectedLocation);
      final cohortMatch = matchesOpportunityEligibility(item, selectedCohort);
      final statusMatch =
          selectedStatus == 'All' ||
          opportunityStatusLabel(classifyOpportunity(item)) == selectedStatus;
      final queryMatch = query.isEmpty || searchable.contains(query);
      return categoryMatch &&
          locationMatch &&
          cohortMatch &&
          statusMatch &&
          queryMatch;
    }).toList();
  }

  Future<void> openFilters() async {
    final result = await Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(
        builder: (_) => FilterSortPage(
          category: selectedFilter == 'All' ? 'For you' : selectedFilter,
          location: selectedLocation,
          cohort: selectedCohort,
          status: selectedStatus,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      final nextCategory = result['category'] ?? selectedFilter;
      selectedFilter = nextCategory == 'For you' ? 'All' : nextCategory;
      selectedLocation = result['location'] ?? selectedLocation;
      selectedCohort = result['cohort'] ?? selectedCohort;
      selectedStatus = result['status'] ?? selectedStatus;
      resetPaginationAnchor();
    });
  }

  @override
  Widget build(BuildContext context) {
    return CarbonPage(
      scrollController: _scrollController,
      onRefresh: nexoraPullRefresh,
      children: [
        CarbonSearchBar(
          controller: searchController,
          onChanged: (_) => setState(() {
            resetPaginationAnchor();
          }),
          onFilterTap: openFilters,
        ),
        const SizedBox(height: NexoraSpace.lg),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              CarbonChip(
                label: 'All',
                active: selectedFilter == 'All',
                onTap: () => setState(() {
                  selectedFilter = 'All';
                  resetPaginationAnchor();
                }),
              ),
              CarbonChip(
                label: 'Internships',
                active: selectedFilter == 'Internships',
                onTap: () => setState(() {
                  selectedFilter = 'Internships';
                  resetPaginationAnchor();
                }),
              ),
              CarbonChip(
                label: 'Hackathons',
                active: selectedFilter == 'Hackathons',
                onTap: () => setState(() {
                  selectedFilter = 'Hackathons';
                  resetPaginationAnchor();
                }),
              ),
              CarbonChip(
                label: 'Research',
                active: selectedFilter == 'Research',
                onTap: () => setState(() {
                  selectedFilter = 'Research';
                  resetPaginationAnchor();
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: NexoraSpace.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final status in const [
                'All',
                'Fixed deadline',
                'TBA',
                'Explore platform',
              ])
                CarbonChip(
                  label: status,
                  active: selectedStatus == status,
                  onTap: () => setState(() {
                    selectedStatus = status;
                    resetPaginationAnchor();
                  }),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        CarbonSectionHeader(title: 'Featured', action: null),
        const SizedBox(height: CarbonCanvas.gapSm),
        StreamBuilder<List<Opportunity>>(
          stream: watchAllOpportunities(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const NexoraStateCard(
                icon: Icons.cloud_off_rounded,
                title: 'Opportunities unavailable',
                body: 'Check your connection and try again.',
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Column(
                children: [
                  CarbonDiscoverSkeletonCard(),
                  CarbonDiscoverSkeletonCard(),
                  CarbonDiscoverSkeletonCard(),
                ],
              );
            }
            final featured = filteredOpportunities(
              snapshot.data == null || snapshot.data!.isEmpty
                  ? launchReadyOpportunities
                  : snapshot.data!,
            );
            if (featured.isEmpty) {
              return const NexoraStateCard(
                icon: Icons.search_off_rounded,
                title: 'No matching opportunities',
                body: 'Try another keyword or switch to All.',
              );
            }
            // Paginate in place: render one page at a time so the initial
            // build stays cheap even when the filtered set is large (the page
            // sits inside a SingleChildScrollView, so a nested ListView can't
            // virtualize here).
            final shown = featured.take(_visibleCount).toList();
            final remaining = featured.length - shown.length;
            return Column(
              children: [
                for (var index = 0; index < shown.length; index++)
                  KeyedSubtree(
                    key: index == _firstNewOpportunityIndex
                        ? _firstNewOpportunityKey
                        : null,
                    child: CarbonOpportunityMockCard.fromOpportunity(
                      shown[index],
                    ),
                  ),
                if (remaining > 0) ...[
                  const SizedBox(height: NexoraSpace.xxs),
                  NexoraPressable(
                    onTap: showMoreOpportunities,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: NexoraColors.surfaceStrong,
                        borderRadius: BorderRadius.circular(
                          NexoraRadius.control,
                        ),
                        border: Border.all(color: NexoraColors.line),
                      ),
                      child: Text(
                        'Show more ($remaining more)',
                        style: const TextStyle(
                          color: NexoraColors.accentStrong,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class CarbonDiscoverSkeletonCard extends StatelessWidget {
  const CarbonDiscoverSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CarbonGlassCard(
        height: CarbonCanvas.discoverCardHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: CarbonCanvas.discoverLogoSize,
                  height: CarbonCanvas.discoverLogoSize,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: NexoraSpace.smd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 14,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .08),
                          borderRadius: BorderRadius.circular(
                            NexoraRadius.pill,
                          ),
                        ),
                      ),
                      const SizedBox(height: NexoraSpace.xs),
                      Container(
                        height: 10,
                        width: 150,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .06),
                          borderRadius: BorderRadius.circular(
                            NexoraRadius.pill,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              height: 12,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .06),
                borderRadius: BorderRadius.circular(NexoraRadius.pill),
              ),
            ),
            const SizedBox(height: NexoraSpace.xs),
            Container(
              height: 12,
              width: 180,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .05),
                borderRadius: BorderRadius.circular(NexoraRadius.pill),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CarbonOpportunityMockCard extends StatelessWidget {
  const CarbonOpportunityMockCard({
    super.key,
    required this.item,
    required this.logo,
    required this.title,
    required this.org,
    required this.body,
    required this.deadline,
    required this.color,
    required this.website,
  });

  factory CarbonOpportunityMockCard.fromOpportunity(Opportunity item) {
    // Reflect the discovery classification: show the date for fixed deadlines,
    // otherwise the bucket label (Always open / TBA / Explore platform).
    final status = classifyOpportunity(item);
    final deadline = status == OpportunityStatus.fixedDeadline
        ? opportunityDateWindow(item).endDate
        : opportunityStatusLabel(status);
    return CarbonOpportunityMockCard(
      item: item,
      logo: item.logo,
      title: item.title,
      org: item.subtitle,
      body: item.focus,
      deadline: deadline,
      color: item.accent,
      website: item.website,
    );
  }

  final Opportunity item;
  final String logo;
  final String title;
  final String org;
  final String body;
  final String deadline;
  final Color color;
  final String website;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CarbonGlassCard(
        onTap: () => openLinkPage(context, OpportunityDetailsPage(item: item)),
        height: CarbonCanvas.discoverCardHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CarbonLogoBox(label: logo, color: color, website: website),
                const SizedBox(width: NexoraSpace.smd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: NexoraColors.text,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (item.ratingCount > 0)
                            OpportunityRatingChip(
                              avg: item.ratingAvg,
                              count: item.ratingCount,
                              compact: true,
                            )
                          else
                            CarbonBadge(
                              label: item.isCampusEvent
                                  ? 'Registration on Nexora'
                                  : 'Verified',
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        org,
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
              ],
            ),
            const SizedBox(height: NexoraSpace.smd),
            Text(
              body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: NexoraColors.muted,
                fontSize: 13,
                height: 1.25,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                const Icon(
                  Icons.calendar_month_rounded,
                  color: NexoraColors.muted,
                  size: 18,
                ),
                const SizedBox(width: CarbonCanvas.gapXs),
                Expanded(
                  child: Text(
                    'Deadline\n$deadline',
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontSize: 11,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                CarbonRoundButton(
                  icon: Icons.bookmark_border_rounded,
                  onTap: () async {
                    await saveOpportunity(item);
                    if (context.mounted) {
                      showActionMessage(context, 'Saved to your shortlist.');
                    }
                  },
                ),
                const SizedBox(width: CarbonCanvas.gapXs),
                CarbonApplyButton(
                  onTap: () =>
                      openLinkPage(context, OpportunityDetailsPage(item: item)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CarbonFreelanceScreen extends StatelessWidget {
  const CarbonFreelanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CarbonPage(
      children: [
        const Text(
          'What would you like to do?',
          style: TextStyle(
            color: NexoraColors.text,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: CarbonCanvas.gapMd),
        const CarbonFreelanceActions(),
        const SizedBox(height: CarbonCanvas.gapMd),
        // Decorative trust badge only — posting now lives under Create Service.
        const CarbonPosterEntryCard(),
        const SizedBox(height: CarbonCanvas.gapLg),
        const FreelanceMarketHub(),
        const SizedBox(height: CarbonCanvas.gapXl),
        CarbonSectionHeader(
          title: 'Recent Tasks',
          onTap: () => openLinkPage(context, const FreelanceMyWorkPage()),
        ),
        const SizedBox(height: CarbonCanvas.gapSm),
        const CarbonRecentTasks(),
        const SizedBox(height: CarbonCanvas.gapLg),
        CarbonSectionHeader(
          title: 'Your Service Pack',
          onTap: () => openLinkPage(context, const MyServicesPage()),
        ),
        const SizedBox(height: CarbonCanvas.gapSm),
        CarbonServicePack(
          onTap: () => openLinkPage(context, const MyServicesPage()),
        ),
      ],
    );
  }
}

class CarbonFreelanceActions extends StatelessWidget {
  const CarbonFreelanceActions({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stackCards = constraints.maxWidth < 300;
        final findWork = CarbonActionCard(
          key: const ValueKey('freelance-find-work'),
          title: 'Find Work',
          body: 'Browse projects\nand opportunities',
          icon: Icons.business_center_outlined,
          color: NexoraColors.accent,
          onTap: () => openLinkPage(context, const FreelanceFindWorkPage()),
        );
        final createService = CarbonActionCard(
          key: const ValueKey('freelance-create-service'),
          title: 'Create Service',
          body: 'Offer your skills\nand services',
          icon: Icons.rocket_launch_outlined,
          color: NexoraColors.cyan,
          onTap: () =>
              openLinkPage(context, const FreelanceCreateChooserPage()),
        );
        if (stackCards) {
          return Column(
            children: [
              findWork,
              const SizedBox(height: CarbonCanvas.gapMd),
              createService,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: findWork),
            const SizedBox(width: CarbonCanvas.gapMd),
            Expanded(child: createService),
          ],
        );
      },
    );
  }
}

class CarbonTrackScreen extends StatefulWidget {
  const CarbonTrackScreen({super.key});

  @override
  State<CarbonTrackScreen> createState() => _CarbonTrackScreenState();
}

class _CarbonTrackScreenState extends State<CarbonTrackScreen> {
  String selectedStatusFilter = 'All';

  List<QueryDocumentSnapshot<Map<String, dynamic>>> filteredDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (selectedStatusFilter == 'All') return docs;
    final statuses = carbonStatusesForFilter(selectedStatusFilter);
    return docs.where((doc) {
      final status = (doc.data()['status'] ?? 'Saved').toString();
      return statuses.any((item) => item.toLowerCase() == status.toLowerCase());
    }).toList();
  }

  void selectFilter(String filter) {
    setState(() => selectedStatusFilter = filter);
    showActionMessage(
      context,
      filter == 'All'
          ? 'Showing all tracked applications.'
          : 'Showing $filter applications.',
    );
  }

  @override
  Widget build(BuildContext context) {
    // Showcase card: prefer a dated, upcoming entry so the tracker header
    // never highlights a passed/undated opportunity.
    final priorityOpportunity = carbonNextOpportunity(launchReadyOpportunities);
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: watchUserDoc(),
      builder: (context, userSnapshot) {
        if (userSnapshot.hasError) {
          return const CarbonPage(
            children: [
              NexoraStateCard(
                icon: Icons.cloud_off_rounded,
                title: 'Tracker unavailable',
                body: 'Check your connection and try again.',
              ),
            ],
          );
        }
        final prefs =
            (userSnapshot.data?.data()?['trackerPrefs'] as Map?) ?? {};
        final mode = prefs['mode'] == 'auto' ? 'Auto' : 'Manual';
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: watchApplications(),
          builder: (context, applicationSnapshot) {
            if (applicationSnapshot.hasError) {
              return const CarbonPage(
                children: [
                  NexoraStateCard(
                    icon: Icons.cloud_off_rounded,
                    title: 'Applications unavailable',
                    body: 'Check your connection and try again.',
                  ),
                ],
              );
            }
            final docs = applicationSnapshot.data?.docs ?? [];
            return CarbonPage(
              onRefresh: nexoraPullRefresh,
              children: [
                const CarbonSectionHeader(
                  title: 'Application Tracker',
                  action: null,
                ),
                const SizedBox(height: CarbonCanvas.gapSm),
                CarbonTrackerModePanel(
                  selectedMode: mode,
                  onManualTap: () async {
                    await currentUserDoc().set({
                      'trackerPrefs': {
                        'mode': 'manual',
                        'autoEnabled': false,
                        'updatedAt': FieldValue.serverTimestamp(),
                      },
                    }, SetOptions(merge: true));
                    if (context.mounted) {
                      openLinkPage(context, const AddApplicationPage());
                    }
                  },
                  onAutoTap: () async {
                    await currentUserDoc().set({
                      'trackerPrefs': {
                        'mode': 'auto',
                        'autoEnabled': true,
                        'updatedAt': FieldValue.serverTimestamp(),
                      },
                    }, SetOptions(merge: true));
                    if (context.mounted) {
                      openLinkPage(context, const AutoTrackerSetupPage());
                    }
                  },
                ),
                const SizedBox(height: CarbonCanvas.gapLg),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final useTwoColumns =
                        constraints.maxWidth < 340 ||
                        MediaQuery.textScalerOf(context).scale(1) > 1.2;
                    return GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: useTwoColumns ? 2 : 3,
                        crossAxisSpacing: CarbonCanvas.trackGridGap,
                        mainAxisSpacing: CarbonCanvas.trackGridGap,
                        childAspectRatio: useTwoColumns
                            ? 1.3
                            : CarbonCanvas.trackGridAspect,
                      ),
                      children: [
                        CarbonStatCard(
                          icon: Icons.work_outline_rounded,
                          value:
                              '${carbonCountApplications(docs, ['Wishlist', 'Saved'])}',
                          label: 'Saved',
                          color: statusColor('Saved'),
                          active: selectedStatusFilter == 'Saved',
                          onTap: () => selectFilter('Saved'),
                        ),
                        CarbonStatCard(
                          icon: Icons.send_rounded,
                          value:
                              '${carbonCountApplications(docs, ['Applied'])}',
                          label: 'Applied',
                          color: statusColor('Applied'),
                          active: selectedStatusFilter == 'Applied',
                          onTap: () => selectFilter('Applied'),
                        ),
                        CarbonStatCard(
                          icon: Icons.access_time_rounded,
                          value:
                              '${carbonCountApplications(docs, ['Interview', 'Shortlisted'])}',
                          label: 'Interview',
                          color: statusColor('Interview'),
                          active: selectedStatusFilter == 'Interview',
                          onTap: () => selectFilter('Interview'),
                        ),
                        CarbonStatCard(
                          icon: Icons.description_outlined,
                          value: '${carbonCountApplications(docs, ['Offer'])}',
                          label: 'Offer',
                          color: statusColor('Offer'),
                          active: selectedStatusFilter == 'Offer',
                          onTap: () => selectFilter('Offer'),
                        ),
                        CarbonStatCard(
                          icon: Icons.close_rounded,
                          value:
                              '${carbonCountApplications(docs, ['Rejected'])}',
                          label: 'Rejected',
                          color: statusColor('Rejected'),
                          active: selectedStatusFilter == 'Rejected',
                          onTap: () => selectFilter('Rejected'),
                        ),
                        CarbonStatCard(
                          icon: Icons.check_circle_outline_rounded,
                          value:
                              '${carbonCountApplications(docs, ['Completed', 'Won'])}',
                          label: 'Completed',
                          color: statusColor('Completed'),
                          active: selectedStatusFilter == 'Completed',
                          onTap: () => selectFilter('Completed'),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: CarbonCanvas.gapXl),
                const CarbonSectionHeader(
                  title: 'Worth your time this week',
                  action: null,
                ),
                const SizedBox(height: CarbonCanvas.gapSm),
                const CarbonRegretCard(),
                const SizedBox(height: CarbonCanvas.gapXl),
                const CarbonSectionHeader(
                  title: 'Priority Actions',
                  action: null,
                ),
                const SizedBox(height: CarbonCanvas.gapSm),
                CarbonPriorityList(
                  opportunity: priorityOpportunity,
                  profileData: userSnapshot.data?.data() ?? const {},
                ),
                const SizedBox(height: CarbonCanvas.gapXl),
                const CarbonSectionHeader(
                  title: 'Application Pipeline',
                  action: null,
                ),
                const SizedBox(height: CarbonCanvas.gapSm),
                CarbonPipelineList(
                  docs: filteredDocs(docs),
                  activeFilter: selectedStatusFilter,
                ),
                const SizedBox(height: CarbonCanvas.gapXl),
                CarbonGlassCard(
                  accent: NexoraColors.gold,
                  onTap: () => openLinkPage(context, const WinningVaultPage()),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: NexoraColors.gold.withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(
                            NexoraRadius.control,
                          ),
                        ),
                        child: const Icon(
                          Icons.emoji_events_outlined,
                          color: NexoraColors.gold,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: NexoraSpace.smd),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Winning applications',
                              style: TextStyle(
                                color: NexoraColors.text,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: NexoraSpace.xxs),
                            Text(
                              'See the applications that actually got in',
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
                        color: NexoraColors.gold,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class CarbonTrackerModePanel extends StatelessWidget {
  const CarbonTrackerModePanel({
    super.key,
    required this.selectedMode,
    required this.onManualTap,
    required this.onAutoTap,
  });

  final String selectedMode;
  final VoidCallback onManualTap;
  final VoidCallback onAutoTap;

  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: NexoraColors.accent.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(NexoraRadius.control),
                ),
                child: const Icon(
                  Icons.auto_awesome_motion_rounded,
                  color: NexoraColors.accent,
                  size: 19,
                ),
              ),
              const SizedBox(width: NexoraSpace.sm),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tracker mode',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: NexoraColors.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Add manually or connect Auto Tracker.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: NexoraColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: NexoraColors.accent.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(NexoraRadius.pill),
                ),
                child: const Text(
                  'Setup',
                  style: TextStyle(
                    color: NexoraColors.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: NexoraSpace.md),
          Row(
            children: [
              Expanded(
                child: CarbonTrackerModeButton(
                  icon: Icons.edit_note_rounded,
                  title: 'Manual',
                  body: 'Add one application',
                  active: selectedMode == 'Manual',
                  color: NexoraColors.accent,
                  onTap: onManualTap,
                ),
              ),
              const SizedBox(width: NexoraSpace.sm),
              Expanded(
                child: CarbonTrackerModeButton(
                  icon: Icons.bolt_rounded,
                  title: 'Auto',
                  body: 'Gmail assisted',
                  active: selectedMode == 'Auto',
                  color: NexoraColors.cyan,
                  onTap: onAutoTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CarbonTrackerModeButton extends StatelessWidget {
  const CarbonTrackerModeButton({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color color;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        constraints: const BoxConstraints(minHeight: 82),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: active ? .16 : .08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color.withValues(alpha: active ? .42 : .18),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(width: NexoraSpace.sm),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.xxs),
                  Text(
                    body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 11,
                      height: 1.18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CarbonProfileScreen extends StatefulWidget {
  const CarbonProfileScreen({super.key});

  @override
  State<CarbonProfileScreen> createState() => _CarbonProfileScreenState();
}

class _CarbonProfileScreenState extends State<CarbonProfileScreen> {
  int activeTab = 0;

  @override
  Widget build(BuildContext context) {
    return CarbonPage(
      children: [
        const CarbonProfileHeader(),
        const SizedBox(height: CarbonCanvas.gapLg),
        const CarbonStrengthCard(),
        const SizedBox(height: CarbonCanvas.gapLg),
        const CarbonLinkedAccounts(),
        const SizedBox(height: CarbonCanvas.gapLg),
        CarbonProfileTabs(
          activeIndex: activeTab,
          onSelect: (index) => setState(() => activeTab = index),
        ),
        const SizedBox(height: CarbonCanvas.gapMd),
        // Tabs switch this content inline — no new page is pushed.
        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: watchUserDoc(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const NexoraStateCard(
                icon: Icons.cloud_off_rounded,
                title: 'Profile content unavailable',
                body: 'Check your connection and try again.',
              );
            }
            final data = snapshot.data?.data() ?? const <String, dynamic>{};
            return CarbonProfileTabContent(tab: activeTab, data: data);
          },
        ),
      ],
    );
  }
}

// Inline content for the three profile tabs, all using the same card design.
class CarbonProfileTabContent extends StatelessWidget {
  const CarbonProfileTabContent({
    super.key,
    required this.tab,
    required this.data,
  });

  final int tab;
  final Map<String, dynamic> data;

  List<Map<String, dynamic>> _list(String key) =>
      ((data[key] as List?) ?? const [])
          .whereType<Map>()
          .map((item) => item.cast<String, dynamic>())
          .toList();

  @override
  Widget build(BuildContext context) {
    switch (tab) {
      case 1:
        return _portfolio(context);
      case 2:
        return _achievements(context);
      default:
        return _projects(context);
    }
  }

  Widget _projects(BuildContext context) {
    final projects = _list('projects');
    return Column(
      children: [
        CarbonReverseMatchButton(profile: data),
        const SizedBox(height: NexoraSpace.smd),
        if (projects.isEmpty)
          const NexoraStateCard(
            icon: Icons.workspaces_rounded,
            title: 'No projects yet',
            body: 'Add proof of work with stack and outcome.',
          )
        else
          for (final project in projects)
            CarbonProfileItemCard(
              title: (project['title'] ?? 'Project').toString(),
              tag: (project['stack'] ?? '').toString().split(',').first.trim(),
              subtitle: (project['outcome'] ?? project['stack'] ?? '')
                  .toString(),
              icon: Icons.terminal_rounded,
              onTap: () {
                final url = (project['url'] ?? '').toString();
                if (url.startsWith('https://')) {
                  openExternalUri(context, Uri.parse(url));
                } else {
                  showActionMessage(context, 'No link added for this project.');
                }
              },
            ),
        const SizedBox(height: NexoraSpace.xxs),
        CarbonProfileAddButton(
          label: 'Add project',
          onTap: () => openLinkPage(context, const AddProjectPage()),
        ),
      ],
    );
  }

  Widget _achievements(BuildContext context) {
    final achievements = _list('achievements');
    return Column(
      children: [
        if (achievements.isEmpty)
          const NexoraStateCard(
            icon: Icons.military_tech_rounded,
            title: 'No achievements yet',
            body: 'Add wins, certificates and rankings.',
          )
        else
          for (final achievement in achievements)
            CarbonProfileItemCard(
              title: (achievement['title'] ?? 'Achievement').toString(),
              tag: (achievement['type'] ?? '').toString(),
              subtitle: (achievement['issuer'] ?? '').toString(),
              icon: Icons.military_tech_rounded,
            ),
        const SizedBox(height: NexoraSpace.xxs),
        CarbonProfileAddButton(
          label: 'Add achievement',
          onTap: () => openLinkPage(context, const AddAchievementPage()),
        ),
      ],
    );
  }

  Widget _portfolio(BuildContext context) {
    final links = <(String, String, IconData)>[
      (
        'Portfolio',
        (data['portfolioUrl'] ?? '').toString(),
        Icons.public_rounded,
      ),
      ('GitHub', (data['githubUrl'] ?? '').toString(), Icons.code_rounded),
      (
        'LinkedIn',
        (data['linkedinUrl'] ?? '').toString(),
        Icons.business_center_rounded,
      ),
      (
        'Resume',
        (data['resumeUrl'] ?? '').toString(),
        Icons.description_rounded,
      ),
    ].where((link) => link.$2.startsWith('https://')).toList();
    return Column(
      children: [
        if (links.isEmpty)
          const NexoraStateCard(
            icon: Icons.link_rounded,
            title: 'No links yet',
            body: 'Add your portfolio, GitHub, LinkedIn or resume.',
          )
        else
          for (final link in links)
            CarbonProfileItemCard(
              title: link.$1,
              subtitle: link.$2,
              icon: link.$3,
              onTap: () => openExternalUri(context, Uri.parse(link.$2)),
            ),
        const SizedBox(height: NexoraSpace.xxs),
        CarbonProfileAddButton(
          label: 'Edit links',
          icon: Icons.edit_rounded,
          onTap: () => openLinkPage(context, const ProfileEditPage()),
        ),
      ],
    );
  }
}

// Shared card used across all three profile tabs (project/achievement/link).
class CarbonProfileItemCard extends StatelessWidget {
  const CarbonProfileItemCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.tag = '',
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String tag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CarbonGlassCard(
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: NexoraColors.accent.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
              child: Icon(icon, color: NexoraColors.accent, size: 20),
            ),
            const SizedBox(width: NexoraSpace.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: NexoraColors.text,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (tag.trim().isNotEmpty) ...[
                        const SizedBox(width: NexoraSpace.xs),
                        CarbonBadge(label: tag),
                      ],
                    ],
                  ),
                  if (subtitle.trim().isNotEmpty) ...[
                    const SizedBox(height: NexoraSpace.xxs),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right_rounded,
                color: NexoraColors.muted,
              ),
          ],
        ),
      ),
    );
  }
}

class CarbonProfileAddButton extends StatelessWidget {
  const CarbonProfileAddButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.add_rounded,
  });

  final String label;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: NexoraColors.accent,
        side: const BorderSide(color: NexoraColors.accent),
        minimumSize: const Size.fromHeight(48),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NexoraRadius.control),
        ),
      ),
    );
  }
}

class CarbonLogoBox extends StatelessWidget {
  const CarbonLogoBox({
    super.key,
    required this.label,
    required this.color,
    this.website = '',
  });

  final String label;
  final Color color;
  final String website;

  @override
  Widget build(BuildContext context) {
    final logoUrl = websiteLogoUrl(website);
    final fallback = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: color,
        fontSize: label.length > 2 ? 11 : 17,
        fontWeight: FontWeight.w700,
      ),
    );
    return Container(
      width: CarbonCanvas.discoverLogoSize,
      height: CarbonCanvas.discoverLogoSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(7),
      ),
      child: logoUrl.isEmpty
          ? fallback
          : ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                logoUrl,
                width: CarbonCanvas.discoverLogoSize - 10,
                height: CarbonCanvas.discoverLogoSize - 10,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, _, _) => fallback,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return fallback;
                },
              ),
            ),
    );
  }
}

class CarbonBadge extends StatelessWidget {
  const CarbonBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: NexoraColors.accent.withValues(alpha: .22),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF7AA7FF),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class CarbonRoundButton extends StatelessWidget {
  const CarbonRoundButton({
    super.key,
    required this.icon,
    this.size = CarbonCanvas.discoverActionSize,
    this.onTap,
  });

  final IconData icon;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFF0A1018),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: .10)),
        ),
        child: Icon(icon, color: NexoraColors.muted, size: size * .53),
      ),
    );
  }
}

class CarbonApplyButton extends StatelessWidget {
  const CarbonApplyButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: CarbonCanvas.discoverActionSize,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
        label: const Text('Apply'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF12357E),
          foregroundColor: NexoraColors.text,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class CarbonActionCard extends StatelessWidget {
  const CarbonActionCard({
    super.key,
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final String title;
  final String body;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      accent: color,
      padding: const EdgeInsets.all(10),
      height: CarbonCanvas.freelanceActionHeight,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: CarbonCanvas.freelanceActionIcon,
            height: CarbonCanvas.freelanceActionIcon,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: .12),
              border: Border.all(color: color.withValues(alpha: .40)),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: CarbonCanvas.gapSm),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: NexoraSpace.xxs),
          Text(
            body,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: NexoraColors.muted,
              fontSize: 12,
              height: 1.2,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: CarbonCanvas.gapSm),
          const CarbonRoundButton(
            icon: Icons.arrow_forward_rounded,
            size: CarbonCanvas.freelanceArrowSize,
          ),
        ],
      ),
    );
  }
}

class CarbonPosterEntryCard extends StatelessWidget {
  const CarbonPosterEntryCard({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      onTap: onTap,
      accent: NexoraColors.success,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: NexoraColors.success.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(NexoraRadius.feature),
              border: Border.all(
                color: NexoraColors.success.withValues(alpha: .28),
              ),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: NexoraColors.success,
            ),
          ),
          const SizedBox(width: NexoraSpace.smd),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Become a Verified Poster',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: NexoraSpace.xxs),
                Text(
                  'Post vetted gigs and manage applicants.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: NexoraSpace.xs),
          const FreelanceVerifiedPill(label: 'Trust Gate'),
        ],
      ),
    );
  }
}

// Status → (colour, icon) for a freelance application row.
(Color, IconData) _taskStatusStyle(String status) {
  switch (status) {
    case 'Completed':
      return (NexoraColors.success, Icons.check_circle_outline_rounded);
    case 'Hired':
    case 'Ongoing':
      return (NexoraColors.warning, Icons.access_time_rounded);
    case 'Shortlisted':
      return (NexoraColors.accentStrong, Icons.star_outline_rounded);
    default:
      return (NexoraColors.accent, Icons.send_rounded);
  }
}

// Live "Recent Tasks" list — the viewer's three most recent freelance
// applications. Shows status (not money) per the marketplace's no-payment model.
class CarbonRecentTasks extends StatelessWidget {
  const CarbonRecentTasks({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: watchFreelanceApplications(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const NexoraStateCard(
            icon: Icons.cloud_off_rounded,
            title: 'Tasks unavailable',
            body: 'Check your connection and try again.',
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingList(count: 2);
        }
        final docs = [...?snapshot.data?.docs];
        docs.sort((a, b) {
          final at = a.data()['createdAt'];
          final bt = b.data()['createdAt'];
          if (at is Timestamp && bt is Timestamp) return bt.compareTo(at);
          return 0;
        });
        if (docs.isEmpty) {
          return CarbonGlassCard(
            onTap: () => openLinkPage(context, const FreelanceFindWorkPage()),
            height: CarbonCanvas.freelanceTaskHeight,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: const Row(
              children: [
                Icon(
                  Icons.work_outline_rounded,
                  color: NexoraColors.accent,
                  size: 22,
                ),
                SizedBox(width: CarbonCanvas.gapMd),
                Expanded(
                  child: Text(
                    'No tasks yet — apply to work in Find Work.',
                    style: TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return Column(
          children: [
            for (final doc in docs.take(3))
              Builder(
                builder: (_) {
                  final data = doc.data();
                  final status = (data['status'] ?? 'Applied').toString();
                  final style = _taskStatusStyle(status);
                  return CarbonTaskRow(
                    title: (data['jobTitle'] ?? 'Freelance task').toString(),
                    category: (data['clientName'] ?? 'Client').toString(),
                    status: status,
                    amount: (data['duration'] ?? '').toString(),
                    color: style.$1,
                    icon: style.$2,
                    onTap: () =>
                        openLinkPage(context, const FreelanceMyWorkPage()),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class CarbonTaskRow extends StatelessWidget {
  const CarbonTaskRow({
    super.key,
    required this.title,
    required this.category,
    required this.status,
    required this.amount,
    required this.color,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String category;
  final String status;
  final String amount;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CarbonGlassCard(
        onTap: onTap,
        height: CarbonCanvas.freelanceTaskHeight,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(width: CarbonCanvas.gapMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  amount,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CarbonServicePack extends StatelessWidget {
  const CarbonServicePack({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: watchServicePacks(),
      builder: (context, serviceSnap) {
        final serviceDocs = serviceSnap.data?.docs ?? const [];
        final active = serviceDocs
            .where((d) => (d.data()['status'] ?? '') == 'active')
            .length;
        final drafts = serviceDocs
            .where((d) => (d.data()['status'] ?? '') == 'draft')
            .length;
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: watchFreelanceApplications(),
          builder: (context, appSnap) {
            final applications = appSnap.data?.docs.length ?? 0;
            return CarbonGlassCard(
              onTap: onTap,
              height: CarbonCanvas.freelanceServiceHeight,
              child: Row(
                children: [
                  Expanded(
                    child: CarbonMiniMetric(
                      value: serviceSnap.hasData ? '$active' : '—',
                      label: 'Active Services',
                    ),
                  ),
                  const CarbonDivider(),
                  Expanded(
                    child: CarbonMiniMetric(
                      value: serviceSnap.hasData ? '$drafts' : '—',
                      label: 'Drafts',
                    ),
                  ),
                  const CarbonDivider(),
                  Expanded(
                    child: CarbonMiniMetric(
                      value: appSnap.hasData ? '$applications' : '—',
                      label: 'Applications',
                    ),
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

class CarbonMiniMetric extends StatelessWidget {
  const CarbonMiniMetric({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: NexoraColors.text,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: NexoraSpace.xxs),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: NexoraColors.muted, fontSize: 11),
        ),
      ],
    );
  }
}

class CarbonDivider extends StatelessWidget {
  const CarbonDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 44,
      color: Colors.white.withValues(alpha: .08),
    );
  }
}

class CarbonStatCard extends StatelessWidget {
  const CarbonStatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.active = false,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      onTap: onTap,
      accent: active ? color : null,
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: CarbonCanvas.trackStatIcon),
          const SizedBox(height: NexoraSpace.xs),
          Text(
            value,
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: NexoraColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class CarbonPriorityList extends StatelessWidget {
  const CarbonPriorityList({
    super.key,
    required this.opportunity,
    required this.profileData,
  });

  final Opportunity? opportunity;
  final Map<String, dynamic> profileData;

  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          if (opportunity != null)
            CarbonPriorityRow(
              icon: Icons.calendar_month_rounded,
              text:
                  '${opportunity!.title}\n${carbonDeadlineSummary(opportunity!)}',
              color: NexoraColors.warning,
              onTap: () => openLinkPage(
                context,
                OpportunityDetailsPage(item: opportunity!),
              ),
            ),
          if (profileGrowthScore(profileData) < 80)
            CarbonPriorityRow(
              icon: Icons.person_outline_rounded,
              text: 'Complete your profile\nfor stronger matches',
              color: NexoraColors.accent,
              onTap: () => openLinkPage(context, const ProfileEditPage()),
            ),
          CarbonPriorityRow(
            icon: Icons.chat_bubble_outline_rounded,
            text: 'Review messages and\nrecent conversations',
            color: NexoraColors.success,
            last: true,
            onTap: () => openLinkPage(context, const MessagesPage()),
          ),
        ],
      ),
    );
  }
}

class CarbonPriorityRow extends StatelessWidget {
  const CarbonPriorityRow({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
    this.last = false,
    this.onTap,
  });

  final IconData icon;
  final String text;
  final Color color;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: CarbonCanvas.gapMd,
          vertical: CarbonCanvas.trackPriorityRowV,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: last
                  ? Colors.transparent
                  : Colors.white.withValues(alpha: .07),
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(width: CarbonCanvas.gapMd),
            Expanded(
              child: Text(
                text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: NexoraColors.text,
                  fontSize: 13,
                  height: 1.22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: NexoraColors.muted),
          ],
        ),
      ),
    );
  }
}

class CarbonPipelineList extends StatelessWidget {
  const CarbonPipelineList({
    super.key,
    required this.docs,
    required this.activeFilter,
  });

  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;
  final String activeFilter;

  @override
  Widget build(BuildContext context) {
    if (docs.isEmpty) {
      return CarbonGlassCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.timeline_rounded, color: NexoraColors.accent),
            const SizedBox(height: NexoraSpace.smd),
            Text(
              activeFilter == 'All'
                  ? 'No applications tracked yet.'
                  : 'No $activeFilter applications yet.',
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add an application manually or save an opportunity from Discover to start your pipeline.',
              style: TextStyle(
                color: NexoraColors.muted,
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final doc in docs)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CarbonPipelineCard(
              doc: doc,
              onTap: () => openLinkPage(
                context,
                CarbonApplicationStatusPage(application: doc),
              ),
            ),
          ),
      ],
    );
  }
}

class CarbonPipelineCard extends StatelessWidget {
  const CarbonPipelineCard({super.key, required this.doc, required this.onTap});

  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final title = (data['title'] ?? 'No tracked application yet').toString();
    final status = (data['status'] ?? 'Wishlist').toString();
    final organizer = (data['organizer'] ?? data['category'] ?? 'Tracker ready')
        .toString();
    final statusIndex = switch (status.toLowerCase()) {
      'needs review' || 'review' => 0,
      'applied' => 1,
      'screening' || 'shortlisted' || 'interview' => 2,
      'offer' || 'won' || 'completed' => 3,
      _ => 0,
    };
    final accent = statusColor(status);
    return CarbonGlassCard(
      onTap: onTap,
      accent: accent.withValues(alpha: .7),
      height: CarbonCanvas.trackPipelineHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                initialsFromTitle(title),
                style: TextStyle(
                  color: accent,
                  fontSize: 29,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: CarbonCanvas.gapMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: NexoraColors.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.xxs),
                    Text(
                      organizer,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              CarbonBadge(label: status),
            ],
          ),
          const SizedBox(height: CarbonCanvas.gapLg),
          Row(
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    color: i <= statusIndex
                        ? accent
                        : Colors.white.withValues(alpha: .12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: CarbonCanvas.gapXs),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Applied',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: NexoraColors.muted, fontSize: 11),
                ),
              ),
              Flexible(
                child: Text(
                  'Screening',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: NexoraColors.muted, fontSize: 11),
                ),
              ),
              Flexible(
                child: Text(
                  'Interview',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: NexoraColors.muted, fontSize: 11),
                ),
              ),
              Flexible(
                child: Text(
                  'Decision',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: NexoraColors.muted, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CarbonApplicationStatusPage extends StatefulWidget {
  const CarbonApplicationStatusPage({super.key, required this.application});

  final QueryDocumentSnapshot<Map<String, dynamic>> application;

  @override
  State<CarbonApplicationStatusPage> createState() =>
      _CarbonApplicationStatusPageState();
}

class _CarbonApplicationStatusPageState
    extends State<CarbonApplicationStatusPage> {
  bool saving = false;
  bool deleting = false;

  Widget gmailEvidenceCard(Map<String, dynamic> data) {
    final subject = (data['gmailSubject'] ?? data['title'] ?? '').toString();
    final from = (data['gmailFrom'] ?? data['organizer'] ?? '').toString();
    final date = (data['gmailDate'] ?? '').toString();
    final messageId = (data['gmailMessageId'] ?? '').toString();
    final hasEvidence =
        subject.trim().isNotEmpty ||
        from.trim().isNotEmpty ||
        date.trim().isNotEmpty ||
        messageId.trim().isNotEmpty;
    if (!hasEvidence) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: CarbonGlassCard(
        accent: NexoraColors.accentStrong,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.mark_email_read_rounded,
                  color: NexoraColors.accentStrong,
                  size: 20,
                ),
                SizedBox(width: NexoraSpace.sm),
                Expanded(
                  child: Text(
                    'Gmail metadata retrieved',
                    style: TextStyle(
                      color: NexoraColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: NexoraSpace.smd),
            CarbonEvidenceRow(label: 'Sender', value: from),
            CarbonEvidenceRow(label: 'Subject line', value: subject),
            CarbonEvidenceRow(label: 'Received', value: date),
            CarbonEvidenceRow(label: 'Message ID', value: messageId),
            const SizedBox(height: NexoraSpace.xs),
            const Text(
              'Only Gmail metadata is shown here. Email body content is not displayed.',
              style: TextStyle(
                color: NexoraColors.muted,
                fontSize: 11,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> updateStatus(String status) async {
    setState(() => saving = true);
    try {
      await widget.application.reference.set({
        'status': status,
        'needsReview': false,
        'reviewedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (!mounted) return;
      showActionMessage(context, 'Status updated to $status.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> deleteTrackedApplication() async {
    final shouldDelete = await showCarbonConfirm(
      context: context,
      title: 'Remove from pipeline?',
      body: 'This will delete the tracker item from your application pipeline.',
      confirmLabel: 'Delete',
      icon: Icons.delete_outline_rounded,
      destructive: true,
    );
    if (!shouldDelete || !mounted) return;
    setState(() => deleting = true);
    try {
      await widget.application.reference.delete();
      if (!mounted) return;
      showActionMessage(context, 'Removed from application pipeline.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.application.data();
    final title = (data['title'] ?? 'Tracked application').toString();
    final organizer = (data['organizer'] ?? data['category'] ?? 'Opportunity')
        .toString();
    final status = (data['status'] ?? 'Saved').toString();
    final notes = (data['notes'] ?? '').toString();
    final isGmailSource =
        (data['source'] ?? '').toString() == 'gmail_auto_tracker';
    final isCampusEvent =
        (data['source'] ?? '').toString() == 'campus_event' ||
        data['lockedBySystem'] == true;
    final showNotes =
        notes.trim().isNotEmpty &&
        !(isGmailSource && notes.startsWith('Detected from Gmail:'));
    final needsReview =
        data['needsReview'] == true || status.toLowerCase() == 'needs review';
    final accent = statusColor(status);

    return LinkSubPage(
      eyebrow: 'PIPELINE CONTROL',
      title: isCampusEvent ? 'Event\nregistration.' : 'Update\nstatus.',
      subtitle: isCampusEvent
          ? 'This registration is managed by Nexora and stays synced automatically.'
          : 'Move this application through your growth pipeline.',
      children: [
        CarbonGlassCard(
          accent: accent,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: accent.withValues(alpha: .35)),
                    ),
                    child: Text(
                      initialsFromTitle(title),
                      style: TextStyle(
                        color: accent,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: NexoraSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: NexoraColors.text,
                            fontSize: 17,
                            height: 1.1,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: NexoraSpace.xxs),
                        Text(
                          organizer,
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
                  CarbonBadge(label: status),
                ],
              ),
              if (showNotes) ...[
                const SizedBox(height: NexoraSpace.lg),
                Text(
                  notes,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 12,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (isGmailSource) gmailEvidenceCard(data),
              if (needsReview) ...[
                const SizedBox(height: NexoraSpace.lg),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: accent.withValues(alpha: .28)),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.rate_review_rounded,
                        color: NexoraColors.warning,
                        size: 20,
                      ),
                      SizedBox(width: NexoraSpace.sm),
                      Expanded(
                        child: Text(
                          'Unmatched Gmail signal. Confirm the opportunity and move it to Applied, Saved, or another tracker stage.',
                          style: TextStyle(
                            color: NexoraColors.text,
                            fontSize: 12,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (isCampusEvent) ...[
          OutlineDarkButton(
            label: 'View event registration',
            icon: Icons.how_to_reg_rounded,
            onTap: () =>
                openOfficialLink(context, (data['website'] ?? '').toString()),
          ),
        ] else ...[
          const Text(
            'Choose next status',
            style: TextStyle(
              color: NexoraColors.text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
          for (final item in carbonPipelineStatuses)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CarbonStatusChoice(
                label: item,
                active: item.toLowerCase() == status.toLowerCase(),
                saving: saving || deleting,
                onTap: () => updateStatus(item),
              ),
            ),
          const SizedBox(height: 6),
          CarbonGlassCard(
            accent: NexoraColors.danger,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            onTap: saving || deleting ? null : deleteTrackedApplication,
            child: Row(
              children: [
                const Icon(
                  Icons.delete_outline_rounded,
                  color: NexoraColors.danger,
                  size: 22,
                ),
                const SizedBox(width: NexoraSpace.smd),
                const Expanded(
                  child: Text(
                    'Delete from pipeline',
                    style: TextStyle(
                      color: NexoraColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (deleting)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: NexoraColors.danger,
                    ),
                  )
                else
                  const Icon(
                    Icons.close_rounded,
                    color: NexoraColors.danger,
                    size: 21,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class CarbonEvidenceRow extends StatelessWidget {
  const CarbonEvidenceRow({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final display = value.trim().isEmpty ? 'Not available' : value.trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 86,
            child: Text(
              label,
              style: const TextStyle(
                color: NexoraColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              display,
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 12,
                height: 1.3,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CarbonStatusChoice extends StatelessWidget {
  const CarbonStatusChoice({
    super.key,
    required this.label,
    required this.active,
    required this.saving,
    required this.onTap,
  });

  final String label;
  final bool active;
  final bool saving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(label);
    return CarbonGlassCard(
      accent: active ? color : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: saving ? null : onTap,
      child: Row(
        children: [
          Icon(statusIcon(label), color: color, size: 22),
          const SizedBox(width: NexoraSpace.smd),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (active)
            const Icon(
              Icons.check_circle_rounded,
              color: NexoraColors.accent,
              size: 20,
            )
          else
            const Icon(
              Icons.chevron_right_rounded,
              color: NexoraColors.muted,
              size: 22,
            ),
        ],
      ),
    );
  }
}

class CarbonProfileHeader extends StatelessWidget {
  const CarbonProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: watchUserDoc(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() ?? {};
        final name = carbonDisplayName(data);
        final headline = (data['headline'] ?? 'Student builder').toString();
        final email =
            (FirebaseAuth.instance.currentUser?.email ??
                    data['email'] ??
                    'student@nexora.app')
                .toString();
        final location = (data['location'] ?? '').toString().trim();
        final hasLocation = location.isNotEmpty;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: CarbonCanvas.profileAvatar,
              height: CarbonCanvas.profileAvatar,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: NexoraColors.accent),
                boxShadow: [
                  BoxShadow(
                    color: NexoraColors.accent.withValues(alpha: .35),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: Text(
                initialsFromTitle(name),
                style: const TextStyle(
                  color: NexoraColors.text,
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: CarbonCanvas.gapLg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: NexoraSpace.xxs),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: NexoraColors.text,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const CarbonBadge(label: 'Student'),
                    ],
                  ),
                  const SizedBox(height: NexoraSpace.xxs),
                  Text(
                    headline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.xxs),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: NexoraColors.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: hasLocation
                        ? null
                        : () => openLinkPage(context, const ProfileEditPage()),
                    borderRadius: BorderRadius.circular(NexoraRadius.control),
                    child: Row(
                      children: [
                        Icon(
                          hasLocation
                              ? Icons.location_on_outlined
                              : Icons.add_location_alt_outlined,
                          color: hasLocation
                              ? NexoraColors.muted
                              : NexoraColors.accent,
                          size: 15,
                        ),
                        const SizedBox(width: NexoraSpace.xxs),
                        Expanded(
                          child: Text(
                            hasLocation ? location : 'Add location',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: hasLocation
                                  ? NexoraColors.muted
                                  : NexoraColors.accent,
                              fontSize: 12,
                              fontWeight: hasLocation
                                  ? FontWeight.w500
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () => openLinkPage(context, const ProfileEditPage()),
              borderRadius: BorderRadius.circular(14),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.edit_outlined,
                  color: NexoraColors.muted,
                  size: 20,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class CarbonStrengthCard extends StatelessWidget {
  const CarbonStrengthCard({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: watchUserDoc(),
      builder: (context, snapshot) {
        final score = profileGrowthScore(snapshot.data?.data() ?? {});
        final label = score >= 80
            ? 'Excellent!'
            : score >= 55
            ? 'Getting stronger'
            : 'Keep building';
        return CarbonGlassCard(
          height: CarbonCanvas.profileStrengthHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CarbonSectionHeader(
                title: 'Profile Strength',
                action: 'View Details',
                onTap: () => openLinkPage(context, const ProfileEditPage()),
              ),
              const SizedBox(height: CarbonCanvas.gapXs),
              Row(
                children: [
                  SizedBox(
                    width: CarbonCanvas.profileRingSize,
                    height: CarbonCanvas.profileRingSize,
                    child: CarbonStrengthRing(score: score),
                  ),
                  const SizedBox(width: CarbonCanvas.gapLg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            color: NexoraColors.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Complete profile fields to improve matches.',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: NexoraColors.muted,
                            fontSize: 13,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class CarbonStrengthRing extends StatelessWidget {
  const CarbonStrengthRing({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        CircularProgressIndicator(
          value: (score / 100).clamp(0, 1),
          strokeWidth: 8,
          backgroundColor: Colors.white.withValues(alpha: .08),
          valueColor: const AlwaysStoppedAnimation(NexoraColors.accent),
        ),
        Text(
          '$score%',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: NexoraColors.text,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class CarbonLinkedAccounts extends StatelessWidget {
  const CarbonLinkedAccounts({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: watchUserDoc(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() ?? {};
        final githubConnected = (data['githubUrl'] ?? '')
            .toString()
            .trim()
            .isNotEmpty;
        final linkedinConnected = (data['linkedinUrl'] ?? '')
            .toString()
            .trim()
            .isNotEmpty;
        return CarbonGlassCard(
          height: CarbonCanvas.profileLinkedHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CarbonSectionHeader(
                title: 'Linked Accounts',
                action: 'Manage',
                onTap: () => openLinkPage(context, const ProfileEditPage()),
              ),
              const SizedBox(height: CarbonCanvas.gapSm),
              Row(
                children: [
                  Expanded(
                    child: CarbonAccountItem(
                      icon: Icons.code_rounded,
                      label: 'GitHub',
                      connected: githubConnected,
                      onTap: () =>
                          openLinkPage(context, const ProfileEditPage()),
                    ),
                  ),
                  const CarbonDivider(),
                  Expanded(
                    child: CarbonAccountItem(
                      icon: Icons.business_rounded,
                      label: 'LinkedIn',
                      connected: linkedinConnected,
                      onTap: () =>
                          openLinkPage(context, const ProfileEditPage()),
                    ),
                  ),
                  const CarbonDivider(),
                  Expanded(
                    child: CarbonAccountItem(
                      icon: Icons.g_mobiledata_rounded,
                      label: 'Google',
                      connected: userHasAuthenticationProvider(
                        FirebaseAuth.instance.currentUser,
                        'google.com',
                      ),
                      onTap: () => showActionMessage(
                        context,
                        userHasAuthenticationProvider(
                              FirebaseAuth.instance.currentUser,
                              'google.com',
                            )
                            ? 'Google is connected through your sign-in account.'
                            : 'Sign in with Google to connect this account.',
                        kind: ActionMessageKind.info,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class CarbonAccountItem extends StatelessWidget {
  const CarbonAccountItem({
    super.key,
    required this.icon,
    required this.label,
    this.connected = true,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool connected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: [
          Container(
            width: CarbonCanvas.profileAccountIcon,
            height: CarbonCanvas.profileAccountIcon,
            decoration: BoxDecoration(
              color: const Color(0xFF101722),
              borderRadius: BorderRadius.circular(NexoraRadius.control),
              border: Border.all(color: Colors.white.withValues(alpha: .08)),
            ),
            child: Icon(icon, color: NexoraColors.text, size: 25),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            connected ? 'Connected' : 'Add link',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: connected ? NexoraColors.success : NexoraColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class CarbonProfileTabs extends StatelessWidget {
  const CarbonProfileTabs({
    super.key,
    required this.activeIndex,
    required this.onSelect,
  });

  final int activeIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    const labels = ['Projects', 'Portfolio', 'Achievements'];
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          CarbonTab(
            label: labels[i],
            active: i == activeIndex,
            onTap: () => onSelect(i),
          ),
      ],
    );
  }
}

class CarbonTab extends StatelessWidget {
  const CarbonTab({
    super.key,
    required this.label,
    this.active = false,
    this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.only(bottom: 9),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? NexoraColors.accent : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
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

class CarbonProjectCard extends StatelessWidget {
  const CarbonProjectCard({
    super.key,
    required this.title,
    required this.tag,
    required this.body,
    required this.rating,
    required this.forks,
    required this.updated,
    this.onTap,
  });

  final String title;
  final String tag;
  final String body;
  final String rating;
  final String forks;
  final String updated;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CarbonGlassCard(
        onTap: onTap,
        height: CarbonCanvas.profileProjectHeight,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                CarbonBadge(label: tag),
              ],
            ),
            const SizedBox(height: NexoraSpace.xs),
            Text(
              body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: NexoraColors.muted, fontSize: 13),
            ),
            const Spacer(),
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: NexoraColors.warning,
                  size: 16,
                ),
                const SizedBox(width: NexoraSpace.xxs),
                Text(
                  rating,
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: NexoraSpace.md),
                const Icon(
                  Icons.call_split_rounded,
                  color: NexoraColors.muted,
                  size: 14,
                ),
                const SizedBox(width: NexoraSpace.xxs),
                Text(
                  'Forks $forks',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: NexoraSpace.sm),
                const Spacer(),
                Text(
                  'Updated $updated',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
