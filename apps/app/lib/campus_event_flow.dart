part of 'main.dart';

const _campusEventErrors = <String, String>{
  'email_not_verified': 'Verify your email before registering.',
  'event_not_found': 'This event is no longer available.',
  'already_registered': 'You are already registered for this event.',
  'registration_not_open': 'Registration is not open for this event.',
  'registration_not_started': 'Registration has not started yet.',
  'registration_closed': 'Registration for this event has closed.',
  'team_registration_required': 'This event requires a team registration.',
  'individual_registration_required':
      'This event only accepts individual registrations.',
  'invalid_invite_code': 'That team invitation code is not valid.',
  'team_full': 'This team has reached its maximum size.',
  'registration_not_found': 'No active registration was found.',
  'invalid_payment_reference': 'Enter a valid UPI transaction ID.',
  'duplicate_payment_reference':
      'That transaction ID has already been submitted.',
  'waitlisted_payment_not_required':
      'Do not pay while you are on the waitlist.',
  'payment_reference_locked':
      'This payment reference can no longer be changed.',
};

String _campusEventError(Object error) {
  final raw = error.toString().replaceFirst('Exception: ', '').trim();
  return _campusEventErrors[raw] ?? raw.replaceAll('_', ' ');
}

/// Route into the registration form only for verified students. The server
/// enforces this too (email_not_verified); gating here sends the user to the
/// fix *before* they invest time filling the form.
Future<void> openCampusRegistration(
  BuildContext context, {
  required String eventId,
  String fallbackTitle = '',
}) async {
  if (!await ensureVerifiedStudent(context)) return;
  if (!context.mounted) return;
  openLinkPage(
    context,
    CampusEventRegistrationPage(eventId: eventId, fallbackTitle: fallbackTitle),
  );
}

Future<Map<String, dynamic>> callCampusEventApi(
  String action,
  Map<String, dynamic> payload,
) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) throw Exception('Sign in to register for this event.');
  final token = await user.getIdToken();
  final response = await http.post(
    Uri.parse('$cloudFunctionsBaseUrl/campusEventApi'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({'action': action, ...payload}),
  );
  final decoded = jsonDecode(response.body);
  final body = decoded is Map
      ? Map<String, dynamic>.from(decoded)
      : <String, dynamic>{};
  if (response.statusCode < 200 ||
      response.statusCode >= 300 ||
      body['ok'] != true) {
    throw Exception((body['error'] ?? 'request_failed').toString());
  }
  return body;
}

DateTime? _campusEventDate(String value) {
  if (value.trim().isEmpty) return null;
  return DateTime.tryParse(value)?.toLocal();
}

String _campusEventDateLabel(String value) {
  final date = _campusEventDate(value);
  if (date == null) return 'Date TBA';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

bool _campusRegistrationOpen(Opportunity item) {
  final deadline = _campusEventDate(item.registrationDeadline);
  return deadline == null || !DateTime.now().isAfter(deadline);
}

Opportunity _campusOpportunityFromEvent(
  DocumentSnapshot<Map<String, dynamic>> doc,
) {
  final data = doc.data() ?? const <String, dynamic>{};
  final category = (data['category'] ?? 'Campus event').toString();
  final slug = (data['slug'] ?? '').toString();
  return Opportunity(
    id: 'campus_${doc.id}',
    logo: 'NX',
    title: (data['title'] ?? 'Campus event').toString(),
    subtitle: (data['organizationName'] ?? 'Campus organizer').toString(),
    tag: category,
    meta: (data['mode'] ?? 'in_person').toString(),
    accent: accentForTag(category),
    focus: (data['summary'] ?? data['description'] ?? '').toString(),
    mode: (data['mode'] ?? 'in_person').toString(),
    eligibility: (data['eligibility'] ?? 'Check organizer rules').toString(),
    website: slug.isEmpty
        ? 'https://tonexora.com/campus-events'
        : 'https://tonexora.com/campus-events/$slug',
    startDate: (data['eventStartAt'] ?? '').toString(),
    endDate: (data['eventEndAt'] ?? data['eventStartAt'] ?? '').toString(),
    source: 'campus_event',
    sourceType: 'campus_event',
    campusEventId: doc.id,
    hostedByNexora: true,
    registrationType: (data['registrationMode'] ?? '').toString(),
    registrationDeadline: (data['registrationCloseAt'] ?? '').toString(),
  );
}

class CampusEventsHomeTile extends StatelessWidget {
  const CampusEventsHomeTile({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Opportunity>>(
      stream: watchAllOpportunities(),
      builder: (context, snapshot) {
        final events = (snapshot.data ?? const <Opportunity>[])
            .where((item) => item.isCampusEvent)
            .toList();
        final openCount = events.where(_campusRegistrationOpen).length;
        events.sort((a, b) {
          final aDate = _campusEventDate(a.startDate);
          final bDate = _campusEventDate(b.startDate);
          if (aDate == null) return 1;
          if (bDate == null) return -1;
          return aDate.compareTo(bDate);
        });
        final nextDate = !snapshot.hasData
            ? 'Loading events…'
            : events.isEmpty
            ? 'New events will appear here'
            : 'Next: ${_campusEventDateLabel(events.first.startDate)}';
        return CarbonGlassCard(
          accent: NexoraColors.cyan,
          onTap: () => openLinkPage(context, const CampusEventsHubPage()),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: NexoraColors.cyan.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(NexoraRadius.feature),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: NexoraColors.cyan,
                  size: 28,
                ),
              ),
              const SizedBox(width: NexoraSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Campus Events',
                            style: TextStyle(
                              color: NexoraColors.text,
                              fontSize: 16,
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
                            color: NexoraColors.cyan.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(
                              NexoraRadius.pill,
                            ),
                          ),
                          child: Text(
                            snapshot.hasData ? '$openCount open' : '— open',
                            style: const TextStyle(
                              color: NexoraColors.cyan,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: NexoraSpace.xxs),
                    const Text(
                      'Competitions, hackathons and workshops',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 12,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      nextDate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: NexoraColors.text,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: NexoraSpace.xs),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: NexoraColors.muted,
                size: 17,
              ),
            ],
          ),
        );
      },
    );
  }
}

class CampusEventsHubPage extends StatefulWidget {
  const CampusEventsHubPage({super.key});

  @override
  State<CampusEventsHubPage> createState() => _CampusEventsHubPageState();
}

class _CampusEventsHubPageState extends State<CampusEventsHubPage> {
  final _search = TextEditingController();
  String _filter = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Opportunity item) {
    final query = _search.text.trim().toLowerCase();
    final haystack = '${item.title} ${item.subtitle} ${item.tag} ${item.mode}'
        .toLowerCase();
    if (query.isNotEmpty && !haystack.contains(query)) return false;
    final tag = item.tag.toLowerCase();
    return switch (_filter) {
      'Competitions' => tag.contains('competition'),
      'Hackathons' => tag.contains('hackathon'),
      'Workshops' => tag.contains('workshop'),
      'Team' => item.registrationType == 'team',
      _ => true,
    };
  }

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      eyebrow: 'NEXORA CAMPUS',
      title: 'Campus Events',
      subtitle:
          'Discover verified campus competitions and register without leaving Nexora.',
      child: StreamBuilder<List<Opportunity>>(
        stream: watchAllOpportunities(),
        builder: (context, eventSnapshot) {
          if (eventSnapshot.connectionState == ConnectionState.waiting &&
              !eventSnapshot.hasData) {
            return const LoadingList(count: 3);
          }
          final allEvents =
              (eventSnapshot.data ?? const <Opportunity>[])
                  .where((item) => item.isCampusEvent)
                  .toList()
                ..sort((a, b) {
                  final aDate = _campusEventDate(a.startDate);
                  final bDate = _campusEventDate(b.startDate);
                  if (aDate == null) return 1;
                  if (bDate == null) return -1;
                  return aDate.compareTo(bDate);
                });
          final visibleEvents = allEvents.where(_matches).toList();
          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: watchApplications(),
            builder: (context, applicationSnapshot) {
              if (applicationSnapshot.connectionState ==
                      ConnectionState.waiting &&
                  !applicationSnapshot.hasData) {
                return const SizedBox.shrink();
              }
              final registrations = (applicationSnapshot.data?.docs ?? [])
                  .where((doc) {
                    final data = doc.data();
                    return (data['source'] == 'campus_event' ||
                            (data['campusEventId'] ?? '')
                                .toString()
                                .isNotEmpty) &&
                        data['status'] != 'Cancelled';
                  })
                  .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CampusEventsHero(
                    openCount: allEvents.where(_campusRegistrationOpen).length,
                    registrationCount: registrations.length,
                  ),
                  const SizedBox(height: NexoraSpace.md),
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Search events or organizers',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.smd),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final filter in const [
                          'All',
                          'Competitions',
                          'Hackathons',
                          'Workshops',
                          'Team',
                        ]) ...[
                          FreelanceFilterChip(
                            label: filter,
                            active: _filter == filter,
                            onTap: () => setState(() => _filter = filter),
                          ),
                          const SizedBox(width: NexoraSpace.xs),
                        ],
                      ],
                    ),
                  ),
                  if (registrations.isNotEmpty) ...[
                    const SizedBox(height: NexoraSpace.xxl),
                    const CarbonSectionHeader(title: 'My events', action: null),
                    const SizedBox(height: NexoraSpace.sm),
                    for (final registration in registrations) ...[
                      _CampusRegistrationSummaryCard(data: registration.data()),
                      const SizedBox(height: NexoraSpace.sm),
                    ],
                  ],
                  const SizedBox(height: NexoraSpace.xxl),
                  CarbonSectionHeader(
                    title: 'Open for registration',
                    action: '${visibleEvents.length} events',
                  ),
                  const SizedBox(height: NexoraSpace.sm),
                  if (eventSnapshot.connectionState ==
                          ConnectionState.waiting &&
                      allEvents.isEmpty)
                    const LoadingList(count: 3)
                  else if (visibleEvents.isEmpty)
                    const NexoraStateCard(
                      icon: Icons.event_busy_rounded,
                      title: 'No matching campus events',
                      body:
                          'Try another filter. New organizer-approved events will appear here automatically.',
                    )
                  else
                    for (final item in visibleEvents) ...[
                      _CampusEventHubCard(item: item),
                      const SizedBox(height: NexoraSpace.sm),
                    ],
                  const SizedBox(height: NexoraSpace.lg),
                  const _PastCampusEventsSection(),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _CampusEventsHero extends StatelessWidget {
  const _CampusEventsHero({
    required this.openCount,
    required this.registrationCount,
  });

  final int openCount;
  final int registrationCount;

  @override
  Widget build(BuildContext context) {
    return RevampSurface(
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: NexoraColors.cyan.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: NexoraColors.cyan,
              size: 30,
            ),
          ),
          const SizedBox(width: NexoraSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your campus event hub',
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: NexoraSpace.xxs),
                Text(
                  '$openCount open · $registrationCount in My events',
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
    );
  }
}

class _CampusEventHubCard extends StatelessWidget {
  const _CampusEventHubCard({required this.item, this.past = false});

  final Opportunity item;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final registrationLabel = item.registrationType == 'team'
        ? 'Team'
        : 'Individual';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => openCampusRegistration(
          context,
          eventId: item.campusEventId,
          fallbackTitle: item.title,
        ),
        borderRadius: BorderRadius.circular(28),
        child: RevampSurface(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: item.accent.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(NexoraRadius.feature),
                ),
                child: Icon(
                  iconForOpportunityTag(item.tag),
                  color: item.accent,
                  size: 24,
                ),
              ),
              const SizedBox(width: NexoraSpace.smd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        FreelanceVerifiedPill(
                          label: past ? 'Registration closed' : 'Nexora event',
                        ),
                        FreelanceVerifiedPill(label: registrationLabel),
                      ],
                    ),
                    const SizedBox(height: NexoraSpace.xs),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: NexoraColors.text,
                        fontSize: 15,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.xxs),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.sm),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          color: NexoraColors.muted,
                          size: 15,
                        ),
                        const SizedBox(width: NexoraSpace.xxs),
                        Expanded(
                          child: Text(
                            _campusEventDateLabel(item.startDate),
                            style: const TextStyle(
                              color: NexoraColors.text,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          past ? 'View' : 'Apply in app',
                          style: const TextStyle(
                            color: NexoraColors.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: NexoraSpace.xxs),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: NexoraColors.accent,
                          size: 16,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CampusRegistrationSummaryCard extends StatelessWidget {
  const _CampusRegistrationSummaryCard({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final eventId = (data['campusEventId'] ?? '').toString();
    final status = (data['status'] ?? 'Registered').toString();
    return CarbonGlassCard(
      accent: NexoraColors.cyan,
      onTap: eventId.isEmpty
          ? null
          : () => openCampusRegistration(
              context,
              eventId: eventId,
              fallbackTitle: (data['title'] ?? 'Campus event').toString(),
            ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const Icon(
            Icons.confirmation_number_outlined,
            color: NexoraColors.cyan,
            size: 25,
          ),
          const SizedBox(width: NexoraSpace.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (data['title'] ?? 'Campus event').toString(),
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
                  status,
                  style: const TextStyle(
                    color: NexoraColors.cyan,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: NexoraColors.muted,
            size: 15,
          ),
        ],
      ),
    );
  }
}

class _PastCampusEventsSection extends StatelessWidget {
  const _PastCampusEventsSection();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: sharedAppStream(
        'campus_events_past',
        () => FirebaseFirestore.instance
            .collection('campus_events')
            .where(
              'status',
              whereIn: const ['registration_closed', 'completed'],
            )
            .snapshots(),
      ),
      builder: (context, snapshot) {
        final events =
            (snapshot.data?.docs ?? [])
                .map(_campusOpportunityFromEvent)
                .toList()
              ..sort((a, b) {
                final aDate = _campusEventDate(a.startDate);
                final bDate = _campusEventDate(b.startDate);
                if (aDate == null) return 1;
                if (bDate == null) return -1;
                return bDate.compareTo(aDate);
              });
        if (events.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CarbonSectionHeader(title: 'Past events', action: null),
            const SizedBox(height: NexoraSpace.sm),
            for (final item in events.take(6)) ...[
              _CampusEventHubCard(item: item, past: true),
              const SizedBox(height: NexoraSpace.sm),
            ],
          ],
        );
      },
    );
  }
}

class CampusEventRegistrationPage extends StatefulWidget {
  const CampusEventRegistrationPage({
    super.key,
    required this.eventId,
    this.fallbackTitle = 'Campus event',
  });

  final String eventId;
  final String fallbackTitle;

  @override
  State<CampusEventRegistrationPage> createState() =>
      _CampusEventRegistrationPageState();
}

class _CampusEventRegistrationPageState
    extends State<CampusEventRegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _college = TextEditingController();
  final _phone = TextEditingController();
  final _teamName = TextEditingController();
  final _inviteCode = TextEditingController();
  final _transactionId = TextEditingController();
  final Map<String, TextEditingController> _answers = {};
  final Map<String, dynamic> _choiceAnswers = {};

  Map<String, dynamic>? _event;
  Map<String, dynamic>? _registration;
  List<Map<String, dynamic>> _fields = const [];
  String _teamAction = 'create';
  String _savedInviteCode = '';
  bool _loading = true;
  bool _submitting = false;
  String _error = '';

  bool get _isTeam => _event?['registrationMode'] == 'team';
  bool get _isPaid => _event?['paymentType'] == 'upi_manual';
  String get _paymentStatus =>
      (_registration?['paymentStatus'] ?? 'not_required').toString();
  bool get _hasActiveRegistration =>
      _registration != null && _registration!['status'] != 'cancelled';
  bool get _canRegister {
    if (_event?['status'] != 'published') return false;
    final now = DateTime.now();
    final opens = DateTime.tryParse(
      (_event?['registrationOpenAt'] ?? '').toString(),
    )?.toLocal();
    final closes = DateTime.tryParse(
      (_event?['registrationCloseAt'] ?? '').toString(),
    )?.toLocal();
    if (opens != null && now.isBefore(opens)) return false;
    if (closes != null && now.isAfter(closes)) return false;
    return true;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _college.dispose();
    _phone.dispose();
    _teamName.dispose();
    _inviteCode.dispose();
    _transactionId.dispose();
    for (final controller in _answers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Sign in to register for this event.');
      final eventRef = FirebaseFirestore.instance
          .collection('campus_events')
          .doc(widget.eventId);
      final results = await Future.wait([
        eventRef.get(),
        eventRef.collection('form_fields').orderBy('order').get(),
        eventRef.collection('registrations').doc(user.uid).get(),
        currentUserDoc().get(),
      ]);
      final eventSnap = results[0] as DocumentSnapshot<Map<String, dynamic>>;
      if (!eventSnap.exists) throw Exception('event_not_found');
      final fieldSnap = results[1] as QuerySnapshot<Map<String, dynamic>>;
      final registrationSnap =
          results[2] as DocumentSnapshot<Map<String, dynamic>>;
      final profileSnap = results[3] as DocumentSnapshot<Map<String, dynamic>>;
      final fields = fieldSnap.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
      for (final field in fields) {
        final type = (field['type'] ?? 'text').toString();
        if (type == 'text' || type == 'long_text') {
          _answers[field['id'].toString()] = TextEditingController();
        } else if (type == 'multiple_choice') {
          _choiceAnswers[field['id'].toString()] = <String>{};
        } else if (type == 'consent') {
          _choiceAnswers[field['id'].toString()] = false;
        }
      }
      final profile = profileSnap.data() ?? const <String, dynamic>{};
      final registration = registrationSnap.data();
      _name.text =
          (registration?['name'] ??
                  profile['displayName'] ??
                  user.displayName ??
                  '')
              .toString();
      _college.text = (registration?['college'] ?? profile['college'] ?? '')
          .toString();
      _phone.text = (registration?['phone'] ?? profile['phone'] ?? '')
          .toString();

      if (registration != null &&
          registration['status'] != 'cancelled' &&
          registration['teamId'] != null) {
        try {
          final teamSnap = await eventRef
              .collection('teams')
              .doc(registration['teamId'].toString())
              .get();
          if (teamSnap.exists) {
            _savedInviteCode = (teamSnap.data()?['inviteCode'] ?? '')
                .toString();
          }
        } catch (_) {
          // Registration details remain usable even if the team was withdrawn.
        }
      }
      if (!mounted) return;
      setState(() {
        _event = eventSnap.data();
        _fields = fields;
        _registration = registration;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _campusEventError(error);
        _loading = false;
      });
    }
  }

  String _formatEventDate(Object? value) {
    if (value == null || value.toString().isEmpty) return 'To be announced';
    final date = DateTime.tryParse(value.toString())?.toLocal();
    if (date == null) return value.toString();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final suffix = date.hour >= 12 ? 'PM' : 'AM';
    return '${date.day} ${months[date.month - 1]} ${date.year}, '
        '$hour:$minute $suffix';
  }

  Map<String, dynamic> _dynamicAnswers() {
    final result = <String, dynamic>{};
    for (final field in _fields) {
      final id = field['id'].toString();
      final type = (field['type'] ?? 'text').toString();
      if (type == 'text' || type == 'long_text') {
        result[id] = _answers[id]?.text.trim() ?? '';
      } else if (type == 'multiple_choice') {
        result[id] = ((_choiceAnswers[id] as Set<String>?) ?? const <String>{})
            .toList();
      } else {
        result[id] = _choiceAnswers[id];
      }
    }
    return result;
  }

  String? _validateCustomField(Map<String, dynamic> field) {
    if (field['required'] != true) return null;
    final id = field['id'].toString();
    final type = (field['type'] ?? 'text').toString();
    final value = (type == 'text' || type == 'long_text')
        ? _answers[id]?.text.trim()
        : _choiceAnswers[id];
    final missing =
        value == null ||
        value == '' ||
        value == false ||
        (value is Set && value.isEmpty);
    return missing ? 'This answer is required.' : null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _submitting = true;
      _error = '';
    });
    try {
      final payload = <String, dynamic>{
        'eventId': widget.eventId,
        'name': _name.text.trim(),
        'college': _college.text.trim(),
        'phone': _phone.text.trim(),
        'answers': _dynamicAnswers(),
      };
      late final Map<String, dynamic> result;
      if (!_isTeam) {
        result = await callCampusEventApi('registerIndividual', payload);
      } else if (_teamAction == 'create') {
        result = await callCampusEventApi('createTeam', {
          ...payload,
          'teamName': _teamName.text.trim(),
        });
      } else {
        result = await callCampusEventApi('joinTeam', {
          ...payload,
          'inviteCode': _inviteCode.text.trim().toUpperCase(),
        });
      }
      if (!mounted) return;
      setState(() {
        _registration = {
          'status': result['status'] ?? 'confirmed',
          'role': _teamAction == 'create' ? 'leader' : 'member',
          'paymentStatus': _isPaid && result['status'] != 'waitlisted'
              ? 'awaiting_reference'
              : 'not_required',
        };
        _savedInviteCode = (result['inviteCode'] ?? '').toString();
      });
      showActionMessage(
        context,
        result['status'] == 'waitlisted'
            ? 'You joined the event waitlist. Do not pay unless promoted.'
            : _isPaid
            ? 'Your place is reserved. Complete your UPI payment.'
            : _isTeam && result['status'] == 'forming'
            ? 'Team created. Invite teammates with your code.'
            : 'Registration confirmed.',
      );
    } catch (error) {
      if (mounted) setState(() => _error = _campusEventError(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitPaymentReference() async {
    final reference = _transactionId.text.trim();
    if (reference.length < 6) {
      setState(() => _error = 'Enter a valid UPI transaction ID.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = '';
    });
    try {
      await callCampusEventApi('submitPaymentReference', {
        'eventId': widget.eventId,
        'transactionId': reference,
      });
      if (!mounted) return;
      setState(() {
        _registration = {
          ...?_registration,
          'paymentStatus': 'pending_verification',
        };
        _transactionId.clear();
      });
      showActionMessage(
        context,
        'Payment reference submitted for organizer verification.',
      );
    } catch (error) {
      if (mounted) setState(() => _error = _campusEventError(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _cancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel registration?'),
        content: Text(
          _isTeam && _registration?['role'] == 'leader'
              ? 'This will withdraw the whole team.'
              : 'Your place will be released to the next eligible student.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep registration'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel registration'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _submitting = true);
    try {
      await callCampusEventApi('cancelRegistration', {
        'eventId': widget.eventId,
      });
      if (!mounted) return;
      setState(() {
        _registration = {'status': 'cancelled'};
        _savedInviteCode = '';
      });
      showActionMessage(context, 'Registration cancelled.');
    } catch (error) {
      if (mounted) setState(() => _error = _campusEventError(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _field(Map<String, dynamic> field) {
    final id = field['id'].toString();
    final label = (field['label'] ?? 'Question').toString();
    final type = (field['type'] ?? 'text').toString();
    final options = ((field['options'] as List?) ?? const [])
        .map((option) => option.toString())
        .toList();
    final required = field['required'] == true;
    if (type == 'single_choice') {
      return DropdownButtonFormField<String>(
        initialValue: _choiceAnswers[id] as String?,
        decoration: InputDecoration(labelText: '$label${required ? ' *' : ''}'),
        items: options
            .map(
              (option) => DropdownMenuItem(value: option, child: Text(option)),
            )
            .toList(),
        onChanged: (value) => setState(() => _choiceAnswers[id] = value),
        validator: (_) => _validateCustomField(field),
      );
    }
    if (type == 'multiple_choice') {
      final selected = (_choiceAnswers[id] as Set<String>?) ?? <String>{};
      return FormField<Set<String>>(
        initialValue: selected,
        validator: (_) => _validateCustomField(field),
        builder: (state) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$label${required ? ' *' : ''}',
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            for (final option in options)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(option),
                value: selected.contains(option),
                onChanged: (checked) {
                  setState(() {
                    checked == true
                        ? selected.add(option)
                        : selected.remove(option);
                    _choiceAnswers[id] = selected;
                  });
                  state.didChange(selected);
                },
              ),
            if (state.hasError)
              Text(
                state.errorText!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
          ],
        ),
      );
    }
    if (type == 'consent') {
      return FormField<bool>(
        initialValue: _choiceAnswers[id] == true,
        validator: (_) => _validateCustomField(field),
        builder: (state) => CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text('$label${required ? ' *' : ''}'),
          subtitle: state.hasError
              ? Text(
                  state.errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                )
              : null,
          value: _choiceAnswers[id] == true,
          onChanged: (value) {
            setState(() => _choiceAnswers[id] = value == true);
            state.didChange(value == true);
          },
        ),
      );
    }
    return TextFormField(
      controller: _answers[id],
      minLines: type == 'long_text' ? 3 : 1,
      maxLines: type == 'long_text' ? 6 : 1,
      decoration: InputDecoration(labelText: '$label${required ? ' *' : ''}'),
      validator: (_) => _validateCustomField(field),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      title: 'Event Registration',
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _event == null
          ? NexoraStateCard(
              icon: Icons.event_busy_rounded,
              title: 'Event unavailable',
              body: _error.isEmpty ? 'This event could not be loaded.' : _error,
            )
          : Column(
              children: [
                RevampSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FreelanceVerifiedPill(
                        label: _isTeam
                            ? 'Team registration'
                            : 'Individual registration',
                      ),
                      const SizedBox(height: NexoraSpace.sm),
                      Text(
                        (_event?['title'] ?? widget.fallbackTitle).toString(),
                        style: const TextStyle(
                          color: NexoraColors.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: NexoraSpace.xxs),
                      Text(
                        (_event?['organizationName'] ?? 'Campus organizer')
                            .toString(),
                        style: const TextStyle(
                          color: NexoraColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_isPaid) ...[
                        const SizedBox(height: NexoraSpace.sm),
                        FreelanceVerifiedPill(
                          label:
                              '₹${(((_event?['feeAmountPaise'] as num?) ?? 0) / 100).toStringAsFixed(2)} per participant',
                        ),
                      ],
                      const SizedBox(height: NexoraSpace.lg),
                      Row(
                        children: [
                          Expanded(
                            child: FreelanceMiniFact(
                              icon: Icons.calendar_month_rounded,
                              title: _formatEventDate(_event?['eventStartAt']),
                              label: 'Starts',
                            ),
                          ),
                          Expanded(
                            child: FreelanceMiniFact(
                              icon: Icons.timer_outlined,
                              title: _formatEventDate(
                                _event?['registrationCloseAt'],
                              ),
                              label: 'Apply by',
                            ),
                          ),
                          Expanded(
                            child: FreelanceMiniFact(
                              icon: Icons.location_on_outlined,
                              title: (_event?['mode'] ?? 'in_person')
                                  .toString()
                                  .replaceAll('_', ' '),
                              label: 'Format',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: NexoraSpace.smd),
                if (_error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: NexoraStateCard(
                      icon: Icons.error_outline_rounded,
                      title: 'Could not complete registration',
                      body: _error,
                    ),
                  ),
                if (_hasActiveRegistration)
                  _registeredView()
                else if (!_canRegister)
                  _registrationUnavailableView()
                else
                  _registrationForm(),
              ],
            ),
    );
  }

  Widget _registeredView() {
    final status = (_registration?['status'] ?? 'confirmed')
        .toString()
        .replaceAll('_', ' ');
    return Column(
      children: [
        RevampSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.verified_rounded,
                color: NexoraColors.success,
                size: 34,
              ),
              const SizedBox(height: NexoraSpace.smd),
              const Text(
                'You are registered',
                style: TextStyle(
                  color: NexoraColors.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: NexoraSpace.xxs),
              Text(
                'Status: $status. This event is also available in Track.',
                style: const TextStyle(color: NexoraColors.muted, height: 1.45),
              ),
              if (_savedInviteCode.isNotEmpty) ...[
                const SizedBox(height: NexoraSpace.lg),
                const Text(
                  'Team invitation code',
                  style: TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SelectableText(
                  _savedInviteCode,
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 22,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              if (_isPaid) ...[
                const SizedBox(height: NexoraSpace.sm),
                Text(
                  _paymentStatus == 'verified'
                      ? 'Payment verified'
                      : _paymentStatus == 'pending_verification'
                      ? 'Payment awaiting organizer verification'
                      : _paymentStatus == 'awaiting_reference'
                      ? 'Payment reference required'
                      : 'No payment is required while waitlisted',
                  style: TextStyle(
                    color: _paymentStatus == 'verified'
                        ? NexoraColors.success
                        : NexoraColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              RevampSmallButton(
                label: _submitting ? 'Cancelling…' : 'Cancel registration',
                icon: Icons.event_busy_outlined,
                onTap: _submitting ? () {} : _cancel,
              ),
            ],
          ),
        ),
        if (_isPaid &&
            _registration?['status'] != 'waitlisted' &&
            _paymentStatus == 'awaiting_reference') ...[
          const SizedBox(height: NexoraSpace.smd),
          _paymentView(),
        ],
      ],
    );
  }

  Widget _paymentView() {
    final amountPaise = (_event?['feeAmountPaise'] as num?)?.toInt() ?? 0;
    final amount = (amountPaise / 100).toStringAsFixed(2);
    final payee = (_event?['paymentPayeeName'] ?? 'School').toString();
    final upiId = (_event?['paymentUpiId'] ?? '').toString();
    final upiUri = upiId.isEmpty
        ? ''
        : 'upi://pay?pa=${Uri.encodeComponent(upiId)}&pn=${Uri.encodeComponent(payee)}&am=$amount&cu=INR&tn=${Uri.encodeComponent((_event?['title'] ?? 'Campus event').toString())}';
    final uploadedQr = (_event?['paymentQrUrl'] ?? '').toString();
    return RevampSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pay ₹$amount',
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pay directly to $payee. Nexora does not receive the money.',
            style: const TextStyle(color: NexoraColors.muted, height: 1.45),
          ),
          const SizedBox(height: NexoraSpace.md),
          Center(
            child: Container(
              padding: const EdgeInsets.all(12),
              color: Colors.white,
              child:
                  _event?['paymentQrMode'] == 'uploaded_qr' &&
                      uploadedQr.isNotEmpty
                  ? Image.network(
                      uploadedQr,
                      width: 210,
                      height: 210,
                      fit: BoxFit.contain,
                    )
                  : QrImageView(data: upiUri, size: 210),
            ),
          ),
          if (upiUri.isNotEmpty) ...[
            const SizedBox(height: NexoraSpace.md),
            RevampSmallButton(
              label: 'Open UPI app',
              icon: Icons.account_balance_wallet_outlined,
              onTap: () async {
                final uri = Uri.parse(upiUri);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
            ),
          ],
          if ((_event?['paymentInstructions'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: NexoraSpace.md),
            Text(
              _event!['paymentInstructions'].toString(),
              style: const TextStyle(color: NexoraColors.muted, height: 1.45),
            ),
          ],
          const SizedBox(height: NexoraSpace.md),
          TextField(
            controller: _transactionId,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'UPI transaction ID *',
              hintText: 'Bank or UPI reference',
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
          RevampSmallButton(
            label: _submitting ? 'Submitting…' : 'Submit payment reference',
            icon: Icons.receipt_long_outlined,
            onTap: _submitting ? () {} : _submitPaymentReference,
          ),
        ],
      ),
    );
  }

  Widget _registrationUnavailableView() {
    final opens = DateTime.tryParse(
      (_event?['registrationOpenAt'] ?? '').toString(),
    )?.toLocal();
    final reason =
        _event?['status'] == 'published' &&
            opens != null &&
            DateTime.now().isBefore(opens)
        ? 'Registration opens on ${_campusEventDateLabel(opens.toIso8601String())}.'
        : 'Registration is closed. You can still review the event details here.';
    return RevampSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.event_busy_outlined,
            color: NexoraColors.muted,
            size: 32,
          ),
          const SizedBox(height: NexoraSpace.smd),
          const Text(
            'Registration unavailable',
            style: TextStyle(
              color: NexoraColors.text,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            reason,
            style: const TextStyle(color: NexoraColors.muted, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _registrationForm() {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    return Form(
      key: _formKey,
      child: Column(
        children: [
          RevampSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your details',
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: NexoraSpace.md),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Full name *'),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Enter your full name.'
                      : null,
                ),
                const SizedBox(height: NexoraSpace.smd),
                TextFormField(
                  initialValue: email,
                  enabled: false,
                  decoration: const InputDecoration(
                    labelText: 'Verified email',
                  ),
                ),
                const SizedBox(height: NexoraSpace.smd),
                TextFormField(
                  controller: _college,
                  decoration: const InputDecoration(labelText: 'College *'),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Enter your college.'
                      : null,
                ),
                const SizedBox(height: NexoraSpace.smd),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone *'),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Enter your phone number.'
                      : null,
                ),
              ],
            ),
          ),
          if (_isTeam) ...[
            const SizedBox(height: NexoraSpace.smd),
            RevampSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Team',
                    style: TextStyle(
                      color: NexoraColors.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.sm),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'create',
                        label: Text('Create team'),
                      ),
                      ButtonSegment(value: 'join', label: Text('Join team')),
                    ],
                    selected: {_teamAction},
                    onSelectionChanged: (value) =>
                        setState(() => _teamAction = value.first),
                  ),
                  const SizedBox(height: NexoraSpace.md),
                  if (_teamAction == 'create')
                    TextFormField(
                      controller: _teamName,
                      decoration: const InputDecoration(
                        labelText: 'Team name *',
                      ),
                      validator: (value) =>
                          _isTeam &&
                              _teamAction == 'create' &&
                              (value ?? '').trim().isEmpty
                          ? 'Enter a team name.'
                          : null,
                    )
                  else
                    TextFormField(
                      controller: _inviteCode,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Invitation code *',
                      ),
                      validator: (value) =>
                          _isTeam &&
                              _teamAction == 'join' &&
                              (value ?? '').trim().isEmpty
                          ? 'Enter the team invitation code.'
                          : null,
                    ),
                ],
              ),
            ),
          ],
          if (_fields.isNotEmpty) ...[
            const SizedBox(height: NexoraSpace.smd),
            RevampSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Organizer questions',
                    style: TextStyle(
                      color: NexoraColors.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.md),
                  for (var index = 0; index < _fields.length; index++) ...[
                    _field(_fields[index]),
                    if (index != _fields.length - 1)
                      const SizedBox(height: NexoraSpace.smd),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: _submitting ? null : _submit,
            icon: _submitting
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.send_rounded),
            label: Text(
              _submitting
                  ? 'Submitting…'
                  : _isTeam && _teamAction == 'create'
                  ? 'Create team and register'
                  : _isTeam
                  ? 'Join team and register'
                  : 'Register for event',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: NexoraColors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(double.infinity, 50),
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
