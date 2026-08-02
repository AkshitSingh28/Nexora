part of 'main.dart';

class RevampSurface extends StatelessWidget {
  const RevampSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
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
            color: NexoraColors.accent.withValues(alpha: .12),
            blurRadius: 32,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: child,
    );
  }
}

class NexoraCommandHeader extends StatelessWidget {
  const NexoraCommandHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return RevampSurface(
      padding: const EdgeInsets.all(18),
      child: Stack(
        children: [
          Positioned(
            right: -46,
            top: -48,
            child: GlowBlob(
              color: NexoraColors.accentStrong.withValues(alpha: .15),
              size: 168,
            ),
          ),
          Positioned(
            right: 28,
            bottom: -76,
            child: GlowBlob(
              color: NexoraColors.cyan.withValues(alpha: .08),
              size: 156,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: NexoraColors.cyan.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(NexoraRadius.pill),
                        border: Border.all(
                          color: NexoraColors.cyan.withValues(alpha: .20),
                        ),
                      ),
                      child: Text(
                        eyebrow,
                        style: const TextStyle(
                          color: NexoraColors.cyan,
                          fontSize: 10,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.md),
                    Text(
                      title,
                      style: const TextStyle(
                        color: NexoraColors.text,
                        fontSize: 34,
                        height: .98,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.7,
                      ),
                    ),
                    const SizedBox(height: NexoraSpace.sm),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: NexoraSpace.smd),
              Column(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [NexoraColors.cyan, NexoraColors.accent],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: NexoraColors.cyan.withValues(alpha: .20),
                          blurRadius: 22,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: NexoraColors.ink, size: 26),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(height: NexoraSpace.sm),
                    trailing!,
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class NexoraMetricPill extends StatelessWidget {
  const NexoraMetricPill({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.color = NexoraColors.cyan,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: NexoraColors.surface.withValues(alpha: .78),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: .18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: NexoraSpace.sm),
          Text(
            value,
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: NexoraColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class AppLogoButton extends StatelessWidget {
  const AppLogoButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LinkTone.line(context)),
      ),
      child: Image.asset(
        LinkAssets.logoTransparent,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.link_rounded, color: NexoraColors.cyan, size: 20),
      ),
    );
  }
}

class DiscoverSearchConsole extends StatelessWidget {
  const DiscoverSearchConsole({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onFilterTap,
    this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilterTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            padding: const EdgeInsets.only(left: 14, right: 6),
            decoration: BoxDecoration(
              color: NexoraColors.surfaceStrong,
              borderRadius: BorderRadius.circular(NexoraRadius.control),
              border: Border.all(color: NexoraColors.line),
              boxShadow: [
                BoxShadow(
                  color: NexoraColors.accentStrong.withValues(alpha: .08),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: NexoraColors.muted, size: 19),
                const SizedBox(width: NexoraSpace.sm),
                Expanded(
                  child: TextField(
                    controller: controller,
                    onChanged: onChanged,
                    textInputAction: TextInputAction.search,
                    style: const TextStyle(
                      color: NexoraColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search opportunities...',
                      hintStyle: const TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                if (onClear != null)
                  IconButton(
                    onPressed: onClear,
                    icon: Icon(
                      Icons.close_rounded,
                      color: NexoraColors.muted,
                      size: 18,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: NexoraSpace.sm),
        InkWell(
          onTap: onFilterTap,
          borderRadius: BorderRadius.circular(NexoraRadius.control),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: NexoraColors.accent,
              borderRadius: BorderRadius.circular(NexoraRadius.control),
              boxShadow: [
                BoxShadow(
                  color: NexoraColors.accent.withValues(alpha: .22),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(Icons.tune_rounded, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class RevampTrackerHeader extends StatelessWidget {
  const RevampTrackerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const NexoraCommandHeader(
      eyebrow: 'GROWTH PIPELINE',
      title: 'From saved\nto selected.',
      subtitle:
          'Track applications, event deadlines, team invites, follow-ups, and every serious next step.',
      icon: Icons.timeline_rounded,
    );
  }
}

class RevampTrackerModePanel extends StatelessWidget {
  const RevampTrackerModePanel({
    super.key,
    required this.selectedMode,
    required this.onModeChanged,
  });

  final String selectedMode;
  final ValueChanged<String> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return RevampSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tracker mode',
            style: TextStyle(
              color: NexoraColors.text,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.xxs),
          Text(
            selectedMode == 'Auto'
                ? 'Auto mode uses email signals to keep you updated.'
                : 'You have full control. You update every stage.',
            style: const TextStyle(
              color: NexoraColors.muted,
              fontSize: 12,
              height: 1.3,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: NexoraSpace.md),
          Row(
            children: [
              Expanded(
                child: RevampModeChoice(
                  title: 'Manual',
                  subtitle: 'You update stages',
                  icon: Icons.touch_app_rounded,
                  active: selectedMode == 'Manual',
                  onTap: () => onModeChanged('Manual'),
                ),
              ),
              const SizedBox(width: NexoraSpace.sm),
              Expanded(
                child: RevampModeChoice(
                  title: 'Auto',
                  subtitle: 'Email signal scanning',
                  icon: Icons.auto_awesome_rounded,
                  active: selectedMode == 'Auto',
                  onTap: () => onModeChanged('Auto'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RevampModeChoice extends StatelessWidget {
  const RevampModeChoice({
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
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active
              ? NexoraColors.accent.withValues(alpha: .08)
              : NexoraColors.surface.withValues(alpha: .78),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active ? NexoraColors.accent : NexoraColors.line,
            width: active ? 1.2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: active ? NexoraColors.accent : NexoraColors.muted,
              size: 21,
            ),
            const SizedBox(height: NexoraSpace.smd),
            Text(
              title,
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 15,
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

class RevampActionButton extends StatelessWidget {
  const RevampActionButton({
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
    return SizedBox(
      height: 58,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          backgroundColor: NexoraColors.surfaceStrong,
          foregroundColor: NexoraColors.accent,
          side: const BorderSide(color: NexoraColors.line),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}

class RevampTrackerStats extends StatelessWidget {
  const RevampTrackerStats({
    super.key,
    required this.saved,
    required this.applied,
    required this.interview,
    required this.offer,
  });

  final int saved;
  final int applied;
  final int interview;
  final int offer;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: RevampStatTile(
            icon: Icons.bookmark_border_rounded,
            label: 'Saved',
            value: saved,
            color: NexoraColors.accent,
          ),
        ),
        const SizedBox(width: NexoraSpace.xs),
        Expanded(
          child: RevampStatTile(
            icon: Icons.send_rounded,
            label: 'Applied',
            value: applied,
            color: NexoraColors.accent,
          ),
        ),
        const SizedBox(width: NexoraSpace.xs),
        Expanded(
          child: RevampStatTile(
            icon: Icons.groups_rounded,
            label: 'Interview',
            value: interview,
            color: const Color(0xFFFF9F1C),
          ),
        ),
        const SizedBox(width: NexoraSpace.xs),
        Expanded(
          child: RevampStatTile(
            icon: Icons.emoji_events_rounded,
            label: 'Offer',
            value: offer,
            color: const Color(0xFF18B870),
          ),
        ),
      ],
    );
  }
}

class RevampStatTile extends StatelessWidget {
  const RevampStatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: NexoraColors.surfaceStrong,
        borderRadius: BorderRadius.circular(NexoraRadius.feature),
        border: Border.all(color: NexoraColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: NexoraSpace.sm),
          Text(
            '$value',
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: NexoraColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class RevampAutoSetupCard extends StatelessWidget {
  const RevampAutoSetupCard({super.key});

  @override
  Widget build(BuildContext context) {
    const steps = [
      ('Connect Gmail', 'Securely connect your Gmail account'),
      ('Choose detection preferences', 'Select what Nexora should look for'),
      ('Review matched applications', 'Confirm and start tracking'),
    ];
    return RevampSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Auto Tracker setup',
            style: TextStyle(
              color: NexoraColors.text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.smd),
          for (var i = 0; i < steps.length; i++) ...[
            Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: NexoraColors.accent.withValues(alpha: .10),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: NexoraColors.accent,
                      fontSize: 11,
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
                        steps[i].$1,
                        style: const TextStyle(
                          color: NexoraColors.text,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        steps[i].$2,
                        style: const TextStyle(
                          color: NexoraColors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: NexoraColors.muted,
                ),
              ],
            ),
            if (i != steps.length - 1) const SizedBox(height: NexoraSpace.md),
          ],
          const SizedBox(height: NexoraSpace.md),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: NexoraColors.accent.withValues(alpha: .07),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, color: NexoraColors.accent),
                SizedBox(width: NexoraSpace.sm),
                Expanded(
                  child: Text(
                    'Auto tracking helps detect updates from official emails when available.',
                    style: TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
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

class RevampApplicationCard extends StatelessWidget {
  const RevampApplicationCard({
    super.key,
    required this.id,
    required this.data,
  });

  final String id;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final title = (data['title'] ?? 'Opportunity').toString();
    final organizer = (data['organizer'] ?? 'Organizer').toString();
    final status = (data['status'] ?? 'Wishlist').toString();
    final website = (data['website'] ?? data['officialUrl'] ?? '').toString();
    final accent = accentForTag(
      (data['category'] ?? data['tag'] ?? '').toString(),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NexoraPressable(
        onTap: () => openLinkPage(
          context,
          ApplicationDetailsPage(applicationId: id, initialData: data),
        ),
        child: RevampSurface(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: NexoraColors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                  ),
                  Container(width: 2, height: 82, color: NexoraColors.line),
                ],
              ),
              const SizedBox(width: NexoraSpace.smd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        LightOpportunityLogoTile(
                          text: initialsFromTitle(title),
                          color: accent,
                          website: website,
                        ),
                        const SizedBox(width: NexoraSpace.smd),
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
                                  fontSize: 16,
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
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: NexoraColors.muted,
                        ),
                      ],
                    ),
                    const SizedBox(height: NexoraSpace.smd),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in [
                          'Wishlist',
                          'Applied',
                          'Interview',
                          'Offer',
                          'Rejected',
                        ])
                          NexoraPressable(
                            onTap: () => updateApplicationStatus(id, item),
                            child: DiscoverMetaPill(
                              label: item,
                              color: status == item
                                  ? NexoraColors.accent
                                  : null,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: NexoraSpace.smd),
                    Row(
                      children: [
                        Expanded(
                          child: RevampSmallButton(
                            label: 'Open details',
                            icon: Icons.open_in_new_rounded,
                            onTap: () => openLinkPage(
                              context,
                              ApplicationDetailsPage(
                                applicationId: id,
                                initialData: data,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: NexoraSpace.sm),
                        Expanded(
                          child: RevampSmallButton(
                            label: 'Delete',
                            icon: Icons.delete_outline_rounded,
                            danger: true,
                            onTap: () => deleteApplication(id),
                          ),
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

class RevampSmallButton extends StatelessWidget {
  const RevampSmallButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.danger = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? const Color(0xFFD94B4B) : NexoraColors.accent;
    return SizedBox(
      height: 42,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 17),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color.withValues(alpha: .22)),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NexoraRadius.control),
          ),
        ),
      ),
    );
  }
}

Future<void> reportCommunityPost(BuildContext context, String postId) async {
  if (!await ensureVerifiedStudent(context)) return;
  if (!context.mounted) return;
  try {
    await reportsCollection.add({
      'uid': currentUid,
      'targetType': 'post',
      'targetId': postId,
      'reason': 'Reported from community feed',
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

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return NexoraSubPageShell(
      title: 'Community',
      eyebrow: 'COMMUNITY',
      subtitle:
          'Build logs, demos, wins, questions, and team needs from verified students.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PremiumButton(
            label: 'Write a post',
            icon: Icons.edit_rounded,
            onTap: () => openLinkPage(context, const CreateCommunityPostPage()),
          ),
          const SizedBox(height: 18),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: sharedAppStream(
              'community_posts',
              () => postsCollection
                  .where('visibility', isEqualTo: 'public')
                  .limit(100)
                  .snapshots(),
            ),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const NexoraStateCard(
                  icon: Icons.cloud_off_rounded,
                  title: 'Community unavailable',
                  body: 'Check your connection and try again.',
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingList(count: 3);
              }
              final docs = [...?snapshot.data?.docs];
              // Sort newest-first client-side so the feed needs no composite
              // Firestore index (the equality filter alone keeps the query
              // within the public-read security rule).
              docs.sort((a, b) {
                final at = a.data()['createdAt'];
                final bt = b.data()['createdAt'];
                if (at is Timestamp && bt is Timestamp) return bt.compareTo(at);
                return 0;
              });
              if (docs.isEmpty) {
                return const EmptyStateCard(
                  icon: Icons.forum_rounded,
                  title: 'No posts yet',
                  body: 'Be the first to share a build log, demo or win.',
                );
              }
              return Column(
                children: [for (final doc in docs) CommunityPostCard(doc: doc)],
              );
            },
          ),
        ],
      ),
    );
  }
}

class CommunityPostCard extends StatelessWidget {
  const CommunityPostCard({super.key, required this.doc});

  final QueryDocumentSnapshot<Map<String, dynamic>> doc;

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final likes = (data['likes'] ?? 0) as int;
    final title = (data['title'] ?? 'Community post').toString();
    final author = (data['authorName'] ?? 'Student').toString();
    final tags = (data['tags'] ?? '').toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        button: true,
        label: '$title by $author',
        child: NexoraPressable(
          onTap: () => openLinkPage(context, PostDetailsPage(postId: doc.id)),
          child: RevampSurface(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tags.trim().isEmpty ? author : '$author  -  $tags',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: NexoraSpace.smd),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => likePost(context, doc.id, likes),
                      icon: const Icon(Icons.favorite_border_rounded, size: 18),
                      label: Text('$likes'),
                      style: TextButton.styleFrom(
                        foregroundColor: NexoraColors.accent,
                        minimumSize: const Size(
                          NexoraMetrics.minTouchTarget,
                          NexoraMetrics.minTouchTarget,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Report post',
                      onPressed: () => reportCommunityPost(context, doc.id),
                      icon: const Icon(Icons.flag_outlined, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
