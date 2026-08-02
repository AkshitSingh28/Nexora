part of 'main.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final nameController = TextEditingController();
  final headlineController = TextEditingController();
  final portfolioController = TextEditingController();
  final githubController = TextEditingController();
  final linkedinController = TextEditingController();
  bool loading = false;

  @override
  void initState() {
    super.initState();
    currentUserDoc().get().then((doc) {
      final data = doc.data() ?? {};
      if (!mounted) return;
      nameController.text = (data['displayName'] ?? currentUserName).toString();
      headlineController.text = (data['headline'] ?? '').toString();
      portfolioController.text = (data['portfolioUrl'] ?? '').toString();
      githubController.text = (data['githubUrl'] ?? '').toString();
      linkedinController.text = (data['linkedinUrl'] ?? '').toString();
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    headlineController.dispose();
    portfolioController.dispose();
    githubController.dispose();
    linkedinController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    setState(() => loading = true);
    final name = cleanText(nameController.text, maxLength: 80);
    try {
      await FirebaseAuth.instance.currentUser?.updateDisplayName(name);
      await currentUserDoc().set({
        'displayName': name,
        'headline': cleanText(headlineController.text, maxLength: 160),
        'portfolioUrl': cleanOptionalHttpsUrl(portfolioController.text),
        'githubUrl': cleanOptionalHttpsUrl(githubController.text),
        'linkedinUrl': cleanOptionalHttpsUrl(linkedinController.text),
        'email': FirebaseAuth.instance.currentUser?.email,
        'emailVerified': FirebaseAuth.instance.currentUser?.emailVerified,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await upsertPublicProfile();
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      eyebrow: 'EDIT PROFILE',
      title: 'Edit profile',
      subtitle:
          'Keep your account, portfolio, and public builder identity aligned.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ProfileStrengthCard(),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Display name',
            hint: 'Sukhbir Singh',
            controller: nameController,
            required: true,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Headline',
            hint: 'Flutter developer, AI builder',
            controller: headlineController,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Portfolio URL',
            hint: 'https://...',
            controller: portfolioController,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'GitHub URL',
            hint: 'https://github.com/yourname',
            controller: githubController,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'LinkedIn URL',
            hint: 'https://linkedin.com/in/yourname',
            controller: linkedinController,
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: loading ? null : saveProfile,
            icon: const Icon(Icons.check_rounded),
            label: Text(loading ? 'Saving...' : 'Save profile'),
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

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return NexoraPageShell(
      topBar: NexoraTopBar(
        title: 'Settings',
        showSettings: false,
        showNotifications: false,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        NexoraSpace.page,
        NexoraSpace.md,
        NexoraSpace.page,
        NexoraSpace.xxl,
      ),
      child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: watchUserDoc(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const NexoraStateCard(
              icon: Icons.cloud_off_rounded,
              title: 'Settings unavailable',
              body: 'Check your connection and try opening Settings again.',
            );
          }
          final data = snapshot.data?.data() ?? {};
          final name = (data['displayName'] ?? currentUserName).toString();
          final headline = (data['headline'] ?? 'Student builder').toString();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: NexoraColors.text,
                  fontSize: NexoraType.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: NexoraSpace.xs),
              Text(
                headline,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: NexoraColors.muted,
                  fontSize: NexoraType.body,
                ),
              ),
              const SizedBox(height: NexoraSpace.xl),
              const Text(
                'Account',
                style: TextStyle(
                  color: NexoraColors.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: NexoraSpace.sm),
              const LightSettingsTile(
                label: 'Notifications',
                body: 'Push alerts, reminders, and updates',
                icon: Icons.notifications_rounded,
                page: NotificationsPage(),
              ),
              const LightSettingsTile(
                label: 'Profile edit',
                body: 'Name, headline, links, and resume',
                icon: Icons.person_rounded,
                page: ProfileEditPage(),
              ),
              const LightSettingsTile(
                label: 'Saved opportunities',
                body: 'Your saved shortlist',
                icon: Icons.bookmark_rounded,
                page: SavedOpportunitiesPage(),
              ),
              const LightSettingsTile(
                label: 'Messages',
                body: 'Inbox and conversations',
                icon: Icons.chat_bubble_rounded,
                page: MessagesPage(),
              ),
              const SizedBox(height: NexoraSpace.smd),
              const Text(
                'Safety and support',
                style: TextStyle(
                  color: NexoraColors.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: NexoraSpace.sm),
              const LightSettingsTile(
                label: 'Report and safety',
                body: 'Report issues and review safety controls',
                icon: Icons.flag_rounded,
                page: ReportPage(),
              ),
              const LightSettingsTile(
                label: 'Help and support',
                body: 'Get help using Nexora',
                icon: Icons.help_rounded,
                page: HelpSupportPage(),
              ),
              const LightSettingsTile(
                label: 'Privacy and terms',
                body: 'Policies, terms, and privacy',
                icon: Icons.privacy_tip_rounded,
                page: PrivacyTermsPage(),
              ),
              StreamBuilder<bool>(
                stream: watchIsAdmin(),
                builder: (context, adminSnapshot) {
                  if (adminSnapshot.data != true) {
                    return const SizedBox.shrink();
                  }
                  return const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: NexoraSpace.smd),
                      Text(
                        'Admin previews',
                        style: TextStyle(
                          color: NexoraColors.text,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: NexoraSpace.sm),
                      LightSettingsTile(
                        label: 'Offline state preview',
                        body: 'Preview app offline state',
                        icon: Icons.wifi_off_rounded,
                        page: OfflineStatePage(),
                      ),
                      LightSettingsTile(
                        label: 'Error state preview',
                        body: 'Preview global error state',
                        icon: Icons.error_rounded,
                        page: GlobalErrorPage(),
                      ),
                      LightSettingsTile(
                        label: 'Loading state preview',
                        body: 'Preview skeleton loading state',
                        icon: Icons.hourglass_top_rounded,
                        page: LoadingSkeletonPage(),
                      ),
                      LightSettingsTile(
                        label: 'AI usage',
                        body: 'Gemini calls by day, feature and user',
                        icon: Icons.insights_rounded,
                        page: AiUsagePage(),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: NexoraSpace.smd),
              const LightSettingsTile(
                label: 'Delete account',
                body: 'Request permanent account deletion',
                icon: Icons.delete_forever_rounded,
                danger: true,
                page: AccountDeletionPage(),
              ),
              const SizedBox(height: NexoraSpace.smd),
              LightSettingsActionTile(
                label: 'Sign out',
                body: 'Return to the login screen on this device',
                icon: Icons.logout_rounded,
                danger: true,
                onTap: () async {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  await FirebaseAuth.instance.signOut();
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class SettingsProfileCard extends StatelessWidget {
  const SettingsProfileCard({
    super.key,
    required this.name,
    required this.headline,
  });

  final String name;
  final String headline;

  @override
  Widget build(BuildContext context) {
    return RevampSurface(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF7EF2E7), Color(0xFF9B5CFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: NexoraColors.line),
            ),
            child: Text(
              initialsFromTitle(name),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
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
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: NexoraColors.text,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.4,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.verified_rounded,
                      color: NexoraColors.success,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: NexoraSpace.xxs),
                Text(
                  headline,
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
    );
  }
}

class LightSettingsTile extends StatelessWidget {
  const LightSettingsTile({
    super.key,
    required this.label,
    required this.body,
    required this.icon,
    required this.page,
    this.danger = false,
  });

  final String label;
  final String body;
  final IconData icon;
  final Widget page;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return LightSettingsActionTile(
      label: label,
      body: body,
      icon: icon,
      danger: danger,
      onTap: () => openLinkPage(context, page),
    );
  }
}

class LightSettingsActionTile extends StatelessWidget {
  const LightSettingsActionTile({
    super.key,
    required this.label,
    required this.body,
    required this.icon,
    required this.onTap,
    this.danger = false,
  });

  final String label;
  final String body;
  final IconData icon;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? NexoraColors.danger : NexoraColors.accent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F172A), Color(0xFF09111E)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: .07)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: .05),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: NexoraSpace.smd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: NexoraColors.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.xxs),
                    Text(
                      body,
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
              ),
              Icon(Icons.chevron_right_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class InternshipPreferencesPage extends StatefulWidget {
  const InternshipPreferencesPage({super.key});

  @override
  State<InternshipPreferencesPage> createState() =>
      _InternshipPreferencesPageState();
}

class _InternshipPreferencesPageState extends State<InternshipPreferencesPage> {
  final rolesController = TextEditingController();
  final areaController = TextEditingController();
  bool openToInternships = true;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    currentUserDoc().get().then((doc) {
      final data = doc.data() ?? {};
      if (!mounted) return;
      setState(() {
        openToInternships = data['openToInternships'] != false;
        rolesController.text =
            (data['internshipRoles'] ?? 'Software, AI/ML, Product').toString();
        areaController.text =
            (data['internshipAreas'] ?? 'Remote, India, Global').toString();
      });
    });
  }

  @override
  void dispose() {
    rolesController.dispose();
    areaController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    setState(() => loading = true);
    try {
      await currentUserDoc().set({
        'openToInternships': openToInternships,
        'internshipRoles': cleanText(rolesController.text, maxLength: 180),
        'internshipAreas': cleanText(areaController.text, maxLength: 180),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await createNotification(
        'Internship preferences updated',
        openToInternships
            ? 'Nexora will use your role and area preferences for matching.'
            : 'Your profile is no longer marked open to internships.',
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'INTERNSHIP SIGNAL',
      title: 'Choose how\nyour profile appears.',
      subtitle:
          'These preferences help Nexora shape recommendations and profile signals.',
      children: [
        MissionCard(
          title: openToInternships
              ? 'Open to internships'
              : 'Not open right now',
          body: openToInternships
              ? 'Your profile can show internship availability.'
              : 'You can still discover and save internships privately.',
          action: openToInternships ? 'On' : 'Off',
          icon: Icons.work_rounded,
          onTap: () => setState(() => openToInternships = !openToInternships),
        ),
        const SizedBox(height: NexoraSpace.md),
        LinkInput(
          label: 'Preferred roles',
          hint: 'Software, AI/ML, Product, Design',
          icon: Icons.badge_rounded,
          controller: rolesController,
        ),
        const SizedBox(height: NexoraSpace.md),
        LinkInput(
          label: 'Preferred area',
          hint: 'Remote, India, USA, Global',
          icon: Icons.public_rounded,
          controller: areaController,
        ),
        const SizedBox(height: NexoraSpace.xxl),
        PremiumButton(
          label: loading ? 'Saving...' : 'Save preferences',
          icon: Icons.check_rounded,
          onTap: loading ? () {} : save,
        ),
      ],
    );
  }
}

class CommunityPresencePage extends StatefulWidget {
  const CommunityPresencePage({super.key});

  @override
  State<CommunityPresencePage> createState() => _CommunityPresencePageState();
}

class _CommunityPresencePageState extends State<CommunityPresencePage> {
  final teamController = TextEditingController();
  final statusController = TextEditingController();
  bool availableForTeams = true;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    currentUserDoc().get().then((doc) {
      final data = doc.data() ?? {};
      if (!mounted) return;
      setState(() {
        availableForTeams = data['availableForTeams'] != false;
        teamController.text =
            (data['teamInterests'] ?? 'Hackathons, AI builds, Flutter apps')
                .toString();
        statusController.text =
            (data['communityStatus'] ?? 'Open to serious student teams')
                .toString();
      });
    });
  }

  @override
  void dispose() {
    teamController.dispose();
    statusController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    setState(() => loading = true);
    try {
      await currentUserDoc().set({
        'availableForTeams': availableForTeams,
        'teamInterests': cleanText(teamController.text, maxLength: 180),
        'communityStatus': cleanText(statusController.text, maxLength: 180),
        'communityWaitlist': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await createNotification(
        'Community presence updated',
        'Your team and community signal has been saved.',
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'COMMUNITY PRESENCE',
      title: 'Show how\nyou build with others.',
      subtitle:
          'Community is still in preview, but your availability and interests can be saved now.',
      children: [
        MissionCard(
          title: availableForTeams ? 'Available for teams' : 'Hidden for now',
          body: availableForTeams
              ? 'Students can discover you for team-based work.'
              : 'Your community availability is private.',
          action: availableForTeams ? 'Visible' : 'Private',
          icon: Icons.groups_rounded,
          onTap: () => setState(() => availableForTeams = !availableForTeams),
        ),
        const SizedBox(height: NexoraSpace.md),
        LinkInput(
          label: 'Team interests',
          hint: 'Hackathons, AI, frontend, design',
          icon: Icons.interests_rounded,
          controller: teamController,
        ),
        const SizedBox(height: NexoraSpace.md),
        LinkInput(
          label: 'Community status',
          hint: 'Open to weekend build teams',
          icon: Icons.forum_rounded,
          controller: statusController,
        ),
        const SizedBox(height: NexoraSpace.xxl),
        PremiumButton(
          label: loading ? 'Saving...' : 'Save community signal',
          icon: Icons.check_rounded,
          onTap: loading ? () {} : save,
        ),
      ],
    );
  }
}

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'HELP',
      title: 'Support for\nstudent builders.',
      subtitle:
          'FAQs, account help, listing reports, safety resources and product feedback.',
      children: [
        MissionCard(
          icon: Icons.support_agent_rounded,
          title: 'Contact Provaris',
          body:
              'For account help, product feedback, listing quality, partnerships or safety concerns, contact the Nexora team through support@nexora.app.',
          action: 'Email',
          onTap: () => openExternalUri(
            context,
            Uri(
              scheme: 'mailto',
              path: 'support@nexora.app',
              query: 'subject=Nexora support request',
            ),
          ),
        ),
        const SizedBox(height: NexoraSpace.smd),
        MissionCard(
          icon: Icons.flag_rounded,
          title: 'Report unsafe listings',
          body:
              'If an opportunity looks misleading, outdated, unsafe or spammy, use Report and safety so admins can review it before students act on it.',
          action: 'Report',
          onTap: () => openLinkPage(context, const ReportPage()),
        ),
        const SizedBox(height: NexoraSpace.smd),
        MissionCard(
          title: 'Open report flow',
          body: 'Send a listing, profile or community concern for review.',
          action: 'Report',
          icon: Icons.shield_rounded,
          onTap: () => openLinkPage(context, const ReportPage()),
        ),
      ],
    );
  }
}

class PrivacyTermsPage extends StatelessWidget {
  const PrivacyTermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'LEGAL',
      title: 'Privacy\nand terms.',
      subtitle:
          'The core legal and safety commitments shown before public launch.',
      children: [
        MissionCard(
          icon: Icons.verified_user_rounded,
          title: 'Privacy summary',
          body:
              'Nexora uses account, profile, interests, saved listings, application tracker, community and usage data to provide discovery, recommendations, safety, support and product improvement.',
          action: 'Open',
          onTap: () =>
              openOfficialLink(context, 'https://tonexora.com/privacy'),
        ),
        const SizedBox(height: NexoraSpace.smd),
        MissionCard(
          icon: Icons.rule_rounded,
          title: 'Terms summary',
          body:
              'Students must provide accurate information, verify opportunity details on official sources, and avoid spam, abuse, misleading content or unsafe community behavior.',
          action: 'Open',
          onTap: () => openOfficialLink(context, 'https://tonexora.com/terms'),
        ),
        const SizedBox(height: NexoraSpace.smd),
        MissionCard(
          icon: Icons.delete_outline_rounded,
          title: 'Data deletion',
          body:
              'Users can request account deletion from settings. Deletion requests should be reviewed with the published privacy policy and account records.',
          action: 'Request',
          onTap: () => openLinkPage(context, const AccountDeletionPage()),
        ),
      ],
    );
  }
}

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final emailController = TextEditingController();
  String? status;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> sendReset() async {
    final email = emailController.text.trim();
    if (email.isEmpty) return;
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      setState(() => status = 'Reset email sent.');
    } on FirebaseAuthException catch (error) {
      setState(() => status = error.message ?? 'Unable to send reset email.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'ACCOUNT RECOVERY',
      title: 'Reset your\npassword.',
      subtitle:
          'Recover access with a secure reset link sent to your registered email.',
      children: [
        LinkInput(
          label: 'Student email',
          hint: 'you@university.edu',
          icon: Icons.mail_rounded,
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: NexoraSpace.md),
        PremiumButton(
          label: 'Send reset link',
          icon: Icons.mark_email_read_rounded,
          onTap: sendReset,
        ),
        if (status != null) ...[
          const SizedBox(height: 18),
          EmptyStateCard(
            icon: Icons.lock_reset_rounded,
            title: 'Password recovery',
            body: status!,
          ),
        ],
      ],
    );
  }
}

class EmailVerificationPage extends StatelessWidget {
  const EmailVerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'STUDENT TRUST',
      title: 'Verify your\nstudent email.',
      subtitle:
          'Verification keeps teams, mentors, and opportunity owners safer as the network grows.',
      children: [
        const EmptyStateCard(
          icon: Icons.verified_rounded,
          title: 'University email verification',
          body:
              'Send a secure verification email and unlock student-only posting once confirmed.',
        ),
        const SizedBox(height: 18),
        PremiumButton(
          label: 'Send verification email',
          icon: Icons.mark_email_read_rounded,
          onTap: () async {
            final sent = await sendNexoraEmailVerification();
            if (context.mounted) {
              showActionMessage(
                context,
                sent
                    ? 'Verification email sent.'
                    : 'Verification email is temporarily rate-limited. Please try again later.',
                kind: sent ? ActionMessageKind.info : ActionMessageKind.warning,
              );
            }
          },
        ),
      ],
    );
  }
}

class PublicProfilePage extends StatelessWidget {
  const PublicProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: watchUserDoc(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() ?? {};
        final name = (data['displayName'] ?? currentUserName).toString();
        final headline = (data['headline'] ?? 'Student builder').toString();
        final portfolio = (data['portfolioUrl'] ?? '').toString();
        final githubUrl = (data['githubUrl'] ?? '').toString();
        final linkedinUrl = (data['linkedinUrl'] ?? '').toString();
        final linkedProofCount = [
          portfolio,
          githubUrl,
          linkedinUrl,
        ].where((value) => value.trim().isNotEmpty).length;
        return LinkSubPage(
          eyebrow: 'PUBLIC PROFILE',
          title: name,
          subtitle: headline,
          children: [
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      LinkAvatar(initials: initialsFromTitle(name)),
                      const SizedBox(width: NexoraSpace.md),
                      Expanded(
                        child: Text(
                          headline,
                          style: TextStyle(color: LinkTone.muted(context)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    portfolio.isEmpty
                        ? 'Portfolio link not added yet.'
                        : 'Portfolio: $portfolio',
                    style: TextStyle(
                      color: LinkTone.text(context),
                      fontSize: 15,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.smd),
                  if (githubUrl.isNotEmpty)
                    LinkSocialRow(
                      label: 'GitHub',
                      value: githubUrl,
                      icon: Icons.code_rounded,
                    ),
                  if (linkedinUrl.isNotEmpty) ...[
                    const SizedBox(height: NexoraSpace.sm),
                    LinkSocialRow(
                      label: 'LinkedIn',
                      value: linkedinUrl,
                      icon: Icons.business_center_rounded,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: NexoraSpace.lg),
            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    value: linkedProofCount.toString(),
                    label: 'Links',
                    color: NexoraColors.cyan,
                  ),
                ),
                const SizedBox(width: NexoraSpace.smd),
                Expanded(
                  child: MetricCard(
                    value: portfolio.isNotEmpty ? 'Yes' : 'No',
                    label: 'Portfolio',
                    color: NexoraColors.gold,
                  ),
                ),
                const SizedBox(width: NexoraSpace.smd),
                Expanded(
                  child: MetricCard(
                    value:
                        FirebaseAuth.instance.currentUser?.emailVerified == true
                        ? 'Yes'
                        : 'No',
                    label: 'Verified',
                    color: NexoraColors.teal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: NexoraSpace.lg),
            if (portfolio.isEmpty && githubUrl.isEmpty && linkedinUrl.isEmpty)
              MissionCard(
                title: 'No public proof added yet',
                body:
                    'Add your portfolio, GitHub, or LinkedIn from profile edit to make this page useful.',
                action: 'Edit',
                icon: Icons.add_link_rounded,
                onTap: () => openLinkPage(context, const ProfileEditPage()),
              )
            else
              MissionCard(
                title: 'Public proof links',
                body:
                    'This profile now shows only links and verification data added by the user.',
                action: 'Manage',
                icon: Icons.verified_rounded,
                onTap: () => openLinkPage(context, const ProfileEditPage()),
              ),
          ],
        );
      },
    );
  }
}

class LinkSocialRow extends StatelessWidget {
  const LinkSocialRow({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return NexoraPressable(
      onTap: () => openOfficialLink(context, value),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LinkTone.panel(context),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: LinkTone.line(context)),
        ),
        child: Row(
          children: [
            Icon(icon, color: LinkTone.accent(context), size: 20),
            const SizedBox(width: NexoraSpace.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: LinkTone.text(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.xxs),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: LinkTone.muted(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.open_in_new_rounded,
              color: LinkTone.accent(context),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class TeamDetailsPage extends StatelessWidget {
  const TeamDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'TEAM MATCHING',
      title: 'Find a team\nthat can ship.',
      subtitle:
          'A serious team page for hackathons, competitions and student project squads.',
      children: [
        PremiumButton(
          label: 'Create team',
          icon: Icons.add_rounded,
          onTap: () => openLinkPage(context, const CreateTeamPage()),
        ),
        const SizedBox(height: NexoraSpace.lg),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: sharedAppStream(
            'teams_recent',
            () => teamsCollection
                .orderBy('createdAt', descending: true)
                .limit(20)
                .snapshots(),
          ),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? [];
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingList(count: 2);
            }
            if (docs.isEmpty) {
              return const EmptyStateCard(
                icon: Icons.groups_2_rounded,
                title: 'No teams yet',
                body: 'Create a team brief and invite student builders.',
              );
            }
            return Column(
              children: docs.map((doc) {
                final data = doc.data();
                final isOwner = data['ownerId'] == currentUid;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: MissionCard(
                    title: (data['name'] ?? 'Team').toString(),
                    body:
                        '${data['competition'] ?? 'Open project'} - roles: ${data['roles'] ?? 'Builders'}',
                    action: isOwner ? 'Delete' : 'Join',
                    icon: Icons.groups_rounded,
                    onTap: () => isOwner
                        ? deleteTeam(doc.id)
                        : joinTeam(context, doc.id),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class CreateTeamPage extends StatefulWidget {
  const CreateTeamPage({super.key});

  @override
  State<CreateTeamPage> createState() => _CreateTeamPageState();
}

class _CreateTeamPageState extends State<CreateTeamPage> {
  final nameController = TextEditingController();
  final competitionController = TextEditingController();
  final rolesController = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    nameController.dispose();
    competitionController.dispose();
    rolesController.dispose();
    super.dispose();
  }

  Future<void> createTeam() async {
    if (nameController.text.trim().isEmpty) return;
    if (!await ensureVerifiedStudent(context)) return;
    setState(() => loading = true);
    try {
      await teamsCollection.add({
        'name': cleanText(nameController.text, maxLength: 120),
        'competition': cleanText(competitionController.text, maxLength: 160),
        'roles': cleanText(rolesController.text, maxLength: 300),
        'ownerId': currentUid,
        'ownerName': currentUserName,
        'members': [currentUid],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await createNotification('Team created', nameController.text.trim());
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'CREATE TEAM',
      title: 'Assemble your\nbuild crew.',
      subtitle: 'Post a team need with clear roles, timeline and ambition.',
      children: [
        LinkInput(
          label: 'Team name',
          hint: 'Nexus Builders',
          icon: Icons.badge_rounded,
          controller: nameController,
        ),
        const SizedBox(height: NexoraSpace.md),
        LinkInput(
          label: 'Competition',
          hint: 'Global AI Challenge',
          icon: Icons.emoji_events_rounded,
          controller: competitionController,
        ),
        const SizedBox(height: NexoraSpace.md),
        LinkInput(
          label: 'Roles needed',
          hint: 'Flutter, ML, Design',
          icon: Icons.groups_rounded,
          controller: rolesController,
        ),
        const SizedBox(height: NexoraSpace.xl),
        PremiumButton(
          label: loading ? 'Publishing...' : 'Publish team brief',
          icon: Icons.publish_rounded,
          onTap: loading ? () {} : createTeam,
        ),
      ],
    );
  }
}

class PostDetailsPage extends StatelessWidget {
  const PostDetailsPage({super.key, this.postId});

  final String? postId;

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'COMMUNITY POST',
      title: 'Student stories\nwith signal.',
      subtitle:
          'Posts should surface learnings, demos, wins, questions and authentic student momentum.',
      children: [
        if (postId == null)
          const EmptyStateCard(
            icon: Icons.forum_rounded,
            title: 'Select a post',
            body: 'Open a community post from the feed to view details.',
          )
        else
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: sharedAppStream(
              'post/$postId',
              () => postsCollection.doc(postId).snapshots(),
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingList(count: 2);
              }
              final data = snapshot.data?.data() ?? {};
              final likes = (data['likes'] ?? 0) as int;
              final owner = data['authorId'] == currentUid;
              return GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (data['title'] ?? 'Community post').toString(),
                      style: TextStyle(
                        color: LinkTone.text(context),
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.xs),
                    Text(
                      '${data['authorName'] ?? 'Student'} - ${data['tags'] ?? 'Build update'}',
                      style: TextStyle(color: LinkTone.muted(context)),
                    ),
                    const SizedBox(height: NexoraSpace.lg),
                    Row(
                      children: [
                        Expanded(
                          child: MiniActionButton(
                            label: '$likes likes',
                            icon: Icons.favorite_rounded,
                            onTap: () => likePost(context, postId!, likes),
                          ),
                        ),
                        if (owner) ...[
                          const SizedBox(width: NexoraSpace.sm),
                          Expanded(
                            child: MiniActionButton(
                              label: 'Delete',
                              icon: Icons.delete_rounded,
                              onTap: () {
                                deletePost(postId!);
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        const SizedBox(height: NexoraSpace.md),
        MissionCard(
          title: 'Create your own post',
          body: 'Share a build log, demo, team need, question or win.',
          action: 'Write',
          icon: Icons.edit_rounded,
          onTap: () => openLinkPage(context, const CreateCommunityPostPage()),
        ),
      ],
    );
  }
}

class CreateCommunityPostPage extends StatefulWidget {
  const CreateCommunityPostPage({super.key});

  @override
  State<CreateCommunityPostPage> createState() =>
      _CreateCommunityPostPageState();
}

class _CreateCommunityPostPageState extends State<CreateCommunityPostPage> {
  final titleController = TextEditingController();
  final tagsController = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    titleController.dispose();
    tagsController.dispose();
    super.dispose();
  }

  Future<void> createPost() async {
    if (titleController.text.trim().isEmpty) return;
    if (!await ensureVerifiedStudent(context)) return;
    setState(() => loading = true);
    final title = cleanText(titleController.text, maxLength: 140);
    try {
      final postDoc = postsCollection.doc();
      await postDoc.set({
        'title': title,
        'body': '',
        'tags': cleanText(tagsController.text, maxLength: 180),
        'authorId': currentUid,
        'authorName': currentUserName,
        'likes': 0,
        'visibility': 'public',
        'status': 'published',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await createNotification(
        'Post published',
        title,
        icon: 'forum',
        targetType: 'post',
        targetId: postDoc.id,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'CREATE POST',
      title: 'Share useful\nstudent signal.',
      subtitle:
          'Share a concise build log, question, win, demo note or team need.',
      children: [
        LinkInput(
          label: 'Post title',
          hint: 'What did you build or learn?',
          icon: Icons.title_rounded,
          controller: titleController,
        ),
        const SizedBox(height: NexoraSpace.md),
        LinkInput(
          label: 'Tags',
          hint: 'Flutter, AI, Hackathon',
          icon: Icons.sell_rounded,
          controller: tagsController,
        ),
        const SizedBox(height: NexoraSpace.xl),
        PremiumButton(
          label: loading ? 'Publishing...' : 'Publish post',
          icon: Icons.send_rounded,
          onTap: loading ? () {} : createPost,
        ),
      ],
    );
  }
}

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'MESSAGES',
      title: 'Focused inbox\nfor builders.',
      subtitle:
          'Conversations from gigs, services and team-ups you are part of.',
      children: [
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: watchThreads(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingList(count: 4);
            }
            final docs = [...?snapshot.data?.docs];
            docs.sort((a, b) {
              final at = a.data()['updatedAt'];
              final bt = b.data()['updatedAt'];
              if (at is Timestamp && bt is Timestamp) return bt.compareTo(at);
              return 0;
            });
            if (docs.isEmpty) {
              return const EmptyStateCard(
                icon: Icons.forum_rounded,
                title: 'No conversations yet',
                body:
                    'Message a seller, applicant or service contact to start a chat.',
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
        ),
      ],
    );
  }
}

class ResumeManagerPage extends StatelessWidget {
  const ResumeManagerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'RESUME',
      title: 'Resume versions\nready to send.',
      subtitle:
          'Manage internship, hackathon and project-focused resumes in one place.',
      children: [
        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: watchUserDoc(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const LoadingList(count: 1);
            }
            final data = snapshot.data?.data() ?? {};
            final resumeUrl = (data['resumeUrl'] ?? '').toString();
            final resumeLabel = (data['resumeLabel'] ?? 'Primary resume')
                .toString();
            return Column(
              children: [
                if (resumeUrl.isEmpty)
                  const EmptyStateCard(
                    icon: Icons.description_rounded,
                    title: 'No resume link added yet',
                    body:
                        'Add a Google Drive, OneDrive, Notion, portfolio or PDF link so you can open it quickly before applying.',
                  )
                else ...[
                  MissionCard(
                    title: resumeLabel,
                    body: 'Saved resume link - ready to open before applying.',
                    action: 'Open',
                    icon: Icons.picture_as_pdf_rounded,
                    onTap: () => openOfficialLink(context, resumeUrl),
                  ),
                  const SizedBox(height: NexoraSpace.smd),
                  MissionCard(
                    title: 'Resume review checklist',
                    body:
                        'Check proof of work, quantified impact, project links, spelling and role-specific keywords.',
                    action: 'Review',
                    icon: Icons.fact_check_rounded,
                    onTap: () => openLinkPage(
                      context,
                      ResumeReviewChecklistPage(resumeUrl: resumeUrl),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                PremiumButton(
                  label: resumeUrl.isEmpty
                      ? 'Add resume link'
                      : 'Update resume link',
                  icon: Icons.cloud_upload_rounded,
                  onTap: () =>
                      openLinkPage(context, const ResumeLinkEditorPage()),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class ResumeLinkEditorPage extends StatefulWidget {
  const ResumeLinkEditorPage({super.key});

  @override
  State<ResumeLinkEditorPage> createState() => _ResumeLinkEditorPageState();
}

class _ResumeLinkEditorPageState extends State<ResumeLinkEditorPage> {
  final labelController = TextEditingController(text: 'Primary resume');
  final urlController = TextEditingController();
  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    currentUserDoc().get().then((doc) {
      final data = doc.data() ?? {};
      if (!mounted) return;
      labelController.text = (data['resumeLabel'] ?? 'Primary resume')
          .toString();
      urlController.text = (data['resumeUrl'] ?? '').toString();
    });
  }

  @override
  void dispose() {
    labelController.dispose();
    urlController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final resumeUrl = cleanOptionalHttpsUrl(urlController.text);
    if (resumeUrl.isEmpty) {
      setState(() => error = 'Add a valid https resume link.');
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await currentUserDoc().set({
        'resumeLabel': cleanText(labelController.text, maxLength: 80),
        'resumeUrl': resumeUrl,
        'resumeUpdatedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await createNotification(
        'Resume updated',
        'Your resume link is ready from Profile and Resume Manager.',
      );
      if (mounted) Navigator.of(context).pop();
    } catch (saveError) {
      if (mounted) {
        setState(() => error = friendlySaveError(saveError));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'RESUME LINK',
      title: 'Keep one\nresume ready.',
      subtitle:
          'Add a secure, shareable resume link for applications and profile reviews.',
      children: [
        LinkInput(
          label: 'Resume label',
          hint: 'Software internship resume',
          icon: Icons.label_rounded,
          controller: labelController,
        ),
        const SizedBox(height: NexoraSpace.md),
        LinkInput(
          label: 'Resume URL',
          hint: 'https://drive.google.com/...',
          icon: Icons.link_rounded,
          controller: urlController,
          keyboardType: TextInputType.url,
        ),
        if (error != null) ...[
          const SizedBox(height: NexoraSpace.smd),
          Text(
            error!,
            style: const TextStyle(
              color: NexoraColors.danger,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: NexoraSpace.xxl),
        PremiumButton(
          label: loading ? 'Saving...' : 'Save resume',
          icon: Icons.check_rounded,
          onTap: loading ? () {} : save,
        ),
      ],
    );
  }
}

class ResumeReviewChecklistPage extends StatelessWidget {
  const ResumeReviewChecklistPage({super.key, required this.resumeUrl});

  final String resumeUrl;

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'RESUME REVIEW',
      title: 'Final check\nbefore applying.',
      subtitle:
          'Use this checklist before sending your resume to internships, research programs and competitions.',
      children: [
        const EmptyStateCard(
          icon: Icons.checklist_rounded,
          title: 'Review checklist',
          body:
              'Confirm your latest projects, proof links, role keywords, quantified outcomes, education details and contact information are accurate.',
        ),
        const SizedBox(height: NexoraSpace.smd),
        MissionCard(
          title: 'Open resume file',
          body:
              'Review the saved resume in your external browser or drive app.',
          action: 'Open',
          icon: Icons.open_in_new_rounded,
          onTap: () => openOfficialLink(context, resumeUrl),
        ),
      ],
    );
  }
}

class PortfolioProjectsPage extends StatelessWidget {
  const PortfolioProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'PORTFOLIO',
      title: 'Proof of work\nthat speaks.',
      subtitle: 'Projects with clear problem, stack, role, outcome and links.',
      children: [
        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: watchUserDoc(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const LoadingList(count: 2);
            }
            final data = snapshot.data?.data() ?? {};
            final projects = ((data['projects'] as List?) ?? [])
                .whereType<Map>()
                .map((item) => item.cast<String, dynamic>())
                .toList();
            if (projects.isEmpty) {
              return const EmptyStateCard(
                icon: Icons.workspaces_rounded,
                title: 'No projects added yet',
                body:
                    'Add real portfolio projects with stack, role, outcome, and public links.',
              );
            }
            return Column(
              children: [
                for (final project in projects) ...[
                  MissionCard(
                    title: (project['title'] ?? 'Project').toString(),
                    body:
                        '${project['stack'] ?? 'Stack'} - ${project['outcome'] ?? 'Outcome'}',
                    action: 'Open',
                    icon: Icons.terminal_rounded,
                    onTap: () {
                      final url = (project['url'] ?? '').toString();
                      if (url.isEmpty) {
                        showActionMessage(context, 'Project link not added.');
                      } else {
                        openOfficialLink(context, url);
                      }
                    },
                  ),
                  const SizedBox(height: NexoraSpace.smd),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        PremiumButton(
          label: 'Add project',
          icon: Icons.add_rounded,
          onTap: () => openLinkPage(context, const AddProjectPage()),
        ),
      ],
    );
  }
}

class AddProjectPage extends StatefulWidget {
  const AddProjectPage({super.key});

  @override
  State<AddProjectPage> createState() => _AddProjectPageState();
}

class _AddProjectPageState extends State<AddProjectPage> {
  final titleController = TextEditingController();
  final stackController = TextEditingController();
  final outcomeController = TextEditingController();
  final urlController = TextEditingController();
  bool loading = false;
  String? error;

  @override
  void dispose() {
    titleController.dispose();
    stackController.dispose();
    outcomeController.dispose();
    urlController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final title = cleanText(titleController.text, maxLength: 100);
    if (title.isEmpty) {
      setState(() => error = 'Add a project title.');
      return;
    }
    final projectUrl = cleanOptionalHttpsUrl(urlController.text);
    if (urlController.text.trim().isNotEmpty && projectUrl.isEmpty) {
      setState(() => error = 'Use a valid https project link.');
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await currentUserDoc().set({
        'projects': FieldValue.arrayUnion([
          {
            'title': title,
            'stack': cleanText(stackController.text, maxLength: 120),
            'outcome': cleanText(outcomeController.text, maxLength: 160),
            'url': projectUrl,
            'createdAtText': DateTime.now().toIso8601String(),
          },
        ]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await createNotification('Project added', title);
      await upsertPublicProfile();
      if (mounted) Navigator.of(context).pop();
    } catch (saveError) {
      if (mounted) {
        setState(() => error = friendlySaveError(saveError));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      eyebrow: 'ADD PROJECT',
      title: 'Add a project',
      subtitle:
          'Use public demos, GitHub repositories, case studies or portfolio pages.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostFormInput(
            label: 'Project title',
            hint: 'AI Resume Reviewer',
            controller: titleController,
            required: true,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Stack',
            hint: 'Flutter, cloud backend, Python',
            controller: stackController,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Outcome',
            hint: 'Helped students improve resumes faster',
            controller: outcomeController,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Project URL',
            hint: 'https://github.com/...',
            controller: urlController,
          ),
          if (error != null) ...[
            const SizedBox(height: NexoraSpace.smd),
            Text(
              error!,
              style: const TextStyle(
                color: NexoraColors.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: NexoraSpace.xxl),
          ElevatedButton.icon(
            onPressed: loading ? null : save,
            icon: const Icon(Icons.check_rounded),
            label: Text(loading ? 'Saving...' : 'Save project'),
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

class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'ACHIEVEMENTS',
      title: 'Badges, wins\nand proof.',
      subtitle:
          'A dedicated record of hackathon wins, certificates, ranks and community milestones.',
      children: [
        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: watchUserDoc(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const LoadingList(count: 2);
            }
            final data = snapshot.data?.data() ?? {};
            final achievements = ((data['achievements'] as List?) ?? [])
                .whereType<Map>()
                .map((item) => item.cast<String, dynamic>())
                .toList();
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: MetricCard(
                        value: achievements.length.toString(),
                        label: 'Added',
                        color: NexoraColors.gold,
                      ),
                    ),
                    const SizedBox(width: NexoraSpace.smd),
                    const Expanded(
                      child: MetricCard(
                        value: '0',
                        label: 'Verified',
                        color: NexoraColors.cyan,
                      ),
                    ),
                    const SizedBox(width: NexoraSpace.smd),
                    const Expanded(
                      child: MetricCard(
                        value: 'New',
                        label: 'Ledger',
                        color: NexoraColors.teal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: NexoraSpace.lg),
                if (achievements.isEmpty)
                  const EmptyStateCard(
                    icon: Icons.military_tech_rounded,
                    title: 'Achievement ledger',
                    body:
                        'Store certificates, rankings, team wins and verified participation here.',
                  )
                else
                  for (final achievement in achievements) ...[
                    MissionCard(
                      title: (achievement['title'] ?? 'Achievement').toString(),
                      body:
                          '${achievement['type'] ?? 'Proof'} - ${achievement['issuer'] ?? 'Issuer'}',
                      action: 'Saved',
                      icon: Icons.military_tech_rounded,
                      onTap: () => showActionMessage(
                        context,
                        'Achievement saved in your profile.',
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.smd),
                  ],
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        PremiumButton(
          label: 'Add achievement',
          icon: Icons.add_rounded,
          onTap: () => openLinkPage(context, const AddAchievementPage()),
        ),
      ],
    );
  }
}

class AddAchievementPage extends StatefulWidget {
  const AddAchievementPage({super.key});

  @override
  State<AddAchievementPage> createState() => _AddAchievementPageState();
}

class _AddAchievementPageState extends State<AddAchievementPage> {
  final titleController = TextEditingController();
  final issuerController = TextEditingController();
  final typeController = TextEditingController();
  bool loading = false;
  String? error;

  @override
  void dispose() {
    titleController.dispose();
    issuerController.dispose();
    typeController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final title = cleanText(titleController.text, maxLength: 100);
    if (title.isEmpty) {
      setState(() => error = 'Add an achievement title.');
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await currentUserDoc().set({
        'achievements': FieldValue.arrayUnion([
          {
            'title': title,
            'issuer': cleanText(issuerController.text, maxLength: 100),
            'type': cleanText(typeController.text, maxLength: 80),
            'createdAtText': DateTime.now().toIso8601String(),
          },
        ]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await createNotification('Achievement added', title);
      await upsertPublicProfile();
      if (mounted) Navigator.of(context).pop();
    } catch (saveError) {
      if (mounted) {
        setState(() => error = friendlySaveError(saveError));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FreelanceSubPage(
      eyebrow: 'ADD ACHIEVEMENT',
      title: 'Add an achievement',
      subtitle:
          'Add hackathon wins, certificates, rankings, volunteering proof or competition results.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostFormInput(
            label: 'Title',
            hint: 'Top 10 finalist',
            controller: titleController,
            required: true,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Issuer',
            hint: 'Organizer or institution',
            controller: issuerController,
          ),
          const SizedBox(height: NexoraSpace.md),
          PostFormInput(
            label: 'Type',
            hint: 'Hackathon, certificate, competition',
            controller: typeController,
          ),
          if (error != null) ...[
            const SizedBox(height: NexoraSpace.smd),
            Text(
              error!,
              style: const TextStyle(
                color: NexoraColors.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: NexoraSpace.xxl),
          ElevatedButton.icon(
            onPressed: loading ? null : save,
            icon: const Icon(Icons.check_rounded),
            label: Text(loading ? 'Saving...' : 'Save achievement'),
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

class MentorDirectoryPage extends StatelessWidget {
  const MentorDirectoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'MENTORS',
      title: 'Guidance from\npeople ahead.',
      subtitle: 'Resume reviews, mock interviews, build feedback and roadmaps.',
      children: [
        MissionCard(
          title: 'Anika Rao',
          body: 'Product designer - portfolio reviews - hackathon pitching.',
          action: 'View',
          icon: Icons.person_search_rounded,
          onTap: () => openLinkPage(context, const MentorProfilePage()),
        ),
        const SizedBox(height: NexoraSpace.smd),
        MissionCard(
          title: 'Dev Mehta',
          body: 'Backend engineer - system design - internship prep.',
          action: 'View',
          icon: Icons.engineering_rounded,
          onTap: () => openLinkPage(context, const MentorProfilePage()),
        ),
      ],
    );
  }
}

class MentorProfilePage extends StatelessWidget {
  const MentorProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'MENTOR PROFILE',
      title: 'Book sharper\nfeedback.',
      subtitle:
          'Mentor pages should make availability, expertise and outcomes clear.',
      children: [
        GlassPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  LinkAvatar(initials: 'AR'),
                  SizedBox(width: NexoraSpace.smd),
                ],
              ),
              const SizedBox(height: NexoraSpace.smd),
              Text(
                'Anika Rao - Senior Product Designer',
                style: TextStyle(
                  color: LinkTone.text(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: NexoraSpace.lg),
              Text(
                'Helps students sharpen portfolios, tell better project stories and prepare stronger hackathon demos.',
                style: TextStyle(color: LinkTone.muted(context), height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        PremiumButton(
          label: 'Request session',
          icon: Icons.calendar_month_rounded,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final targetController = TextEditingController();
  final reasonController = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    targetController.dispose();
    reasonController.dispose();
    super.dispose();
  }

  Future<void> submitReport() async {
    final target = cleanText(targetController.text, maxLength: 160);
    final reason = cleanText(reasonController.text, maxLength: 1000);
    if (target.isEmpty || reason.isEmpty) {
      showActionMessage(context, 'Add what you are reporting and the reason.');
      return;
    }
    if (!await ensureVerifiedStudent(context)) return;
    if (!mounted) return;
    setState(() => loading = true);
    try {
      await reportsCollection.add({
        'uid': currentUid,
        'targetType': 'general',
        'targetId': target,
        'reason': reason,
        'status': 'pending_review',
        'createdAt': FieldValue.serverTimestamp(),
      });
      await createNotification(
        'Report submitted',
        'Your safety report was sent to the review queue.',
        icon: 'shield',
      );
      if (!mounted) return;
      showActionMessage(context, 'Report submitted for review.');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showSaveError(context, error);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'SAFETY',
      title: 'Report a\nlisting or user.',
      subtitle:
          'Trust flows are essential before community posts, DMs and public profiles launch.',
      children: [
        LinkInput(
          label: 'What are you reporting?',
          hint: 'Listing, post, message or profile',
          icon: Icons.flag_rounded,
          controller: targetController,
        ),
        const SizedBox(height: NexoraSpace.md),
        LinkInput(
          label: 'Reason',
          hint: 'Spam, scam, harassment, misleading opportunity',
          icon: Icons.report_problem_rounded,
          controller: reasonController,
        ),
        const SizedBox(height: NexoraSpace.xl),
        PremiumButton(
          label: loading ? 'Submitting...' : 'Submit report',
          icon: Icons.shield_rounded,
          onTap: loading ? () {} : submitReport,
        ),
      ],
    );
  }
}

class AdminModerationPage extends StatelessWidget {
  const AdminModerationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'ADMIN',
      title: 'Moderation\ncommand center.',
      subtitle:
          'For reviewing listings, reports, flagged posts and student verification.',
      children: [
        StreamBuilder<bool>(
          stream: watchIsAdmin(),
          builder: (context, adminSnapshot) {
            final isAdmin = adminSnapshot.data ?? false;
            if (!isAdmin) {
              return const EmptyStateCard(
                icon: Icons.admin_panel_settings_rounded,
                title: 'Admin access required',
                body:
                    'Create an admin record for your user ID to approve, reject, edit or delete official listings.',
              );
            }
            return Column(
              children: [
                const SeedOpportunitiesCard(),
                const SizedBox(height: NexoraSpace.smd),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: sharedAppStream(
                    'opportunities_pending_review',
                    () => opportunitiesCollection
                        .where('status', isEqualTo: 'pending_review')
                        .snapshots(),
                  ),
                  builder: (context, snapshot) {
                    final docs = snapshot.data?.docs ?? [];
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const LoadingList(count: 2);
                    }
                    if (docs.isEmpty) {
                      return const EmptyStateCard(
                        icon: Icons.fact_check_rounded,
                        title: 'No pending listings',
                        body:
                            'Submitted opportunities will appear here before they go live.',
                      );
                    }
                    return Column(
                      children: docs.map((doc) {
                        final item = Opportunity.fromFirestore(doc);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AdminOpportunityReviewCard(
                            item: item,
                            id: doc.id,
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: NexoraSpace.smd),
                MissionCard(
                  title: 'Safety reports',
                  body: 'Reports and moderation queues are admin-only.',
                  action: 'Open',
                  icon: Icons.shield_rounded,
                  onTap: () => openLinkPage(context, const ReportPage()),
                ),
                const SizedBox(height: NexoraSpace.smd),
                MissionCard(
                  title: 'Student verification queue',
                  body: 'Verify university emails and public profile claims.',
                  action: 'Verify',
                  icon: Icons.verified_user_rounded,
                  onTap: () => showActionMessage(
                    context,
                    'Verification queue is reserved for the admin workflow.',
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class AdminOpportunityReviewCard extends StatelessWidget {
  const AdminOpportunityReviewCard({
    super.key,
    required this.item,
    required this.id,
  });

  final Opportunity item;
  final String id;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OpportunityCard(
            item: item,
            onTap: () => openOfficialLink(context, item.website),
          ),
          const SizedBox(height: NexoraSpace.smd),
          Row(
            children: [
              Expanded(
                child: MiniActionButton(
                  label: 'Approve',
                  icon: Icons.check_rounded,
                  onTap: () async {
                    await updateOpportunityApproval(id, 'approved');
                  },
                ),
              ),
              const SizedBox(width: NexoraSpace.sm),
              Expanded(
                child: MiniActionButton(
                  label: 'Reject',
                  icon: Icons.close_rounded,
                  onTap: () async {
                    await updateOpportunityApproval(id, 'rejected');
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SeedOpportunitiesCard extends StatefulWidget {
  const SeedOpportunitiesCard({super.key});

  @override
  State<SeedOpportunitiesCard> createState() => _SeedOpportunitiesCardState();
}

class _SeedOpportunitiesCardState extends State<SeedOpportunitiesCard> {
  bool loading = false;
  String? status;

  Future<void> seed() async {
    setState(() {
      loading = true;
      status = null;
    });
    try {
      await seedOpportunitiesToFirestore();
      final count = launchReadyOpportunities.length;
      setState(() => status = 'Uploaded $count current listings.');
    } catch (error) {
      setState(() => status = 'Upload failed: $error');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> confirmAndSeed(BuildContext context) async {
    final confirmed = await showCarbonConfirm(
      context: context,
      title: 'Upload dataset?',
      body:
          'This re-seeds the opportunities collection and deletes any stored listings that are no longer launch-ready. This cannot be undone.',
      confirmLabel: 'Upload',
      icon: Icons.cloud_upload_rounded,
    );
    if (confirmed) await seed();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MissionCard(
          title: 'Upload PDF dataset',
          body:
              'Seeds ${launchReadyOpportunities.length} dated, upcoming hackathons, internships and competitions into the live opportunities dataset.',
          action: loading ? 'Uploading' : 'Upload',
          icon: Icons.cloud_upload_rounded,
          onTap: loading ? () {} : () => confirmAndSeed(context),
        ),
        if (status != null) ...[
          const SizedBox(height: NexoraSpace.sm),
          Text(
            status!,
            style: TextStyle(
              color: LinkTone.muted(context),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
