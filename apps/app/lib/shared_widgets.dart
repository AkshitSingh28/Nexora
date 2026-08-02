part of 'main.dart';

class LoadingSkeletonPage extends StatelessWidget {
  const LoadingSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'SYSTEM STATE',
      title: 'Loading that\nfeels premium.',
      subtitle: 'Skeleton screens for feeds, cards, profiles and dashboards.',
      children: const [
        SkeletonBlock(height: 150),
        SizedBox(height: NexoraSpace.smd),
        SkeletonBlock(height: 82),
        SizedBox(height: NexoraSpace.smd),
        SkeletonBlock(height: 82),
        SizedBox(height: NexoraSpace.smd),
        SkeletonBlock(height: 82),
      ],
    );
  }
}

class GlobalErrorPage extends StatelessWidget {
  const GlobalErrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'SYSTEM STATE',
      title: 'Something\nneeds attention.',
      subtitle: 'A calm error surface for failed requests and broken states.',
      children: [
        const EmptyStateCard(
          icon: Icons.error_rounded,
          title: 'We could not load this',
          body:
              'Retry the request, check the connection, or return to the dashboard.',
        ),
        const SizedBox(height: 18),
        PremiumButton(
          label: 'Try again',
          icon: Icons.refresh_rounded,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class OfflineStatePage extends StatelessWidget {
  const OfflineStatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LinkSubPage(
      eyebrow: 'SYSTEM STATE',
      title: 'Offline,\nbut composed.',
      subtitle:
          'A production app needs cached content and clear offline messaging.',
      children: [
        EmptyStateCard(
          icon: Icons.wifi_off_rounded,
          title: 'You are offline',
          body:
              'Saved opportunities, profile drafts and recent messages can remain available while connection returns.',
        ),
      ],
    );
  }
}

class AccountDeletionPage extends StatelessWidget {
  const AccountDeletionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'DANGER ZONE',
      title: 'Delete your\naccount.',
      subtitle:
          'Production deletion should explain impact, require confirmation and remove personal data safely.',
      children: [
        const EmptyStateCard(
          icon: Icons.delete_forever_rounded,
          title: 'Permanent action',
          body:
              'This submits a permanent deletion request for your account and associated activity. Review the policy before continuing.',
        ),
        const SizedBox(height: 18),
        PremiumButton(
          label: 'Request deletion',
          icon: Icons.warning_rounded,
          onTap: () async {
            await deletionRequestsCollection.doc(currentUid).set({
              'uid': currentUid,
              'email': FirebaseAuth.instance.currentUser?.email,
              'status': 'requested',
              'requestedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
            if (context.mounted) {
              showActionMessage(
                context,
                'Deletion request sent for review.',
                kind: ActionMessageKind.info,
              );
              Navigator.of(context).pop();
            }
          },
        ),
      ],
    );
  }
}

class SkeletonBlock extends StatelessWidget {
  const SkeletonBlock({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: LinkTone.panel(context),
        borderRadius: BorderRadius.circular(NexoraRadius.floating),
        border: Border.all(color: LinkTone.line(context)),
        gradient: LinearGradient(
          colors: [
            LinkTone.panel(context),
            NexoraColors.cyan.withValues(alpha: .08),
            LinkTone.panel(context),
          ],
        ),
      ),
    );
  }
}

/// The canonical tap wrapper: every pressable surface acknowledges contact
/// with a subtle scale-down the moment the finger lands, instead of the
/// dead-until-release feel of a bare [GestureDetector]. Use this (or an
/// Ink-based control) for anything tappable.
class NexoraPressable extends StatefulWidget {
  const NexoraPressable({
    super.key,
    required this.onTap,
    required this.child,
    this.onLongPress,
    this.behavior,
    this.enabled = true,
  });

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final HitTestBehavior? behavior;
  final bool enabled;
  final Widget child;

  @override
  State<NexoraPressable> createState() => _NexoraPressableState();
}

class _NexoraPressableState extends State<NexoraPressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled ||
        (widget.onTap == null && widget.onLongPress == null)) {
      return widget.child;
    }
    return GestureDetector(
      behavior: widget.behavior ?? HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) => _setPressed(false),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _pressed ? .98 : 1,
        duration: NexoraMotion.press,
        curve: NexoraMotion.enter,
        child: widget.child,
      ),
    );
  }
}

class LoadingList extends StatelessWidget {
  const LoadingList({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < count; i++) ...[
          const SkeletonBlock(height: 88),
          if (i != count - 1) const SizedBox(height: NexoraSpace.smd),
        ],
      ],
    );
  }
}

class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 46});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .18),
      decoration: BoxDecoration(
        color: NexoraColors.background,
        borderRadius: BorderRadius.circular(size * .32),
        border: Border.all(
          color: NexoraColors.accentStrong.withValues(alpha: .36),
        ),
        boxShadow: [
          BoxShadow(
            color: NexoraColors.accentStrong.withValues(alpha: .18),
            blurRadius: size * .85,
          ),
        ],
      ),
      child: Image.asset(LinkAssets.logoTransparent, fit: BoxFit.contain),
    );
  }
}

class LinkAvatar extends StatelessWidget {
  const LinkAvatar({super.key, required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: LinkTone.panel(context),
        shape: BoxShape.circle,
        border: Border.all(color: LinkTone.line(context)),
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: LinkTone.text(context),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class MissionHero extends StatelessWidget {
  const MissionHero({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'LINK MISSION',
                style: TextStyle(
                  color: LinkTone.accentStrong(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              const LogoMark(size: 54),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Discover opportunities. Meet builders. Prove your work.',
            style: TextStyle(
              color: LinkTone.text(context),
              fontSize: 28,
              height: 1.08,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.md),
          Text(
            'A student-first network for hackathons, internships, competitions, events, and freelance projects.',
            style: TextStyle(
              color: LinkTone.muted(context),
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF111722), Color(0xFF0B111A), Color(0xFF070A0F)],
        ),
        borderRadius: BorderRadius.circular(CarbonCanvas.cardRadius),
        border: Border.all(color: Colors.white.withValues(alpha: .085)),
        boxShadow: [
          BoxShadow(
            color: NexoraColors.accentStrong.withValues(alpha: .08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class LiveHackathonTicker extends StatefulWidget {
  const LiveHackathonTicker({super.key});

  @override
  State<LiveHackathonTicker> createState() => _LiveHackathonTickerState();
}

class _LiveHackathonTickerState extends State<LiveHackathonTicker>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final pulse =
            .45 + math.sin(controller.value * math.pi * 2).abs() * .55;
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: LinkTone.panel(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: LinkTone.line(context)),
          ),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: NexoraColors.teal.withValues(alpha: pulse),
                  boxShadow: [
                    BoxShadow(
                      color: NexoraColors.teal.withValues(alpha: .32 * pulse),
                      blurRadius: 18,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: NexoraSpace.smd),
              Expanded(
                child: Text(
                  'Live build room: 24 hackathons open - 9 teams matching',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: LinkTone.text(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: NexoraSpace.sm),
              Text(
                '</>',
                style: TextStyle(
                  color: LinkTone.accentStrong(context),
                  fontSize: 12,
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

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.value,
    required this.label,
    required this.color,
    this.onTap,
  });

  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LinkTone.panel(context),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: LinkTone.line(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 25,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: NexoraSpace.xxs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: LinkTone.muted(context), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: NexoraColors.text,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class MissionCard extends StatelessWidget {
  const MissionCard({
    super.key,
    required this.title,
    required this.body,
    required this.action,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String body;
  final String action;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NexoraRadius.feature),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                NexoraColors.surfaceStrong,
                NexoraColors.surface,
                NexoraColors.background,
              ],
            ),
            borderRadius: BorderRadius.circular(NexoraRadius.feature),
            border: Border.all(color: NexoraColors.line),
            boxShadow: [
              BoxShadow(
                color: NexoraColors.accent.withValues(alpha: .07),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: NexoraColors.accent.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: NexoraColors.accent.withValues(alpha: .22),
                  ),
                ),
                child: Icon(icon, color: NexoraColors.accent, size: 22),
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
                    const SizedBox(height: NexoraSpace.xxs),
                    Text(
                      body,
                      maxLines: 3,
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
              const SizedBox(width: NexoraSpace.smd),
              Text(
                action,
                style: const TextStyle(
                  color: NexoraColors.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                color: NexoraColors.accent,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LinkSearchBar extends StatelessWidget {
  const LinkSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.only(left: 18, right: 10),
      decoration: BoxDecoration(
        color: NexoraColors.surfaceStrong,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: NexoraColors.line),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: NexoraColors.muted, size: 20),
          const SizedBox(width: NexoraSpace.smd),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                color: NexoraColors.text,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search hackathons, internships, skills...',
                hintStyle: const TextStyle(
                  color: NexoraColors.muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          if (onClear != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: onClear,
              icon: Icon(
                Icons.close_rounded,
                color: NexoraColors.muted,
                size: 18,
              ),
            ),
        ],
      ),
    );
  }
}

class FilterRow extends StatelessWidget {
  const FilterRow({
    super.key,
    required this.filters,
    this.selected,
    this.onSelected,
  });

  final List<String> filters;
  final String? selected;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < filters.length; i++)
            Padding(
              padding: EdgeInsets.only(right: i == filters.length - 1 ? 0 : 10),
              child: LinkChip(
                label: filters[i],
                active: selected == null ? i == 0 : selected == filters[i],
                onTap: onSelected == null
                    ? null
                    : () => onSelected?.call(filters[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class LinkChip extends StatelessWidget {
  const LinkChip({
    super.key,
    required this.label,
    required this.active,
    this.onTap,
    this.compact = false,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return NexoraPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        constraints: compact ? const BoxConstraints(maxWidth: 150) : null,
        height: compact ? 31 : 42,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 16,
          vertical: 0,
        ),
        decoration: BoxDecoration(
          color: active
              ? NexoraColors.accentStrong
              : const Color(0xFF111722).withValues(alpha: .9),
          borderRadius: BorderRadius.circular(NexoraRadius.pill),
          border: Border.all(
            color: active
                ? NexoraColors.accentStrong.withValues(alpha: .65)
                : Colors.white.withValues(alpha: .085),
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: NexoraColors.accentStrong.withValues(alpha: .24),
                    blurRadius: 14,
                    offset: const Offset(0, 7),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: active ? Colors.white : NexoraColors.text,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class SpotlightCard extends StatelessWidget {
  const SpotlightCard({super.key, required this.item});

  final Opportunity item;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STUDENT MATCH',
                  style: TextStyle(
                    color: LinkTone.accentStrong(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  item.title,
                  style: TextStyle(
                    color: LinkTone.text(context),
                    fontSize: 27,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: NexoraSpace.sm),
                Text(
                  '${item.focus} - ${item.mode}. Verify dates and rules on the official source.',
                  style: TextStyle(
                    color: LinkTone.muted(context),
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: NexoraColors.gold,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () => openOfficialLink(context, item.website),
                  child: const Text(
                    'Official source',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          LogoTile(
            text: item.logo,
            color: item.accent,
            website: item.website,
            large: true,
          ),
        ],
      ),
    );
  }
}

class LightOpportunityLogoTile extends StatelessWidget {
  const LightOpportunityLogoTile({
    super.key,
    required this.text,
    required this.color,
    this.website = '',
    this.large = false,
  });

  final String text;
  final Color color;
  final String website;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final size = large ? 70.0 : 56.0;
    final iconSize = large ? 60.0 : 48.0;
    final logoUrl = websiteLogoUrl(website);
    final fallback = Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: large ? 26 : 16,
        fontWeight: FontWeight.w700,
      ),
    );
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(large ? 20 : 16),
        border: Border.all(color: NexoraColors.line),
      ),
      child: logoUrl.isEmpty
          ? fallback
          : ClipRRect(
              borderRadius: BorderRadius.circular(large ? 16 : 12),
              child: Image.network(
                logoUrl,
                width: iconSize,
                height: iconSize,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }
}

class OpportunityCard extends StatelessWidget {
  const OpportunityCard({super.key, required this.item, this.onTap});

  final Opportunity item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final deadlineLabel = discoverDeadlineLabel(item);
    final deadlineColor = discoverDeadlineColor(item);
    return NexoraPressable(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: NexoraColors.surfaceStrong,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: NexoraColors.line),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .045),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            LightOpportunityLogoTile(
              text: item.logo,
              color: item.accent,
              website: item.website,
            ),
            const SizedBox(width: NexoraSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: NexoraColors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.xxs),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: NexoraColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.smd),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      DiscoverMetaPill(label: item.tag),
                      DiscoverMetaPill(label: item.meta),
                      DiscoverMetaPill(
                        label: deadlineLabel,
                        color: deadlineColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: NexoraSpace.sm),
              Icon(
                Icons.chevron_right_rounded,
                color: NexoraColors.muted,
                size: 28,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class DiscoverMetaPill extends StatelessWidget {
  const DiscoverMetaPill({super.key, required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tone = color ?? NexoraColors.text;
    return Container(
      constraints: const BoxConstraints(maxWidth: 152),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color == null
            ? const Color(0xFFF7F8FC)
            : color!.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(NexoraRadius.pill),
        border: Border.all(
          color: color == null
              ? NexoraColors.line
              : color!.withValues(alpha: .26),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color == null ? NexoraColors.text : tone,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class LogoTile extends StatelessWidget {
  const LogoTile({
    super.key,
    required this.text,
    required this.color,
    this.website = '',
    this.large = false,
  });

  final String text;
  final Color color;
  final String website;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final size = large ? 70.0 : 56.0;
    final iconSize = large ? 60.0 : 48.0;
    final logoUrl = websiteLogoUrl(website);
    final fallback = Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: large ? 26 : 16,
        fontWeight: FontWeight.w700,
      ),
    );
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: LinkTone.panel(context),
        borderRadius: BorderRadius.circular(large ? 20 : 16),
        border: Border.all(
          color: LinkTone.line(context).withValues(alpha: .55),
          width: .6,
        ),
      ),
      child: logoUrl.isEmpty
          ? fallback
          : ClipRRect(
              borderRadius: BorderRadius.circular(large ? 16 : 12),
              child: Image.network(
                logoUrl,
                width: iconSize,
                height: iconSize,
                fit: BoxFit.cover,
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

class PipelineItem extends StatelessWidget {
  const PipelineItem({
    super.key,
    required this.title,
    required this.subtitle,
    this.active = false,
  });

  final String title;
  final String subtitle;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active
                    ? NexoraColors.cyan
                    : LinkTone.iconSurface(context),
                border: Border.all(color: LinkTone.chipLine(context)),
              ),
            ),
            Container(width: 3, height: 58, color: LinkTone.line(context)),
          ],
        ),
        const SizedBox(width: NexoraSpace.lg),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 18),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: LinkTone.panel(context),
              borderRadius: BorderRadius.circular(NexoraRadius.floating),
              border: Border.all(color: LinkTone.line(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: LinkTone.text(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: LinkTone.muted(context),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ProfileStrengthCard extends StatelessWidget {
  const ProfileStrengthCard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return _ProfileStrengthCardContent(
        initials: initialsFromTitle('Student Builder'),
      );
    }
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: watchUserDoc(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() ?? {};
        final name =
            (data['displayName'] ?? user.displayName ?? currentUserName)
                .toString();
        return _ProfileStrengthCardContent(initials: initialsFromTitle(name));
      },
    );
  }
}

class _ProfileStrengthCardContent extends StatelessWidget {
  const _ProfileStrengthCardContent({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: NexoraColors.gold,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: NexoraSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Growth score',
                  style: TextStyle(
                    color: LinkTone.text(context),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: NexoraSpace.xxs),
                Text(
                  'Resume, skills, projects and links tell the story.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: LinkTone.muted(context),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: NexoraSpace.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(NexoraRadius.pill),
                  child: LinearProgressIndicator(
                    value: .76,
                    minHeight: 7,
                    backgroundColor: LinkTone.progressTrack(context),
                    valueColor: const AlwaysStoppedAnimation(NexoraColors.gold),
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

class StepProgressCard extends StatelessWidget {
  const StepProgressCard({
    super.key,
    required this.step,
    required this.label,
    required this.progress,
  });

  final int step;
  final String label;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'STEP $step',
            style: TextStyle(
              color: LinkTone.accentStrong(context),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: .8,
            ),
          ),
          const SizedBox(height: NexoraSpace.sm),
          Text(
            label,
            style: TextStyle(
              color: LinkTone.text(context),
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(NexoraRadius.pill),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: LinkTone.progressTrack(context),
              valueColor: AlwaysStoppedAnimation(LinkTone.accent(context)),
            ),
          ),
        ],
      ),
    );
  }
}

class TimelineStep extends StatelessWidget {
  const TimelineStep({
    super.key,
    required this.title,
    required this.body,
    required this.active,
  });

  final String title;
  final String body;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: active
                    ? NexoraColors.cyan
                    : LinkTone.iconSurface(context),
                shape: BoxShape.circle,
                border: Border.all(color: LinkTone.chipLine(context)),
              ),
            ),
            Container(width: 2, height: 56, color: LinkTone.line(context)),
          ],
        ),
        const SizedBox(width: NexoraSpace.md),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: LinkTone.panel(context),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: LinkTone.line(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                  body,
                  style: TextStyle(
                    color: LinkTone.muted(context),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    this.id,
    required this.title,
    required this.body,
    required this.icon,
    this.data = const {},
  });

  final String? id;
  final String title;
  final String body;
  final IconData icon;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MissionCard(
        title: title,
        body: body,
        action: 'Open',
        icon: icon,
        onTap: () => openNotificationTarget(context, data),
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.label,
    required this.icon,
    required this.page,
  });

  final String label;
  final IconData icon;
  final Widget page;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MissionCard(
        title: label,
        body: 'Manage $label settings and account actions.',
        action: 'Open',
        icon: icon,
        onTap: () => openLinkPage(context, page),
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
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
    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: LinkTone.iconSurface(context),
              borderRadius: BorderRadius.circular(NexoraRadius.feature),
              border: Border.all(color: LinkTone.chipLine(context)),
            ),
            child: Icon(icon, color: LinkTone.accent(context)),
          ),
          const SizedBox(height: NexoraSpace.lg),
          Text(
            title,
            style: TextStyle(
              color: LinkTone.text(context),
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: NexoraSpace.xs),
          Text(
            body,
            style: TextStyle(
              color: LinkTone.muted(context),
              fontSize: 13,
              height: 1.38,
            ),
          ),
        ],
      ),
    );
  }
}

class LinkBottomNav extends StatelessWidget {
  const LinkBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
  });

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_outlined, Icons.home_rounded, 'Home'),
      (Icons.explore_outlined, Icons.explore_rounded, 'Discover'),
      (Icons.payments_outlined, Icons.payments_rounded, 'Freelance'),
      (Icons.timeline_outlined, Icons.timeline_rounded, 'Track'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
    ];

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Container(
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0B111B).withValues(alpha: .98),
              const Color(0xFF050913).withValues(alpha: .98),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: .10)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .34),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
            BoxShadow(
              color: NexoraColors.accentStrong.withValues(alpha: .12),
              blurRadius: 30,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == index,
                  label: items[i].$3,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onChanged(i);
                    },
                    child: AnimatedContainer(
                      duration: NexoraMotion.base,
                      curve: NexoraMotion.enter,
                      height: 54,
                      decoration: BoxDecoration(
                        color: i == index
                            ? NexoraColors.accentStrong.withValues(alpha: .12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: i == index
                              ? NexoraColors.accentStrong.withValues(alpha: .22)
                              : Colors.transparent,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            i == index ? items[i].$2 : items[i].$1,
                            size: 19,
                            color: i == index
                                ? NexoraColors.accentStrong
                                : NexoraColors.muted,
                          ),
                          const SizedBox(height: NexoraSpace.xxs),
                          Text(
                            items[i].$3,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: TextStyle(
                              color: i == index
                                  ? NexoraColors.accentStrong
                                  : NexoraColors.muted,
                              fontSize: 11,
                              fontWeight: i == index
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
