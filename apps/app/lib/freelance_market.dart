part of 'main.dart';

// ───────────────────────── shared helpers ─────────────────────────

String _httpsOrEmpty(dynamic value) {
  final text = (value ?? '').toString().trim();
  return text.startsWith('https://') && text.length <= 500 ? text : '';
}

// Mirrors a safe subset of the user's profile into public_profiles/{uid} so
// posters/buyers can view who they are working with. Never copies email/phone.
Future<void> upsertPublicProfile() async {
  try {
    final snap = await currentUserDoc().get();
    final data = snap.data() ?? const {};
    await FirebaseFirestore.instance
        .collection('public_profiles')
        .doc(currentUid)
        .set({
          'uid': currentUid,
          'displayName': cleanText(
            (data['displayName'] ?? currentUserName).toString(),
            maxLength: 80,
          ),
          'headline': cleanText(
            (data['headline'] ?? '').toString(),
            maxLength: 160,
          ),
          'about': cleanText((data['about'] ?? '').toString(), maxLength: 500),
          'skills': ((data['skills'] as List?) ?? const [])
              .take(30)
              .map((e) => e.toString())
              .toList(),
          'photoUrl': (data['photoUrl'] ?? '').toString(),
          'portfolioUrl': _httpsOrEmpty(data['portfolioUrl']),
          'githubUrl': _httpsOrEmpty(data['githubUrl']),
          'linkedinUrl': _httpsOrEmpty(data['linkedinUrl']),
          'projects': ((data['projects'] as List?) ?? const [])
              .take(30)
              .toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  } catch (_) {
    // Best-effort; a missing public profile only degrades the viewer experience.
  }
}

// Saves a Find Work gig to the viewer's saved_gigs. Only Firestore-backed gigs
// (with a jobId) can be saved.
Future<void> saveGig(BuildContext context, FreelanceWorkItem item) async {
  if (item.jobId == null) {
    showActionMessage(
      context,
      'Preview listings are read-only.',
      kind: ActionMessageKind.info,
    );
    return;
  }
  try {
    await currentUserDoc().collection('saved_gigs').doc(item.jobId).set({
      'jobId': item.jobId,
      'title': cleanText(item.title, maxLength: 140),
      'client': cleanText(item.client, maxLength: 120),
      'category': cleanText(item.category, maxLength: 80),
      'budget': cleanText(item.budget, maxLength: 80),
      'duration': cleanText(item.duration, maxLength: 80),
      'externalUrl': _httpsOrEmpty(item.externalUrl),
      'sourceType': item.sourceType,
      'savedAt': FieldValue.serverTimestamp(),
    });
    if (context.mounted) showActionMessage(context, 'Saved to your gigs.');
  } catch (error) {
    if (context.mounted) showSaveError(context, error);
  }
}

// Returns a deterministic thread id for a pair (+ optional context) and creates
// the thread doc if it does not exist yet.
Future<String> openOrCreateThread({
  required String otherUid,
  required String otherName,
  String subject = '',
  String contextType = '',
  String contextId = '',
}) async {
  final ids = [currentUid, otherUid]..sort();
  final base = ids.join('_');
  final threadId = contextId.isEmpty ? base : '${base}_$contextId';
  final ref = FirebaseFirestore.instance.collection('threads').doc(threadId);
  final snap = await ref.get();
  if (!snap.exists) {
    await ref.set({
      'participants': ids,
      'participantNames': {
        currentUid: cleanText(currentUserName, maxLength: 80),
        otherUid: cleanText(otherName, maxLength: 80),
      },
      'subject': cleanText(subject, maxLength: 160),
      'contextType': cleanText(contextType, maxLength: 40),
      'contextId': cleanText(contextId, maxLength: 160),
      'lastMessage': '',
      'lastSenderUid': '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
  return threadId;
}

Future<void> openThreadWith(
  BuildContext context, {
  required String otherUid,
  required String otherName,
  String subject = '',
  String contextType = '',
  String contextId = '',
}) async {
  if (otherUid == currentUid || otherUid.isEmpty) {
    showActionMessage(context, 'Messaging is unavailable for this contact.');
    return;
  }
  if (!await ensureVerifiedStudent(context)) return;
  try {
    final threadId = await openOrCreateThread(
      otherUid: otherUid,
      otherName: otherName,
      subject: subject,
      contextType: contextType,
      contextId: contextId,
    );
    if (context.mounted) {
      openLinkPage(
        context,
        MessageThreadPage(threadId: threadId, title: otherName),
      );
    }
  } catch (error) {
    if (context.mounted) showSaveError(context, error);
  }
}

// Colour for a request/application status chip.
String prettyStatus(String status) {
  if (status.isEmpty) return 'Requested';
  return status
      .split('_')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

const kServiceRequestStatuses = [
  'requested',
  'accepted',
  'in_progress',
  'completed',
  'declined',
];

const kApplicationStatuses = [
  'Applied',
  'Shortlisted',
  'Hired',
  'Completed',
  'Declined',
];

// ───────────────────────── safety: report + block ─────────────────────────

Future<void> reportContent(
  BuildContext context, {
  required String targetType,
  required String targetId,
  String reason = '',
}) async {
  if (!await ensureVerifiedStudent(context)) return;
  if (!context.mounted) return;
  try {
    await reportsCollection.add({
      'uid': currentUid,
      'targetType': cleanText(targetType, maxLength: 40),
      'targetId': cleanText(targetId, maxLength: 160),
      'reason': cleanText(
        reason.isEmpty ? 'Reported from app' : reason,
        maxLength: 1000,
      ),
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

Future<void> blockUser(
  BuildContext context, {
  required String uid,
  required String name,
}) async {
  if (uid.isEmpty || uid == currentUid) return;
  final ok = await confirmDestructive(
    context,
    title: 'Block $name?',
    message:
        'You will no longer see messages or conversations from this person.',
    confirmLabel: 'Block',
  );
  if (!ok) return;
  try {
    await currentUserDoc().collection('blocks').doc(uid).set({
      'blockedUid': uid,
      'blockedName': cleanText(name, maxLength: 120),
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (context.mounted) showActionMessage(context, '$name blocked.');
  } catch (error) {
    if (context.mounted) showSaveError(context, error);
  }
}

// Report / Block action sheet shown from messaging, requests, and reviews.
Future<void> showSafetySheet(
  BuildContext context, {
  required String otherUid,
  required String otherName,
  required String targetType,
  required String targetId,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: NexoraColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: NexoraSpace.xs),
            ListTile(
              leading: const Icon(
                Icons.flag_outlined,
                color: NexoraColors.danger,
              ),
              title: const Text(
                'Report',
                style: TextStyle(
                  color: NexoraColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: const Text(
                'Flag this for admin review',
                style: TextStyle(color: NexoraColors.muted),
              ),
              onTap: () {
                Navigator.of(sheetContext).pop();
                reportContent(
                  context,
                  targetType: targetType,
                  targetId: targetId,
                  reason: 'Reported $otherName',
                );
              },
            ),
            if (otherUid.isNotEmpty && otherUid != currentUid)
              ListTile(
                leading: const Icon(
                  Icons.block_rounded,
                  color: NexoraColors.danger,
                ),
                title: Text(
                  'Block $otherName',
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: const Text(
                  'Hide their messages and conversations',
                  style: TextStyle(color: NexoraColors.muted),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  blockUser(context, uid: otherUid, name: otherName);
                },
              ),
            const SizedBox(height: NexoraSpace.xs),
          ],
        ),
      );
    },
  );
}

// ───────────────────────── market hub ─────────────────────────

class FreelanceMarketHub extends StatelessWidget {
  const FreelanceMarketHub({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = <(String, IconData, Widget)>[
      (
        'Browse Services',
        Icons.storefront_outlined,
        const ServicesMarketPage(),
      ),
      ('Requests', Icons.assignment_outlined, const RequestsPage()),
      ('Activity', Icons.notifications_none_rounded, const ActivityHubPage()),
      ('Saved Gigs', Icons.bookmark_outline_rounded, const SavedGigsPage()),
    ];
    return Row(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0) const SizedBox(width: NexoraSpace.xs),
          Expanded(
            child: InkWell(
              onTap: () => openLinkPage(context, entries[i].$3),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 6,
                ),
                decoration: BoxDecoration(
                  color: NexoraColors.surfaceStrong,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NexoraColors.line),
                ),
                child: Column(
                  children: [
                    Icon(entries[i].$2, color: NexoraColors.accent, size: 20),
                    const SizedBox(height: NexoraSpace.xs),
                    Text(
                      entries[i].$1,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: const TextStyle(
                        color: NexoraColors.text,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ───────────────────────── services marketplace ─────────────────────────

class ServicesMarketPage extends StatefulWidget {
  const ServicesMarketPage({super.key});

  @override
  State<ServicesMarketPage> createState() => _ServicesMarketPageState();
}

class _ServicesMarketPageState extends State<ServicesMarketPage> {
  String? categoryFilter;
  final searchController = TextEditingController();
  bool sortByPrice = false;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = searchController.text.trim().toLowerCase();
    return FreelanceSubPage(
      title: 'Browse Services',
      subtitle:
          'Service packs published by other students. Payment is arranged '
          'off-platform between you and the seller.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search services...',
                    hintStyle: const TextStyle(color: Color(0xFF9AA6BB)),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: NexoraColors.muted,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: NexoraColors.surfaceStrong,
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(NexoraRadius.control),
                      borderSide: const BorderSide(color: NexoraColors.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(NexoraRadius.control),
                      borderSide: const BorderSide(color: NexoraColors.accent),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: NexoraSpace.xs),
              FreelanceFilterChip(
                label: sortByPrice ? 'Price' : 'Recent',
                active: true,
                onTap: () => setState(() => sortByPrice = !sortByPrice),
              ),
            ],
          ),
          const SizedBox(height: NexoraSpace.smd),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FreelanceFilterChip(
                  label: 'All',
                  active: categoryFilter == null,
                  onTap: () => setState(() => categoryFilter = null),
                ),
                const SizedBox(width: NexoraSpace.xs),
                for (final category in kFreelanceCategories) ...[
                  FreelanceFilterChip(
                    label: category,
                    active: categoryFilter == category,
                    onTap: () => setState(() => categoryFilter = category),
                  ),
                  const SizedBox(width: NexoraSpace.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: NexoraSpace.lg),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: sharedAppStream(
              'market_service_packs',
              () => FirebaseFirestore.instance
                  .collectionGroup('service_packs')
                  .where('status', isEqualTo: 'active')
                  .limit(80)
                  .snapshots(),
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingList(count: 3);
              }
              final docs = [...?snapshot.data?.docs].where((d) {
                final sellerUid = d.reference.parent.parent?.id;
                if (sellerUid == currentUid) return false; // hide own packs
                final data = d.data();
                if (categoryFilter != null &&
                    (data['category'] ?? '') != categoryFilter) {
                  return false;
                }
                if (query.isEmpty) return true;
                final tags = ((data['tags'] as List?) ?? const []).join(' ');
                return '${data['title']} ${data['category']} ${data['description']} $tags'
                    .toLowerCase()
                    .contains(query);
              }).toList();
              docs.sort((a, b) {
                if (sortByPrice) {
                  final pa = (a.data()['price'] as num?) ?? 0;
                  final pb = (b.data()['price'] as num?) ?? 0;
                  return pa.compareTo(pb);
                }
                final at = a.data()['updatedAt'];
                final bt = b.data()['updatedAt'];
                if (at is Timestamp && bt is Timestamp) return bt.compareTo(at);
                return 0;
              });
              if (docs.isEmpty) {
                return const RevampSurface(
                  child: Text(
                    'No published services yet. Be the first — create a service pack.',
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
                    ServiceMarketCard(
                      data: doc.data(),
                      sellerUid: doc.reference.parent.parent!.id,
                      servicePackId: doc.id,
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

class ServiceMarketCard extends StatelessWidget {
  const ServiceMarketCard({
    super.key,
    required this.data,
    required this.sellerUid,
    required this.servicePackId,
  });

  final Map<String, dynamic> data;
  final String sellerUid;
  final String servicePackId;

  @override
  Widget build(BuildContext context) {
    final category = (data['category'] ?? 'Other').toString();
    final price = data['price'];
    return InkWell(
      onTap: () => openLinkPage(
        context,
        ServicePackDetailPage(
          data: data,
          sellerUid: sellerUid,
          servicePackId: servicePackId,
        ),
      ),
      borderRadius: BorderRadius.circular(NexoraRadius.feature),
      child: RevampSurface(
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: freelanceCategoryColor(category).withValues(alpha: .18),
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
              child: Icon(
                freelanceCategoryIcon(category),
                color: freelanceCategoryColor(category),
              ),
            ),
            const SizedBox(width: NexoraSpace.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (data['title'] ?? 'Service').toString(),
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
                    '$category · ${(data['deliveryTime'] ?? 'Flexible')}',
                    style: const TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SellerRatingBadge(uid: sellerUid),
                ],
              ),
            ),
            if (price is num && price > 0)
              Text(
                'Rs ${price.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: NexoraColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Compact average-rating badge for a seller, fetched once (not a live stream)
// to keep list rendering light.
class SellerRatingBadge extends StatelessWidget {
  const SellerRatingBadge({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection('reviews')
          .where('subjectUid', isEqualTo: uid)
          .limit(50)
          .get(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? const [];
        if (docs.isEmpty) return const SizedBox.shrink();
        final avg =
            docs
                .map((d) => (d.data()['rating'] as num?)?.toDouble() ?? 0)
                .fold<double>(0, (a, b) => a + b) /
            docs.length;
        return Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.star_rounded,
                color: NexoraColors.warning,
                size: 13,
              ),
              const SizedBox(width: NexoraSpace.xxs),
              Text(
                '${avg.toStringAsFixed(1)} (${docs.length})',
                style: const TextStyle(
                  color: NexoraColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ServicePackDetailPage extends StatelessWidget {
  const ServicePackDetailPage({
    super.key,
    required this.data,
    required this.sellerUid,
    required this.servicePackId,
  });

  final Map<String, dynamic> data;
  final String sellerUid;
  final String servicePackId;

  @override
  Widget build(BuildContext context) {
    final title = (data['title'] ?? 'Service').toString();
    final category = (data['category'] ?? 'Other').toString();
    final price = data['price'];
    final deliverables = ((data['deliverables'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();
    final tags = ((data['tags'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();
    final sellerName = (data['sellerName'] ?? 'Seller').toString();
    final isOwn = sellerUid == currentUid;
    return FreelanceSubPage(
      eyebrow: 'SERVICE',
      title: 'Service Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RevampSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$category · Delivery ${(data['deliveryTime'] ?? 'Flexible')}',
                  style: const TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (price is num && price > 0) ...[
                  const SizedBox(height: NexoraSpace.sm),
                  Text(
                    'From Rs ${price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: NexoraColors.accent,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
          if ((data['description'] ?? '').toString().trim().isNotEmpty)
            FreelanceBriefSection(
              icon: Icons.article_outlined,
              title: 'About this service',
              body: data['description'].toString(),
            ),
          if (deliverables.isNotEmpty) ...[
            const SizedBox(height: NexoraSpace.smd),
            FreelanceBriefSection(
              icon: Icons.fact_check_outlined,
              title: 'Deliverables',
              bullets: deliverables,
            ),
          ],
          if (tags.isNotEmpty) ...[
            const SizedBox(height: NexoraSpace.smd),
            FreelanceBriefSection(
              icon: Icons.sell_outlined,
              title: 'Skills',
              chips: tags,
            ),
          ],
          const SizedBox(height: NexoraSpace.smd),
          InkWell(
            onTap: () => openLinkPage(
              context,
              FreelancerPublicProfilePage(
                uid: sellerUid,
                fallbackName: sellerName,
              ),
            ),
            borderRadius: BorderRadius.circular(14),
            child: const RevampSurface(
              child: Row(
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    color: NexoraColors.accent,
                  ),
                  SizedBox(width: NexoraSpace.sm),
                  Expanded(
                    child: Text(
                      'View seller profile',
                      style: TextStyle(
                        color: NexoraColors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: NexoraColors.muted),
                ],
              ),
            ),
          ),
          const SizedBox(height: NexoraSpace.lg),
          if (!isOwn)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => openThreadWith(
                      context,
                      otherUid: sellerUid,
                      otherName: sellerName,
                      subject: title,
                      contextType: 'service',
                      contextId: servicePackId,
                    ),
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: const Text('Message'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: NexoraColors.accent,
                      side: const BorderSide(color: NexoraColors.accent),
                      minimumSize: const Size.fromHeight(50),
                    ),
                  ),
                ),
                const SizedBox(width: NexoraSpace.sm),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => openLinkPage(
                      context,
                      RequestServicePage(
                        sellerUid: sellerUid,
                        sellerName: sellerName,
                        servicePackId: servicePackId,
                        serviceTitle: title,
                      ),
                    ),
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Request service'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NexoraColors.accent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size.fromHeight(50),
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: NexoraSpace.sm),
          const MarketPaymentNote(),
        ],
      ),
    );
  }
}

class MarketPaymentNote extends StatelessWidget {
  const MarketPaymentNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: NexoraColors.accent.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(NexoraRadius.control),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: NexoraColors.accent,
            size: 18,
          ),
          SizedBox(width: NexoraSpace.sm),
          Expanded(
            child: Text(
              'Nexora does not process payments. Any amount shown is for reference '
              'only — arrange payment directly with the other person.',
              style: TextStyle(
                color: NexoraColors.muted,
                fontSize: 11,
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

class RequestServicePage extends StatefulWidget {
  const RequestServicePage({
    super.key,
    required this.sellerUid,
    required this.sellerName,
    required this.servicePackId,
    required this.serviceTitle,
  });

  final String sellerUid;
  final String sellerName;
  final String servicePackId;
  final String serviceTitle;

  @override
  State<RequestServicePage> createState() => _RequestServicePageState();
}

class _RequestServicePageState extends State<RequestServicePage> {
  final scopeController = TextEditingController();
  final attachmentController = TextEditingController();
  final amountController = TextEditingController();
  String timeline = '1 week';
  bool submitting = false;

  @override
  void dispose() {
    scopeController.dispose();
    attachmentController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (scopeController.text.trim().isEmpty) {
      showActionMessage(context, 'Describe what you need before sending.');
      return;
    }
    if (!await ensureVerifiedStudent(context)) return;
    final amountDigits = amountController.text.replaceAll(
      RegExp(r'[^0-9.]'),
      '',
    );
    final amount = (double.tryParse(amountDigits) ?? 0).clamp(0, 1000000);
    setState(() => submitting = true);
    try {
      await upsertPublicProfile();
      await FirebaseFirestore.instance.collection('service_requests').add({
        'servicePackId': widget.servicePackId,
        'serviceTitle': cleanText(widget.serviceTitle, maxLength: 160),
        'sellerUid': widget.sellerUid,
        'sellerName': cleanText(widget.sellerName, maxLength: 120),
        'buyerUid': currentUid,
        'buyerName': cleanText(currentUserName, maxLength: 120),
        'scope': cleanText(scopeController.text, maxLength: 1000),
        'timeline': cleanText(timeline, maxLength: 80),
        'attachmentUrl': _httpsOrEmpty(attachmentController.text),
        'agreedAmount': amount,
        'status': 'requested',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      showActionMessage(context, 'Request sent.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      eyebrow: 'SERVICE',
      title: 'Request Service',
      subtitle: widget.serviceTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostFormInput(
            label: 'What do you need?',
            hint: 'Describe the scope, references and expectations',
            controller: scopeController,
            required: true,
            maxLines: 5,
          ),
          const SizedBox(height: NexoraSpace.md),
          _ServiceSelectBox(
            label: 'Timeline',
            value: timeline,
            icon: Icons.schedule_rounded,
            required: true,
            onTap: () async {
              final picked = await showFreelancePicker(
                context,
                title: 'Timeline',
                options: kFreelanceDeliveryOptions,
                selected: timeline,
              );
              if (picked != null) setState(() => timeline = picked);
            },
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Reference link (optional, https)',
            hint: 'https://...',
            controller: attachmentController,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Proposed amount (INR, info only)',
            hint: 'e.g. 1,500',
            controller: amountController,
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: submitting ? null : submit,
            icon: const Icon(Icons.send_rounded),
            label: Text(submitting ? 'Sending...' : 'Send request'),
            style: ElevatedButton.styleFrom(
              backgroundColor: NexoraColors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size.fromHeight(52),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
          const MarketPaymentNote(),
        ],
      ),
    );
  }
}

// ───────────────────────── requests (received / sent) ─────────────────────────

class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: const NexoraTabbedPageShell(
        title: 'Requests',
        tabs: ['Received', 'Sent'],
        children: [
          _RequestsList(asSeller: true),
          _RequestsList(asSeller: false),
        ],
      ),
    );
  }
}

class _RequestsList extends StatelessWidget {
  const _RequestsList({required this.asSeller});

  final bool asSeller;

  @override
  Widget build(BuildContext context) {
    final field = asSeller ? 'sellerUid' : 'buyerUid';
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: sharedAppStream(
        'service_requests/$field/$currentUid',
        () => FirebaseFirestore.instance
            .collection('service_requests')
            .where(field, isEqualTo: currentUid)
            .snapshots(),
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(NexoraSpace.page),
            child: NexoraStateCard(
              icon: Icons.cloud_off_rounded,
              title: 'Requests unavailable',
              body: 'Check your connection and try again.',
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(18),
            child: LoadingList(count: 3),
          );
        }
        final docs = [...?snapshot.data?.docs];
        docs.sort((a, b) {
          final at = a.data()['createdAt'];
          final bt = b.data()['createdAt'];
          if (at is Timestamp && bt is Timestamp) return bt.compareTo(at);
          return 0;
        });
        if (docs.isEmpty) {
          return Center(
            child: Text(
              asSeller
                  ? 'No incoming requests yet.'
                  : 'You have not requested any service yet.',
              style: const TextStyle(
                color: NexoraColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            for (final doc in docs) ...[
              ServiceRequestCard(
                requestId: doc.id,
                data: doc.data(),
                asSeller: asSeller,
              ),
              const SizedBox(height: NexoraSpace.smd),
            ],
          ],
        );
      },
    );
  }
}

class ServiceRequestCard extends StatelessWidget {
  const ServiceRequestCard({
    super.key,
    required this.requestId,
    required this.data,
    required this.asSeller,
  });

  final String requestId;
  final Map<String, dynamic> data;
  final bool asSeller;

  Future<void> _setStatus(BuildContext context, String status) async {
    try {
      await FirebaseFirestore.instance
          .collection('service_requests')
          .doc(requestId)
          .update({
            'status': status,
            'updatedAt': FieldValue.serverTimestamp(),
          });
      if (context.mounted) showActionMessage(context, 'Marked $status.');
    } catch (error) {
      if (context.mounted) showSaveError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = (data['status'] ?? 'requested').toString();
    final otherName =
        (asSeller ? data['buyerName'] : data['sellerName'] ?? 'User')
            .toString();
    final otherUid = (asSeller ? data['buyerUid'] : data['sellerUid'] ?? '')
        .toString();
    final amount = data['agreedAmount'];
    return RevampSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  (data['serviceTitle'] ?? 'Service').toString(),
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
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
                  prettyStatus(status),
                  style: TextStyle(
                    color: statusColor(status),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${asSeller ? 'From' : 'To'} $otherName · ${data['timeline'] ?? 'Flexible'}',
            style: const TextStyle(
              color: NexoraColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if ((data['scope'] ?? '').toString().trim().isNotEmpty) ...[
            const SizedBox(height: NexoraSpace.xs),
            Text(
              data['scope'].toString(),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (amount is num && amount > 0) ...[
            const SizedBox(height: NexoraSpace.xs),
            Text(
              'Proposed: Rs ${amount.toStringAsFixed(0)} (info only)',
              style: const TextStyle(
                color: NexoraColors.accent,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: NexoraSpace.smd),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => openThreadWith(
                    context,
                    otherUid: otherUid,
                    otherName: otherName,
                    subject: (data['serviceTitle'] ?? '').toString(),
                    contextType: 'service_request',
                    contextId: requestId,
                  ),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
                  label: const Text('Message'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: NexoraColors.accent,
                    side: const BorderSide(color: NexoraColors.line),
                  ),
                ),
              ),
              const SizedBox(width: NexoraSpace.sm),
              if (asSeller)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final picked = await showFreelancePicker(
                        context,
                        title: 'Update status',
                        options: kServiceRequestStatuses
                            .map(prettyStatus)
                            .toList(),
                        selected: prettyStatus(status),
                      );
                      if (picked != null && context.mounted) {
                        final raw = kServiceRequestStatuses.firstWhere(
                          (s) => prettyStatus(s) == picked,
                          orElse: () => status,
                        );
                        await _setStatus(context, raw);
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
                )
              else if (status == 'requested')
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _setStatus(context, 'cancelled'),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Cancel'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: NexoraColors.danger,
                      side: const BorderSide(color: NexoraColors.line),
                    ),
                  ),
                ),
            ],
          ),
          if (status == 'completed') ...[
            const SizedBox(height: NexoraSpace.xs),
            TextButton.icon(
              onPressed: () => openLinkPage(
                context,
                LeaveReviewPage(
                  subjectUid: otherUid,
                  subjectName: otherName,
                  contextType: 'service_request',
                  contextId: requestId,
                ),
              ),
              icon: const Icon(Icons.star_outline_rounded, size: 16),
              label: const Text('Leave a review'),
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────── application detail (timeline) ─────────────────────────

class ApplicationDetailPage extends StatelessWidget {
  const ApplicationDetailPage({super.key, required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final status = (data['status'] ?? 'Applied').toString();
    final stages = ['Applied', 'Shortlisted', 'Hired', 'Completed'];
    final isDeclined = status == 'Declined';
    final currentIndex = stages.indexOf(status);
    return FreelanceSubPage(
      eyebrow: 'APPLICATION',
      title: (data['jobTitle'] ?? 'Application').toString(),
      subtitle: (data['clientName'] ?? '').toString(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RevampSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Progress',
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: NexoraSpace.smd),
                if (isDeclined)
                  Row(
                    children: const [
                      Icon(Icons.cancel_outlined, color: NexoraColors.danger),
                      SizedBox(width: NexoraSpace.sm),
                      Text(
                        'This application was declined.',
                        style: TextStyle(
                          color: NexoraColors.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  )
                else
                  for (var i = 0; i < stages.length; i++)
                    _TimelineRow(
                      label: stages[i],
                      done: i <= currentIndex,
                      isLast: i == stages.length - 1,
                    ),
              ],
            ),
          ),
          if ((data['proposalText'] ?? '').toString().trim().isNotEmpty) ...[
            const SizedBox(height: NexoraSpace.smd),
            FreelanceBriefSection(
              icon: Icons.description_outlined,
              title: 'Your proposal',
              body: data['proposalText'].toString(),
            ),
          ],
          if ((data['portfolioUrl'] ?? '').toString().startsWith(
            'https://',
          )) ...[
            const SizedBox(height: NexoraSpace.smd),
            RevampSmallButton(
              label: 'Open portfolio link',
              icon: Icons.link_rounded,
              onTap: () => openExternalUri(
                context,
                Uri.parse(data['portfolioUrl'].toString()),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.label,
    required this.done,
    required this.isLast,
  });

  final String label;
  final bool done;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = done ? NexoraColors.success : NexoraColors.muted;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              done ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: color,
              size: 20,
            ),
            if (!isLast)
              Container(width: 2, height: 22, color: NexoraColors.line),
          ],
        ),
        const SizedBox(width: NexoraSpace.smd),
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Text(
            label,
            style: TextStyle(
              color: done ? NexoraColors.text : NexoraColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── public profile + reviews ─────────────────────────

class FreelancerPublicProfilePage extends StatelessWidget {
  const FreelancerPublicProfilePage({
    super.key,
    required this.uid,
    this.fallbackName = 'User',
  });

  final String uid;
  final String fallbackName;

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      eyebrow: 'PROFILE',
      title: fallbackName,
      trailing: uid == currentUid
          ? null
          : PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert_rounded,
                color: NexoraColors.text,
              ),
              color: NexoraColors.surfaceStrong,
              onSelected: (value) {
                if (value == 'message') {
                  openThreadWith(
                    context,
                    otherUid: uid,
                    otherName: fallbackName,
                    contextType: 'profile',
                  );
                } else {
                  showSafetySheet(
                    context,
                    otherUid: uid,
                    otherName: fallbackName,
                    targetType: 'profile',
                    targetId: uid,
                  );
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'message', child: Text('Message')),
                PopupMenuItem(value: 'safety', child: Text('Report or block')),
              ],
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            future: FirebaseFirestore.instance
                .collection('public_profiles')
                .doc(uid)
                .get(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingList(count: 2);
              }
              final data = snapshot.data?.data();
              if (data == null) {
                return const RevampSurface(
                  child: Text(
                    'This user has not set up a public profile yet.',
                    style: TextStyle(
                      color: NexoraColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }
              final skills = ((data['skills'] as List?) ?? const [])
                  .map((e) => e.toString())
                  .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RevampSurface(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (data['displayName'] ?? fallbackName).toString(),
                          style: const TextStyle(
                            color: NexoraColors.text,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if ((data['headline'] ?? '').toString().isNotEmpty) ...[
                          const SizedBox(height: NexoraSpace.xxs),
                          Text(
                            data['headline'].toString(),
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
                  if ((data['about'] ?? '').toString().trim().isNotEmpty) ...[
                    const SizedBox(height: NexoraSpace.smd),
                    FreelanceBriefSection(
                      icon: Icons.person_outline_rounded,
                      title: 'About',
                      body: data['about'].toString(),
                    ),
                  ],
                  if (skills.isNotEmpty) ...[
                    const SizedBox(height: NexoraSpace.smd),
                    FreelanceBriefSection(
                      icon: Icons.sell_outlined,
                      title: 'Skills',
                      chips: skills,
                    ),
                  ],
                  for (final field in const [
                    ('portfolioUrl', 'Portfolio'),
                    ('githubUrl', 'GitHub'),
                    ('linkedinUrl', 'LinkedIn'),
                  ])
                    if ((data[field.$1] ?? '').toString().startsWith(
                      'https://',
                    ))
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: RevampSmallButton(
                          label: 'Open ${field.$2}',
                          icon: Icons.link_rounded,
                          onTap: () => openExternalUri(
                            context,
                            Uri.parse(data[field.$1].toString()),
                          ),
                        ),
                      ),
                ],
              );
            },
          ),
          const SizedBox(height: NexoraSpace.lg),
          const Text(
            'Reviews',
            style: TextStyle(
              color: NexoraColors.text,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.sm),
          ReviewsList(subjectUid: uid),
        ],
      ),
    );
  }
}

class ReviewsList extends StatelessWidget {
  const ReviewsList({super.key, required this.subjectUid});

  final String subjectUid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: sharedAppStream(
        'reviews/$subjectUid',
        () => FirebaseFirestore.instance
            .collection('reviews')
            .where('subjectUid', isEqualTo: subjectUid)
            .limit(50)
            .snapshots(),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const LoadingList(count: 2);
        }
        final docs = [...?snapshot.data?.docs];
        if (docs.isEmpty) {
          return const RevampSurface(
            child: Text(
              'No reviews yet.',
              style: TextStyle(
                color: NexoraColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }
        final avg =
            docs
                .map((d) => (d.data()['rating'] as num?)?.toDouble() ?? 0)
                .fold<double>(0, (a, b) => a + b) /
            docs.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: NexoraColors.warning,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  '${avg.toStringAsFixed(1)} · ${docs.length} review(s)',
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: NexoraSpace.sm),
            for (final doc in docs) ...[
              Builder(
                builder: (_) {
                  final data = doc.data();
                  final rating = (data['rating'] as num?)?.toInt() ?? 0;
                  return RevampSurface(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            for (var i = 0; i < 5; i++)
                              Icon(
                                i < rating
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                color: NexoraColors.warning,
                                size: 16,
                              ),
                            const SizedBox(width: NexoraSpace.xs),
                            Expanded(
                              child: Text(
                                (data['authorName'] ?? 'Anonymous').toString(),
                                style: const TextStyle(
                                  color: NexoraColors.muted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if ((data['text'] ?? '')
                            .toString()
                            .trim()
                            .isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            data['text'].toString(),
                            style: const TextStyle(
                              color: NexoraColors.text,
                              fontSize: 12,
                              height: 1.35,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: NexoraSpace.sm),
            ],
          ],
        );
      },
    );
  }
}

class LeaveReviewPage extends StatefulWidget {
  const LeaveReviewPage({
    super.key,
    required this.subjectUid,
    required this.subjectName,
    required this.contextType,
    required this.contextId,
  });

  final String subjectUid;
  final String subjectName;
  final String contextType;
  final String contextId;

  @override
  State<LeaveReviewPage> createState() => _LeaveReviewPageState();
}

class _LeaveReviewPageState extends State<LeaveReviewPage> {
  int rating = 5;
  final textController = TextEditingController();
  bool submitting = false;

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (widget.subjectUid == currentUid || widget.subjectUid.isEmpty) {
      showActionMessage(context, 'You cannot review this user.');
      return;
    }
    if (!await ensureVerifiedStudent(context)) return;
    setState(() => submitting = true);
    try {
      await FirebaseFirestore.instance.collection('reviews').add({
        'subjectUid': widget.subjectUid,
        'authorUid': currentUid,
        'authorName': cleanText(currentUserName, maxLength: 120),
        'rating': rating,
        'text': cleanText(textController.text, maxLength: 1000),
        'contextType': cleanText(widget.contextType, maxLength: 40),
        'contextId': cleanText(widget.contextId, maxLength: 160),
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      showActionMessage(context, 'Review posted.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      eyebrow: 'REVIEW',
      title: 'Review ${widget.subjectName}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rating',
            style: TextStyle(
              color: NexoraColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.xs),
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  onPressed: () => setState(() => rating = i),
                  icon: Icon(
                    i <= rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: NexoraColors.warning,
                    size: 30,
                  ),
                ),
            ],
          ),
          const SizedBox(height: NexoraSpace.xs),
          PostFormInput(
            label: 'Your review',
            hint: 'How was working together?',
            controller: textController,
            maxLines: 5,
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: submitting ? null : submit,
            icon: const Icon(Icons.send_rounded),
            label: Text(submitting ? 'Posting...' : 'Post review'),
            style: ElevatedButton.styleFrom(
              backgroundColor: NexoraColors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size.fromHeight(52),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── activity hub ─────────────────────────

// Unifies notifications (Updates) and conversations (Messages) in one place.
class ActivityHubPage extends StatelessWidget {
  const ActivityHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: const NexoraTabbedPageShell(
        title: 'Activity',
        tabs: ['Updates', 'Messages'],
        children: [_ActivityUpdates(), _ActivityMessages()],
      ),
    );
  }
}

class _ActivityUpdates extends StatelessWidget {
  const _ActivityUpdates();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: watchNotifications(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(18),
            child: LoadingList(count: 4),
          );
        }
        final docs = [...?snapshot.data?.docs];
        docs.sort((a, b) {
          final at = a.data()['createdAt'];
          final bt = b.data()['createdAt'];
          if (at is Timestamp && bt is Timestamp) return bt.compareTo(at);
          return 0;
        });
        if (docs.isEmpty) {
          return const Center(
            child: Text(
              'No updates yet.',
              style: TextStyle(
                color: NexoraColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            for (final doc in docs) ...[
              _ActivityUpdateRow(id: doc.id, data: doc.data()),
              const SizedBox(height: NexoraSpace.sm),
            ],
          ],
        );
      },
    );
  }
}

class _ActivityUpdateRow extends StatelessWidget {
  const _ActivityUpdateRow({required this.id, required this.data});

  final String id;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final read = data['read'] == true;
    return InkWell(
      onTap: () async {
        if (!read) {
          await notificationsCollection().doc(id).update({
            'read': true,
            'readAt': FieldValue.serverTimestamp(),
          });
        }
        if (context.mounted) openNotificationTarget(context, data);
      },
      borderRadius: BorderRadius.circular(NexoraRadius.feature),
      child: RevampSurface(
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: NexoraColors.accent.withValues(alpha: read ? .08 : .16),
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
              child: const Icon(
                Icons.notifications_rounded,
                color: NexoraColors.accent,
                size: 18,
              ),
            ),
            const SizedBox(width: NexoraSpace.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (data['title'] ?? 'Update').toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: NexoraColors.text,
                      fontSize: 14,
                      fontWeight: read ? FontWeight.w600 : FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    (data['body'] ?? '').toString(),
                    maxLines: 2,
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
            if (!read)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: NexoraColors.accent,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActivityMessages extends StatelessWidget {
  const _ActivityMessages();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: watchBlocks(),
      builder: (context, blockSnap) {
        final blocked = {
          for (final b in blockSnap.data?.docs ?? const []) b.id,
        };
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: watchThreads(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(18),
                child: LoadingList(count: 4),
              );
            }
            final docs = [...?snapshot.data?.docs].where((d) {
              final other = ((d.data()['participants'] as List?) ?? const [])
                  .map((e) => e.toString())
                  .firstWhere((p) => p != currentUid, orElse: () => '');
              return !blocked.contains(other);
            }).toList();
            docs.sort((a, b) {
              final at = a.data()['updatedAt'];
              final bt = b.data()['updatedAt'];
              if (at is Timestamp && bt is Timestamp) return bt.compareTo(at);
              return 0;
            });
            if (docs.isEmpty) {
              return const Center(
                child: Text(
                  'No conversations yet.',
                  style: TextStyle(
                    color: NexoraColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                for (final doc in docs) ...[
                  _ThreadRow(threadId: doc.id, data: doc.data()),
                  const SizedBox(height: NexoraSpace.sm),
                ],
              ],
            );
          },
        );
      },
    );
  }
}

// ───────────────────────── messaging ─────────────────────────

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      title: 'Messages',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: watchBlocks(),
        builder: (context, blockSnap) {
          final blocked = {
            for (final b in blockSnap.data?.docs ?? const []) b.id,
          };
          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: watchThreads(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingList(count: 4);
              }
              final docs = [...?snapshot.data?.docs].where((d) {
                final other = ((d.data()['participants'] as List?) ?? const [])
                    .map((e) => e.toString())
                    .firstWhere((p) => p != currentUid, orElse: () => '');
                return !blocked.contains(other);
              }).toList();
              docs.sort((a, b) {
                final at = a.data()['updatedAt'];
                final bt = b.data()['updatedAt'];
                if (at is Timestamp && bt is Timestamp) {
                  return bt.compareTo(at);
                }
                return 0;
              });
              if (docs.isEmpty) {
                return const RevampSurface(
                  child: Text(
                    'No conversations yet. Message a seller or applicant to start one.',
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
                    _ThreadRow(threadId: doc.id, data: doc.data()),
                    const SizedBox(height: NexoraSpace.sm),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ThreadRow extends StatelessWidget {
  const _ThreadRow({required this.threadId, required this.data});

  final String threadId;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final names = (data['participantNames'] as Map?) ?? const {};
    final participants = ((data['participants'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();
    final otherUid = participants.firstWhere(
      (uid) => uid != currentUid,
      orElse: () => '',
    );
    final otherName = (names[otherUid] ?? data['subject'] ?? 'Conversation')
        .toString();
    final last = (data['lastMessage'] ?? '').toString();
    return InkWell(
      onTap: () => openLinkPage(
        context,
        MessageThreadPage(threadId: threadId, title: otherName),
      ),
      borderRadius: BorderRadius.circular(NexoraRadius.feature),
      child: RevampSurface(
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: NexoraColors.accent.withValues(alpha: .18),
              child: Text(
                otherName.isNotEmpty ? otherName[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: NexoraColors.accent,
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
                    otherName,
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
                    last.isEmpty ? 'No messages yet' : last,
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
          ],
        ),
      ),
    );
  }
}

class MessageThreadPage extends StatefulWidget {
  const MessageThreadPage({
    super.key,
    required this.threadId,
    required this.title,
  });

  final String threadId;
  final String title;

  @override
  State<MessageThreadPage> createState() => _MessageThreadPageState();
}

class _MessageThreadPageState extends State<MessageThreadPage> {
  final messageController = TextEditingController();
  bool sending = false;
  String otherUid = '';
  String otherName = '';

  @override
  void initState() {
    super.initState();
    _loadParticipant();
  }

  Future<void> _loadParticipant() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('threads')
          .doc(widget.threadId)
          .get();
      final data = snap.data() ?? const {};
      final participants = ((data['participants'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList();
      final names = (data['participantNames'] as Map?) ?? const {};
      final uid = participants.firstWhere(
        (p) => p != currentUid,
        orElse: () => '',
      );
      if (!mounted) return;
      setState(() {
        otherUid = uid;
        otherName = (names[uid] ?? widget.title).toString();
      });
    } catch (_) {
      // Non-fatal — the safety menu just stays disabled.
    }
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final text = messageController.text.trim();
    if (text.isEmpty) return;
    if (!await ensureVerifiedStudent(context)) return;
    setState(() => sending = true);
    final threadRef = FirebaseFirestore.instance
        .collection('threads')
        .doc(widget.threadId);
    try {
      await threadRef.collection('messages').add({
        'senderUid': currentUid,
        'senderName': cleanText(currentUserName, maxLength: 120),
        'text': cleanText(text, maxLength: 1000),
        'createdAt': FieldValue.serverTimestamp(),
      });
      await threadRef.update({
        'lastMessage': cleanText(text, maxLength: 500),
        'lastSenderUid': currentUid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      messageController.clear();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NexoraFixedPageShell(
      title: widget.title,
      trailing: IconButton(
        onPressed: otherUid.isEmpty
            ? null
            : () => showSafetySheet(
                context,
                otherUid: otherUid,
                otherName: otherName,
                targetType: 'thread',
                targetId: widget.threadId,
              ),
        icon: const Icon(Icons.more_vert_rounded),
        tooltip: 'Report or block',
      ),
      child: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: sharedAppStream(
                'thread_messages/${widget.threadId}',
                () => FirebaseFirestore.instance
                    .collection('threads')
                    .doc(widget.threadId)
                    .collection('messages')
                    .orderBy('createdAt', descending: true)
                    .limit(200)
                    .snapshots(),
              ),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(NexoraSpace.page),
                      child: NexoraStateCard(
                        icon: Icons.cloud_off_rounded,
                        title: 'Messages unavailable',
                        body: 'Check your connection and try again.',
                      ),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = [...?snapshot.data?.docs];
                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'Start the conversation.',
                      style: TextStyle(
                        color: NexoraColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    final mine = data['senderUid'] == currentUid;
                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * .72,
                        ),
                        decoration: BoxDecoration(
                          color: mine
                              ? NexoraColors.accent
                              : NexoraColors.surfaceStrong,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: mine
                                ? NexoraColors.accent
                                : NexoraColors.line,
                          ),
                        ),
                        child: Text(
                          (data['text'] ?? '').toString(),
                          style: TextStyle(
                            color: mine ? Colors.white : NexoraColors.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: const BoxDecoration(
              color: NexoraColors.background,
              border: Border(top: BorderSide(color: NexoraColors.line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    minLines: 1,
                    maxLines: 4,
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Message...',
                      hintStyle: const TextStyle(color: Color(0xFF9AA6BB)),
                      filled: true,
                      fillColor: NexoraColors.surfaceStrong,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(color: NexoraColors.line),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(color: NexoraColors.line),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: NexoraSpace.xs),
                IconButton(
                  onPressed: sending ? null : send,
                  icon: const Icon(Icons.send_rounded),
                  color: Colors.white,
                  style: IconButton.styleFrom(
                    backgroundColor: NexoraColors.accent,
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

// ───────────────────────── saved gigs ─────────────────────────

class SavedGigsPage extends StatelessWidget {
  const SavedGigsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      title: 'Saved Gigs',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: sharedAppStream(
          'saved_gigs/$currentUid',
          () => currentUserDoc().collection('saved_gigs').snapshots(),
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingList(count: 3);
          }
          final docs = [...?snapshot.data?.docs];
          docs.sort((a, b) {
            final at = a.data()['savedAt'];
            final bt = b.data()['savedAt'];
            if (at is Timestamp && bt is Timestamp) return bt.compareTo(at);
            return 0;
          });
          if (docs.isEmpty) {
            return const RevampSurface(
              child: Text(
                'No saved gigs yet. Tap "Save" on a gig in Find Work.',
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
                _SavedGigCard(id: doc.id, data: doc.data()),
                const SizedBox(height: NexoraSpace.smd),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SavedGigCard extends StatelessWidget {
  const _SavedGigCard({required this.id, required this.data});

  final String id;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final category = (data['category'] ?? 'Other').toString();
    final url = (data['externalUrl'] ?? '').toString();
    return RevampSurface(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: freelanceCategoryColor(category).withValues(alpha: .18),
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
                Text(
                  (data['client'] ?? '').toString(),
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
          if (url.startsWith('https://'))
            IconButton(
              onPressed: () => openExternalUri(context, Uri.parse(url)),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              color: NexoraColors.accent,
            ),
          IconButton(
            onPressed: () =>
                currentUserDoc().collection('saved_gigs').doc(id).delete(),
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            color: NexoraColors.danger,
          ),
        ],
      ),
    );
  }
}
