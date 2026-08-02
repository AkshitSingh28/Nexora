part of 'main.dart';

Future<void> reportFreelanceJob(BuildContext context, String jobId) async {
  if (!await ensureVerifiedStudent(context)) return;
  if (!context.mounted) return;
  try {
    await reportsCollection.add({
      'uid': currentUid,
      'targetType': 'freelance_job',
      'targetId': jobId,
      'reason': 'Reported from Find Work',
      'status': 'pending_review',
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (context.mounted) {
      showActionMessage(context, 'Report submitted for review.');
    }
  } catch (error) {
    if (context.mounted) showSaveError(context, error);
  }
}

// Reached from the "Create Service" card. Lets the user choose between posting
// a gig to hire (poster dashboard) or creating a service pack to offer.
class FreelanceCreateChooserPage extends StatelessWidget {
  const FreelanceCreateChooserPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      eyebrow: 'FREELANCE',
      title: 'Create',
      subtitle:
          'Post a gig to hire students, or create a service to offer your own skills.',
      child: Column(
        children: [
          FreelanceEntryOption(
            icon: Icons.post_add_rounded,
            title: 'Post a Gig',
            body:
                'Share student-friendly work for others to apply to, and review applicants.',
            onTap: () => openLinkPage(context, const FreelancePosterModePage()),
          ),
          const SizedBox(height: NexoraSpace.md),
          FreelanceEntryOption(
            icon: Icons.business_center_rounded,
            title: 'Create a Service',
            body: 'Offer a service pack through your verified profile.',
            onTap: () =>
                openLinkPage(context, const FreelanceServiceDetailsPage()),
          ),
        ],
      ),
    );
  }
}

class PostFreelanceJobPage extends StatefulWidget {
  const PostFreelanceJobPage({super.key});

  @override
  State<PostFreelanceJobPage> createState() => _PostFreelanceJobPageState();
}

class _PostFreelanceJobPageState extends State<PostFreelanceJobPage> {
  final titleController = TextEditingController();
  final bodyController = TextEditingController();
  final budgetController = TextEditingController();
  final durationController = TextEditingController();
  final categoryController = TextEditingController();
  final skillsController = TextEditingController();
  final linkController = TextEditingController();
  bool publishing = false;

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    budgetController.dispose();
    durationController.dispose();
    categoryController.dispose();
    skillsController.dispose();
    linkController.dispose();
    super.dispose();
  }

  Future<void> publishJob() async {
    HapticFeedback.mediumImpact();
    if (titleController.text.trim().isEmpty) {
      showActionMessage(context, 'Add a gig title before posting.');
      return;
    }
    if (!await ensureVerifiedStudent(context)) return;
    final link = linkController.text.trim();
    final skills = skillsController.text
        .split(',')
        .map((value) => cleanText(value, maxLength: 40))
        .where((value) => value.isNotEmpty)
        .take(12)
        .toList();
    setState(() => publishing = true);
    try {
      await FirebaseFirestore.instance.collection('freelance_jobs').add({
        'title': cleanText(titleController.text, maxLength: 140),
        'client': cleanText(currentUserName, maxLength: 120),
        'body': cleanText(bodyController.text, maxLength: 500),
        'category': cleanText(
          categoryController.text.trim().isEmpty
              ? 'General'
              : categoryController.text,
          maxLength: 80,
        ),
        'mode': 'Remote',
        'budget': cleanText(
          budgetController.text.trim().isEmpty
              ? 'Not specified'
              : budgetController.text,
          maxLength: 80,
        ),
        'duration': cleanText(
          durationController.text.trim().isEmpty
              ? 'Flexible'
              : durationController.text,
          maxLength: 80,
        ),
        'deadline': 'Open',
        'skills': skills,
        'sourceType': 'platform',
        'source': 'user',
        'externalUrl': link.startsWith('https://') && link.length <= 500
            ? link
            : '',
        'status': 'active',
        'posterUid': currentUid,
        'posterName': cleanText(currentUserName, maxLength: 120),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      showActionMessage(context, 'Gig posted to Find Work.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      eyebrow: 'FREELANCE',
      title: 'Post a Gig',
      subtitle: 'Share student-friendly work for others to apply to.',
      child: Column(
        children: [
          PostFormInput(
            label: 'Gig title',
            hint: 'e.g. Flutter UI cleanup',
            controller: titleController,
            required: true,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Description',
            hint: 'What needs doing, scope and expectations',
            controller: bodyController,
            maxLines: 4,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Category',
            hint: 'Design, Flutter, Writing...',
            controller: categoryController,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Budget (optional)',
            hint: 'e.g. Rs 5,000 or Unpaid',
            controller: budgetController,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Duration (optional)',
            hint: 'e.g. 5 days',
            controller: durationController,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Skills (comma separated)',
            hint: 'Flutter, UI, Git',
            controller: skillsController,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Apply link (optional, https)',
            hint: 'https://...',
            controller: linkController,
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: publishing ? null : publishJob,
            icon: const Icon(Icons.publish_rounded),
            label: Text(publishing ? 'Posting...' : 'Post gig'),
            style: ElevatedButton.styleFrom(
              backgroundColor: NexoraColors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size.fromHeight(52),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FreelanceEntryHeader extends StatelessWidget {
  const FreelanceEntryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return NexoraCommandHeader(
      eyebrow: 'FREELANCE',
      title: 'Choose your\nfreelance path.',
      subtitle:
          'Find student-friendly work or package your skills into a clear service offer.',
      icon: Icons.payments_rounded,
      trailing: IconButton(
        onPressed: () =>
            showActionMessage(context, 'Freelance updates will appear here.'),
        icon: const Icon(Icons.notifications_none_rounded),
        style: IconButton.styleFrom(
          backgroundColor: NexoraColors.surface.withValues(alpha: .82),
          foregroundColor: NexoraColors.text,
          side: const BorderSide(color: NexoraColors.line),
          fixedSize: const Size(44, 44),
        ),
      ),
    );
  }
}

class FreelanceEntryOption extends StatelessWidget {
  const FreelanceEntryOption({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: RevampSurface(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF745CFF), Color(0xFF1769FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(NexoraRadius.feature),
                boxShadow: [
                  BoxShadow(
                    color: NexoraColors.accent.withValues(alpha: .18),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: NexoraSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.xxs),
                  Text(
                    body,
                    style: const TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 12,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: NexoraSpace.sm),
            const Icon(Icons.chevron_right_rounded, color: NexoraColors.text),
          ],
        ),
      ),
    );
  }
}

class FreelanceEntryNote extends StatelessWidget {
  const FreelanceEntryNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NexoraColors.accent.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(NexoraRadius.feature),
        border: Border.all(color: NexoraColors.accent.withValues(alpha: .12)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: NexoraColors.accent),
          SizedBox(width: NexoraSpace.smd),
          Expanded(
            child: Text(
              'Nexora helps students discover and connect for projects. '
              'Collaboration and any payment happen directly between you and the '
              'other person, off-platform — Nexora does not process payments or '
              'guarantee work.',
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
}

class FreelanceFlowFooter extends StatelessWidget {
  const FreelanceFlowFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final items = const [
      (Icons.search_rounded, 'Find Work'),
      (Icons.article_rounded, 'View Brief'),
      (Icons.send_rounded, 'Apply'),
      (Icons.business_center_rounded, 'My Work'),
    ];
    return RevampSurface(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Expanded(child: Container(height: 1, color: NexoraColors.line)),
            Column(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: NexoraColors.accent.withValues(alpha: .08),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: NexoraColors.accent.withValues(alpha: .18),
                    ),
                  ),
                  child: Icon(
                    items[i].$1,
                    color: NexoraColors.accent,
                    size: 20,
                  ),
                ),
                const SizedBox(height: NexoraSpace.xs),
                Text(
                  items[i].$2,
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class FreelanceWorkItem {
  const FreelanceWorkItem({
    required this.title,
    required this.client,
    required this.body,
    required this.budget,
    required this.duration,
    required this.deadline,
    required this.category,
    required this.mode,
    required this.icon,
    required this.color,
    required this.match,
    required this.skills,
    this.sourceType = 'platform',
    this.externalUrl,
    this.status = 'Applied',
    this.badge = 'Client verified',
    this.jobId,
    this.posterUid,
  });

  final String title;
  final String client;
  final String body;
  final String budget;
  final String duration;
  final String deadline;
  final String category;
  final String mode;
  final IconData icon;
  final Color color;
  final int match;
  final List<String> skills;
  final String sourceType;
  final String? externalUrl;
  final String status;
  final String badge;
  // Set only for Firestore-backed gigs (web-sourced or user-posted).
  final String? jobId;
  final String? posterUid;

  factory FreelanceWorkItem.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final skills = ((data['skills'] as List?) ?? const [])
        .map((value) => value.toString())
        .toList();
    final sourceType = (data['sourceType'] ?? 'web').toString();
    return FreelanceWorkItem(
      title: (data['title'] ?? 'Freelance gig').toString(),
      client: (data['client'] ?? data['clientName'] ?? 'External source')
          .toString(),
      body: (data['body'] ?? data['description'] ?? '').toString(),
      budget: (data['budget'] ?? 'Not specified').toString(),
      duration: (data['duration'] ?? 'Flexible').toString(),
      deadline: (data['deadline'] ?? 'Open').toString(),
      category: (data['category'] ?? 'General').toString(),
      mode: (data['mode'] ?? 'Remote').toString(),
      icon: Icons.work_outline_rounded,
      color: NexoraColors.accentStrong,
      match: data['match'] is num ? (data['match'] as num).toInt() : 0,
      skills: skills,
      sourceType: sourceType,
      externalUrl: (data['externalUrl'] ?? data['url'])?.toString(),
      status: (data['status'] ?? 'Open').toString(),
      // A user-posted gig always comes from a verified poster (rules enforce
      // verified() to create), so the badge reflects real verification.
      badge: sourceType == 'platform' ? 'Verified Poster' : 'External Listing',
      jobId: doc.id,
      posterUid: data['posterUid']?.toString(),
    );
  }

  bool get isPlatform => sourceType == 'platform';
  bool get isExternal => sourceType == 'web';
  String get sourceLabel => isPlatform ? 'Nexora Verified' : 'External';
  String get actionLabel => isPlatform ? 'Apply' : 'Open Source';

  // Phase 4 skill match: percentage overlap between the gig's skills and the
  // viewer's profile skills. Falls back to any stored match when either side
  // has no skills listed.
  int matchFor(List<String> userSkills) {
    if (skills.isEmpty || userSkills.isEmpty) return match;
    final lowerUser = userSkills.map((value) => value.toLowerCase()).toSet();
    final overlap = skills
        .where((s) => lowerUser.contains(s.toLowerCase()))
        .length;
    if (overlap == 0) return match;
    return (40 + (overlap / skills.length) * 59).round().clamp(0, 99);
  }

  FreelanceWorkItem copyWith({int? match}) {
    return FreelanceWorkItem(
      title: title,
      client: client,
      body: body,
      budget: budget,
      duration: duration,
      deadline: deadline,
      category: category,
      mode: mode,
      icon: icon,
      color: color,
      match: match ?? this.match,
      skills: skills,
      sourceType: sourceType,
      externalUrl: externalUrl,
      status: status,
      badge: badge,
      jobId: jobId,
      posterUid: posterUid,
    );
  }
}

const freelanceWorkItems = [
  FreelanceWorkItem(
    title: 'Landing Page Redesign',
    client: 'TeamLogic Studio',
    body: 'Redesign a student-facing landing page with strong mobile polish.',
    budget: 'Rs 3,500',
    duration: '5 days',
    deadline: '24 June',
    category: 'Design',
    mode: 'Remote',
    icon: Icons.draw_rounded,
    color: NexoraColors.accentStrong,
    match: 95,
    skills: ['UI/UX', 'Flutter', 'Responsive'],
    status: 'Shortlisted',
    badge: 'Verified Poster',
  ),
  FreelanceWorkItem(
    title: 'Student Design Task',
    client: 'External board',
    body: 'Create simple social graphics for a campus community campaign.',
    budget: 'Rs 2,000',
    duration: '3 days',
    deadline: '21 June',
    category: 'Design',
    mode: 'Remote',
    icon: Icons.open_in_new_rounded,
    color: NexoraColors.warning,
    match: 82,
    skills: ['Canva', 'Branding'],
    sourceType: 'web',
    externalUrl: 'https://www.internshala.com/freelance-jobs',
    status: 'Saved',
    badge: 'External Listing',
  ),
  FreelanceWorkItem(
    title: 'Flutter UI Polish',
    client: 'BlueOrbit Studio',
    body:
        'Clean, refactor and make existing screens responsive across devices.',
    budget: 'Rs 15,000',
    duration: '4 days',
    deadline: '26 June',
    category: 'Flutter',
    mode: 'Remote',
    icon: Icons.flutter_dash_rounded,
    color: Color(0xFF46B5FF),
    match: 90,
    skills: ['Flutter', 'UI cleanup', 'Git'],
    status: 'Applied',
    badge: 'Verified Poster',
  ),
  FreelanceWorkItem(
    title: 'Pitch Deck Redesign',
    client: 'SeedRoom Labs',
    body:
        'Redesign a 12-slide pitch deck to make it modern and investor-ready.',
    budget: 'Rs 8,000',
    duration: '3 days',
    deadline: '28 June',
    category: 'Design',
    mode: 'Remote',
    icon: Icons.slideshow_rounded,
    color: Color(0xFFE4572E),
    match: 88,
    skills: ['Pitch deck', 'Visual design'],
    status: 'Ongoing',
    badge: 'Verified Poster',
  ),
];

class FreelanceSubPage extends StatelessWidget {
  const FreelanceSubPage({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    required this.child,
    this.trailing,
    this.onRefresh,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return NexoraSubPageShell(
      eyebrow: eyebrow,
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      onRefresh: onRefresh,
      child: child,
    );
  }
}

class FreelanceFindWorkPage extends StatefulWidget {
  const FreelanceFindWorkPage({super.key});

  @override
  State<FreelanceFindWorkPage> createState() => _FreelanceFindWorkPageState();
}

class _FreelanceFindWorkPageState extends State<FreelanceFindWorkPage> {
  final searchController = TextEditingController();
  String activeFilter = 'All';
  String? categoryFilter;
  bool remoteOnly = false;
  List<String> userSkills = const [];

  bool get hasExtraFilters => categoryFilter != null || remoteOnly;

  @override
  void initState() {
    super.initState();
    // Load the viewer's profile skills once so each gig can show a real
    // skill-match score instead of a hardcoded number.
    currentUserDoc().get().then((snapshot) {
      if (!mounted) return;
      final skills = ((snapshot.data()?['skills'] as List?) ?? const [])
          .map((value) => value.toString())
          .toList();
      setState(() => userSkills = skills);
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  bool _matchesFilters(FreelanceWorkItem item, String query) {
    final sourceMatches = switch (activeFilter) {
      'Vetted' => item.isPlatform,
      'External' => item.isExternal,
      'Design' => item.category == 'Design',
      'Flutter' =>
        item.category == 'Flutter' || item.skills.contains('Flutter'),
      _ => true,
    };
    if (!sourceMatches) return false;
    if (categoryFilter != null && item.category != categoryFilter) return false;
    if (remoteOnly && !item.mode.toLowerCase().contains('remote')) return false;
    if (query.isEmpty) return true;
    return '${item.title} ${item.client} ${item.category} ${item.body} ${item.skills.join(' ')}'
        .toLowerCase()
        .contains(query);
  }

  Future<void> _openFilters() async {
    var tempCategory = categoryFilter;
    var tempRemote = remoteOnly;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: NexoraColors.background,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheet) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Filter work',
                      style: TextStyle(
                        color: NexoraColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.md),
                    const Text(
                      'Category',
                      style: TextStyle(
                        color: NexoraColors.text,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.xs),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FreelanceFilterChip(
                          label: 'Any',
                          active: tempCategory == null,
                          onTap: () => setSheet(() => tempCategory = null),
                        ),
                        for (final category in kFreelanceCategories)
                          FreelanceFilterChip(
                            label: category,
                            active: tempCategory == category,
                            onTap: () =>
                                setSheet(() => tempCategory = category),
                          ),
                      ],
                    ),
                    const SizedBox(height: NexoraSpace.lg),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Remote only',
                        style: TextStyle(
                          color: NexoraColors.text,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      activeThumbColor: NexoraColors.accent,
                      value: tempRemote,
                      onChanged: (value) => setSheet(() => tempRemote = value),
                    ),
                    const SizedBox(height: NexoraSpace.xs),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setSheet(() {
                                tempCategory = null;
                                tempRemote = false;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: NexoraColors.muted,
                              side: const BorderSide(color: NexoraColors.line),
                              minimumSize: const Size.fromHeight(48),
                            ),
                            child: const Text('Reset'),
                          ),
                        ),
                        const SizedBox(width: NexoraSpace.sm),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: NexoraColors.accent,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              minimumSize: const Size.fromHeight(48),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: const Text('Apply'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    setState(() {
      categoryFilter = tempCategory;
      remoteOnly = tempRemote;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      title: 'Find Work',
      onRefresh: nexoraPullRefresh,
      subtitle:
          'Vetted gigs apply inside Nexora. External gigs open at their source.',
      trailing: IconButton(
        onPressed: () => openLinkPage(context, const FreelanceMyWorkPage()),
        icon: const Icon(Icons.business_center_outlined),
        color: NexoraColors.accent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DiscoverSearchConsole(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            onClear: searchController.text.trim().isEmpty
                ? null
                : () {
                    searchController.clear();
                    setState(() {});
                  },
            onFilterTap: _openFilters,
          ),
          const SizedBox(height: NexoraSpace.smd),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final filter in const [
                  'All',
                  'Vetted',
                  'External',
                  'Design',
                  'Flutter',
                ]) ...[
                  FreelanceFilterChip(
                    label: filter,
                    active: activeFilter == filter,
                    onTap: () => setState(() => activeFilter = filter),
                  ),
                  const SizedBox(width: NexoraSpace.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: NexoraSpace.lg),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            // Live web-sourced/admin-posted gigs from freelance_jobs, merged
            // with the built-in seed listings. When the collection is empty the
            // page falls back to the seed, so Find Work is never blank.
            stream: sharedAppStream(
              'freelance_jobs_active',
              () => FirebaseFirestore.instance
                  .collection('freelance_jobs')
                  .where('status', isEqualTo: 'active')
                  .limit(100)
                  .snapshots(),
            ),
            builder: (context, snapshot) {
              final remote = [
                for (final doc in snapshot.data?.docs ?? const [])
                  FreelanceWorkItem.fromFirestore(doc),
              ];
              final query = searchController.text.trim().toLowerCase();
              // Live feed is the source of truth. The built-in seed listings
              // only appear as a fallback when the collection is empty, so a
              // real marketplace never shows demo gigs alongside real ones.
              final source = remote.isNotEmpty
                  ? remote
                  : [...remote, ...freelanceWorkItems];
              final items = source
                  .where((item) => _matchesFilters(item, query))
                  .map(
                    (item) => item.copyWith(match: item.matchFor(userSkills)),
                  )
                  .toList();
              if (items.isEmpty) {
                return const RevampSurface(
                  child: Text(
                    'No matching work yet. Try another skill, role, or keyword.',
                    style: TextStyle(
                      color: NexoraColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final item in items) ...[
                    FreelanceWorkCard(
                      item: item,
                      onTap: () => openLinkPage(
                        context,
                        FreelanceWorkBriefPage(item: item),
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.smd),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class FreelanceFilterChip extends StatelessWidget {
  const FreelanceFilterChip({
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NexoraRadius.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: active ? NexoraColors.accent : NexoraColors.surface,
            borderRadius: BorderRadius.circular(NexoraRadius.pill),
            border: Border.all(
              color: active ? NexoraColors.accent : NexoraColors.line,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : NexoraColors.text,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class FreelanceWorkCard extends StatelessWidget {
  const FreelanceWorkCard({super.key, required this.item, required this.onTap});

  final FreelanceWorkItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: RevampSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FreelanceWorkIcon(item: item),
                  const SizedBox(width: NexoraSpace.smd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: NexoraColors.text,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            FreelanceMatchBadge(match: item.match),
                          ],
                        ),
                        const SizedBox(height: NexoraSpace.xxs),
                        FreelanceVerifiedPill(
                          label: item.sourceLabel,
                          external: item.isExternal,
                        ),
                        const SizedBox(height: NexoraSpace.xs),
                        Text(
                          item.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: NexoraColors.muted,
                            fontSize: 12,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: NexoraSpace.md),
              Row(
                children: [
                  Expanded(
                    child: FreelanceMiniFact(
                      icon: Icons.payments_outlined,
                      title: item.budget,
                      label: 'Budget',
                    ),
                  ),
                  Expanded(
                    child: FreelanceMiniFact(
                      icon: Icons.schedule_rounded,
                      title: item.duration,
                      label: 'Duration',
                    ),
                  ),
                  Expanded(
                    child: FreelanceMiniFact(
                      icon: Icons.work_outline_rounded,
                      title: item.category,
                      label: 'Category',
                    ),
                  ),
                  Expanded(
                    child: FreelanceMiniFact(
                      icon: Icons.computer_rounded,
                      title: item.mode,
                      label: 'Mode',
                    ),
                  ),
                ],
              ),
              const Divider(height: 22, color: NexoraColors.line),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.isPlatform
                          ? 'Status tracking enabled'
                          : 'External listing - apply at source',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    item.actionLabel,
                    style: const TextStyle(
                      color: NexoraColors.accent,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: NexoraSpace.xs),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: NexoraColors.accent,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FreelanceWorkBriefPage extends StatelessWidget {
  const FreelanceWorkBriefPage({super.key, required this.item});

  final FreelanceWorkItem item;

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      title: 'Work Brief',
      child: Column(
        children: [
          RevampSurface(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    FreelanceWorkIcon(item: item),
                    const SizedBox(width: NexoraSpace.smd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FreelanceVerifiedPill(
                            label: item.sourceLabel,
                            external: item.isExternal,
                          ),
                          const SizedBox(height: NexoraSpace.xxs),
                          FreelanceVerifiedPill(label: item.badge),
                          const SizedBox(height: NexoraSpace.xxs),
                          Text(
                            item.title,
                            style: const TextStyle(
                              color: NexoraColors.text,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Posted by ${item.client}',
                            style: const TextStyle(
                              color: NexoraColors.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FreelanceMatchRingLight(match: item.match),
                  ],
                ),
                const SizedBox(height: NexoraSpace.lg),
                Row(
                  children: [
                    Expanded(
                      child: FreelanceMiniFact(
                        icon: Icons.payments_outlined,
                        title: item.budget,
                        label: 'Budget',
                      ),
                    ),
                    Expanded(
                      child: FreelanceMiniFact(
                        icon: Icons.schedule_rounded,
                        title: item.duration,
                        label: 'Duration',
                      ),
                    ),
                    Expanded(
                      child: FreelanceMiniFact(
                        icon: Icons.calendar_month_rounded,
                        title: item.deadline,
                        label: 'Deadline',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
          FreelanceBriefSection(
            icon: Icons.article_outlined,
            title: 'Work summary',
            body:
                'Make existing app screens responsive, refine layouts, and clean up the codebase for better maintainability.',
          ),
          const SizedBox(height: NexoraSpace.smd),
          FreelanceBriefSection(
            icon: Icons.business_center_outlined,
            title: 'Skills required',
            chips: item.skills,
          ),
          const SizedBox(height: NexoraSpace.smd),
          FreelanceBriefSection(
            icon: Icons.fact_check_outlined,
            title: 'Deliverables',
            bullets: const [
              'Updated responsive screens',
              'Tested and bug-free build',
              'Final GitHub repository with clean code',
            ],
          ),
          const SizedBox(height: NexoraSpace.smd),
          FreelanceBriefSection(
            icon: Icons.flag_outlined,
            title: 'Milestones',
            bullets: const [
              'Audit current UI',
              'Fix layouts',
              'Final polish and handoff',
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: RevampSmallButton(
                  label: 'Save Work',
                  icon: Icons.bookmark_border_rounded,
                  onTap: () => saveGig(context, item),
                ),
              ),
              const SizedBox(width: NexoraSpace.sm),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (item.isExternal) {
                      final uri = Uri.tryParse(item.externalUrl ?? '');
                      if (uri == null) {
                        showActionMessage(context, 'Source link unavailable.');
                        return;
                      }
                      final opened = await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                      if (!opened && context.mounted) {
                        showActionMessage(context, 'Could not open source.');
                      }
                      return;
                    }
                    if (context.mounted) {
                      openLinkPage(context, FreelanceApplyPage(item: item));
                    }
                  },
                  icon: Icon(
                    item.isExternal
                        ? Icons.open_in_new_rounded
                        : Icons.send_rounded,
                  ),
                  label: Text(item.isExternal ? 'Open Source' : 'Apply in app'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: NexoraColors.accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size.fromHeight(46),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(NexoraRadius.control),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (item.jobId != null && item.posterUid == currentUid) ...[
            const SizedBox(height: NexoraSpace.smd),
            RevampSmallButton(
              label: 'View applicants',
              icon: Icons.groups_outlined,
              onTap: () => openLinkPage(
                context,
                FreelanceApplicantsPage(jobId: item.jobId!),
              ),
            ),
          ],
          if (item.jobId != null && item.posterUid != currentUid) ...[
            const SizedBox(height: NexoraSpace.sm),
            Center(
              child: TextButton.icon(
                onPressed: () => reportFreelanceJob(context, item.jobId!),
                icon: const Icon(Icons.flag_outlined, size: 16),
                label: const Text('Report gig'),
                style: TextButton.styleFrom(
                  foregroundColor: NexoraColors.muted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class FreelanceApplicantsPage extends StatelessWidget {
  const FreelanceApplicantsPage({super.key, required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      eyebrow: 'FREELANCE',
      title: 'Applicants',
      subtitle: 'Students who applied to your gig.',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: sharedAppStream(
          'freelance_job_applications/$jobId',
          () => FirebaseFirestore.instance
              .collection('freelance_jobs')
              .doc(jobId)
              .collection('applications')
              .snapshots(),
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingList(count: 3);
          }
          final docs = [...?snapshot.data?.docs];
          docs.sort((a, b) {
            final at = a.data()['createdAt'];
            final bt = b.data()['createdAt'];
            if (at is Timestamp && bt is Timestamp) return bt.compareTo(at);
            return 0;
          });
          if (docs.isEmpty) {
            return const RevampSurface(
              child: Text(
                'No applicants yet. Share your gig to get proposals.',
                style: TextStyle(
                  color: NexoraColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }
          return Column(
            children: [
              for (final doc in docs) ...[
                FreelancePosterApplicantCard(jobId: jobId, data: doc.data()),
                const SizedBox(height: NexoraSpace.smd),
              ],
            ],
          );
        },
      ),
    );
  }
}

class FreelancePosterApplicantCard extends StatelessWidget {
  const FreelancePosterApplicantCard({
    super.key,
    required this.jobId,
    required this.data,
  });

  final String jobId;
  final Map<String, dynamic> data;

  Future<void> _setStatus(BuildContext context, String status) async {
    final applicantUid = (data['applicantUid'] ?? '').toString();
    if (applicantUid.isEmpty) return;
    try {
      await FirebaseFirestore.instance
          .collection('freelance_jobs')
          .doc(jobId)
          .collection('applications')
          .doc(applicantUid)
          .update({'status': status});
      if (context.mounted) showActionMessage(context, 'Marked $status.');
    } catch (error) {
      if (context.mounted) showSaveError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = (data['applicantName'] ?? 'Student').toString();
    final proposal = (data['proposalText'] ?? '').toString();
    final portfolio = (data['portfolioUrl'] ?? '').toString();
    final applicantUid = (data['applicantUid'] ?? '').toString();
    final status = (data['status'] ?? 'Applied').toString();
    return RevampSurface(
      padding: const EdgeInsets.all(14),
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
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor(status).withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(NexoraRadius.pill),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor(status),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (proposal.trim().isNotEmpty) ...[
            const SizedBox(height: NexoraSpace.xs),
            Text(
              proposal,
              style: const TextStyle(
                color: NexoraColors.muted,
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (portfolio.startsWith('https://')) ...[
            const SizedBox(height: NexoraSpace.smd),
            NexoraPressable(
              onTap: () => openExternalUri(context, Uri.parse(portfolio)),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.link_rounded,
                    size: 16,
                    color: NexoraColors.accent,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'View portfolio',
                    style: TextStyle(
                      color: NexoraColors.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: NexoraSpace.smd),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: applicantUid.isEmpty
                    ? null
                    : () => openLinkPage(
                        context,
                        FreelancerPublicProfilePage(
                          uid: applicantUid,
                          fallbackName: name,
                        ),
                      ),
                icon: const Icon(Icons.person_outline_rounded, size: 16),
                label: const Text('Profile'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: NexoraColors.accent,
                  side: const BorderSide(color: NexoraColors.line),
                ),
              ),
              OutlinedButton.icon(
                onPressed: applicantUid.isEmpty
                    ? null
                    : () => openThreadWith(
                        context,
                        otherUid: applicantUid,
                        otherName: name,
                        subject: (data['jobTitle'] ?? '').toString(),
                        contextType: 'gig',
                        contextId: jobId,
                      ),
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
                label: const Text('Message'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: NexoraColors.accent,
                  side: const BorderSide(color: NexoraColors.line),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  final picked = await showFreelancePicker(
                    context,
                    title: 'Set applicant status',
                    options: kApplicationStatuses,
                    selected: status,
                  );
                  if (picked != null && context.mounted) {
                    await _setStatus(context, picked);
                  }
                },
                icon: const Icon(Icons.tune_rounded, size: 16),
                label: const Text('Status'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NexoraColors.accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
              ),
              if (status == 'Completed')
                OutlinedButton.icon(
                  onPressed: applicantUid.isEmpty
                      ? null
                      : () => openLinkPage(
                          context,
                          LeaveReviewPage(
                            subjectUid: applicantUid,
                            subjectName: name,
                            contextType: 'gig',
                            contextId: jobId,
                          ),
                        ),
                  icon: const Icon(Icons.star_outline_rounded, size: 16),
                  label: const Text('Review'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: NexoraColors.warning,
                    side: const BorderSide(color: NexoraColors.line),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class FreelanceApplyPage extends StatefulWidget {
  const FreelanceApplyPage({super.key, required this.item});

  final FreelanceWorkItem item;

  @override
  State<FreelanceApplyPage> createState() => _FreelanceApplyPageState();
}

class _FreelanceApplyPageState extends State<FreelanceApplyPage> {
  final pitchController = TextEditingController();
  final portfolioController = TextEditingController();
  final resumeController = TextEditingController();

  String availability = 'Available for new work';
  String completion = 'Within 5 days';
  bool submitting = false;

  @override
  void dispose() {
    pitchController.dispose();
    portfolioController.dispose();
    resumeController.dispose();
    super.dispose();
  }

  Future<void> submitApplication() async {
    HapticFeedback.mediumImpact();
    if (pitchController.text.trim().isEmpty) {
      showActionMessage(context, 'Add a short pitch before submitting.');
      return;
    }
    if (!await ensureVerifiedStudent(context)) return;
    final item = widget.item;
    final portfolio = portfolioController.text.trim();
    final portfolioUrl =
        portfolio.startsWith('https://') && portfolio.length <= 500
        ? portfolio
        : '';
    setState(() => submitting = true);
    try {
      // Mirror a safe public profile so the poster can vet this applicant.
      await upsertPublicProfile();
      await currentUserDoc().collection('freelance_applications').add({
        'jobId':
            item.jobId ??
            item.title
                .toLowerCase()
                .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
                .replaceAll(RegExp(r'^-|-$'), ''),
        'jobTitle': cleanText(item.title, maxLength: 160),
        'clientName': cleanText(item.client, maxLength: 120),
        'proposalText': cleanText(pitchController.text, maxLength: 1000),
        'portfolioUrl': portfolioUrl,
        'experienceDesc': cleanText(resumeController.text, maxLength: 1000),
        'availability': cleanText(availability, maxLength: 80),
        'duration': cleanText(item.duration, maxLength: 80),
        'status': 'Applied',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // For user-posted gigs, also write a poster-readable copy so the gig
      // owner can see applicants (and gets notified by a Cloud Function).
      if (item.jobId != null && item.posterUid != null) {
        await FirebaseFirestore.instance
            .collection('freelance_jobs')
            .doc(item.jobId)
            .collection('applications')
            .doc(currentUid)
            .set({
              'applicantUid': currentUid,
              'applicantName': cleanText(currentUserName, maxLength: 120),
              'jobId': item.jobId,
              'jobTitle': cleanText(item.title, maxLength: 160),
              'proposalText': cleanText(pitchController.text, maxLength: 1000),
              'portfolioUrl': portfolioUrl,
              'status': 'Applied',
              'createdAt': FieldValue.serverTimestamp(),
            });
      }
      if (!mounted) return;
      showActionMessage(context, 'Application submitted.');
      openLinkPage(context, const FreelanceMyWorkPage());
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return FreelanceSubPage(
      eyebrow: 'FREELANCE',
      title: 'Apply',
      child: Column(
        children: [
          RevampSurface(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                FreelanceWorkIcon(item: item),
                const SizedBox(width: NexoraSpace.smd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FreelanceVerifiedPill(label: item.badge),
                      const SizedBox(height: NexoraSpace.xxs),
                      Text(
                        item.title,
                        style: const TextStyle(
                          color: NexoraColors.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        item.client,
                        style: const TextStyle(
                          color: NexoraColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      item.budget,
                      style: const TextStyle(
                        color: NexoraColors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.xxs),
                    Text(
                      item.duration,
                      style: const TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
          RevampSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Profile being used',
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: NexoraSpace.sm),
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FreelanceReadyPill(label: 'Profile Ready'),
                    FreelanceReadyPill(label: 'Projects Synced'),
                    FreelanceReadyPill(label: 'Resume Added'),
                  ],
                ),
                const SizedBox(height: NexoraSpace.lg),
                FreelanceApplyField(
                  label: 'Short pitch',
                  controller: pitchController,
                  maxLines: 4,
                ),
                const SizedBox(height: NexoraSpace.smd),
                FreelanceApplyField(
                  label: 'Portfolio link',
                  controller: portfolioController,
                ),
                const SizedBox(height: NexoraSpace.smd),
                FreelanceApplyField(
                  label: 'Resume link',
                  controller: resumeController,
                ),
                const SizedBox(height: NexoraSpace.smd),
                _ServiceSelectBox(
                  label: 'Availability',
                  value: availability,
                  icon: Icons.expand_more_rounded,
                  onTap: () async {
                    final picked = await showFreelancePicker(
                      context,
                      title: 'Availability',
                      options: kFreelanceAvailability,
                      selected: availability,
                    );
                    if (picked != null) setState(() => availability = picked);
                  },
                ),
                const SizedBox(height: NexoraSpace.smd),
                _ServiceSelectBox(
                  label: 'Expected completion time',
                  value: completion,
                  icon: Icons.expand_more_rounded,
                  onTap: () async {
                    final picked = await showFreelancePicker(
                      context,
                      title: 'Expected completion time',
                      options: kFreelanceCompletion,
                      selected: completion,
                    );
                    if (picked != null) setState(() => completion = picked);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: NexoraColors.accent.withValues(alpha: .07),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_user_outlined, color: NexoraColors.accent),
                SizedBox(width: NexoraSpace.sm),
                Expanded(
                  child: Text(
                    'Your Nexora profile, projects, and proof will be attached automatically.',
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
          const SizedBox(height: NexoraSpace.md),
          ElevatedButton.icon(
            onPressed: submitting ? null : submitApplication,
            icon: const Icon(Icons.send_rounded),
            label: Text(submitting ? 'Submitting...' : 'Submit Application'),
            style: ElevatedButton.styleFrom(
              backgroundColor: NexoraColors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size.fromHeight(52),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FreelanceMyWorkPage extends StatefulWidget {
  const FreelanceMyWorkPage({super.key});

  @override
  State<FreelanceMyWorkPage> createState() => _FreelanceMyWorkPageState();
}

class _FreelanceMyWorkPageState extends State<FreelanceMyWorkPage> {
  String activeStatus = 'All';

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      title: 'My Work',
      subtitle: 'Track the freelance work you have applied to.',
      trailing: IconButton(
        onPressed: () => openLinkPage(context, const FreelanceFindWorkPage()),
        icon: const Icon(Icons.add_rounded),
        color: NexoraColors.text,
      ),
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: watchFreelanceApplications(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingList(count: 3);
          }
          final docs = [...?snapshot.data?.docs];
          docs.sort((a, b) {
            final at = a.data()['createdAt'];
            final bt = b.data()['createdAt'];
            if (at is Timestamp && bt is Timestamp) return bt.compareTo(at);
            return 0;
          });
          String statusOf(QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              (d.data()['status'] ?? 'Applied').toString();
          final applied = docs.where((d) => statusOf(d) == 'Applied').length;
          final ongoing = docs.where((d) => statusOf(d) == 'Ongoing').length;
          final completed = docs
              .where((d) => statusOf(d) == 'Completed')
              .length;
          final stats = [
            (Icons.send_rounded, '$applied', 'Applied'),
            (Icons.sync_rounded, '$ongoing', 'Ongoing'),
            (Icons.check_circle_outline_rounded, '$completed', 'Done'),
            (Icons.work_outline_rounded, '${docs.length}', 'Total'),
          ];
          final visibleDocs = activeStatus == 'All'
              ? docs
              : docs.where((d) => statusOf(d) == activeStatus).toList();
          return Column(
            children: [
              Row(
                children: [
                  for (var i = 0; i < stats.length; i++) ...[
                    if (i > 0) const SizedBox(width: NexoraSpace.xs),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: NexoraColors.surfaceStrong,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: NexoraColors.line),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              stats[i].$1,
                              color: NexoraColors.accent,
                              size: 18,
                            ),
                            const SizedBox(height: NexoraSpace.xs),
                            Text(
                              stats[i].$2,
                              style: const TextStyle(
                                color: NexoraColors.text,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              stats[i].$3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: NexoraColors.muted,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: NexoraSpace.lg),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final status in const [
                      'All',
                      'Applied',
                      'Shortlisted',
                      'Ongoing',
                      'Completed',
                    ]) ...[
                      FreelanceFilterChip(
                        label: status,
                        active: activeStatus == status,
                        onTap: () => setState(() => activeStatus = status),
                      ),
                      const SizedBox(width: NexoraSpace.xs),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: NexoraSpace.lg),
              for (final doc in visibleDocs) ...[
                FreelanceApplicationCard(doc: doc),
                const SizedBox(height: NexoraSpace.smd),
              ],
              if (visibleDocs.isEmpty)
                const RevampSurface(
                  child: Text(
                    'No applications in this stage yet. Apply to work from Find Work.',
                    style: TextStyle(
                      color: NexoraColors.muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(height: NexoraSpace.smd),
              const FreelanceProofPromptCard(),
            ],
          );
        },
      ),
    );
  }
}

class FreelanceApplicationCard extends StatelessWidget {
  const FreelanceApplicationCard({super.key, required this.doc});

  final QueryDocumentSnapshot<Map<String, dynamic>> doc;

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final title = (data['jobTitle'] ?? 'Freelance work').toString();
    final client = (data['clientName'] ?? 'Client').toString();
    final status = (data['status'] ?? 'Applied').toString();
    final proposal = (data['proposalText'] ?? '').toString();
    return RevampSurface(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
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
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.xxs),
                    Text(
                      client,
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
              FreelanceVerifiedPill(label: status),
            ],
          ),
          if (proposal.trim().isNotEmpty) ...[
            const SizedBox(height: NexoraSpace.sm),
            Text(
              proposal,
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
          const SizedBox(height: NexoraSpace.smd),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              NexoraPressable(
                onTap: () =>
                    openLinkPage(context, ApplicationDetailPage(data: data)),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timeline_rounded,
                      size: 16,
                      color: NexoraColors.accent,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'View details',
                      style: TextStyle(
                        color: NexoraColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              NexoraPressable(
                onTap: () => doc.reference.delete(),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: Color(0xFFD94B4B),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Withdraw',
                      style: TextStyle(
                        color: Color(0xFFD94B4B),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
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
  }
}

class FreelanceMyWorkCard extends StatelessWidget {
  const FreelanceMyWorkCard({
    super.key,
    required this.item,
    required this.status,
    required this.action,
  });

  final FreelanceWorkItem item;
  final String status;
  final String action;

  @override
  Widget build(BuildContext context) {
    return RevampSurface(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FreelanceWorkIcon(item: item),
              const SizedBox(width: NexoraSpace.smd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FreelanceVerifiedPill(
                      label: item.sourceLabel,
                      external: item.isExternal,
                    ),
                    const SizedBox(height: NexoraSpace.xxs),
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: NexoraColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      item.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 12,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              FreelanceFilterChip(label: status, active: true),
            ],
          ),
          const SizedBox(height: NexoraSpace.md),
          Row(
            children: [
              Expanded(
                child: FreelanceMiniFact(
                  icon: Icons.payments_outlined,
                  title: item.budget,
                  label: 'Budget',
                ),
              ),
              Expanded(
                child: FreelanceMiniFact(
                  icon: Icons.schedule_rounded,
                  title: item.duration,
                  label: 'Duration',
                ),
              ),
              Expanded(
                child: FreelanceMiniFact(
                  icon: Icons.work_outline_rounded,
                  title: item.category,
                  label: 'Category',
                ),
              ),
              Expanded(
                child: FreelanceMiniFact(
                  icon: Icons.calendar_month_rounded,
                  title: item.deadline,
                  label: 'Deadline',
                ),
              ),
            ],
          ),
          const Divider(height: 22, color: NexoraColors.line),
          Row(
            children: [
              Expanded(
                child: Text(
                  action,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: NexoraColors.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: NexoraColors.accent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FreelanceProofPromptCard extends StatelessWidget {
  const FreelanceProofPromptCard({super.key});

  @override
  Widget build(BuildContext context) {
    return RevampSurface(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: NexoraColors.accentStrong.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(NexoraRadius.feature),
              border: Border.all(
                color: NexoraColors.accentStrong.withValues(alpha: .28),
              ),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              color: NexoraColors.accentStrong,
            ),
          ),
          const SizedBox(width: NexoraSpace.smd),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Completed work becomes Proof Tags',
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: NexoraSpace.xxs),
                Text(
                  'Verified posters can add short proof signals after a gig is done.',
                  style: TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 12,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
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

class FreelancePosterModePage extends StatelessWidget {
  const FreelancePosterModePage({super.key});

  @override
  Widget build(BuildContext context) {
    final verified = currentUserVerified;
    return FreelanceSubPage(
      eyebrow: 'POSTER MODE',
      title: 'Your posted gigs',
      subtitle:
          'Post student-friendly gigs and review everyone who applies, in one place.',
      child: Column(
        children: [
          RevampSurface(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: NexoraColors.success.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: NexoraColors.success.withValues(alpha: .25),
                    ),
                  ),
                  child: const Icon(
                    Icons.verified_user_rounded,
                    color: NexoraColors.success,
                  ),
                ),
                const SizedBox(width: NexoraSpace.smd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FreelanceVerifiedPill(
                        label: verified
                            ? 'Verified poster'
                            : 'Verify your email',
                      ),
                      const SizedBox(height: NexoraSpace.xs),
                      const Text(
                        'Post real student-friendly gigs',
                        style: TextStyle(
                          color: NexoraColors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: NexoraSpace.xxs),
                      Text(
                        verified
                            ? 'Your verified badge shows on every gig you post.'
                            : 'Verify your email to post gigs and review applicants.',
                        style: const TextStyle(
                          color: NexoraColors.muted,
                          fontSize: 12,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: NexoraSpace.md),
          ElevatedButton.icon(
            onPressed: () async {
              if (!await ensureVerifiedStudent(context)) return;
              if (context.mounted) {
                openLinkPage(context, const PostFreelanceJobPage());
              }
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Post a gig'),
            style: ElevatedButton.styleFrom(
              backgroundColor: NexoraColors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size.fromHeight(52),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Gigs you posted',
              style: TextStyle(
                color: NexoraColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: NexoraSpace.sm),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: sharedAppStream(
              'freelance_jobs_posted/$currentUid',
              () => FirebaseFirestore.instance
                  .collection('freelance_jobs')
                  .where('posterUid', isEqualTo: currentUid)
                  .snapshots(),
            ),
            builder: (context, snapshot) {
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
                return const RevampSurface(
                  child: Text(
                    'You have not posted any gigs yet. Tap "Post a gig" to share work for students to apply to.',
                    style: TextStyle(
                      color: NexoraColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }
              return Column(
                children: [
                  for (final doc in docs) ...[
                    FreelancePostedGigCard(jobId: doc.id, data: doc.data()),
                    const SizedBox(height: NexoraSpace.sm),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: NexoraSpace.md),
          const FreelanceProofPromptCard(),
        ],
      ),
    );
  }
}

// A gig the current user posted, with a live applicant count; tap to manage
// applicants (shortlist / hire / message / review).
class FreelancePostedGigCard extends StatelessWidget {
  const FreelancePostedGigCard({
    super.key,
    required this.jobId,
    required this.data,
  });

  final String jobId;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final category = (data['category'] ?? 'General').toString();
    return InkWell(
      onTap: () => openLinkPage(context, FreelanceApplicantsPage(jobId: jobId)),
      borderRadius: BorderRadius.circular(NexoraRadius.feature),
      child: RevampSurface(
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: freelanceCategoryColor(category).withValues(alpha: .16),
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
              child: Icon(
                freelanceCategoryIcon(category),
                color: freelanceCategoryColor(category),
                size: 20,
              ),
            ),
            const SizedBox(width: NexoraSpace.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (data['title'] ?? 'Gig').toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.xxs),
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: sharedAppStream(
                      'freelance_job_applications/$jobId',
                      () => FirebaseFirestore.instance
                          .collection('freelance_jobs')
                          .doc(jobId)
                          .collection('applications')
                          .snapshots(),
                    ),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Text(
                          '— applicants',
                          style: TextStyle(
                            color: NexoraColors.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }
                      final count = snapshot.data?.docs.length ?? 0;
                      return Text(
                        count == 1 ? '1 applicant' : '$count applicants',
                        style: const TextStyle(
                          color: NexoraColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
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

class FreelanceApplicantCard extends StatelessWidget {
  const FreelanceApplicantCard({
    super.key,
    required this.initials,
    required this.name,
    required this.role,
    required this.pitch,
    required this.status,
  });

  final String initials;
  final String name;
  final String role;
  final String pitch;
  final String status;

  @override
  Widget build(BuildContext context) {
    return RevampSurface(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: NexoraColors.accentStrong.withValues(
                  alpha: .16,
                ),
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: NexoraColors.text,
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
                      style: const TextStyle(
                        color: NexoraColors.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      role,
                      style: const TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              FreelanceFilterChip(label: status, active: status == 'New'),
            ],
          ),
          const SizedBox(height: NexoraSpace.smd),
          Text(
            pitch,
            style: const TextStyle(
              color: NexoraColors.muted,
              fontSize: 12,
              height: 1.3,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
          Row(
            children: [
              Expanded(
                child: RevampSmallButton(
                  label: 'Shortlist',
                  icon: Icons.check_rounded,
                  onTap: () => showActionMessage(context, '$name shortlisted.'),
                ),
              ),
              const SizedBox(width: NexoraSpace.sm),
              Expanded(
                child: RevampSmallButton(
                  label: 'Reject',
                  icon: Icons.close_rounded,
                  onTap: () => showActionMessage(context, '$name rejected.'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FreelanceWorkIcon extends StatelessWidget {
  const FreelanceWorkIcon({super.key, required this.item});

  final FreelanceWorkItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: item.color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(NexoraRadius.feature),
        border: Border.all(color: item.color.withValues(alpha: .22)),
      ),
      child: Icon(item.icon, color: item.color, size: 30),
    );
  }
}

class FreelanceMatchBadge extends StatelessWidget {
  const FreelanceMatchBadge({super.key, required this.match});

  final int match;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF8EE),
        borderRadius: BorderRadius.circular(NexoraRadius.pill),
      ),
      child: Text(
        '$match% Match',
        style: const TextStyle(
          color: Color(0xFF2E9D4F),
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class FreelanceMatchRingLight extends StatelessWidget {
  const FreelanceMatchRingLight({super.key, required this.match});

  final int match;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 58,
      height: 58,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: match / 100,
            strokeWidth: 5,
            backgroundColor: const Color(0xFFE7F4EA),
            color: const Color(0xFF58C465),
          ),
          Text(
            '$match%',
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class FreelanceMiniFact extends StatelessWidget {
  const FreelanceMiniFact({
    super.key,
    required this.icon,
    required this.title,
    required this.label,
  });

  final IconData icon;
  final String title;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: NexoraColors.muted, size: 16),
        const SizedBox(height: NexoraSpace.xxs),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: NexoraColors.text,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: NexoraColors.muted,
            fontSize: 8,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class FreelanceVerifiedPill extends StatelessWidget {
  const FreelanceVerifiedPill({
    super.key,
    required this.label,
    this.external = false,
  });

  final String label;
  final bool external;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: external ? const Color(0xFFFFF4E2) : const Color(0xFFEAF8EE),
        borderRadius: BorderRadius.circular(NexoraRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            external ? Icons.open_in_new_rounded : Icons.check_circle_rounded,
            color: external ? const Color(0xFFB76B00) : const Color(0xFF2E9D4F),
            size: 12,
          ),
          const SizedBox(width: NexoraSpace.xxs),
          Text(
            label,
            style: TextStyle(
              color: external
                  ? const Color(0xFFB76B00)
                  : const Color(0xFF2E9D4F),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class FreelanceReadyPill extends StatelessWidget {
  const FreelanceReadyPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FC),
        borderRadius: BorderRadius.circular(NexoraRadius.pill),
        border: Border.all(color: NexoraColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: NexoraColors.success,
            size: 14,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class FreelanceBriefSection extends StatelessWidget {
  const FreelanceBriefSection({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.bullets,
    this.chips,
  });

  final IconData icon;
  final String title;
  final String? body;
  final List<String>? bullets;
  final List<String>? chips;

  @override
  Widget build(BuildContext context) {
    return RevampSurface(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: NexoraColors.accent.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(NexoraRadius.control),
            ),
            child: Icon(icon, color: NexoraColors.accent, size: 20),
          ),
          const SizedBox(width: NexoraSpace.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (body != null) ...[
                  const SizedBox(height: NexoraSpace.xs),
                  Text(
                    body!,
                    style: const TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 12,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (bullets != null) ...[
                  const SizedBox(height: NexoraSpace.xs),
                  for (final bullet in bullets!)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '• ',
                            style: TextStyle(color: NexoraColors.accent),
                          ),
                          Expanded(
                            child: Text(
                              bullet,
                              style: const TextStyle(
                                color: NexoraColors.muted,
                                fontSize: 12,
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                if (chips != null) ...[
                  const SizedBox(height: NexoraSpace.xs),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final chip in chips!)
                        DiscoverMetaPill(
                          label: chip,
                          color: NexoraColors.accent,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FreelanceApplyField extends StatelessWidget {
  const FreelanceApplyField({
    super.key,
    required this.label,
    required this.controller,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return NexoraField(
      controller: controller,
      label: label,
      maxLines: maxLines,
    );
  }
}

class FreelanceServicePack {
  const FreelanceServicePack({
    required this.title,
    required this.body,
    required this.status,
    required this.date,
    required this.icon,
    required this.color,
  });

  final String title;
  final String body;
  final String status;
  final String date;
  final IconData icon;
  final Color color;
}

class FreelanceServiceTabs extends StatelessWidget {
  const FreelanceServiceTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final tabs = ['All (3)', 'Draft (1)', 'Under Review (1)', 'Approved (1)'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++) ...[
            if (i > 0) const SizedBox(width: NexoraSpace.xs),
            InkWell(
              onTap: () => onChanged(i),
              borderRadius: BorderRadius.circular(NexoraRadius.pill),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: selected == i
                      ? NexoraColors.accent.withValues(alpha: .16)
                      : NexoraColors.surface.withValues(alpha: .78),
                  borderRadius: BorderRadius.circular(NexoraRadius.pill),
                  border: Border.all(
                    color: selected == i
                        ? NexoraColors.accent
                        : NexoraColors.line,
                  ),
                ),
                child: Text(
                  tabs[i],
                  style: TextStyle(
                    color: selected == i
                        ? NexoraColors.accent
                        : NexoraColors.text,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class FreelanceServicePackCard extends StatelessWidget {
  const FreelanceServicePackCard({super.key, required this.item});

  final FreelanceServicePack item;

  Color get statusColor {
    if (item.status == 'Approved') return NexoraColors.success;
    if (item.status == 'Under Review') return const Color(0xFFB98300);
    return NexoraColors.accent;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () =>
          openLinkPage(context, FreelanceServicePreviewPage(item: item)),
      borderRadius: BorderRadius.circular(NexoraRadius.control),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: NexoraColors.surfaceStrong,
          borderRadius: BorderRadius.circular(NexoraRadius.control),
          border: Border.all(color: NexoraColors.line),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .035),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: item.color,
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
              child: Icon(item.icon, color: Colors.white, size: 28),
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
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: NexoraColors.text,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(
                            NexoraRadius.pill,
                          ),
                        ),
                        child: Text(
                          item.status,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: NexoraSpace.xs),
                  Text(
                    item.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontSize: 11,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.xs),
                  Text(
                    item.date,
                    style: const TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: NexoraSpace.xs),
            const Icon(Icons.chevron_right_rounded, color: NexoraColors.text),
          ],
        ),
      ),
    );
  }
}

class FreelanceServiceFlowStrip extends StatelessWidget {
  const FreelanceServiceFlowStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = [
      (Icons.description_rounded, 'Submitted', 'Your service is submitted'),
      (Icons.schedule_rounded, 'Under Review', 'Our team checks quality'),
      (Icons.check_rounded, 'Approved', 'Your service is live'),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: NexoraColors.surfaceStrong,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NexoraColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'What happens next?',
            style: TextStyle(
              color: NexoraColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.md),
          for (var i = 0; i < steps.length; i++) ...[
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0E9FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    steps[i].$1,
                    color: NexoraColors.accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: NexoraSpace.smd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        steps[i].$2,
                        style: const TextStyle(
                          color: NexoraColors.text,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        steps[i].$3,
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
            if (i != steps.length - 1) const SizedBox(height: NexoraSpace.smd),
          ],
        ],
      ),
    );
  }
}

class FreelanceServiceDetailsPage extends StatefulWidget {
  const FreelanceServiceDetailsPage({super.key, this.editId, this.initial});

  // When set, the page edits an existing service_packs doc instead of adding
  // a new one. [initial] holds the current field values to prefill the form.
  final String? editId;
  final Map<String, dynamic>? initial;

  @override
  State<FreelanceServiceDetailsPage> createState() =>
      _FreelanceServiceDetailsPageState();
}

class _FreelanceServiceDetailsPageState
    extends State<FreelanceServiceDetailsPage> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  String category = 'Design';
  String delivery = '3 days';
  final skills = <String>[];
  final deliverables = <String>[];
  bool publishing = false;

  bool get isEditing => widget.editId != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null) {
      titleController.text = (initial['title'] ?? '').toString();
      descriptionController.text = (initial['description'] ?? '').toString();
      final price = initial['price'];
      if (price is num && price > 0) {
        priceController.text = price.toStringAsFixed(0);
      }
      final cat = (initial['category'] ?? '').toString();
      if (cat.isNotEmpty) category = cat;
      final del = (initial['deliveryTime'] ?? '').toString();
      if (del.isNotEmpty) delivery = del;
      skills.addAll(
        ((initial['tags'] as List?) ?? const []).map((e) => e.toString()),
      );
      deliverables.addAll(
        ((initial['deliverables'] as List?) ?? const []).map(
          (e) => e.toString(),
        ),
      );
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    super.dispose();
  }

  Future<void> pickCategory() async {
    final picked = await showFreelancePicker(
      context,
      title: 'Service category',
      options: kFreelanceCategories,
      selected: category,
    );
    if (picked != null) setState(() => category = picked);
  }

  Future<void> pickDelivery() async {
    final picked = await showFreelancePicker(
      context,
      title: 'Delivery time',
      options: kFreelanceDeliveryOptions,
      selected: delivery,
    );
    if (picked != null) setState(() => delivery = picked);
  }

  Future<void> addDeliverable() async {
    if (deliverables.length >= 20) {
      showActionMessage(context, 'Up to 20 deliverables.');
      return;
    }
    final value = await promptForText(
      context,
      title: 'Add deliverable',
      hint: 'e.g. 10 Instagram post designs',
      maxLength: 120,
    );
    if (value != null && value.isNotEmpty) {
      setState(() => deliverables.add(value));
    }
  }

  Future<void> addSkill() async {
    if (skills.length >= 5) {
      showActionMessage(context, 'Up to 5 skills.');
      return;
    }
    final value = await promptForText(
      context,
      title: 'Add skill',
      hint: 'e.g. Canva',
      maxLength: 40,
    );
    if (value != null && value.isNotEmpty) {
      setState(() => skills.add(value));
    }
  }

  Future<void> publishService({bool asDraft = false}) async {
    if (titleController.text.trim().isEmpty) {
      showActionMessage(context, 'Add a service title before publishing.');
      return;
    }
    if (!asDraft && descriptionController.text.trim().isEmpty) {
      showActionMessage(context, 'Add a short description before publishing.');
      return;
    }
    if (!asDraft && formKey.currentState?.validate() != true) {
      showActionMessage(
        context,
        'Complete the required fields before publishing.',
        kind: ActionMessageKind.warning,
      );
      return;
    }
    if (!asDraft && deliverables.isEmpty) {
      showActionMessage(context, 'Add at least one deliverable.');
      return;
    }
    if (!await ensureVerifiedStudent(context)) return;
    final priceDigits = priceController.text.replaceAll(RegExp(r'[^0-9.]'), '');
    final price = (double.tryParse(priceDigits) ?? 0).clamp(0, 1000000);
    setState(() => publishing = true);
    try {
      // Published services need a public seller profile for buyers to view.
      if (!asDraft) await upsertPublicProfile();
      final data = <String, dynamic>{
        'title': cleanText(titleController.text, maxLength: 140),
        'category': cleanText(category, maxLength: 80),
        'description': cleanText(descriptionController.text, maxLength: 500),
        'price': price,
        'deliveryTime': cleanText(delivery, maxLength: 80),
        'tags': skills
            .take(12)
            .map((s) => cleanText(s, maxLength: 40))
            .toList(),
        'deliverables': deliverables
            .take(20)
            .map((s) => cleanText(s, maxLength: 120))
            .toList(),
        'status': asDraft ? 'draft' : 'active',
        'updatedAt': FieldValue.serverTimestamp(),
      };
      final services = currentUserDoc().collection('service_packs');
      if (isEditing) {
        await services.doc(widget.editId).set(data, SetOptions(merge: true));
      } else {
        data['createdAt'] = FieldValue.serverTimestamp();
        await services.add(data);
      }
      if (!mounted) return;
      showActionMessage(
        context,
        asDraft
            ? 'Draft saved.'
            : isEditing
            ? 'Service updated.'
            : 'Service pack published.',
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NexoraFixedPageShell(
      title: isEditing ? 'Edit Service' : 'Service Details',
      trailing: TextButton(
        onPressed: publishing ? null : () => publishService(asDraft: true),
        child: const Text('Save'),
      ),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(
                NexoraSpace.page,
                NexoraSpace.md,
                NexoraSpace.page,
                NexoraSpace.xl,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PostFormInput(
                      label: 'Service title',
                      hint: 'Canva Social Media Pack',
                      controller: titleController,
                      required: true,
                    ),
                    const SizedBox(height: NexoraSpace.md),
                    _ServiceSelectBox(
                      label: 'Category',
                      value: category,
                      icon: Icons.palette_rounded,
                      required: true,
                      onTap: pickCategory,
                    ),
                    const SizedBox(height: NexoraSpace.md),
                    PostFormInput(
                      label: 'Short description',
                      hint: 'Describe your service',
                      controller: descriptionController,
                      required: true,
                      maxLines: 4,
                    ),
                    const SizedBox(height: NexoraSpace.md),
                    _DeliverablesBox(
                      items: deliverables,
                      onAdd: addDeliverable,
                      onRemove: (i) => setState(() => deliverables.removeAt(i)),
                    ),
                    const SizedBox(height: NexoraSpace.md),
                    Row(
                      children: [
                        Expanded(
                          child: _ServiceSelectBox(
                            label: 'Delivery time',
                            value: delivery,
                            icon: Icons.calendar_month_rounded,
                            required: true,
                            onTap: pickDelivery,
                          ),
                        ),
                        const SizedBox(width: NexoraSpace.sm),
                        Expanded(
                          child: PostFormInput(
                            label: 'Starting price (INR)',
                            hint: '1,500',
                            controller: priceController,
                            required: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: NexoraSpace.md),
                    const Text(
                      'Skills used (Max 5)',
                      style: TextStyle(
                        color: NexoraColors.text,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.xs),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < skills.length; i++)
                          _SkillToken(
                            label: skills[i],
                            onRemove: () => setState(() => skills.removeAt(i)),
                          ),
                        _SkillToken(
                          label: '+ Add',
                          active: false,
                          onTap: addSkill,
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: publishing
                                ? null
                                : () => publishService(asDraft: true),
                            icon: const Icon(Icons.bookmark_border_rounded),
                            label: const Text('Save Draft'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: NexoraColors.accent,
                              side: const BorderSide(
                                color: NexoraColors.accent,
                              ),
                              minimumSize: const Size.fromHeight(54),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: NexoraSpace.sm),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: publishing ? null : publishService,
                            icon: const Icon(Icons.publish_rounded),
                            label: Text(
                              publishing
                                  ? 'Publishing...'
                                  : isEditing
                                  ? 'Update'
                                  : 'Publish',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: NexoraColors.accent,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              minimumSize: const Size.fromHeight(54),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FreelanceServicePreviewPage extends StatelessWidget {
  const FreelanceServicePreviewPage({super.key, required this.item});

  final FreelanceServicePack item;

  @override
  Widget build(BuildContext context) {
    return NexoraFixedPageShell(
      title: 'Preview Service',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          NexoraSpace.page,
          NexoraSpace.md,
          NexoraSpace.page,
          NexoraSpace.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: NexoraColors.surfaceStrong,
                borderRadius: BorderRadius.circular(NexoraRadius.feature),
                border: Border.all(color: NexoraColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 150,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(NexoraRadius.feature),
                      ),
                      gradient: LinearGradient(
                        colors: [NexoraColors.surfaceStrong, Color(0xFF0D2B68)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 16,
                          top: 16,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: item.color,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              item.icon,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 18,
                          bottom: 22,
                          child: SizedBox(
                            width: 170,
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                color: NexoraColors.text,
                                fontSize: 25,
                                height: 1.05,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 16,
                          top: 26,
                          child: Container(
                            width: 116,
                            height: 88,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .82),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.dashboard_customize_rounded,
                              color: NexoraColors.accent,
                              size: 42,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.body,
                          style: const TextStyle(
                            color: NexoraColors.text,
                            fontSize: 13,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Includes',
                          style: TextStyle(
                            color: NexoraColors.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: NexoraSpace.sm),
                        const _PreviewInclude(
                          text: '10 Instagram post designs',
                        ),
                        const _PreviewInclude(
                          text: '3 Instagram story designs',
                        ),
                        const _PreviewInclude(text: 'Editable Canva link'),
                        const _PreviewInclude(text: 'PNG files (High quality)'),
                        const _PreviewInclude(text: '2 revisions'),
                        const SizedBox(height: NexoraSpace.md),
                        const Divider(color: NexoraColors.line),
                        const SizedBox(height: NexoraSpace.sm),
                        const Row(
                          children: [
                            Expanded(
                              child: _PreviewStat(
                                title: 'Delivery time',
                                value: '3 days',
                              ),
                            ),
                            Expanded(
                              child: _PreviewStat(
                                title: 'Starting from',
                                value: '?1,500',
                              ),
                            ),
                            Expanded(
                              child: _PreviewStat(
                                title: 'Category',
                                value: 'Design',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: NexoraSpace.lg),
                        const Text(
                          'Skills',
                          style: TextStyle(
                            color: NexoraColors.text,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: NexoraSpace.xs),
                        const Wrap(
                          spacing: 8,
                          children: [
                            _SkillToken(label: 'Canva'),
                            _SkillToken(label: 'Design'),
                            _SkillToken(label: 'Social Media'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: NexoraSpace.md),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F1FF),
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: NexoraColors.accent),
                  SizedBox(width: NexoraSpace.sm),
                  Expanded(
                    child: Text(
                      'After you submit, our team will review your service. You will be notified once it is approved.',
                      style: TextStyle(
                        color: NexoraColors.text,
                        fontSize: 11,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: NexoraSpace.xxl),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: NexoraColors.accent,
                      side: const BorderSide(color: NexoraColors.accent),
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Edit',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: NexoraSpace.sm),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        showActionMessage(context, 'Submitted for review.'),
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Submit for Review'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NexoraColors.accent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size.fromHeight(54),
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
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

// Shared option lists so Create Service, Apply and (later) filters all draw
// from the same source of truth instead of hardcoded one-off strings.
const kFreelanceCategories = [
  'Design',
  'Web Development',
  'App Development',
  'Writing',
  'Video & Motion',
  'Data & Excel',
  'Marketing',
  'Tutoring',
  'Other',
];

const kFreelanceDeliveryOptions = [
  '1 day',
  '3 days',
  '5 days',
  '1 week',
  '2 weeks',
  '1 month',
];

const kFreelanceAvailability = [
  'Available for new work',
  'Available part-time',
  'Available in a week',
  'Limited availability',
];

const kFreelanceCompletion = [
  'Within 2 days',
  'Within 5 days',
  'Within 1 week',
  'Within 2 weeks',
];

// Reusable single-select bottom sheet. Returns the chosen value or null when
// the sheet is dismissed without a selection.
Future<String?> showFreelancePicker(
  BuildContext context, {
  required String title,
  required List<String> options,
  String? selected,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: NexoraColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
              child: Text(
                title,
                style: const TextStyle(
                  color: NexoraColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final option in options)
                    ListTile(
                      title: Text(
                        option,
                        style: const TextStyle(
                          color: NexoraColors.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      trailing: option == selected
                          ? const Icon(
                              Icons.check_rounded,
                              color: NexoraColors.accent,
                            )
                          : null,
                      onTap: () => Navigator.of(sheetContext).pop(option),
                    ),
                ],
              ),
            ),
            const SizedBox(height: NexoraSpace.xs),
          ],
        ),
      );
    },
  );
}

// Prompts for a single short text value (used for adding skills/deliverables).
Future<String?> promptForText(
  BuildContext context, {
  required String title,
  String hint = '',
  int maxLength = 60,
}) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .72),
    builder: (dialogContext) {
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 22),
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF050A12),
            borderRadius: BorderRadius.circular(NexoraRadius.floating),
            border: Border.all(color: Colors.white.withValues(alpha: .12)),
            boxShadow: [
              BoxShadow(
                color: NexoraColors.accentStrong.withValues(alpha: .18),
                blurRadius: 40,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: NexoraSpace.lg),
              TextField(
                controller: controller,
                autofocus: true,
                maxLength: maxLength,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(color: Color(0xFF8D98B3)),
                  filled: true,
                  fillColor: const Color(0xFF0B111B),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(NexoraRadius.feature),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: .12),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(NexoraRadius.feature),
                    borderSide: const BorderSide(
                      color: NexoraColors.accentStrong,
                    ),
                  ),
                ),
                onSubmitted: (value) =>
                    Navigator.of(dialogContext).pop(value.trim()),
              ),
              const SizedBox(height: NexoraSpace.smd),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: NexoraSpace.smd),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(
                        dialogContext,
                      ).pop(controller.text.trim()),
                      child: const Text('Add'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

// Compact "x ago" label from a Firestore Timestamp (or null).
String freelanceTimeAgo(dynamic timestamp) {
  if (timestamp is! Timestamp) return 'Just now';
  final diff = DateTime.now().difference(timestamp.toDate());
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
  return '${(diff.inDays / 30).floor()}mo ago';
}

// Icon + accent colour for a freelance category, so service/gig cards look
// consistent across the app without per-card hardcoding.
IconData freelanceCategoryIcon(String category) {
  switch (category) {
    case 'Web Development':
      return Icons.terminal_rounded;
    case 'App Development':
      return Icons.phone_iphone_rounded;
    case 'Writing':
      return Icons.edit_note_rounded;
    case 'Video & Motion':
      return Icons.movie_creation_rounded;
    case 'Data & Excel':
      return Icons.table_chart_rounded;
    case 'Marketing':
      return Icons.campaign_rounded;
    case 'Tutoring':
      return Icons.school_rounded;
    case 'Design':
      return Icons.palette_rounded;
    default:
      return Icons.work_outline_rounded;
  }
}

Color freelanceCategoryColor(String category) {
  switch (category) {
    case 'Web Development':
      return NexoraColors.accentStrong;
    case 'App Development':
      return NexoraColors.cyan;
    case 'Writing':
      return NexoraColors.gold;
    case 'Video & Motion':
      return NexoraColors.danger;
    case 'Data & Excel':
      return NexoraColors.teal;
    case 'Marketing':
      return NexoraColors.warning;
    case 'Tutoring':
      return NexoraColors.success;
    default:
      return NexoraColors.accent;
  }
}

// Generic confirm dialog for destructive actions (delete/unpublish).
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
}) async {
  final result = await showCarbonConfirm(
    context: context,
    title: title,
    body: message,
    confirmLabel: confirmLabel,
    icon: Icons.delete_outline_rounded,
    destructive: true,
  );
  return result;
}

class _ServiceSelectBox extends StatelessWidget {
  const _ServiceSelectBox({
    required this.label,
    required this.value,
    required this.icon,
    this.required = false,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool required;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
            children: [
              if (required)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: NexoraColors.danger),
                ),
            ],
          ),
        ),
        const SizedBox(height: NexoraSpace.xs),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: NexoraColors.surfaceStrong,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: NexoraColors.line),
              ),
              child: Row(
                children: [
                  Icon(icon, color: NexoraColors.accent, size: 18),
                  const SizedBox(width: NexoraSpace.sm),
                  Expanded(
                    child: Text(
                      value,
                      style: const TextStyle(
                        color: NexoraColors.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: NexoraColors.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DeliverablesBox extends StatelessWidget {
  const _DeliverablesBox({
    required this.items,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> items;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: NexoraColors.surfaceStrong,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: NexoraColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Deliverables (what is included) *',
            style: TextStyle(
              color: NexoraColors.text,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.sm),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Add what the buyer receives, one line at a time.',
                style: TextStyle(
                  color: NexoraColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: NexoraColors.accent,
                    size: 16,
                  ),
                  const SizedBox(width: NexoraSpace.xs),
                  Expanded(
                    child: Text(
                      items[i],
                      style: const TextStyle(
                        color: NexoraColors.text,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => onRemove(i),
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(
                        Icons.close_rounded,
                        color: NexoraColors.muted,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 2),
          InkWell(
            onTap: onAdd,
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(Icons.add_rounded, color: NexoraColors.accent, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Add deliverable',
                    style: TextStyle(
                      color: NexoraColors.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillToken extends StatelessWidget {
  const _SkillToken({
    required this.label,
    this.active = true,
    this.onTap,
    this.onRemove,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NexoraRadius.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? NexoraColors.accent.withValues(alpha: .16)
                : NexoraColors.surface.withValues(alpha: .78),
            borderRadius: BorderRadius.circular(NexoraRadius.pill),
            border: Border.all(color: NexoraColors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: NexoraColors.text,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (onRemove != null) ...[
                const SizedBox(width: NexoraSpace.xxs),
                InkWell(
                  onTap: onRemove,
                  child: const Icon(
                    Icons.close_rounded,
                    color: NexoraColors.muted,
                    size: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewInclude extends StatelessWidget {
  const _PreviewInclude({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: NexoraColors.accent,
            size: 16,
          ),
          const SizedBox(width: NexoraSpace.xs),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewStat extends StatelessWidget {
  const _PreviewStat({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: NexoraColors.muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: NexoraSpace.xxs),
        Text(
          value,
          style: const TextStyle(
            color: NexoraColors.text,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class FreelanceGig {
  const FreelanceGig({
    required this.title,
    required this.body,
    required this.budget,
    required this.timeline,
    required this.milestones,
    required this.category,
    required this.icon,
    required this.color,
    this.match,
  });

  final String title;
  final String body;
  final String budget;
  final String timeline;
  final String milestones;
  final String category;
  final IconData icon;
  final Color color;
  final int? match;
}

class FreelanceModeSwitch extends StatelessWidget {
  const FreelanceModeSwitch({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: FreelanceModeButton(
              label: 'Generate Work',
              icon: Icons.auto_awesome_rounded,
              active: selected == 0,
              onTap: () => onChanged(0),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FreelanceModeButton(
              label: 'Do Work',
              icon: Icons.business_center_rounded,
              active: selected == 1,
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class FreelanceModeButton extends StatelessWidget {
  const FreelanceModeButton({
    super.key,
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: active
              ? LinearGradient(
                  colors: [
                    NexoraColors.cyan.withValues(alpha: .95),
                    NexoraColors.teal.withValues(alpha: .78),
                  ],
                )
              : null,
          color: active ? null : Colors.transparent,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: active ? Colors.white : LinkTone.muted(context)),
            const SizedBox(width: NexoraSpace.xs),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : LinkTone.text(context),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GenerateWorkView extends StatelessWidget {
  const GenerateWorkView({super.key});

  static const services = [
    FreelanceGig(
      title: 'Landing Page Setup',
      body:
          'Responsive, fast-loading landing page built with HTML, CSS and best practices.',
      budget: 'From Rs 1,499',
      timeline: '3 days',
      milestones: '3 milestones',
      category: 'Web Development',
      icon: Icons.web_rounded,
      color: NexoraColors.cyan,
    ),
    FreelanceGig(
      title: 'Canva Social Media Pack',
      body:
          'Branded social media posts pack with consistent style and engaging layouts.',
      budget: 'From Rs 799',
      timeline: '2 days',
      milestones: '2 milestones',
      category: 'Design',
      icon: Icons.palette_rounded,
      color: Color(0xFF8D5CFF),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FreelanceHeroPanel(),
        const SizedBox(height: 18),
        const ServiceBuilderPanel(),
        const SizedBox(height: NexoraSpace.xxl),
        CarbonSectionHeader(title: 'Your draft services'),
        const SizedBox(height: NexoraSpace.smd),
        for (final service in services) ...[
          DraftServiceCard(gig: service),
          const SizedBox(height: NexoraSpace.smd),
        ],
        const FreelanceTrustStrip(),
      ],
    );
  }
}

class DoWorkView extends StatelessWidget {
  const DoWorkView({super.key});

  static const gigs = [
    FreelanceGig(
      title: 'Flutter UI cleanup',
      body: 'Clean, refactor and make the existing screens responsive.',
      budget: 'Rs 15,000',
      timeline: '5 days',
      milestones: '3 milestones',
      category: 'Mobile Dev',
      icon: Icons.flutter_dash_rounded,
      color: NexoraColors.cyan,
      match: 95,
    ),
    FreelanceGig(
      title: 'Pitch deck redesign',
      body:
          'Redesign the pitch deck with strong visual hierarchy and storytelling.',
      budget: 'Rs 12,000',
      timeline: '4 days',
      milestones: '2 milestones',
      category: 'Design',
      icon: Icons.slideshow_rounded,
      color: NexoraColors.gold,
      match: 92,
    ),
    FreelanceGig(
      title: 'Python data cleanup',
      body:
          'Clean and standardize messy CSV data and generate summary reports.',
      budget: 'Rs 9,000',
      timeline: '3 days',
      milestones: '2 milestones',
      category: 'Data',
      icon: Icons.data_object_rounded,
      color: Color(0xFF8D5CFF),
      match: 88,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FreelanceClientTrustPanel(),
        const SizedBox(height: 18),
        const FreelanceSearchRow(),
        const SizedBox(height: NexoraSpace.xxl),
        CarbonSectionHeader(title: 'Matched work for you'),
        const SizedBox(height: NexoraSpace.smd),
        for (final gig in gigs) ...[
          MatchedWorkCard(gig: gig),
          const SizedBox(height: NexoraSpace.smd),
        ],
      ],
    );
  }
}

class FreelanceHeroPanel extends StatelessWidget {
  const FreelanceHeroPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(24),
      child: Stack(
        children: [
          Positioned(
            right: -26,
            top: -20,
            child: Icon(
              Icons.workspace_premium_rounded,
              size: 130,
              color: NexoraColors.cyan.withValues(alpha: .14),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BUILD. SHOW. EARN.',
                style: TextStyle(
                  color: NexoraColors.cyan,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: NexoraSpace.md),
              Text(
                'Earn with\nstudent skills.',
                style: TextStyle(
                  color: LinkTone.text(context),
                  fontSize: 36,
                  height: .96,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.4,
                ),
              ),
              const SizedBox(height: NexoraSpace.smd),
              Text(
                'Create verified, portfolio-friendly services that help you stand out and get hired.',
                style: TextStyle(
                  color: LinkTone.muted(context),
                  fontSize: 14,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: NexoraSpace.xxl),
              const Row(
                children: [
                  Expanded(
                    child: FreelanceSignal(
                      icon: Icons.verified_user_rounded,
                      title: 'Verified',
                      body: 'by Nexora',
                    ),
                  ),
                  SizedBox(width: NexoraSpace.sm),
                  Expanded(
                    child: FreelanceSignal(
                      icon: Icons.lock_rounded,
                      title: 'Student',
                      body: 'safe',
                    ),
                  ),
                  SizedBox(width: NexoraSpace.sm),
                  Expanded(
                    child: FreelanceSignal(
                      icon: Icons.groups_rounded,
                      title: 'Client',
                      body: 'ready',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ServiceBuilderPanel extends StatelessWidget {
  const ServiceBuilderPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = const [
      (
        Icons.lightbulb_rounded,
        'Generate\nservice idea',
        'Turn your skills into in-demand services.',
        NexoraColors.gold,
      ),
      (
        Icons.edit_note_rounded,
        'Draft scope',
        'Get clear deliverables and assumptions.',
        Color(0xFFB85CFF),
      ),
      (
        Icons.checklist_rounded,
        'Suggest\nmilestones',
        'Break work into realistic student-friendly steps.',
        NexoraColors.cyan,
      ),
      (
        Icons.attach_money_rounded,
        'Set starting\nprice',
        'AI suggests fair student pricing.',
        Color(0xFF9ACB45),
      ),
    ];
    return GlassPanel(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create your service pack from your profile',
            style: TextStyle(
              color: LinkTone.text(context),
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'We will use your verified profile to build strong, credible services.',
            style: TextStyle(color: LinkTone.muted(context), height: 1.35),
          ),
          const SizedBox(height: NexoraSpace.lg),
          const Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              BuilderSourceChip(
                icon: Icons.person_rounded,
                label: 'Profile',
                value: 'Ready',
              ),
              BuilderSourceChip(
                icon: Icons.folder_rounded,
                label: 'Projects',
                value: 'Synced',
              ),
              BuilderSourceChip(
                icon: Icons.military_tech_rounded,
                label: 'Badges',
                value: 'Added',
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'AI-assisted service builder',
            style: TextStyle(
              color: LinkTone.text(context),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: steps.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: .92,
            ),
            itemBuilder: (context, index) {
              final step = steps[index];
              return BuilderStepCard(
                icon: step.$1,
                title: step.$2,
                body: step.$3,
                color: step.$4,
              );
            },
          ),
        ],
      ),
    );
  }
}

class FreelanceGigCard extends StatelessWidget {
  const FreelanceGigCard({super.key, required this.gig});

  final FreelanceGig gig;

  @override
  Widget build(BuildContext context) {
    return DraftServiceCard(gig: gig);
  }
}

class BuilderSourceChip extends StatelessWidget {
  const BuilderSourceChip({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: LinkTone.panel(context),
        borderRadius: BorderRadius.circular(NexoraRadius.feature),
        border: Border.all(color: LinkTone.line(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: NexoraColors.cyan, size: 20),
          const SizedBox(width: NexoraSpace.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: LinkTone.text(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: LinkTone.muted(context),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(width: NexoraSpace.xs),
          const Icon(
            Icons.check_circle_rounded,
            color: NexoraColors.teal,
            size: 16,
          ),
        ],
      ),
    );
  }
}

class BuilderStepCard extends StatelessWidget {
  const BuilderStepCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LinkTone.panel(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LinkTone.line(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: .38)),
            ),
            child: Icon(icon, color: color),
          ),
          const Spacer(),
          Text(
            title,
            style: TextStyle(
              color: LinkTone.text(context),
              fontSize: 15,
              height: 1.06,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: LinkTone.muted(context),
              fontSize: 12,
              height: 1.25,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class DraftServiceCard extends StatelessWidget {
  const DraftServiceCard({super.key, required this.gig});

  final FreelanceGig gig;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FreelanceIconBox(icon: gig.icon, color: gig.color),
          const SizedBox(width: NexoraSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gig.title,
                  style: TextStyle(
                    color: LinkTone.text(context),
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                LinkChip(label: gig.category, active: true, compact: true),
                const SizedBox(height: NexoraSpace.sm),
                Text(
                  gig.body,
                  style: TextStyle(
                    color: LinkTone.muted(context),
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: NexoraSpace.smd),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    LinkChip(label: gig.timeline, active: false, compact: true),
                    LinkChip(
                      label: gig.milestones,
                      active: false,
                      compact: true,
                    ),
                    LinkChip(label: gig.budget, active: false, compact: true),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: NexoraSpace.sm),
          Column(
            children: [
              LinkChip(label: 'Draft', active: false, compact: true),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () => showActionMessage(
                  context,
                  'Publishing will open after freelance verification.',
                ),
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text('Publish'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NexoraColors.cyan,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FreelanceClientTrustPanel extends StatelessWidget {
  const FreelanceClientTrustPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: const Row(
        children: [
          Expanded(
            child: FreelanceSignal(
              icon: Icons.verified_user_rounded,
              title: 'Verified clients',
              body: '100% verified',
            ),
          ),
          SizedBox(width: NexoraSpace.smd),
          Expanded(
            child: FreelanceSignal(
              icon: Icons.lock_rounded,
              title: 'Safe milestones',
              body: 'Payment held',
            ),
          ),
          SizedBox(width: NexoraSpace.smd),
          Expanded(
            child: FreelanceSignal(
              icon: Icons.shield_rounded,
              title: 'Low spam',
              body: '0% goal',
            ),
          ),
        ],
      ),
    );
  }
}

class FreelanceSearchRow extends StatelessWidget {
  const FreelanceSearchRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: LinkTone.panel(context),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: LinkTone.line(context)),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: LinkTone.muted(context)),
                const SizedBox(width: NexoraSpace.sm),
                Expanded(
                  child: Text(
                    'Search skills, roles, or keywords...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: LinkTone.muted(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: NexoraSpace.sm),
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: LinkTone.panel(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: LinkTone.line(context)),
          ),
          child: Icon(Icons.tune_rounded, color: NexoraColors.cyan),
        ),
      ],
    );
  }
}

class MatchedWorkCard extends StatelessWidget {
  const MatchedWorkCard({super.key, required this.gig});

  final FreelanceGig gig;

  @override
  Widget build(BuildContext context) {
    final match = gig.match ?? 90;
    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FreelanceIconBox(icon: gig.icon, color: gig.color),
              const SizedBox(width: NexoraSpace.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinkChip(
                      label: 'Client verified',
                      active: true,
                      compact: true,
                    ),
                    const SizedBox(height: NexoraSpace.sm),
                    Text(
                      gig.title,
                      style: TextStyle(
                        color: LinkTone.text(context),
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      gig.body,
                      style: TextStyle(
                        color: LinkTone.muted(context),
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: NexoraSpace.sm),
              FreelanceMatchRing(value: match),
            ],
          ),
          const SizedBox(height: NexoraSpace.lg),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              FreelanceFact(
                icon: Icons.payments_rounded,
                value: gig.budget,
                label: 'Budget',
              ),
              FreelanceFact(
                icon: Icons.schedule_rounded,
                value: gig.timeline,
                label: 'Duration',
              ),
              FreelanceFact(
                icon: Icons.category_rounded,
                value: gig.category,
                label: 'Category',
              ),
              LinkChip(label: gig.milestones, active: false, compact: true),
            ],
          ),
          const SizedBox(height: NexoraSpace.lg),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () => showActionMessage(
                context,
                'Brief opening will be available for verified freelance users.',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: NexoraColors.cyan,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Text(match >= 95 ? 'Open brief' : 'Apply'),
            ),
          ),
        ],
      ),
    );
  }
}

class FreelanceIconBox extends StatelessWidget {
  const FreelanceIconBox({super.key, required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 74,
      height: 74,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .46)),
      ),
      child: Icon(icon, color: color, size: 34),
    );
  }
}

class FreelanceSignal extends StatelessWidget {
  const FreelanceSignal({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: NexoraColors.cyan, size: 26),
        const SizedBox(width: NexoraSpace.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: LinkTone.text(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                body,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: LinkTone.muted(context),
                  fontSize: 11,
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

class FreelanceMatchRing extends StatelessWidget {
  const FreelanceMatchRing({super.key, required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(
        children: [
          SizedBox(
            width: 62,
            height: 62,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: value / 100,
                  strokeWidth: 7,
                  backgroundColor: LinkTone.line(context),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF8BD36B)),
                ),
                Text(
                  '$value%',
                  style: TextStyle(
                    color: LinkTone.text(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: NexoraSpace.xs),
          const Text(
            'Match',
            style: TextStyle(
              color: Color(0xFF8BD36B),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class FreelanceFact extends StatelessWidget {
  const FreelanceFact({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: NexoraColors.cyan, size: 19),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: LinkTone.text(context),
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: LinkTone.muted(context),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class FreelanceTrustStrip extends StatelessWidget {
  const FreelanceTrustStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: const Row(
        children: [
          Expanded(
            child: FreelanceSignal(
              icon: Icons.shield_rounded,
              title: 'Student-first',
              body: 'Safe and fair',
            ),
          ),
          SizedBox(width: NexoraSpace.sm),
          Expanded(
            child: FreelanceSignal(
              icon: Icons.verified_rounded,
              title: 'Verified work',
              body: 'Build trust',
            ),
          ),
          SizedBox(width: NexoraSpace.sm),
          Expanded(
            child: FreelanceSignal(
              icon: Icons.groups_rounded,
              title: 'Client-ready',
              body: 'Stand out',
            ),
          ),
        ],
      ),
    );
  }
}
