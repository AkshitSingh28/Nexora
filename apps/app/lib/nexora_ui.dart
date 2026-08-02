part of 'main.dart';

class NexoraTabStage extends StatelessWidget {
  const NexoraTabStage({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return IndexedStack(index: index, children: children);
  }
}

class NexoraTopBar extends StatelessWidget {
  const NexoraTopBar({
    super.key,
    this.leading,
    this.trailing,
    this.title,
    this.showSettings = true,
    this.showNotifications = true,
  });

  final Widget? leading;
  final Widget? trailing;
  final String? title;
  final bool showSettings;
  final bool showNotifications;

  @override
  Widget build(BuildContext context) {
    final sideWidth = title == null ? NexoraMetrics.minTouchTarget : 64.0;
    final left =
        leading ??
        (showSettings
            ? IconButton(
                tooltip: 'Settings',
                onPressed: () => openLinkPage(context, const SettingsPage()),
                icon: const Icon(Icons.settings_outlined),
              )
            : const SizedBox.square(dimension: NexoraMetrics.minTouchTarget));
    final right =
        trailing ??
        (showNotifications
            ? IconButton(
                tooltip: 'Notifications',
                onPressed: () =>
                    openLinkPage(context, const NotificationsPage()),
                icon: const Icon(Icons.notifications_none_rounded),
              )
            : const SizedBox.square(dimension: NexoraMetrics.minTouchTarget));

    return SizedBox(
      height: NexoraMetrics.topBarHeight,
      child: Row(
        children: [
          SizedBox(
            width: sideWidth,
            height: NexoraMetrics.minTouchTarget,
            child: Center(child: left),
          ),
          Expanded(
            child: Center(
              child: title == null
                  ? Semantics(
                      header: true,
                      label: 'Nexora',
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            LinkAssets.logoTransparent,
                            width: 24,
                            height: 24,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.link_rounded,
                              color: NexoraColors.accent,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: NexoraSpace.xs),
                          const Text(
                            'NEXORA',
                            maxLines: 1,
                            style: TextStyle(
                              color: NexoraColors.text,
                              fontSize: 14,
                              letterSpacing: 2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Semantics(
                      header: true,
                      child: Text(
                        title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: NexoraColors.text,
                          fontSize: NexoraType.section,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ),
          ),
          SizedBox(
            width: sideWidth,
            height: NexoraMetrics.minTouchTarget,
            child: Center(child: right),
          ),
        ],
      ),
    );
  }
}

class NexoraPageShell extends StatelessWidget {
  const NexoraPageShell({
    super.key,
    required this.child,
    this.topBar,
    this.padding = const EdgeInsets.fromLTRB(
      NexoraSpace.page,
      NexoraSpace.xs,
      NexoraSpace.page,
      NexoraSpace.lg,
    ),
    this.scrollController,
    this.resizeToAvoidBottomInset = true,
    this.onRefresh,
  });

  final Widget child;
  final Widget? topBar;
  final EdgeInsetsGeometry padding;
  final ScrollController? scrollController;
  final bool resizeToAvoidBottomInset;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NexoraColors.background,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: Stack(
        children: [
          const Positioned.fill(child: CarbonAppBackground()),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: NexoraSpace.xs,
                  ),
                  child: topBar ?? const NexoraTopBar(),
                ),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final scrollView = SingleChildScrollView(
                        controller: scrollController,
                        physics: onRefresh == null
                            ? null
                            : const AlwaysScrollableScrollPhysics(),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: padding,
                        child: child,
                      );
                      if (onRefresh == null) return scrollView;
                      return RefreshIndicator(
                        onRefresh: onRefresh!,
                        color: NexoraColors.accent,
                        backgroundColor: NexoraColors.surfaceStrong,
                        child: scrollView,
                      );
                    },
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

class NexoraSubPageShell extends StatelessWidget {
  const NexoraSubPageShell({
    super.key,
    required this.title,
    required this.child,
    this.eyebrow,
    this.subtitle,
    this.trailing,
    this.scrollController,
    this.onRefresh,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;
  final ScrollController? scrollController;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return NexoraPageShell(
      scrollController: scrollController,
      onRefresh: onRefresh,
      padding: const EdgeInsets.fromLTRB(
        NexoraSpace.page,
        NexoraSpace.xs,
        NexoraSpace.page,
        NexoraSpace.xl,
      ),
      topBar: NexoraTopBar(
        title: title.replaceAll('\n', ' '),
        showSettings: false,
        showNotifications: false,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        trailing: trailing,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null && eyebrow!.trim().isNotEmpty) ...[
            Text(
              eyebrow!.toUpperCase(),
              style: const TextStyle(
                color: NexoraColors.accent,
                fontSize: NexoraType.caption,
                letterSpacing: .8,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: NexoraSpace.xs),
          ],
          if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
            Text(
              subtitle!,
              style: const TextStyle(
                color: NexoraColors.muted,
                fontSize: NexoraType.body,
                height: 1.3,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: NexoraSpace.md),
          ],
          child,
        ],
      ),
    );
  }
}

class NexoraFixedPageShell extends StatelessWidget {
  const NexoraFixedPageShell({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.resizeToAvoidBottomInset = true,
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NexoraColors.background,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: Stack(
        children: [
          const Positioned.fill(child: CarbonAppBackground()),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: NexoraSpace.xs,
                  ),
                  child: NexoraTopBar(
                    title: title,
                    showSettings: false,
                    showNotifications: false,
                    leading: IconButton(
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                      ),
                    ),
                    trailing: trailing,
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NexoraTabbedPageShell extends StatelessWidget {
  const NexoraTabbedPageShell({
    super.key,
    required this.title,
    required this.tabs,
    required this.children,
  });

  final String title;
  final List<String> tabs;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return NexoraFixedPageShell(
      title: title,
      child: Column(
        children: [
          TabBar(tabs: [for (final label in tabs) Tab(text: label)]),
          Expanded(child: TabBarView(children: children)),
        ],
      ),
    );
  }
}

class NexoraCard extends StatelessWidget {
  const NexoraCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(NexoraSpace.sm),
    this.onTap,
    this.accent,
    this.radius = NexoraRadius.control,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? accent;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final content = Ink(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            NexoraColors.surfaceStrong,
            NexoraColors.surface,
            NexoraColors.backgroundRaised,
          ],
        ),
        borderRadius: borderRadius,
        border: Border.all(
          color: (accent ?? NexoraColors.line).withValues(
            alpha: accent == null ? 1 : .55,
          ),
        ),
      ),
      child: child,
    );
    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, borderRadius: borderRadius, child: content),
    );
  }
}

class NexoraField extends StatelessWidget {
  const NexoraField({
    super.key,
    this.controller,
    required this.label,
    this.hint,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.readOnly = false,
    this.maxLines = 1,
    this.prefixIcon,
    this.suffixIcon,
    this.onTap,
    this.onChanged,
  });

  final TextEditingController? controller;
  final String label;
  final String? hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool readOnly;
  final int maxLines;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      readOnly: readOnly,
      maxLines: obscureText ? 1 : maxLines,
      onTap: onTap,
      onChanged: onChanged,
      cursorColor: NexoraColors.accent,
      style: const TextStyle(
        color: NexoraColors.text,
        fontSize: NexoraType.body,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
      ),
    );
  }
}

class NexoraStateCard extends StatelessWidget {
  const NexoraStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.loading = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: '$title. $body',
      child: NexoraCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (loading)
              const SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              )
            else
              Icon(icon, color: NexoraColors.accent, size: 24),
            const SizedBox(height: NexoraSpace.xs),
            Text(
              title,
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: NexoraType.section,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: NexoraSpace.xs),
            Text(
              body,
              style: const TextStyle(
                color: NexoraColors.muted,
                fontSize: NexoraType.body,
                height: 1.3,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: NexoraSpace.sm),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
