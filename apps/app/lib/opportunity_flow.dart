part of 'main.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final selectedInterests = <String>{};
  bool loaded = false;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    currentUserDoc().get().then((doc) {
      final data = doc.data() ?? {};
      final existing = ((data['interests'] as List?) ?? [])
          .map((value) => value.toString())
          .toSet();
      if (!mounted) return;
      setState(() {
        selectedInterests
          ..clear()
          ..addAll(existing.isEmpty ? ['AI/ML', 'Flutter', 'UI/UX'] : existing);
        loaded = true;
      });
    });
  }

  Future<void> saveInterests() async {
    setState(() => saving = true);
    try {
      await currentUserDoc().set({
        'interests': selectedInterests.toList()..sort(),
        'onboardingCompleted': selectedInterests.isNotEmpty,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (!mounted) return;
      showActionMessage(
        context,
        'Your opportunity feed is tuned.',
        kind: ActionMessageKind.info,
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'ONBOARDING',
      title: 'Tune your\nopportunity feed.',
      subtitle:
          'Choose interests so Nexora can shape hackathons, internships, teams and mentors around you.',
      children: [
        StepProgressCard(
          step: 1,
          label: 'Interests selected',
          progress: loaded
              ? (selectedInterests.length / onboardingInterestOptions.length)
                    .clamp(.08, 1)
              : .12,
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final interest in onboardingInterestOptions)
              LinkChip(
                label: interest,
                active: selectedInterests.contains(interest),
                onTap: () {
                  setState(() {
                    if (selectedInterests.contains(interest)) {
                      selectedInterests.remove(interest);
                    } else {
                      selectedInterests.add(interest);
                    }
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: NexoraSpace.lg),
        EmptyStateCard(
          icon: Icons.auto_awesome_rounded,
          title: 'Recommendations will use these interests',
          body: selectedInterests.isEmpty
              ? 'Select at least one interest to personalize your Discover feed.'
              : 'Discover will prioritize ${selectedInterests.join(', ')} opportunities.',
        ),
        const SizedBox(height: NexoraSpace.xxl),
        PremiumButton(
          label: saving ? 'Saving...' : 'Save and tune Discover',
          icon: Icons.arrow_forward_rounded,
          onTap: saving ? () {} : saveInterests,
        ),
      ],
    );
  }
}

String discoverDeadlineLabel(Opportunity item) {
  switch (classifyOpportunity(item)) {
    case OpportunityStatus.explorePlatform:
      return 'Explore platform';
    case OpportunityStatus.alwaysOpen:
      return 'Always open';
    case OpportunityStatus.fixedDeadline:
      final date = opportunityDateRange(item);
      return date.isEmpty ? 'Fixed deadline' : date;
    case OpportunityStatus.tba:
      return 'TBA';
  }
}

Color discoverDeadlineColor(Opportunity item) {
  switch (classifyOpportunity(item)) {
    case OpportunityStatus.explorePlatform:
      return NexoraColors.accentStrong;
    case OpportunityStatus.alwaysOpen:
      return NexoraColors.teal;
    case OpportunityStatus.fixedDeadline:
      return NexoraColors.gold;
    case OpportunityStatus.tba:
      return NexoraColors.cyan;
  }
}

bool discoverReminderRequired(Opportunity item) {
  return classifyOpportunity(item) == OpportunityStatus.fixedDeadline;
}

class OpportunityDetailsPage extends StatelessWidget {
  const OpportunityDetailsPage({super.key, required this.item});

  final Opportunity item;

  void _openApplication(BuildContext context) {
    if (item.isCampusEvent && item.campusEventId.isNotEmpty) {
      openCampusRegistration(
        context,
        eventId: item.campusEventId,
        fallbackTitle: item.title,
      );
      return;
    }
    openOfficialLink(context, item.website);
  }

  @override
  Widget build(BuildContext context) {
    final deadlineLabel = discoverDeadlineLabel(item);
    return FreelanceSubPage(
      title: 'Opportunity Brief',
      trailing: IconButton(
        tooltip: 'Share opportunity',
        onPressed: () =>
            Share.share('${item.title}\n${item.website}', subject: item.title),
        icon: const Icon(Icons.share_rounded),
      ),
      child: Column(
        children: [
          RevampSurface(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LightOpportunityLogoTile(
                      text: item.logo,
                      color: item.accent,
                      website: item.website,
                      large: true,
                    ),
                    const SizedBox(width: NexoraSpace.smd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FreelanceVerifiedPill(
                            label: item.isCampusEvent
                                ? 'Registration on Nexora'
                                : 'Official source',
                            external: !item.isCampusEvent,
                          ),
                          const SizedBox(height: NexoraSpace.xxs),
                          FreelanceVerifiedPill(label: item.tag),
                          const SizedBox(height: NexoraSpace.xs),
                          Text(
                            item.title,
                            style: const TextStyle(
                              color: NexoraColors.text,
                              fontSize: 18,
                              height: 1.1,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: NexoraSpace.xxs),
                          Text(
                            'Organized by ${item.subtitle}',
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
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FreelanceMiniFact(
                        icon: Icons.sync_alt_rounded,
                        title: item.mode.isEmpty ? 'Not specified' : item.mode,
                        label: 'Mode',
                      ),
                    ),
                    Expanded(
                      child: FreelanceMiniFact(
                        icon: Icons.calendar_month_rounded,
                        title: deadlineLabel,
                        label: 'Deadline',
                      ),
                    ),
                    Expanded(
                      child: FreelanceMiniFact(
                        icon: Icons.category_outlined,
                        title: item.tag,
                        label: 'Category',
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
            title: 'Overview',
            body: item.focus.isEmpty
                ? 'Review this opportunity and its requirements before applying.'
                : item.focus,
          ),
          const SizedBox(height: NexoraSpace.smd),
          FreelanceBriefSection(
            icon: Icons.groups_2_outlined,
            title: 'Eligibility',
            body: item.eligibility.isEmpty
                ? 'Check the official requirements before applying.'
                : item.eligibility,
          ),
          const SizedBox(height: NexoraSpace.smd),
          FreelanceBriefSection(
            icon: item.isCampusEvent
                ? Icons.verified_user_outlined
                : Icons.open_in_new_rounded,
            title: item.isCampusEvent ? 'How to apply' : 'Application source',
            body: item.isCampusEvent
                ? 'Complete the organizer form securely inside Nexora. Your registration will appear in Track automatically.'
                : 'Applications are completed on the organizer’s official website. Verify final dates and rules there.',
          ),
          const SizedBox(height: 18),
          if (item.isCampusEvent)
            ElevatedButton.icon(
              onPressed: () => _openApplication(context),
              icon: const Icon(Icons.send_rounded),
              label: const Text('Apply in app'),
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
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: RevampSmallButton(
                    label: 'Save',
                    icon: Icons.bookmark_border_rounded,
                    onTap: () async {
                      try {
                        await saveOpportunity(item);
                        await createNotification(
                          'Opportunity saved',
                          '${item.title} is in your saved shortlist.',
                          icon: 'bookmark',
                          targetType: 'opportunity',
                          targetId: opportunityKey(item),
                        );
                        if (context.mounted) {
                          showActionMessage(
                            context,
                            'Saved to your opportunities.',
                          );
                        }
                      } catch (error) {
                        if (context.mounted) showSaveError(context, error);
                      }
                    },
                  ),
                ),
                const SizedBox(width: NexoraSpace.sm),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _openApplication(context),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: const Text('Open official source'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NexoraColors.accent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size.fromHeight(46),
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          NexoraRadius.control,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: NexoraSpace.sm),
            RevampSmallButton(
              label: 'Add to tracker',
              icon: Icons.add_task_rounded,
              onTap: () async {
                try {
                  await addApplicationFromOpportunity(item);
                  if (context.mounted) {
                    showActionMessage(context, 'Added to tracker.');
                  }
                } catch (error) {
                  if (context.mounted) showSaveError(context, error);
                }
              },
            ),
          ],
          const SizedBox(height: NexoraSpace.xxl),
          CarbonOpportunityIntelligence(item: item),
          const SizedBox(height: NexoraSpace.smd),
          RevampSmallButton(
            label: 'Practice a mock interview',
            icon: Icons.record_voice_over_outlined,
            onTap: () => runProFeature(
              context,
              () => openLinkPage(context, MockInterviewPage(title: item.title)),
            ),
          ),
          const SizedBox(height: NexoraSpace.xxl),
          CarbonReviewsSection(item: item),
          const SizedBox(height: NexoraSpace.lg),
          ReminderToggleRow(
            label: discoverReminderRequired(item)
                ? deadlineLabel.toLowerCase().contains('announced')
                      ? 'Notify me when announced'
                      : 'Remind me before deadline'
                : 'Reminder not required',
            enabled: discoverReminderRequired(item),
          ),
        ],
      ),
    );
  }
}

class DetailIconButton extends StatelessWidget {
  const DetailIconButton({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: NexoraColors.surfaceStrong,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: NexoraColors.line),
        ),
        child: Icon(icon, color: NexoraColors.muted, size: 20),
      ),
    );
  }
}

class DetailDataRow extends StatelessWidget {
  const DetailDataRow({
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, color: NexoraColors.accent, size: 17),
          const SizedBox(width: NexoraSpace.smd),
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: TextStyle(
                color: NexoraColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Official organiser' : value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: NexoraColors.text,
                fontSize: 12,
                height: 1.25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DiscoverDeadlineBadge extends StatelessWidget {
  const DiscoverDeadlineBadge({
    super.key,
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final lower = label.toLowerCase();
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .17),
          borderRadius: BorderRadius.circular(NexoraRadius.control),
          border: Border.all(color: color.withValues(alpha: .28)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              lower.contains('always')
                  ? Icons.all_inclusive_rounded
                  : lower.contains('announced')
                  ? Icons.calendar_month_outlined
                  : Icons.timer_outlined,
              color: color,
              size: 17,
            ),
            const SizedBox(width: NexoraSpace.xs),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OfficialLinkBox extends StatelessWidget {
  const OfficialLinkBox({
    super.key,
    required this.website,
    required this.onTap,
  });

  final String website;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NexoraRadius.control),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: NexoraColors.surfaceStrong,
          borderRadius: BorderRadius.circular(NexoraRadius.control),
          border: Border.all(color: NexoraColors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                website.isEmpty ? 'Official source unavailable' : website,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: NexoraColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.open_in_new_rounded,
              color: NexoraColors.muted,
              size: 17,
            ),
          ],
        ),
      ),
    );
  }
}

class OutlineDarkButton extends StatelessWidget {
  const OutlineDarkButton({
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: NexoraColors.surfaceStrong,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: NexoraColors.line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: NexoraColors.text, size: 18),
            const SizedBox(width: NexoraSpace.xs),
            Text(
              label,
              style: TextStyle(
                color: NexoraColors.text,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReminderToggleRow extends StatelessWidget {
  const ReminderToggleRow({
    super.key,
    required this.label,
    required this.enabled,
  });

  final String label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: NexoraColors.surfaceStrong,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NexoraColors.line),
      ),
      child: Row(
        children: [
          Icon(
            Icons.notifications_none_rounded,
            color: NexoraColors.muted,
            size: 19,
          ),
          const SizedBox(width: NexoraSpace.sm),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: NexoraColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Switch(
            value: enabled,
            onChanged: null,
            activeThumbColor: NexoraColors.accent,
          ),
        ],
      ),
    );
  }
}

class AddApplicationPage extends StatefulWidget {
  const AddApplicationPage({super.key});

  @override
  State<AddApplicationPage> createState() => _AddApplicationPageState();
}

class _AddApplicationPageState extends State<AddApplicationPage> {
  final organizerController = TextEditingController();
  final titleController = TextEditingController();
  final deadlineController = TextEditingController();
  final urlController = TextEditingController();
  final notesController = TextEditingController();
  String status = 'Applied';
  bool loading = false;

  @override
  void dispose() {
    organizerController.dispose();
    titleController.dispose();
    deadlineController.dispose();
    urlController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 7)),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    deadlineController.text =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
  }

  Future<void> saveApplication() async {
    if (titleController.text.trim().isEmpty) {
      showActionMessage(context, 'Add the opportunity name before saving.');
      return;
    }
    setState(() => loading = true);
    try {
      final applicationDoc = applicationsCollection().doc();
      await applicationDoc.set({
        'organizer': cleanText(organizerController.text, maxLength: 160),
        'title': cleanText(titleController.text, maxLength: 140),
        'deadline': cleanText(deadlineController.text, maxLength: 120),
        'website': cleanOptionalHttpsUrl(urlController.text),
        'notes': cleanText(notesController.text, maxLength: 500),
        'status': status,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await createNotification(
        'Application tracked',
        titleController.text.trim(),
        icon: 'timeline',
        targetType: 'application',
        targetId: applicationDoc.id,
      );
      if (mounted) {
        showActionMessage(context, 'Application saved to tracker.');
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'NEW APPLICATION',
      title: 'Track a new\nopportunity.',
      subtitle:
          'Save the role, status, deadline, notes and source link in one place.',
      children: [
        LinkInput(
          label: 'Company / organizer',
          hint: 'Nexus Labs',
          icon: Icons.business_rounded,
          controller: organizerController,
        ),
        const SizedBox(height: NexoraSpace.sm),
        LinkInput(
          label: 'Role / event',
          hint: 'AI Global Hackathon',
          icon: Icons.terminal_rounded,
          controller: titleController,
        ),
        const SizedBox(height: NexoraSpace.sm),
        LinkInput(
          label: 'Deadline',
          hint: 'Pick a date',
          icon: Icons.event_rounded,
          controller: deadlineController,
          readOnly: true,
          onTap: pickDeadline,
        ),
        const SizedBox(height: NexoraSpace.sm),
        LinkInput(
          label: 'Application URL',
          hint: 'https://...',
          icon: Icons.link_rounded,
          controller: urlController,
        ),
        const SizedBox(height: NexoraSpace.sm),
        LinkInput(
          label: 'Notes',
          hint: 'Portfolio link, requirements, reminder, or next step',
          icon: Icons.notes_rounded,
          controller: notesController,
        ),
        const SizedBox(height: NexoraSpace.md),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final item in [
              'Wishlist',
              'Applied',
              'Interview',
              'Offer',
              'Rejected',
            ])
              LinkChip(
                label: item,
                active: status == item,
                onTap: () => setState(() => status = item),
              ),
          ],
        ),
        const SizedBox(height: 18),
        PremiumButton(
          label: loading ? 'Saving...' : 'Save application',
          icon: Icons.check_rounded,
          onTap: loading ? () {} : saveApplication,
        ),
      ],
    );
  }
}

class ApplicationDetailsPage extends StatelessWidget {
  const ApplicationDetailsPage({
    super.key,
    this.applicationId,
    this.initialData,
  });

  final String? applicationId;
  final Map<String, dynamic>? initialData;

  Widget detailsContent(BuildContext context, Map<String, dynamic> data) {
    final title = (data['title'] ?? 'Tracked application').toString();
    final organizer = (data['organizer'] ?? 'Organizer not added').toString();
    final status = (data['status'] ?? 'Wishlist').toString();
    final deadline = (data['deadline'] ?? 'No deadline saved').toString();
    final website = (data['website'] ?? '').toString();
    final notes = (data['notes'] ?? '').toString();
    final isGmailSource =
        (data['source'] ?? '').toString() == 'gmail_auto_tracker';
    final showNotes =
        notes.trim().isNotEmpty &&
        !(isGmailSource && notes.startsWith('Detected from Gmail:'));
    final gmailSubject = (data['gmailSubject'] ?? title).toString();
    final gmailFrom = (data['gmailFrom'] ?? organizer).toString();
    final gmailDate = (data['gmailDate'] ?? '').toString();
    final gmailMessageId = (data['gmailMessageId'] ?? '').toString();
    return Column(
      children: [
        GlassPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: LinkTone.text(context),
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: NexoraSpace.xs),
              Text(
                organizer,
                style: TextStyle(
                  color: LinkTone.muted(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: NexoraSpace.lg),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  LinkChip(label: status, active: true),
                  LinkChip(
                    label: deadline.isEmpty ? 'No deadline' : deadline,
                    active: false,
                  ),
                ],
              ),
              if (showNotes) ...[
                const SizedBox(height: NexoraSpace.lg),
                Text(
                  notes,
                  style: TextStyle(
                    color: LinkTone.muted(context),
                    height: 1.45,
                  ),
                ),
              ],
              if (isGmailSource) ...[
                const SizedBox(height: NexoraSpace.lg),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: NexoraColors.accentStrong.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(NexoraRadius.feature),
                    border: Border.all(
                      color: NexoraColors.accentStrong.withValues(alpha: .28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gmail metadata retrieved',
                        style: TextStyle(
                          color: LinkTone.text(context),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: NexoraSpace.smd),
                      CarbonEvidenceRow(label: 'Sender', value: gmailFrom),
                      CarbonEvidenceRow(
                        label: 'Subject line',
                        value: gmailSubject,
                      ),
                      CarbonEvidenceRow(label: 'Received', value: gmailDate),
                      CarbonEvidenceRow(
                        label: 'Message ID',
                        value: gmailMessageId,
                      ),
                      const SizedBox(height: NexoraSpace.xxs),
                      Text(
                        'Only Gmail metadata is shown here. Email body content is not displayed.',
                        style: TextStyle(
                          color: LinkTone.muted(context),
                          fontSize: 11,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (status == 'Rejected') ...[
          const SizedBox(height: NexoraSpace.lg),
          CarbonRejectionAutopsyButton(title: title),
        ],
        const SizedBox(height: NexoraSpace.lg),
        for (final item in [
          'Wishlist',
          'Applied',
          'Interview',
          'Offer',
          'Rejected',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: MissionCard(
              title: item,
              body: item == status
                  ? 'Current tracker status.'
                  : 'Move this application to $item.',
              action: item == status ? 'Current' : 'Set',
              icon: item == status
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              onTap: applicationId == null || item == status
                  ? () {}
                  : () async {
                      await updateApplicationStatus(applicationId!, item);
                      if (context.mounted) {
                        showActionMessage(context, 'Status updated to $item.');
                      }
                    },
            ),
          ),
        if (website.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          MissionCard(
            title: 'Application link',
            body: website,
            action: 'Open',
            icon: Icons.open_in_new_rounded,
            onTap: () => openOfficialLink(context, website),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'APPLICATION DETAILS',
      title: 'Tracked\napplication.',
      subtitle:
          'Selected application details, status updates, notes, deadlines and source link.',
      children: [
        if (applicationId == null)
          const EmptyStateCard(
            icon: Icons.article_rounded,
            title: 'Open an application from tracker',
            body:
                'Tap a saved application card to view its real organizer, deadline, notes, link and status actions.',
          )
        else
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: sharedAppStream(
              'application/$currentUid/$applicationId',
              () => applicationsCollection().doc(applicationId).snapshots(),
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  snapshot.data == null &&
                  initialData == null) {
                return const LoadingList(count: 2);
              }
              final data = snapshot.data?.data() ?? initialData;
              if (data == null) {
                return const EmptyStateCard(
                  icon: Icons.search_off_rounded,
                  title: 'Application not found',
                  body:
                      'This tracker item may have been deleted or is no longer available.',
                );
              }
              return detailsContent(context, data);
            },
          ),
      ],
    );
  }
}

class SavedOpportunitiesPage extends StatelessWidget {
  const SavedOpportunitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'SAVED',
      title: 'Saved for\nlater.',
      subtitle:
          'Your shortlist of opportunities worth checking, applying to, or tracking next.',
      children: [
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: sharedAppStream(
            'saved_sorted/$currentUid',
            () => savedCollection()
                .orderBy('savedAt', descending: true)
                .snapshots(),
          ),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? [];
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingList();
            }
            if (docs.isEmpty) {
              return const EmptyStateCard(
                icon: Icons.bookmark_border_rounded,
                title: 'No saved opportunities yet',
                body:
                    'Open any listing and tap Save to build your personal shortlist.',
              );
            }
            return Column(
              children: docs.map((doc) {
                final item = Opportunity.fromFirestore(doc);
                return Column(
                  children: [
                    OpportunityCard(
                      item: item,
                      onTap: () => openLinkPage(
                        context,
                        OpportunityDetailsPage(item: item),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: MiniActionButton(
                        label: 'Remove saved',
                        icon: Icons.bookmark_remove_rounded,
                        onTap: () => removeSavedOpportunity(item),
                      ),
                    ),
                  ],
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class SearchResultsPage extends StatefulWidget {
  const SearchResultsPage({super.key});

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  final queryController = TextEditingController();
  String selected = 'Top';

  @override
  void dispose() {
    queryController.dispose();
    super.dispose();
  }

  List<Opportunity> filter(List<Opportunity> items) {
    final query = queryController.text.trim().toLowerCase();
    return items.where((item) {
      final categoryMatch =
          selected == 'Top' ||
          (selected == 'Hackathons' && item.tag == 'Hackathon') ||
          (selected == 'Internships' && item.tag == 'Internship') ||
          (selected == 'Competitions' && item.tag == 'Competition') ||
          (selected == 'Research' && item.tag == 'Research Program') ||
          (selected == 'Volunteer' && item.tag == 'Volunteer Service');
      final queryMatch =
          query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.focus.toLowerCase().contains(query) ||
          item.mode.toLowerCase().contains(query);
      return categoryMatch && queryMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'SEARCH',
      title: 'Results for\nstudent builders.',
      subtitle: 'Search opportunities by title, focus, category and work mode.',
      children: [
        LinkInput(
          label: 'Search',
          hint: 'AI, internship, remote...',
          icon: Icons.search_rounded,
          controller: queryController,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 18),
        FilterRow(
          filters: const [
            'Top',
            'Hackathons',
            'Internships',
            'Competitions',
            'Research',
            'Volunteer',
          ],
          selected: selected,
          onSelected: (value) => setState(() => selected = value),
        ),
        const SizedBox(height: NexoraSpace.xl),
        StreamBuilder<List<Opportunity>>(
          stream: watchAllOpportunities(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingList();
            }
            final results = filter(
              snapshot.data ?? launchReadyOpportunities,
            ).take(80);
            if (results.isEmpty) {
              return const EmptyStateCard(
                icon: Icons.search_off_rounded,
                title: 'No matching opportunities',
                body: 'Try a broader keyword or another category.',
              );
            }
            return Column(
              children: results.map((item) {
                return OpportunityCard(
                  item: item,
                  onTap: () =>
                      openLinkPage(context, OpportunityDetailsPage(item: item)),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class FilterSortPage extends StatefulWidget {
  const FilterSortPage({
    super.key,
    required this.category,
    required this.location,
    required this.cohort,
    this.status = 'All',
  });

  final String category;
  final String location;
  final String cohort;
  final String status;

  @override
  State<FilterSortPage> createState() => _FilterSortPageState();
}

class _FilterSortPageState extends State<FilterSortPage> {
  late String category = widget.category;
  late String location = widget.location;
  late String cohort = widget.cohort;
  late String deadlineStatus = widget.status;

  @override
  Widget build(BuildContext context) {
    return NexoraFixedPageShell(
      title: 'Filters',
      trailing: TextButton(
        onPressed: () => setState(() {
          category = 'For you';
          location = 'All areas';
          cohort = 'All eligibility';
          deadlineStatus = 'All';
        }),
        child: const Text('Reset'),
      ),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Refine the feed.',
              style: TextStyle(
                color: NexoraColors.text,
                fontSize: 32,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -.5,
              ),
            ),
            const SizedBox(height: NexoraSpace.xs),
            const Text(
              'Tune the feed by opportunity type, area, eligibility, and deadline status.',
              style: TextStyle(
                color: NexoraColors.muted,
                fontSize: 13,
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: NexoraSpace.xxl),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: NexoraColors.surfaceStrong,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: NexoraColors.line),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .045),
                    blurRadius: 22,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DiscoverFilterSection(
                    title: 'Opportunity type',
                    filters: const [
                      'For you',
                      'Hackathons',
                      'Internships',
                      'Competitions',
                      'Research Programs',
                      'Volunteer Services',
                    ],
                    selected: category,
                    onSelected: (value) => setState(() => category = value),
                  ),
                  const SizedBox(height: NexoraSpace.xxl),
                  DiscoverFilterSection(
                    title: 'Area',
                    filters: areaFilterOptions,
                    selected: location,
                    onSelected: (value) => setState(() => location = value),
                  ),
                  const SizedBox(height: NexoraSpace.xxl),
                  DiscoverFilterSection(
                    title: 'Eligibility',
                    filters: eligibilityFilterOptions,
                    selected: cohort,
                    onSelected: (value) => setState(() => cohort = value),
                  ),
                  const SizedBox(height: NexoraSpace.xxl),
                  DiscoverFilterSection(
                    title: 'Deadline status',
                    filters: const [
                      'All',
                      'Fixed deadline',
                      'TBA',
                      'Explore platform',
                    ],
                    selected: deadlineStatus,
                    onSelected: (value) =>
                        setState(() => deadlineStatus = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: NexoraSpace.xxl),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop({
                'category': category,
                'location': location,
                'cohort': cohort,
                'status': deadlineStatus,
              }),
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: const Text('Apply filters'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                backgroundColor: NexoraColors.accent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DiscoverFilterSection extends StatelessWidget {
  const DiscoverFilterSection({
    super.key,
    required this.title,
    required this.filters,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final List<String> filters;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: NexoraColors.text,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: NexoraSpace.smd),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final filter in filters)
              HomeFilterPill(
                label: filter,
                active: selected == filter,
                onTap: () => onSelected(filter),
              ),
          ],
        ),
      ],
    );
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'NOTIFICATIONS',
      title: 'Signals that\nmatter.',
      subtitle:
          'Deadlines, saved updates, application changes, and community invites.',
      children: [
        MissionCard(
          title: 'In-app alerts are active',
          body:
              'Saved items, tracker changes, waitlist updates, and enabled device alerts appear here.',
          action: 'Prefs',
          icon: Icons.notifications_active_rounded,
          onTap: () =>
              openLinkPage(context, const NotificationPreferencesPage()),
        ),
        const SizedBox(height: NexoraSpace.smd),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: sharedAppStream(
            'notifications_recent/$currentUid',
            () => notificationsCollection()
                .orderBy('createdAt', descending: true)
                .limit(30)
                .snapshots(),
          ),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? [];
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingList();
            }
            if (docs.isEmpty) {
              return const EmptyStateCard(
                icon: Icons.notifications_none_rounded,
                title: 'No notifications yet',
                body:
                    'Saved items, tracker updates, posts and teams will appear here.',
              );
            }
            return Column(
              children: docs.map((doc) {
                final data = doc.data();
                return NotificationTile(
                  id: doc.id,
                  title: (data['title'] ?? 'Update').toString(),
                  body: (data['body'] ?? '').toString(),
                  icon: Icons.notifications_rounded,
                  data: data,
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class NotificationPreferencesPage extends StatefulWidget {
  const NotificationPreferencesPage({super.key});

  @override
  State<NotificationPreferencesPage> createState() =>
      _NotificationPreferencesPageState();
}

class _NotificationPreferencesPageState
    extends State<NotificationPreferencesPage> {
  bool savedAlerts = true;
  bool trackerAlerts = true;
  bool communityAlerts = false;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    currentUserDoc().get().then((doc) {
      final data = doc.data() ?? {};
      if (!mounted) return;
      final prefs = (data['notificationPrefs'] as Map?) ?? {};
      setState(() {
        savedAlerts = prefs['savedAlerts'] != false;
        trackerAlerts = prefs['trackerAlerts'] != false;
        communityAlerts = prefs['communityAlerts'] == true;
      });
    });
  }

  Future<void> save() async {
    setState(() => loading = true);
    try {
      await currentUserDoc().set({
        'notificationPrefs': {
          'savedAlerts': savedAlerts,
          'trackerAlerts': trackerAlerts,
          'communityAlerts': communityAlerts,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await createNotification(
        'Alert preferences saved',
        'Your in-app notification settings have been updated.',
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget preferenceTile({
    required String title,
    required String body,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MissionCard(
        title: title,
        body: body,
        action: value ? 'On' : 'Off',
        icon: icon,
        onTap: () => onChanged(!value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'ALERT SETTINGS',
      title: 'Choose your\nsignal noise.',
      subtitle: 'Choose which in-app and device alerts Nexora should send.',
      children: [
        preferenceTile(
          title: 'Saved opportunity alerts',
          body: 'Get in-app updates when saved items change or need review.',
          value: savedAlerts,
          onChanged: (value) => setState(() => savedAlerts = value),
          icon: Icons.bookmark_rounded,
        ),
        preferenceTile(
          title: 'Tracker alerts',
          body: 'Get in-app updates when applications move through stages.',
          value: trackerAlerts,
          onChanged: (value) => setState(() => trackerAlerts = value),
          icon: Icons.timeline_rounded,
        ),
        preferenceTile(
          title: 'Community preview alerts',
          body: 'Get notified when community waitlist features open.',
          value: communityAlerts,
          onChanged: (value) => setState(() => communityAlerts = value),
          icon: Icons.groups_rounded,
        ),
        const SizedBox(height: NexoraSpace.sm),
        PremiumButton(
          label: loading ? 'Saving...' : 'Save alert settings',
          icon: Icons.check_rounded,
          onTap: loading ? () {} : save,
        ),
      ],
    );
  }
}

class TrackerModePanel extends StatelessWidget {
  const TrackerModePanel({
    super.key,
    required this.selectedMode,
    required this.onModeChanged,
  });

  final String selectedMode;
  final ValueChanged<String> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tracker mode',
            style: TextStyle(
              color: LinkTone.text(context),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.xs),
          Text(
            selectedMode == 'Auto'
                ? 'Auto mode is selected. Complete setup before Gmail detection can run.'
                : 'Manual mode is active. You control every tracker update.',
            style: TextStyle(
              color: LinkTone.muted(context),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: NexoraSpace.lg),
          Row(
            children: [
              Expanded(
                child: TrackerModeChoice(
                  title: 'Manual',
                  subtitle: 'You update stages',
                  icon: Icons.touch_app_rounded,
                  active: selectedMode == 'Manual',
                  onTap: () => onModeChanged('Manual'),
                ),
              ),
              const SizedBox(width: NexoraSpace.smd),
              Expanded(
                child: TrackerModeChoice(
                  title: 'Auto',
                  subtitle: 'Email signal scanning',
                  icon: Icons.auto_awesome_rounded,
                  active: selectedMode == 'Auto',
                  onTap: () => onModeChanged('Auto'),
                ),
              ),
            ],
          ),
          if (selectedMode == 'Auto') ...[
            const SizedBox(height: NexoraSpace.md),
            MiniActionButton(
              label: 'Review Auto Tracker setup',
              icon: Icons.privacy_tip_rounded,
              onTap: () => openLinkPage(context, const AutoTrackerSetupPage()),
            ),
          ],
        ],
      ),
    );
  }
}

class TrackerModeChoice extends StatelessWidget {
  const TrackerModeChoice({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active
              ? LinkTone.accent(context).withValues(alpha: .16)
              : LinkTone.panel(context),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: active ? LinkTone.accent(context) : LinkTone.line(context),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: active
                  ? LinkTone.accentStrong(context)
                  : LinkTone.muted(context),
              size: 20,
            ),
            const SizedBox(height: NexoraSpace.sm),
            Text(
              title,
              style: TextStyle(
                color: LinkTone.text(context),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: NexoraSpace.xxs),
            Text(
              subtitle,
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
    );
  }
}

class AutoTrackerSetupPage extends StatefulWidget {
  const AutoTrackerSetupPage({super.key});

  @override
  State<AutoTrackerSetupPage> createState() => _AutoTrackerSetupPageState();
}

class _AutoTrackerSetupPageState extends State<AutoTrackerSetupPage>
    with WidgetsBindingObserver {
  bool applicationSignals = true;
  bool interviewSignals = true;
  bool outcomeSignals = true;
  bool storeSnippets = false;
  bool consentGiven = false;
  String autoTrackerStatus = 'not_connected';
  bool loading = true;
  bool saving = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? profileSub;

  bool get isConnected => autoTrackerStatus == 'connected';
  bool get isPendingBrowser =>
      autoTrackerStatus == 'oauth_started' ||
      autoTrackerStatus == 'setup_pending_oauth';

  String get statusTitle {
    if (isConnected) return 'Auto Tracker ready';
    if (isPendingBrowser) return 'Finish setup in browser';
    if (autoTrackerStatus == 'scan_queued') return 'Scan queued';
    if (autoTrackerStatus == 'disconnect_queued') return 'Disconnect queued';
    return 'Auto Tracker status';
  }

  String get statusBody {
    if (isConnected) {
      return 'Connected securely. Nexora can now detect application signals.';
    }
    if (isPendingBrowser) {
      return 'Complete consent in the browser, then return here.';
    }
    if (autoTrackerStatus == 'scan_queued') {
      return 'Nexora is checking for application updates.';
    }
    if (autoTrackerStatus == 'disconnect_queued') {
      return 'Access removal is queued. Manual mode will resume shortly.';
    }
    return 'Not connected yet. Confirm consent to begin setup.';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    profileSub = currentUserDoc().snapshots().listen((doc) {
      if (!mounted) return;
      final prefs = (doc.data()?['autoTracker'] as Map?) ?? {};
      final nextStatus = (prefs['status'] ?? 'not_connected').toString();
      final wasConnected = isConnected;
      setState(() {
        applicationSignals = prefs['applicationSignals'] != false;
        interviewSignals = prefs['interviewSignals'] != false;
        outcomeSignals = prefs['outcomeSignals'] != false;
        storeSnippets = prefs['storeSnippets'] == true;
        consentGiven = prefs['consentGiven'] == true;
        autoTrackerStatus = nextStatus;
        loading = false;
      });
      if (!wasConnected && nextStatus == 'connected') {
        showActionMessage(context, 'Auto Tracker is ready. You can scan now.');
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    profileSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && isPendingBrowser) {
      showActionMessage(context, 'Checking Auto Tracker setup status.');
    }
  }

  Future<void> saveSetup() async {
    if (!consentGiven) {
      showActionMessage(
        context,
        'Confirm consent before enabling Auto Tracker.',
      );
      return;
    }
    if (isConnected) {
      showActionMessage(
        context,
        'Auto Tracker is already connected. Scan now when ready.',
      );
      return;
    }
    setState(() => saving = true);
    try {
      await currentUserDoc().set({
        'trackerPrefs': {
          'mode': 'auto',
          'autoEnabled': true,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        'autoTracker': {
          'status': 'setup_pending_oauth',
          'provider': 'gmail',
          'applicationSignals': applicationSignals,
          'interviewSignals': interviewSignals,
          'outcomeSignals': outcomeSignals,
          'storeSnippets': storeSnippets,
          'consentGiven': true,
          'consentVersion': '2026-06-gmail-auto-tracker-v1',
          'updatedAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));
      setState(() => autoTrackerStatus = 'setup_pending_oauth');
      await createNotification(
        'Auto Tracker setup saved',
        'Gmail auto-detection is queued for the secure backend integration pass.',
        icon: 'timeline',
      );
      if (mounted) {
        showActionMessage(
          context,
          'Auto Tracker setup saved. Connect securely next.',
        );
      }
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> connectGmail() async {
    if (isConnected) {
      showActionMessage(
        context,
        'Auto Tracker is already connected. Scan now when ready.',
      );
      return;
    }
    if (!consentGiven) {
      showActionMessage(context, 'Confirm consent before connecting Gmail.');
      return;
    }
    setState(() => saving = true);
    try {
      await currentUserDoc().set({
        'trackerPrefs': {
          'mode': 'auto',
          'autoEnabled': true,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        'autoTracker': {
          'status': 'setup_pending_oauth',
          'provider': 'gmail',
          'applicationSignals': applicationSignals,
          'interviewSignals': interviewSignals,
          'outcomeSignals': outcomeSignals,
          'storeSnippets': storeSnippets,
          'consentGiven': true,
          'consentVersion': '2026-06-gmail-auto-tracker-v1',
          'updatedAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));

      final requestDoc = currentUserDoc()
          .collection('gmail_connect_requests')
          .doc();
      await requestDoc.set({
        'status': 'pending',
        'source': 'android_app',
        'createdAt': FieldValue.serverTimestamp(),
      });
      final uid = Uri.encodeComponent(currentUid);
      final requestId = Uri.encodeComponent(requestDoc.id);
      final url = Uri.parse(
        '$cloudFunctionsBaseUrl/startGmailAutoTracker?uid=$uid&requestId=$requestId',
      );
      final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        showActionMessage(context, 'Could not open Gmail consent page.');
      } else if (mounted) {
        setState(() => autoTrackerStatus = 'oauth_started');
        showActionMessage(
          context,
          'Complete consent in the browser, then return here.',
        );
      }
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> scanNow() async {
    setState(() => saving = true);
    try {
      await currentUserDoc().collection('gmail_commands').add({
        'type': 'scanNow',
        'status': 'queued',
        'createdAt': FieldValue.serverTimestamp(),
      });
      await currentUserDoc().set({
        'autoTracker': {
          'status': 'scan_queued',
          'updatedAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));
      if (mounted) {
        showActionMessage(
          context,
          'Scan queued. Results will appear in tracker.',
        );
      }
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> disableAutoTracker() async {
    setState(() => saving = true);
    try {
      await currentUserDoc().collection('gmail_commands').add({
        'type': 'disconnect',
        'status': 'queued',
        'createdAt': FieldValue.serverTimestamp(),
      });
      await createNotification(
        'Auto Tracker disconnect queued',
        'Nexora will revoke Gmail access and return your tracker to manual mode.',
        icon: 'timeline',
      );
      if (mounted) {
        setState(() => autoTrackerStatus = 'disconnect_queued');
        showActionMessage(context, 'Auto Tracker disconnect queued.');
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget signalTile({
    required String title,
    required String body,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MissionCard(
        title: title,
        body: body,
        action: value ? 'On' : 'Off',
        icon: icon,
        onTap: () => onChanged(!value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const LinkSubPage(
        eyebrow: 'AUTO TRACKER',
        title: 'Preparing\nsetup.',
        subtitle: 'Loading your tracker preferences.',
        children: [LoadingList(count: 3)],
      );
    }

    return LinkSubPage(
      eyebrow: 'AUTO TRACKER',
      title: 'Let Nexora\nread signals.',
      subtitle: isConnected
          ? 'Setup is complete. Scan when you want Nexora to check for new application signals.'
          : 'Auto Tracker is optional. It requires clear consent and can be disconnected anytime.',
      children: [
        StatusBanner(
          title: statusTitle,
          body: statusBody,
          icon: Icons.mark_email_read_rounded,
        ),
        const SizedBox(height: NexoraSpace.smd),
        const EmptyStateCard(
          icon: Icons.security_rounded,
          title: 'Privacy-first setup',
          body:
              'Nexora will only look for application, registration, interview and outcome emails. Full inbox scanning is not required for normal app use.',
        ),
        const SizedBox(height: NexoraSpace.smd),
        signalTile(
          title: 'Application confirmations',
          body:
              'Detect submitted applications, registrations and saved source confirmations.',
          value: applicationSignals,
          onChanged: (value) => setState(() => applicationSignals = value),
          icon: Icons.mark_email_read_rounded,
        ),
        signalTile(
          title: 'Interview and next steps',
          body:
              'Detect shortlist, interview invite, assessment and follow-up messages.',
          value: interviewSignals,
          onChanged: (value) => setState(() => interviewSignals = value),
          icon: Icons.event_available_rounded,
        ),
        signalTile(
          title: 'Outcome signals',
          body:
              'Detect selected, waitlisted, rejected or closed application updates.',
          value: outcomeSignals,
          onChanged: (value) => setState(() => outcomeSignals = value),
          icon: Icons.verified_rounded,
        ),
        signalTile(
          title: 'Store small email snippets',
          body:
              'Optional. Keep a short matched sentence for audit/debugging. Leave off for minimum-data mode.',
          value: storeSnippets,
          onChanged: (value) => setState(() => storeSnippets = value),
          icon: Icons.text_snippet_rounded,
        ),
        const SizedBox(height: 2),
        ConsentPanel(
          checked: consentGiven,
          onChanged: (value) => setState(() => consentGiven = value),
        ),
        const SizedBox(height: 18),
        if (!isConnected) ...[
          PremiumButton(
            label: saving ? 'Saving...' : 'Save Auto Tracker setup',
            icon: Icons.check_rounded,
            onTap: saving ? () {} : saveSetup,
          ),
          const SizedBox(height: NexoraSpace.smd),
          PremiumButton(
            label: saving
                ? 'Opening...'
                : isPendingBrowser
                ? 'Finish setup in browser'
                : 'Connect securely',
            icon: isPendingBrowser
                ? Icons.open_in_new_rounded
                : Icons.lock_rounded,
            onTap: saving ? () {} : connectGmail,
          ),
          const SizedBox(height: NexoraSpace.smd),
          MiniActionButton(
            label: 'Scan after connecting',
            icon: Icons.manage_search_rounded,
            onTap: () => showActionMessage(
              context,
              'Connect Auto Tracker first, then scan for updates.',
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
        ] else ...[
          PremiumButton(
            label: saving ? 'Scanning...' : 'Scan now',
            icon: Icons.manage_search_rounded,
            onTap: saving ? () {} : scanNow,
          ),
          const SizedBox(height: NexoraSpace.smd),
          MiniActionButton(
            label: 'Setup complete',
            icon: Icons.verified_rounded,
            onTap: () => showActionMessage(
              context,
              'Auto Tracker is connected. You can scan now or disconnect anytime.',
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
        ],
        MiniActionButton(
          label: 'Disable Auto Tracker',
          icon: Icons.block_rounded,
          onTap: saving ? () {} : disableAutoTracker,
        ),
      ],
    );
  }
}

class ConsentPanel extends StatelessWidget {
  const ConsentPanel({
    super.key,
    required this.checked,
    required this.onChanged,
  });

  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!checked),
      borderRadius: BorderRadius.circular(NexoraRadius.floating),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LinkTone.panel(context),
          borderRadius: BorderRadius.circular(NexoraRadius.floating),
          border: Border.all(
            color: checked ? LinkTone.accent(context) : LinkTone.line(context),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              checked
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              color: checked
                  ? LinkTone.accentStrong(context)
                  : LinkTone.muted(context),
            ),
            const SizedBox(width: NexoraSpace.smd),
            Expanded(
              child: Text(
                'I understand Auto Tracker requires Gmail permission, can be disconnected anytime, and will only be used to update my Nexora application tracker.',
                style: TextStyle(
                  color: LinkTone.text(context),
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NexoraColors.accentStrong.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(NexoraRadius.feature),
        border: Border.all(
          color: NexoraColors.accentStrong.withValues(alpha: .30),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: LinkTone.accentStrong(context), size: 22),
          const SizedBox(width: NexoraSpace.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: LinkTone.text(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: NexoraSpace.xxs),
                Text(
                  body,
                  style: TextStyle(
                    color: LinkTone.muted(context),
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

class PostOpportunityTypePage extends StatelessWidget {
  const PostOpportunityTypePage({super.key});

  @override
  Widget build(BuildContext context) {
    return NexoraSubPageShell(
      title: 'Post Opportunity',
      eyebrow: 'PUBLISH',
      subtitle: 'Choose the type of listing you want to share.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostTypeCard(
            icon: Icons.calendar_month_rounded,
            color: NexoraColors.accent,
            title: 'Opportunity / Event',
            body:
                'Post internships, hackathons, competitions, research programs, volunteer opportunities, platforms and more.',
            onTap: () => openLinkPage(
              context,
              const CreateOpportunityPage(
                initialCategory: 'Opportunity / Event',
              ),
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
          PostTypeCard(
            icon: Icons.business_center_rounded,
            color: NexoraColors.success,
            title: 'Freelance Task',
            body:
                'Post student work, projects or tasks that others can work on and earn.',
            onTap: () =>
                openLinkPage(context, const FreelanceServiceDetailsPage()),
          ),
          const SizedBox(height: NexoraSpace.smd),
          PostTypeCard(
            icon: Icons.copy_all_rounded,
            color: NexoraColors.warning,
            title: 'Both',
            body:
                'Post an opportunity and a freelance task if it should show in both sections.',
            onTap: () =>
                openLinkPage(context, const FreelanceServiceDetailsPage()),
          ),
          const SizedBox(height: NexoraSpace.lg),
          const NexoraCard(
            child: Row(
              children: [
                Icon(Icons.verified_user_outlined, color: NexoraColors.accent),
                SizedBox(width: NexoraSpace.smd),
                Expanded(
                  child: Text(
                    'All posts are reviewed by our team before being published to ensure quality and safety.',
                    style: TextStyle(
                      color: NexoraColors.text,
                      fontSize: 12,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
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

class PostTypeCard extends StatelessWidget {
  const PostTypeCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NexoraCard(
      onTap: onTap,
      accent: color,
      padding: const EdgeInsets.all(NexoraSpace.md),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(NexoraRadius.control),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: NexoraSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: NexoraType.section,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: NexoraSpace.xxs),
                Text(
                  body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: NexoraColors.muted,
                    fontSize: NexoraType.caption,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: NexoraColors.text),
        ],
      ),
    );
  }
}

class CreateOpportunityPage extends StatefulWidget {
  const CreateOpportunityPage({super.key, this.initialCategory = 'Internship'});

  final String initialCategory;

  @override
  State<CreateOpportunityPage> createState() => _CreateOpportunityPageState();
}

class _CreateOpportunityPageState extends State<CreateOpportunityPage> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final organizerController = TextEditingController();
  final modeController = TextEditingController();
  final linkController = TextEditingController();
  final shortDescriptionController = TextEditingController();
  final contactController = TextEditingController();
  late String category;
  bool loading = false;

  static const _draftFields = [
    'title',
    'org',
    'mode',
    'link',
    'desc',
    'contact',
    'category',
  ];

  @override
  void initState() {
    super.initState();
    category = switch (widget.initialCategory) {
      'Freelance Task' => 'Freelance',
      'Both' => 'Both',
      'Opportunity / Event' => 'Internship',
      _ => widget.initialCategory,
    };
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final title = prefs.getString('opp_draft_title') ?? '';
    final desc = prefs.getString('opp_draft_desc') ?? '';
    if (title.isEmpty && desc.isEmpty) return;
    if (!mounted) return;
    setState(() {
      titleController.text = title;
      organizerController.text = prefs.getString('opp_draft_org') ?? '';
      modeController.text = prefs.getString('opp_draft_mode') ?? '';
      linkController.text = prefs.getString('opp_draft_link') ?? '';
      shortDescriptionController.text = desc;
      contactController.text = prefs.getString('opp_draft_contact') ?? '';
      final cat = prefs.getString('opp_draft_category');
      if (cat != null && cat.isNotEmpty) category = cat;
    });
  }

  Future<void> saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('opp_draft_title', titleController.text);
    await prefs.setString('opp_draft_org', organizerController.text);
    await prefs.setString('opp_draft_mode', modeController.text);
    await prefs.setString('opp_draft_link', linkController.text);
    await prefs.setString('opp_draft_desc', shortDescriptionController.text);
    await prefs.setString('opp_draft_contact', contactController.text);
    await prefs.setString('opp_draft_category', category);
    if (mounted) showActionMessage(context, 'Draft saved on this device.');
  }

  Future<void> _clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    for (final field in _draftFields) {
      await prefs.remove('opp_draft_$field');
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    organizerController.dispose();
    modeController.dispose();
    linkController.dispose();
    shortDescriptionController.dispose();
    contactController.dispose();
    super.dispose();
  }

  Future<void> createListing() async {
    if (formKey.currentState?.validate() != true) {
      showActionMessage(
        context,
        'Complete the required fields before continuing.',
        kind: ActionMessageKind.warning,
      );
      return;
    }
    if (!await ensureVerifiedStudent(context)) return;
    if (!mounted) return;
    setState(() => loading = true);
    final title = cleanText(titleController.text, maxLength: 140);
    final organizer = cleanText(organizerController.text, maxLength: 160);
    final modeValue = cleanText(modeController.text, maxLength: 80);
    final description = cleanText(
      shortDescriptionController.text,
      maxLength: 260,
    );
    final officialUrl = cleanOptionalHttpsUrl(linkController.text);
    if (linkController.text.trim().isNotEmpty && officialUrl.isEmpty) {
      setState(() => loading = false);
      showActionMessage(
        context,
        'Use a valid https official link.',
        kind: ActionMessageKind.warning,
      );
      return;
    }
    final item = Opportunity(
      logo: initialsFromTitle(title),
      title: title,
      subtitle: description.isEmpty ? organizer : description,
      tag: category,
      meta: modeValue.isEmpty ? 'Verify' : modeValue,
      accent: accentForTag(category),
      focus: organizer.isEmpty ? 'Student opportunity' : organizer,
      mode: modeValue.isEmpty ? 'Varies' : modeValue,
      eligibility: 'Check official rules',
      website: officialUrl,
    );
    try {
      final listingDoc = opportunitiesCollection.doc();
      await listingDoc.set({
        ...item.toFirestore(),
        'createdBy': currentUid,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'pending_review',
      });
      await createNotification(
        'Listing submitted',
        '${item.title} is queued for review before it appears in Discover.',
        icon: 'fact_check',
        targetType: 'opportunity',
        targetId: listingDoc.id,
      );
      await _clearDraft();
      if (mounted) {
        showActionMessage(context, 'Listing submitted for review.');
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NexoraFixedPageShell(
      title: 'New Opportunity / Task',
      trailing: TextButton(
        onPressed: loading ? null : saveDraft,
        child: const Text('Save'),
      ),
      child: Column(
        children: [
          const PostStepIndicator(),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(
                NexoraSpace.page,
                NexoraSpace.lg,
                NexoraSpace.page,
                NexoraSpace.xxl,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '1. Basic Details',
                      style: TextStyle(
                        color: NexoraColors.text,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 18),
                    PostFormInput(
                      label: 'Title',
                      hint: 'Enter opportunity / task title',
                      controller: titleController,
                      required: true,
                    ),
                    const SizedBox(height: NexoraSpace.md),
                    PostFormInput(
                      label: 'Organisation / Posted by',
                      hint: 'Enter organisation or your name',
                      controller: organizerController,
                      required: true,
                    ),
                    const SizedBox(height: NexoraSpace.md),
                    PostFormInput(
                      label: 'Short Description',
                      hint: 'Describe about this opportunity / task',
                      controller: shortDescriptionController,
                      required: true,
                      maxLines: 4,
                    ),
                    const SizedBox(height: NexoraSpace.md),
                    PostFormInput(
                      label: 'Website / Apply Link',
                      hint: 'https://',
                      controller: linkController,
                      required: true,
                      suffixIcon: Icons.link_rounded,
                    ),
                    const SizedBox(height: NexoraSpace.md),
                    PostFormInput(
                      label: 'Contact Email',
                      hint: 'youremail@example.com',
                      controller: contactController,
                    ),
                    const SizedBox(height: NexoraSpace.md),
                    PostFormInput(
                      label: 'Mode / Area',
                      hint: 'Online / Hybrid / India / Global',
                      controller: modeController,
                    ),
                    const SizedBox(height: NexoraSpace.lg),
                    const Text(
                      'Category',
                      style: TextStyle(
                        color: NexoraColors.text,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.sm),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        for (final item in [
                          'Internship',
                          'Hackathon',
                          'Competition',
                          'Research',
                          'Volunteer',
                          'Freelance',
                          'Both',
                        ])
                          HomeFilterPill(
                            label: item,
                            active: category == item,
                            onTap: () => setState(() => category = item),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const NexoraCard(
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: NexoraColors.accent,
                          ),
                          SizedBox(width: NexoraSpace.smd),
                          Expanded(
                            child: Text(
                              'Nexora will generate an initial-based logo for this listing.',
                              style: TextStyle(
                                color: NexoraColors.muted,
                                fontSize: NexoraType.body,
                                height: 1.35,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: loading ? null : createListing,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6E39FF),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              loading ? 'Submitting...' : 'Next',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: NexoraSpace.smd),
                            const Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                      ),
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

class PostStepIndicator extends StatelessWidget {
  const PostStepIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = ['Basic', 'Details', 'Eligibility', 'Deadline', 'Publish'];
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
      decoration: const BoxDecoration(
        color: NexoraColors.surfaceStrong,
        border: Border(
          top: BorderSide(color: NexoraColors.line),
          bottom: BorderSide(color: NexoraColors.line),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Expanded(
              child: Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == 0
                          ? NexoraColors.accent
                          : NexoraColors.surface,
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          color: i == 0 ? Colors.white : NexoraColors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    steps[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: i == 0 ? NexoraColors.text : NexoraColors.muted,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (i != steps.length - 1)
              Container(width: 14, height: 1, color: NexoraColors.line),
          ],
        ],
      ),
    );
  }
}

class PostFormInput extends StatelessWidget {
  const PostFormInput({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.required = false,
    this.maxLines = 1,
    this.suffixIcon,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool required;
  final int maxLines;
  final IconData? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return NexoraField(
      controller: controller,
      label: required ? '$label *' : label,
      hint: hint,
      maxLines: maxLines,
      validator: required
          ? (value) => value == null || value.trim().isEmpty
                ? '$label is required'
                : null
          : null,
      suffixIcon: suffixIcon == null
          ? null
          : Icon(suffixIcon, color: NexoraColors.muted, size: 18),
    );
  }
}

class HomeFilterPill extends StatelessWidget {
  const HomeFilterPill({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NexoraRadius.pill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? NexoraColors.accent.withValues(alpha: .16)
              : NexoraColors.surface.withValues(alpha: .78),
          borderRadius: BorderRadius.circular(NexoraRadius.pill),
          border: Border.all(
            color: active ? const Color(0xFF8D5CFF) : NexoraColors.line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF5B32D6) : NexoraColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
