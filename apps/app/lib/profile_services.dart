part of 'main.dart';

int profileGrowthScore(Map<String, dynamic> data) {
  final fields = [
    data['displayName'],
    data['headline'],
    data['githubUrl'],
    data['linkedinUrl'],
    data['resumeUrl'],
    data['portfolioUrl'],
  ];
  final completed = fields
      .where((value) => value != null && value.toString().trim().isNotEmpty)
      .length;
  return ((completed / fields.length) * 100).round().clamp(18, 100);
}

class ProfileIdentityTile extends StatelessWidget {
  const ProfileIdentityTile({
    super.key,
    required this.name,
    required this.headline,
    required this.onTap,
  });

  final String name;
  final String headline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NexoraRadius.floating),
      child: RevampSurface(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 68,
              height: 68,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF7EF2E7), Color(0xFF9B5CFF)],
                ),
                border: Border.all(color: NexoraColors.line),
              ),
              child: Text(
                initialsFromTitle(name),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: NexoraSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: NexoraColors.text,
                            fontSize: 28,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -.8,
                          ),
                        ),
                      ),
                      const SizedBox(width: NexoraSpace.xs),
                      const Icon(
                        Icons.verified_rounded,
                        color: NexoraColors.cyan,
                      ),
                    ],
                  ),
                  const SizedBox(height: NexoraSpace.xs),
                  Text(
                    headline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.muted,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.sm),
                  Row(
                    children: [
                      Icon(
                        Icons.settings_rounded,
                        color: NexoraColors.accent,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Tap to open settings',
                        style: TextStyle(
                          color: NexoraColors.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: NexoraColors.accent),
          ],
        ),
      ),
    );
  }
}

class ProfileGrowthScoreCard extends StatelessWidget {
  const ProfileGrowthScoreCard({super.key, required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final score = profileGrowthScore(data);
    final points = (score * 10).clamp(0, 1000);
    return GlassPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Growth score',
                style: TextStyle(
                  color: LinkTone.text(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: NexoraSpace.xs),
              Icon(
                Icons.info_outline_rounded,
                color: LinkTone.muted(context),
                size: 18,
              ),
              const Spacer(),
              Text(
                '$score%',
                style: TextStyle(
                  color: LinkTone.text(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: NexoraSpace.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$points',
                style: const TextStyle(
                  color: NexoraColors.cyan,
                  fontSize: 42,
                  height: .95,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.4,
                ),
              ),
              Text(
                ' /1000',
                style: TextStyle(
                  color: LinkTone.muted(context),
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: NexoraSpace.xs),
          Text(
            score >= 70
                ? 'Great progress. Keep building.'
                : 'Add profile links to grow faster.',
            style: TextStyle(
              color: LinkTone.muted(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: NexoraSpace.lg),
          ClipRRect(
            borderRadius: BorderRadius.circular(NexoraRadius.pill),
            child: LinearProgressIndicator(
              value: score / 100,
              minHeight: 9,
              backgroundColor: LinkTone.progressTrack(context),
              valueColor: const AlwaysStoppedAnimation(NexoraColors.cyan),
            ),
          ),
          const SizedBox(height: NexoraSpace.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              LinkChip(label: 'Consistent', active: true, compact: true),
              LinkChip(label: 'Builder', active: false, compact: true),
              LinkChip(label: 'Learner', active: false, compact: true),
              LinkChip(label: 'Contributor', active: false, compact: true),
            ],
          ),
        ],
      ),
    );
  }
}

class LinkedProfilesSection extends StatelessWidget {
  const LinkedProfilesSection({
    super.key,
    required this.githubUrl,
    required this.linkedinUrl,
    required this.resumeUrl,
  });

  final String githubUrl;
  final String linkedinUrl;
  final String resumeUrl;

  @override
  Widget build(BuildContext context) {
    final items = [
      LinkedProfileItem(
        title: 'GitHub',
        value: githubUrl.isEmpty ? 'Not linked' : 'Connected',
        icon: Icons.code_rounded,
        color: NexoraColors.background,
        action: 'Manage',
        connected: githubUrl.isNotEmpty,
        onTap: () => openLinkPage(context, const ProfileEditPage()),
      ),
      LinkedProfileItem(
        title: 'LinkedIn',
        value: linkedinUrl.isEmpty ? 'Not linked' : 'Connected',
        icon: Icons.business_rounded,
        color: const Color(0xFF0A66C2),
        action: 'Manage',
        connected: linkedinUrl.isNotEmpty,
        onTap: () => openLinkPage(context, const ProfileEditPage()),
      ),
      LinkedProfileItem(
        title: 'Resume',
        value: resumeUrl.isEmpty ? 'Add latest' : 'Latest added',
        icon: Icons.description_rounded,
        color: NexoraColors.teal,
        action: resumeUrl.isEmpty ? 'Add' : 'Open',
        connected: resumeUrl.isNotEmpty,
        onTap: resumeUrl.isEmpty
            ? () => openLinkPage(context, const ResumeLinkEditorPage())
            : () => openOfficialLink(context, resumeUrl),
      ),
      LinkedProfileItem(
        title: 'Public profile',
        value: 'Student profile',
        icon: Icons.public_rounded,
        color: const Color(0xFF8D5CFF),
        action: 'Preview',
        connected: true,
        onTap: () => openLinkPage(context, const PublicProfilePage()),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Linked profiles',
          style: TextStyle(
            color: NexoraColors.text,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: NexoraSpace.smd),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.05,
          ),
          itemBuilder: (context, index) =>
              LinkedProfileTile(item: items[index]),
        ),
      ],
    );
  }
}

class LinkedProfileItem {
  const LinkedProfileItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.action,
    required this.connected,
    required this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String action;
  final bool connected;
  final VoidCallback onTap;
}

class LinkedProfileTile extends StatelessWidget {
  const LinkedProfileTile({super.key, required this.item});

  final LinkedProfileItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(NexoraRadius.floating),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF09111E), Color(0xFF070A10)],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withValues(alpha: .07)),
          boxShadow: [
            BoxShadow(
              color: item.color.withValues(alpha: .08),
              blurRadius: 22,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: .16),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: item.color.withValues(alpha: .36),
                    ),
                  ),
                  child: Icon(item.icon, color: item.color, size: 23),
                ),
                const Spacer(),
                Icon(
                  item.connected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: item.connected
                      ? NexoraColors.success
                      : NexoraColors.muted,
                  size: 18,
                ),
              ],
            ),
            const Spacer(),
            Text(
              item.title,
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: NexoraSpace.xxs),
            Text(
              item.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: NexoraColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: NexoraSpace.sm),
            Center(
              child: Text(
                item.action,
                style: const TextStyle(
                  color: NexoraColors.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileSignalCard extends StatelessWidget {
  const ProfileSignalCard({
    super.key,
    required this.title,
    required this.body,
    required this.action,
    required this.icon,
    required this.color,
    required this.metrics,
    required this.onTap,
    this.badge,
    this.highlighted = false,
  });

  final String title;
  final String body;
  final String action;
  final IconData icon;
  final Color color;
  final List<(String, String, IconData)> metrics;
  final VoidCallback onTap;
  final String? badge;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NexoraRadius.floating),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: NexoraColors.surfaceStrong,
          borderRadius: BorderRadius.circular(NexoraRadius.floating),
          border: Border.all(
            color: highlighted
                ? const Color(0xFF9B5CFF).withValues(alpha: .72)
                : NexoraColors.line,
            width: highlighted ? 1.35 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: highlighted ? .16 : .07),
              blurRadius: 24,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(NexoraRadius.feature),
                    border: Border.all(color: color.withValues(alpha: .28)),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(width: NexoraSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                color: NexoraColors.text,
                                fontSize: 16,
                                height: 1.15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: NexoraSpace.xs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF9B5CFF,
                                ).withValues(alpha: .22),
                                borderRadius: BorderRadius.circular(
                                  NexoraRadius.pill,
                                ),
                              ),
                              child: Text(
                                badge!,
                                style: const TextStyle(
                                  color: Color(0xFFB88BFF),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: NexoraSpace.xs),
                      Text(
                        body,
                        style: const TextStyle(
                          color: NexoraColors.muted,
                          fontSize: 13,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: NexoraSpace.xs),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      action,
                      style: const TextStyle(
                        color: NexoraColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: NexoraColors.accent,
                      size: 18,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: NexoraSpace.lg),
            Row(
              children: [
                for (var i = 0; i < metrics.length; i++) ...[
                  if (i > 0)
                    Expanded(
                      child: Container(
                        height: 26,
                        alignment: Alignment.center,
                        child: Container(width: 1, color: NexoraColors.line),
                      ),
                    ),
                  Expanded(
                    flex: 5,
                    child: Row(
                      children: [
                        Icon(metrics[i].$3, color: color, size: 17),
                        const SizedBox(width: NexoraSpace.xs),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                metrics[i].$1,
                                style: TextStyle(
                                  color: NexoraColors.text,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                metrics[i].$2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: NexoraColors.muted,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Maps a stored service_packs status to a display label and accent colour.
(String, Color) serviceStatusDisplay(String status) {
  switch (status) {
    case 'active':
      return ('Live', NexoraColors.teal);
    case 'draft':
      return ('Draft', const Color(0xFFB88BFF));
    case 'under_review':
      return ('Under Review', NexoraColors.gold);
    case 'approved':
      return ('Approved', NexoraColors.teal);
    default:
      return (
        status.isEmpty
            ? 'Draft'
            : '${status[0].toUpperCase()}${status.substring(1)}',
        const Color(0xFF8D5CFF),
      );
  }
}

class MyServicesPage extends StatefulWidget {
  const MyServicesPage({super.key});

  @override
  State<MyServicesPage> createState() => _MyServicesPageState();
}

class _MyServicesPageState extends State<MyServicesPage> {
  String activeFilter = 'All';

  Future<void> _deleteService(String id) async {
    final ok = await confirmDestructive(
      context,
      title: 'Delete service?',
      message: 'This removes the service pack permanently.',
    );
    if (!ok) return;
    try {
      await currentUserDoc().collection('service_packs').doc(id).delete();
      if (mounted) showActionMessage(context, 'Service deleted.');
    } catch (error) {
      if (mounted) showSaveError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NexoraFixedPageShell(
      title: 'My Services',
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          NexoraSpace.page,
          NexoraSpace.md,
          NexoraSpace.page,
          NexoraSpace.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CreateServiceCard(),
            const SizedBox(height: NexoraSpace.xxl),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: watchServicePacks(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const LoadingList(count: 2);
                }
                final docs = [...?snapshot.data?.docs];
                docs.sort((a, b) {
                  final at = a.data()['updatedAt'];
                  final bt = b.data()['updatedAt'];
                  if (at is Timestamp && bt is Timestamp) {
                    return bt.compareTo(at);
                  }
                  return 0;
                });
                String statusOf(
                  QueryDocumentSnapshot<Map<String, dynamic>> d,
                ) => (d.data()['status'] ?? 'draft').toString();
                final liveCount = docs
                    .where((d) => statusOf(d) == 'active')
                    .length;
                final draftCount = docs
                    .where((d) => statusOf(d) == 'draft')
                    .length;
                final tabs = [
                  'All (${docs.length})',
                  'Live ($liveCount)',
                  'Draft ($draftCount)',
                ];
                final filterKeys = ['All', 'active', 'draft'];
                final visible = activeFilter == 'All'
                    ? docs
                    : docs.where((d) => statusOf(d) == activeFilter).toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ServiceStatusTabs(
                      tabs: tabs,
                      activeIndex: filterKeys.indexOf(activeFilter),
                      onSelect: (i) =>
                          setState(() => activeFilter = filterKeys[i]),
                    ),
                    const SizedBox(height: 18),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const LoadingList(count: 2)
                    else if (visible.isEmpty)
                      const RevampSurface(
                        child: Text(
                          'No services yet. Tap "Create New Service" to publish your first one.',
                          style: TextStyle(
                            color: NexoraColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      for (final doc in visible) ...[
                        Builder(
                          builder: (_) {
                            final data = doc.data();
                            final category = (data['category'] ?? 'Other')
                                .toString();
                            final status = statusOf(doc);
                            return MyServiceCard(
                              title: (data['title'] ?? 'Untitled').toString(),
                              body: (data['description'] ?? '').toString(),
                              status: serviceStatusDisplay(status).$1,
                              statusTone: serviceStatusDisplay(status).$2,
                              icon: freelanceCategoryIcon(category),
                              color: freelanceCategoryColor(category),
                              date:
                                  'Updated ${freelanceTimeAgo(data['updatedAt'])}',
                              onTap: () => openLinkPage(
                                context,
                                FreelanceServiceDetailsPage(
                                  editId: doc.id,
                                  initial: data,
                                ),
                              ),
                              onDelete: () => _deleteService(doc.id),
                            );
                          },
                        ),
                        const SizedBox(height: NexoraSpace.md),
                      ],
                  ],
                );
              },
            ),
            const SizedBox(height: NexoraSpace.md),
            const ServiceStatusGuide(),
            const SizedBox(height: 18),
            RevampSurface(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8D5CFF).withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.lightbulb_outline_rounded,
                      color: Color(0xFFB88BFF),
                    ),
                  ),
                  const SizedBox(width: NexoraSpace.smd),
                  Expanded(
                    child: const Text(
                      'When approved, your services appear on your public profile under "Services I Offer".',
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
            ),
          ],
        ),
      ),
    );
  }
}

class CreateServiceCard extends StatelessWidget {
  const CreateServiceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openLinkPage(context, const FreelanceServiceDetailsPage()),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              NexoraColors.accent.withValues(alpha: .20),
              NexoraColors.surfaceStrong,
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: NexoraColors.accent.withValues(alpha: .34)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFB88BFF), Color(0xFF8D5CFF)],
                ),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: NexoraSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Create New Service',
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.xxs),
                  Text(
                    'Build a new service pack',
                    style: const TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: NexoraColors.muted),
          ],
        ),
      ),
    );
  }
}

class ServiceStatusTabs extends StatelessWidget {
  const ServiceStatusTabs({
    super.key,
    required this.tabs,
    required this.activeIndex,
    required this.onSelect,
  });

  final List<String> tabs;
  final int activeIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++) ...[
            if (i > 0) const SizedBox(width: NexoraSpace.xxl),
            NexoraPressable(
              onTap: () => onSelect(i),
              behavior: HitTestBehavior.opaque,
              child: Column(
                children: [
                  Text(
                    tabs[i],
                    style: TextStyle(
                      color: i == activeIndex
                          ? NexoraColors.text
                          : NexoraColors.muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.sm),
                  Container(
                    width: i == activeIndex ? 58 : 0,
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFFB88BFF),
                      borderRadius: BorderRadius.circular(NexoraRadius.pill),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class MyServiceCard extends StatelessWidget {
  const MyServiceCard({
    super.key,
    required this.title,
    required this.body,
    required this.status,
    required this.icon,
    required this.color,
    required this.date,
    this.statusTone,
    this.onTap,
    this.onDelete,
  });

  final String title;
  final String body;
  final String status;
  final IconData icon;
  final Color color;
  final String date;
  final Color? statusTone;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  Color get statusColor {
    if (statusTone != null) return statusTone!;
    if (status == 'Approved') return NexoraColors.teal;
    if (status == 'Under Review') return NexoraColors.gold;
    return const Color(0xFFB88BFF);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: RevampSurface(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(NexoraRadius.feature),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: NexoraSpace.lg),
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
                          style: TextStyle(
                            color: LinkTone.text(context),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: .16),
                          borderRadius: BorderRadius.circular(
                            NexoraRadius.pill,
                          ),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: NexoraSpace.xs),
                  Text(
                    body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: LinkTone.muted(context),
                      fontSize: 13,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.sm),
                  Text(
                    date,
                    style: TextStyle(
                      color: LinkTone.muted(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                color: NexoraColors.danger,
                iconSize: 20,
                tooltip: 'Delete',
              )
            else
              Icon(Icons.chevron_right_rounded, color: LinkTone.muted(context)),
          ],
        ),
      ),
    );
  }
}

class ServiceStatusGuide extends StatelessWidget {
  const ServiceStatusGuide({super.key});

  @override
  Widget build(BuildContext context) {
    return RevampSurface(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Service Status Guide',
            style: TextStyle(
              color: LinkTone.text(context),
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.lg),
          const ServiceGuideRow(
            color: Color(0xFFB88BFF),
            title: 'Draft',
            body: 'Only you can see this service.',
          ),
          const SizedBox(height: NexoraSpace.smd),
          const ServiceGuideRow(
            color: NexoraColors.gold,
            title: 'Under Review',
            body: 'Our team is reviewing your service.',
          ),
          const SizedBox(height: NexoraSpace.smd),
          const ServiceGuideRow(
            color: NexoraColors.teal,
            title: 'Approved',
            body: 'Visible on your profile and to others.',
          ),
        ],
      ),
    );
  }
}

class ServiceGuideRow extends StatelessWidget {
  const ServiceGuideRow({
    super.key,
    required this.color,
    required this.title,
    required this.body,
  });

  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: NexoraSpace.md),
        SizedBox(
          width: 96,
          child: Text(
            title,
            style: TextStyle(
              color: LinkTone.text(context),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            body,
            style: TextStyle(
              color: LinkTone.muted(context),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

void openLinkPage(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}

class LinkSubPage extends StatelessWidget {
  const LinkSubPage({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return NexoraSubPageShell(
      eyebrow: eyebrow,
      title: title,
      subtitle: subtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class QuickAccessItem {
  const QuickAccessItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.page,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Widget page;
}

class QuickAccessGrid extends StatelessWidget {
  const QuickAccessGrid({super.key, required this.items});

  final List<QuickAccessItem> items;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.65,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final itemColor = item.color;
        return NexoraPressable(
          onTap: () => openLinkPage(context, item.page),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: LinkTone.panel(context),
              borderRadius: BorderRadius.circular(NexoraRadius.floating),
              border: Border.all(color: LinkTone.line(context)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: itemColor.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(NexoraRadius.feature),
                    border: Border.all(color: itemColor.withValues(alpha: .35)),
                  ),
                  child: Icon(item.icon, color: itemColor, size: 20),
                ),
                const SizedBox(width: NexoraSpace.smd),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: LinkTone.text(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class MiniActionButton extends StatelessWidget {
  const MiniActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NexoraPressable(
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: LinkTone.panelStrong(context),
          borderRadius: BorderRadius.circular(NexoraRadius.control),
          border: Border.all(color: LinkTone.line(context)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: LinkTone.accent(context), size: 18),
            const SizedBox(width: NexoraSpace.xs),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: LinkTone.text(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HeaderBlock extends StatelessWidget {
  const HeaderBlock({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: TextStyle(
                  color: LinkTone.accentStrong(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: NexoraSpace.xs),
              Text(
                title,
                style: TextStyle(
                  color: LinkTone.text(context),
                  fontSize: 27,
                  height: 1.02,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: NexoraSpace.xs),
              Text(
                subtitle,
                style: TextStyle(
                  color: LinkTone.muted(context),
                  fontSize: 13,
                  height: 1.32,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
