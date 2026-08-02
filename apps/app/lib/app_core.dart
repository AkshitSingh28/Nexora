part of 'main.dart';

bool pushTokenRefreshListenerRegistered = false;
final linkNavigatorKey = GlobalKey<NavigatorState>();
final linkScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarContrastEnforced: false,
    ),
  );
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // A user change must never serve the previous account's cached snapshots.
  FirebaseAuth.instance.authStateChanges().listen(
    (_) => clearSharedAppStreams(),
  );
  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }
  await configureLaunchSecurity();
  runApp(const LinkApp());
}

Future<void> configureLaunchSecurity() async {
  if (!kIsWeb) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }
}

class LinkApp extends StatelessWidget {
  const LinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: linkNavigatorKey,
      scaffoldMessengerKey: linkScaffoldMessengerKey,
      navigatorObservers: [
        FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
      ],
      debugShowCheckedModeBanner: false,
      title: 'Nexora',
      themeMode: ThemeMode.dark,
      theme: NexoraTheme.dark,
      darkTheme: NexoraTheme.dark,
      // Honor accessibility font scaling up to 1.3× — beyond that the dense
      // fixed-height layouts (feature rails, bottom nav) start clipping.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const SplashGate(),
    );
  }
}

class LinkTone {
  static Color bg(BuildContext context) => NexoraColors.background;
  static Color panel(BuildContext context) => NexoraColors.surface;
  static Color panelStrong(BuildContext context) => NexoraColors.surfaceStrong;
  static Color line(BuildContext context) => NexoraColors.line;
  static Color text(BuildContext context) => NexoraColors.text;
  static Color muted(BuildContext context) => NexoraColors.muted;
  static Color accent(BuildContext context) => NexoraColors.accent;
  static Color accentStrong(BuildContext context) => NexoraColors.accentStrong;
  static Color chip(BuildContext context) =>
      NexoraColors.accent.withValues(alpha: .14);
  static Color chipLine(BuildContext context) =>
      NexoraColors.accent.withValues(alpha: .28);
  static Color iconSurface(BuildContext context) =>
      NexoraColors.accent.withValues(alpha: .15);
  static Color progressTrack(BuildContext context) => NexoraColors.line;
  static Color nav(BuildContext context) => const Color(0xF2080B10);
}

String get currentUid =>
    FirebaseAuth.instance.currentUser?.uid ?? 'signed-out-user';

String get currentUserName =>
    FirebaseAuth.instance.currentUser?.displayName?.trim().isNotEmpty == true
    ? FirebaseAuth.instance.currentUser!.displayName!.trim()
    : 'Student Builder';

bool get currentUserVerified =>
    FirebaseAuth.instance.currentUser?.emailVerified == true ||
    hasTrustedOAuthProvider(FirebaseAuth.instance.currentUser);

bool hasTrustedOAuthProvider(User? user) {
  if (user == null) return false;
  return includesAuthenticationProvider(
        user.providerData.map((provider) => provider.providerId),
        'google.com',
      ) ||
      includesAuthenticationProvider(
        user.providerData.map((provider) => provider.providerId),
        'github.com',
      );
}

bool includesAuthenticationProvider(
  Iterable<String> providerIds,
  String providerId,
) {
  return providerIds.contains(providerId);
}

bool userHasAuthenticationProvider(User? user, String providerId) {
  return user != null &&
      includesAuthenticationProvider(
        user.providerData.map((provider) => provider.providerId),
        providerId,
      );
}

String cleanText(String value, {int maxLength = 200}) {
  final normalized = value.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (normalized.length <= maxLength) return normalized;
  return normalized.substring(0, maxLength).trim();
}

bool strongPassword(String password) {
  return password.length >= 8 &&
      RegExp(r'[A-Z]').hasMatch(password) &&
      RegExp(r'[a-z]').hasMatch(password) &&
      RegExp(r'[0-9]').hasMatch(password) &&
      RegExp(r'[^A-Za-z0-9]').hasMatch(password);
}

Future<bool> sendNexoraEmailVerification([User? targetUser]) async {
  final user = targetUser ?? FirebaseAuth.instance.currentUser;
  if (user == null) return false;
  try {
    await user.sendEmailVerification(
      ActionCodeSettings(
        url: 'https://tonexora.com/verify-email',
        handleCodeInApp: true,
      ),
    );
    return true;
  } on FirebaseAuthException catch (error, stack) {
    if (error.code != 'too-many-requests' && !kIsWeb) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: false);
    }
    return false;
  }
}

Future<bool> ensureVerifiedStudent(BuildContext context) async {
  final user = FirebaseAuth.instance.currentUser;
  await user?.reload();
  final refreshed = FirebaseAuth.instance.currentUser;
  if (refreshed?.emailVerified == true || hasTrustedOAuthProvider(refreshed)) {
    await refreshed?.getIdToken(true);
    return true;
  }
  if (context.mounted) {
    showActionMessage(
      context,
      'Verify your email before publishing or joining.',
      kind: ActionMessageKind.warning,
    );
    openLinkPage(context, const EmailVerificationPage());
  }
  return false;
}

DocumentReference<Map<String, dynamic>> currentUserDoc() =>
    FirebaseFirestore.instance.collection('users').doc(currentUid);

CollectionReference<Map<String, dynamic>> savedCollection() =>
    currentUserDoc().collection('saved_opportunities');

CollectionReference<Map<String, dynamic>> applicationsCollection() =>
    currentUserDoc().collection('applications');

CollectionReference<Map<String, dynamic>> notificationsCollection() =>
    currentUserDoc().collection('notifications');

CollectionReference<Map<String, dynamic>> pushTokensCollection() =>
    currentUserDoc().collection('push_tokens');

// Lightweight behavioural signal store. Swipes, views and other interactions
// are appended here so later personalization (Reverse Match, Regret Minimizer)
// has real preference data to learn from. Writes are best-effort — a failure
// must never block the UI.
CollectionReference<Map<String, dynamic>> eventsCollection() =>
    currentUserDoc().collection('events');

// One doc per day (id = yyyy-MM-dd) holding that day's Daily Draft deck and the
// ids the user has already swiped, so reopening the deck resumes where it left.
CollectionReference<Map<String, dynamic>> dailyDraftCollection() =>
    currentUserDoc().collection('daily_draft');

CollectionReference<Map<String, dynamic>> get postsCollection =>
    FirebaseFirestore.instance.collection('posts');

CollectionReference<Map<String, dynamic>> get teamsCollection =>
    FirebaseFirestore.instance.collection('teams');

CollectionReference<Map<String, dynamic>> get mailCollection =>
    FirebaseFirestore.instance.collection('mail');

CollectionReference<Map<String, dynamic>> get deletionRequestsCollection =>
    FirebaseFirestore.instance.collection('deletion_requests');

CollectionReference<Map<String, dynamic>> get reportsCollection =>
    FirebaseFirestore.instance.collection('reports');

String get cloudFunctionsBaseUrl =>
    'https://us-central1-link-app-99ebd.cloudfunctions.net';

String opportunityKey(Opportunity item) {
  if (item.id.isNotEmpty) return item.id;
  return item.title
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
}

String normalizedOpportunityIdentity(Opportunity item) {
  final title = item.title
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final site = item.website
      .trim()
      .toLowerCase()
      .replaceFirst(RegExp(r'^https?://'), '')
      .replaceFirst(RegExp(r'^www\.'), '')
      .replaceAll(RegExp(r'/$'), '');
  return site.isEmpty ? title : '$title|$site';
}

// ---------------------------------------------------------------------------
// Shared stream cache.
//
// StreamBuilder resubscribes whenever it is handed a stream object it hasn't
// seen before. Building streams inline (`stream: query.snapshots()`) therefore
// tears down and recreates the Firestore listener on every rebuild and every
// remount, resetting the snapshot to `waiting` — the source of the app-wide
// "content flashes back to empty" flicker.
//
// [sharedAppStream] returns the *same* stream object for a given key across
// rebuilds and remounts, keeps a single upstream Firestore listener per key,
// and replays the latest event to late subscribers immediately. When the last
// listener detaches the upstream subscription is cancelled, but the last
// value is retained so returning to a screen paints instantly from cache.
// ---------------------------------------------------------------------------
final Map<String, Stream<Object?>> _sharedAppStreams = {};

Stream<T> sharedAppStream<T>(String key, Stream<T> Function() create) {
  return _sharedAppStreams.putIfAbsent(key, () {
        T? last;
        var hasValue = false;
        StreamSubscription<T>? upstream;
        final listeners = <MultiStreamController<T>>[];
        return Stream<T>.multi((controller) {
          if (hasValue) controller.add(last as T);
          listeners.add(controller);
          upstream ??= create().listen(
            (event) {
              hasValue = true;
              last = event;
              for (final listener in List.of(listeners)) {
                listener.add(event);
              }
            },
            onError: (Object error, StackTrace stack) {
              for (final listener in List.of(listeners)) {
                listener.addError(error, stack);
              }
            },
          );
          controller.onCancel = () {
            listeners.remove(controller);
            if (listeners.isEmpty) {
              upstream?.cancel();
              upstream = null;
            }
          };
        });
      })
      as Stream<T>;
}

/// Drop every cached stream (called on sign-out/sign-in so a new user never
/// sees the previous account's cached snapshots).
void clearSharedAppStreams() => _sharedAppStreams.clear();

/// Pull-to-refresh handler for live-stream pages. Firestore snapshots stay
/// current on their own, so the gesture's job is acknowledgement: a tick and a
/// beat long enough to read as "checked".
Future<void> nexoraPullRefresh() async {
  HapticFeedback.lightImpact();
  await Future<void>.delayed(const Duration(milliseconds: 650));
}

Stream<DocumentSnapshot<Map<String, dynamic>>> watchUserDoc() =>
    sharedAppStream('user_doc/$currentUid', () => currentUserDoc().snapshots());

Stream<QuerySnapshot<Map<String, dynamic>>> watchSavedOpportunities() =>
    sharedAppStream('saved/$currentUid', () => savedCollection().snapshots());

Stream<QuerySnapshot<Map<String, dynamic>>> watchApplications() =>
    sharedAppStream(
      'applications/$currentUid',
      () => applicationsCollection().snapshots(),
    );

Stream<QuerySnapshot<Map<String, dynamic>>> watchNotifications() =>
    sharedAppStream(
      'notifications/$currentUid',
      () => notificationsCollection().snapshots(),
    );

Stream<QuerySnapshot<Map<String, dynamic>>> watchFreelanceApplications() =>
    sharedAppStream(
      'freelance_applications/$currentUid',
      () => currentUserDoc().collection('freelance_applications').snapshots(),
    );

Stream<QuerySnapshot<Map<String, dynamic>>> watchServicePacks() =>
    sharedAppStream(
      'service_packs/$currentUid',
      () => currentUserDoc().collection('service_packs').snapshots(),
    );

Stream<QuerySnapshot<Map<String, dynamic>>> watchBlocks() => sharedAppStream(
  'blocks/$currentUid',
  () => currentUserDoc().collection('blocks').snapshots(),
);

Stream<QuerySnapshot<Map<String, dynamic>>> watchThreads() => sharedAppStream(
  'threads/$currentUid',
  () => FirebaseFirestore.instance
      .collection('threads')
      .where('participants', arrayContains: currentUid)
      .limit(100)
      .snapshots(),
);

List<Opportunity> dedupeOpportunities(Iterable<Opportunity> items) {
  final seen = <String>{};
  final result = <Opportunity>[];
  for (final item in items) {
    final key = normalizedOpportunityIdentity(item);
    if (key.isEmpty || seen.contains(key)) continue;
    seen.add(key);
    result.add(item);
  }
  return result;
}

Stream<List<Opportunity>> watchFirestoreOpportunities() {
  return opportunitiesCollection
      .where('status', isEqualTo: 'approved')
      .snapshots()
      .map((snapshot) {
        final items = dedupeOpportunities(
          snapshot.docs
              .map(Opportunity.fromFirestore)
              .where(hasLaunchSafeSource),
        );
        items.sort((a, b) => a.title.compareTo(b.title));
        return items;
      });
}

/// Strict internship gate for auto-sourced rows, mirrored server-side
/// (functions/index.js) and on the web (useOpportunities.ts). The job-board
/// APIs behind the internship adapters return loose matches — full-time
/// graduate/trainee roles, plain developer listings — and the adapters
/// hardcode focus/subtitle to "Internship", so those fields are poisoned. The
/// only field the source itself authored is the TITLE: keep an auto-sourced
/// internship-tagged row only when its title literally says intern/internship
/// (word-bounded, so "international"/"internal" don't count). Curated static
/// entries and manually added docs have no `source` and are never touched.
final RegExp _internTitleRe = RegExp(
  r'\bintern(ship)?s?\b',
  caseSensitive: false,
);

bool isLeakedNonInternship(Opportunity item) {
  if (item.source.isEmpty) return false;
  if (!item.tag.toLowerCase().contains('intern')) return false;
  return !_internTitleRe.hasMatch(item.title);
}

Stream<List<Opportunity>> watchAllOpportunities() {
  return sharedAppStream('all_opportunities', () {
    return watchFirestoreOpportunities().map((items) {
      final merged = dedupeOpportunities([
        ...items,
        ...opportunities.where(hasLaunchReadySource),
      ]).where((item) => !isLeakedNonInternship(item)).toList();
      merged.sort((a, b) => a.title.compareTo(b.title));
      return merged;
    });
  });
}

Future<void> saveOpportunity(Opportunity item) async {
  HapticFeedback.lightImpact();
  await savedCollection().doc(opportunityKey(item)).set({
    ...item.toFirestore(),
    'opportunityId': opportunityKey(item),
    'savedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
}

Future<void> removeSavedOpportunity(Opportunity item) async {
  HapticFeedback.lightImpact();
  await savedCollection().doc(opportunityKey(item)).delete();
}

Future<void> addApplicationFromOpportunity(Opportunity item) async {
  final applicationDoc = applicationsCollection().doc();
  final dateWindow = opportunityDateWindow(item);
  await applicationDoc.set({
    'title': item.title,
    'organizer': item.subtitle,
    'category': item.tag,
    'status': 'Wishlist',
    'deadline': dateWindow.endDate,
    'website': item.website,
    'notes': item.eligibility,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });
  await createNotification(
    'Added to tracker',
    '${item.title} is now in your application pipeline.',
    icon: 'timeline',
    targetType: 'application',
    targetId: applicationDoc.id,
  );
}

Future<void> createNotification(
  String title,
  String body, {
  String icon = 'info',
  String? targetType,
  String? targetId,
}) async {
  final payload = <String, dynamic>{
    'title': title,
    'body': body,
    'icon': icon,
    'createdAt': FieldValue.serverTimestamp(),
  };
  if (targetType != null) payload['targetType'] = targetType;
  if (targetId != null) payload['targetId'] = targetId;
  await notificationsCollection().add(payload);
}

// Append a behavioural signal (best-effort). Never throws — a denied write or
// offline device silently no-ops so the calling UI is never affected.
Future<void> recordUserEvent(
  String type, {
  String action = '',
  String opportunityId = '',
  String title = '',
  String tag = '',
}) async {
  if (currentUid == 'signed-out-user') return;
  final payload = <String, dynamic>{
    'type': type,
    'createdAt': FieldValue.serverTimestamp(),
  };
  if (action.isNotEmpty) payload['action'] = action;
  if (opportunityId.isNotEmpty) payload['opportunityId'] = opportunityId;
  if (title.isNotEmpty) payload['title'] = title;
  if (tag.isNotEmpty) payload['tag'] = tag;
  try {
    await eventsCollection().add(payload);
  } catch (_) {
    // Signal capture is non-critical; swallow failures.
  }
}

Future<void> registerDeviceForPushNotifications() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null || kIsWeb) return;
  try {
    final messaging = FirebaseMessaging.instance;
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) return;

    final token = await messaging.getToken();
    if (token == null || token.isEmpty) return;
    await pushTokensCollection().doc(token).set({
      'token': token,
      'platform': defaultTargetPlatform.name,
      'enabled': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (!pushTokenRefreshListenerRegistered) {
      pushTokenRefreshListenerRegistered = true;
      FirebaseMessaging.instance.onTokenRefresh.listen((refreshedToken) async {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser == null || refreshedToken.isEmpty) return;
        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .collection('push_tokens')
            .doc(refreshedToken)
            .set({
              'token': refreshedToken,
              'platform': defaultTargetPlatform.name,
              'enabled': true,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
      });
    }
  } catch (error, stack) {
    if (!kIsWeb) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: false);
    }
  }
}

enum ActionMessageKind { success, info, warning, error }

void showActionMessage(
  BuildContext context,
  String message, {
  ActionMessageKind kind = ActionMessageKind.success,
}) {
  final Color accent = switch (kind) {
    ActionMessageKind.success => const Color(0xFF35D07F),
    ActionMessageKind.info => NexoraColors.accentStrong,
    ActionMessageKind.warning => NexoraColors.warning,
    ActionMessageKind.error => NexoraColors.danger,
  };
  final IconData icon = switch (kind) {
    ActionMessageKind.success => Icons.check_rounded,
    ActionMessageKind.info => Icons.info_outline_rounded,
    ActionMessageKind.warning => Icons.warning_amber_rounded,
    ActionMessageKind.error => Icons.error_outline_rounded,
  };
  final messenger =
      linkScaffoldMessengerKey.currentState ??
      ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  final hasBottomNavigation =
      Scaffold.maybeOf(context)?.widget.bottomNavigationBar != null;
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      backgroundColor: Colors.transparent,
      margin: EdgeInsets.fromLTRB(18, 0, 18, hasBottomNavigation ? 92 : 18),
      padding: EdgeInsets.zero,
      duration: const Duration(seconds: 3),
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF111722), Color(0xFF07101B)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withValues(alpha: .35)),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: .16),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
              child: Icon(icon, color: accent, size: 19),
            ),
            const SizedBox(width: NexoraSpace.smd),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.25,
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

Future<void> showCarbonNotice(
  BuildContext context, {
  required String title,
  required String body,
  String actionLabel = 'Close',
  IconData icon = Icons.info_outline_rounded,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .72),
    builder: (dialogContext) => Dialog(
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
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: NexoraColors.accentStrong.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(NexoraRadius.feature),
                    border: Border.all(
                      color: NexoraColors.accentStrong.withValues(alpha: .26),
                    ),
                  ),
                  child: Icon(icon, color: NexoraColors.accentStrong),
                ),
                const SizedBox(width: NexoraSpace.smd),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: NexoraSpace.md),
            Text(
              body,
              style: const TextStyle(
                color: Color(0xFFA8B2C7),
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(actionLabel),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<bool> showCarbonConfirm({
  required BuildContext context,
  required String title,
  required String body,
  String cancelLabel = 'Cancel',
  String confirmLabel = 'Confirm',
  IconData icon = Icons.help_outline_rounded,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .72),
    builder: (dialogContext) {
      final accent = destructive
          ? NexoraColors.danger
          : NexoraColors.accentStrong;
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
              BoxShadow(color: accent.withValues(alpha: .18), blurRadius: 40),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(NexoraRadius.feature),
                      border: Border.all(color: accent.withValues(alpha: .26)),
                    ),
                    child: Icon(icon, color: accent),
                  ),
                  const SizedBox(width: NexoraSpace.smd),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: NexoraSpace.md),
              Text(
                body,
                style: const TextStyle(
                  color: Color(0xFFA8B2C7),
                  fontSize: 14,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: NexoraSpace.xl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: Text(cancelLabel),
                    ),
                  ),
                  const SizedBox(width: NexoraSpace.smd),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      child: Text(confirmLabel),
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
  return result == true;
}

String friendlySaveError(Object error) {
  if (error is FirebaseException) {
    if (error.code == 'permission-denied') {
      return 'This could not be saved. Please verify your email and try again.';
    }
    if (error.code == 'unavailable' || error.code == 'deadline-exceeded') {
      return 'Network issue while saving. Please try again.';
    }
    if (error.code == 'invalid-argument') {
      return 'Some details are not valid. Check links and try again.';
    }
  }
  return 'Unable to save right now. Please try again.';
}

void showSaveError(BuildContext context, Object error) {
  if (!context.mounted) return;
  showActionMessage(context, friendlySaveError(error));
}

Future<void> queueWelcomeEmail(User user) async {
  final email = user.email;
  if (email == null || email.trim().isEmpty) return;
  final displayName = user.displayName?.trim().isNotEmpty == true
      ? user.displayName!.trim()
      : 'Builder';
  await mailCollection.add({
    'to': [email],
    'uid': user.uid,
    'type': 'welcome',
    'message': {
      'subject': 'Welcome to Nexora',
      'text':
          'Hi $displayName, welcome to Nexora. Your student opportunity network by Provaris is ready for hackathons, internships, teams, and builder profiles.',
      'html':
          '<p>Hi $displayName,</p><p>Welcome to <strong>Nexora</strong> by Provaris. Your student opportunity network is ready for hackathons, internships, teams, and builder profiles.</p>',
    },
    'createdAt': FieldValue.serverTimestamp(),
  });
}

Future<void> updateApplicationStatus(String id, String status) async {
  await applicationsCollection().doc(id).set({
    'status': status,
    'needsReview': false,
    'reviewedAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
}

Future<void> deleteApplication(String id) async {
  await applicationsCollection().doc(id).delete();
}

Future<void> likePost(BuildContext context, String id, int currentLikes) async {
  // Never a silent no-op: an unverified user gets told why and routed to fix.
  if (!await ensureVerifiedStudent(context)) return;
  await postsCollection.doc(id).set({
    'likes': currentLikes + 1,
  }, SetOptions(merge: true));
}

Future<void> deletePost(String id) async {
  await postsCollection.doc(id).delete();
}

Future<void> joinTeam(BuildContext context, String id) async {
  if (!await ensureVerifiedStudent(context)) return;
  await teamsCollection.doc(id).set({
    'members': FieldValue.arrayUnion([currentUid]),
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
  await createNotification('Team request sent', 'You joined a team space.');
}

Future<void> deleteTeam(String id) async {
  await teamsCollection.doc(id).delete();
}

Future<void> deleteNotification(String id) async {
  await notificationsCollection().doc(id).delete();
}

String opportunityDocumentId(int index, Opportunity item) {
  final slug = item.title
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
  return '${index.toString().padLeft(3, '0')}-$slug';
}

Future<void> seedOpportunitiesToFirestore() async {
  var batch = FirebaseFirestore.instance.batch();
  var operations = 0;
  Future<void> commitIfNeeded({bool force = false}) async {
    if (operations == 0 || (!force && operations < 450)) return;
    await batch.commit();
    batch = FirebaseFirestore.instance.batch();
    operations = 0;
  }

  final safeOpportunities = opportunities.where(hasLaunchReadySource).toList();
  final existingSnapshot = await opportunitiesCollection.get();
  for (final doc in existingSnapshot.docs) {
    final item = Opportunity.fromFirestore(doc);
    if (!hasLaunchReadySource(item)) {
      batch.delete(doc.reference);
      operations++;
      await commitIfNeeded();
    }
  }
  for (var i = 0; i < safeOpportunities.length; i++) {
    final item = safeOpportunities[i];
    final doc = opportunitiesCollection.doc(opportunityDocumentId(i + 1, item));
    batch.set(doc, {
      ...item.toFirestore(),
      'seededFrom': 'hackathons_internships_competitions_age_16_24.pdf',
      'sourceCheckedDate': '2026-05-24',
      'status': 'approved',
    });
    operations++;
    await commitIfNeeded();
  }
  await commitIfNeeded(force: true);
}

Stream<bool> watchIsAdmin() {
  return sharedAppStream(
    'is_admin/$currentUid',
    () => adminsCollection
        .doc(currentUid)
        .snapshots()
        .map((snapshot) => snapshot.exists),
  );
}

Future<void> openOfficialLink(BuildContext context, String raw) async {
  final value = raw.trim();
  if (value.isEmpty ||
      value == 'Official page' ||
      value == 'Official page to verify') {
    showActionMessage(
      context,
      'Official link is not available yet.',
      kind: ActionMessageKind.info,
    );
    return;
  }
  final uri = officialUri(value);
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    showActionMessage(
      context,
      'Could not open $value',
      kind: ActionMessageKind.warning,
    );
  }
}

Future<void> openExternalUri(BuildContext context, Uri uri) async {
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    showActionMessage(
      context,
      'Could not open ${uri.toString()}',
      kind: ActionMessageKind.warning,
    );
  }
}

Future<void> openNotificationTarget(
  BuildContext context,
  Map<String, dynamic> data,
) async {
  final targetType = (data['targetType'] ?? '').toString();
  final targetId = (data['targetId'] ?? '').toString();
  if (targetType == 'application' && targetId.isNotEmpty) {
    final doc = await applicationsCollection().doc(targetId).get();
    if (!context.mounted) return;
    if (doc.exists) {
      openLinkPage(
        context,
        ApplicationDetailsPage(
          applicationId: targetId,
          initialData: doc.data(),
        ),
      );
    } else {
      showActionMessage(context, 'This tracked application no longer exists.');
    }
    return;
  }
  if (targetType == 'opportunity' && targetId.isNotEmpty) {
    final savedDoc = await savedCollection().doc(targetId).get();
    final liveDoc = savedDoc.exists
        ? savedDoc
        : await opportunitiesCollection.doc(targetId).get();
    if (!context.mounted) return;
    if (liveDoc.exists) {
      openLinkPage(
        context,
        OpportunityDetailsPage(item: Opportunity.fromFirestore(liveDoc)),
      );
    } else {
      showActionMessage(context, 'This opportunity is no longer available.');
    }
    return;
  }
  if (targetType == 'campus_event' && targetId.isNotEmpty) {
    if (!context.mounted) return;
    await openCampusRegistration(context, eventId: targetId);
    return;
  }
  if (targetType == 'post' && targetId.isNotEmpty) {
    if (!context.mounted) return;
    openLinkPage(context, PostDetailsPage(postId: targetId));
    return;
  }
  if (targetType == 'thread' && targetId.isNotEmpty) {
    // Open the conversation; resolve the other participant's name for the title.
    final threadDoc = await FirebaseFirestore.instance
        .collection('threads')
        .doc(targetId)
        .get();
    if (!context.mounted) return;
    if (threadDoc.exists) {
      final threadData = threadDoc.data() ?? const {};
      final names = (threadData['participantNames'] as Map?) ?? const {};
      final otherUid = ((threadData['participants'] as List?) ?? const [])
          .map((e) => e.toString())
          .firstWhere((p) => p != currentUid, orElse: () => '');
      openLinkPage(
        context,
        MessageThreadPage(
          threadId: targetId,
          title: (names[otherUid] ?? 'Conversation').toString(),
        ),
      );
    } else {
      openLinkPage(context, const InboxPage());
    }
    return;
  }
  if (targetType == 'service_request' && targetId.isNotEmpty) {
    if (!context.mounted) return;
    openLinkPage(context, const RequestsPage());
    return;
  }
  if (!context.mounted) return;
  await showCarbonNotice(
    context,
    title: (data['title'] ?? 'Notification').toString(),
    body: (data['body'] ?? 'No additional details.').toString(),
    icon: Icons.notifications_rounded,
  );
}

Future<void> openLatestApplicationDetails(BuildContext context) async {
  final snapshot = await applicationsCollection()
      .orderBy('createdAt', descending: true)
      .limit(1)
      .get();
  if (!context.mounted) return;
  if (snapshot.docs.isEmpty) {
    showActionMessage(context, 'Add an application first.');
    openLinkPage(context, const AddApplicationPage());
    return;
  }
  final doc = snapshot.docs.first;
  openLinkPage(
    context,
    ApplicationDetailsPage(applicationId: doc.id, initialData: doc.data()),
  );
}

Future<void> updateOpportunityApproval(String id, String status) async {
  await opportunitiesCollection.doc(id).set({
    'status': status,
    'reviewedBy': currentUid,
    'reviewedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool showAuth = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) setState(() => showAuth = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 700),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: showAuth
          ? StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const PremiumSplashScreen();
                }
                final user = snapshot.data;
                if (user == null) return const AuthScreen();
                return user.emailVerified || hasTrustedOAuthProvider(user)
                    ? const LinkShell()
                    : const EmailVerificationGate();
              },
            )
          : const PremiumSplashScreen(),
    );
  }
}

class EmailVerificationGate extends StatelessWidget {
  const EmailVerificationGate({super.key});

  @override
  Widget build(BuildContext context) {
    return LinkSubPage(
      eyebrow: 'VERIFY EMAIL',
      title: 'Confirm your\nstudent email.',
      subtitle:
          'Nexora requires verified email access before unlocking the network.',
      children: [
        const EmptyStateCard(
          icon: Icons.mark_email_read_rounded,
          title: 'Check your inbox',
          body:
              'Use the verification link from your inbox, then return and refresh.',
        ),
        const SizedBox(height: NexoraSpace.lg),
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
        const SizedBox(height: NexoraSpace.smd),
        MiniActionButton(
          label: 'I verified, refresh',
          icon: Icons.refresh_rounded,
          onTap: () async {
            await FirebaseAuth.instance.currentUser?.reload();
            if (context.mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const SplashGate()),
              );
            }
          },
        ),
        const SizedBox(height: NexoraSpace.smd),
        MiniActionButton(
          label: 'Sign out',
          icon: Icons.logout_rounded,
          onTap: () => FirebaseAuth.instance.signOut(),
        ),
      ],
    );
  }
}

class PremiumSplashScreen extends StatefulWidget {
  const PremiumSplashScreen({super.key});

  @override
  State<PremiumSplashScreen> createState() => _PremiumSplashScreenState();
}

class _PremiumSplashScreenState extends State<PremiumSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  late final Animation<double> logoScale;
  late final Animation<double> fade;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();
    logoScale = CurvedAnimation(
      parent: controller,
      curve: const Interval(.08, .55, curve: Curves.easeOutBack),
    );
    fade = CurvedAnimation(
      parent: controller,
      curve: const Interval(.18, .78, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NexoraColors.background,
      body: Stack(
        children: [
          Center(
            child: FadeTransition(
              opacity: fade,
              child: ScaleTransition(
                scale: Tween<double>(begin: .86, end: 1).animate(logoScale),
                child: Container(
                  width: 220,
                  height: 220,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: NexoraColors.accentStrong.withValues(alpha: .24),
                        blurRadius: 72,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    LinkAssets.logoTransparent,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MinimalSplashBackground extends StatelessWidget {
  const MinimalSplashBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: NexoraColors.background,
      child: Stack(
        children: [
          Positioned(
            top: -180,
            left: -170,
            child: GlowBlob(
              color: NexoraColors.accentStrong.withValues(alpha: .12),
              size: 430,
            ),
          ),
          Positioned(
            bottom: -220,
            right: -190,
            child: GlowBlob(
              color: NexoraColors.cyan.withValues(alpha: .07),
              size: 420,
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x00000000),
                    Color(0xAA000000),
                    Color(0xFF000000),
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

class SplashStatusBar extends StatefulWidget {
  const SplashStatusBar({super.key});

  @override
  State<SplashStatusBar> createState() => _SplashStatusBarState();
}

class _SplashStatusBarState extends State<SplashStatusBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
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
        final value = .58 + controller.value * .34;
        return Container(
          width: 210,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: LinkTone.panel(context),
            borderRadius: BorderRadius.circular(NexoraRadius.pill),
            border: Border.all(color: LinkTone.line(context)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(NexoraRadius.pill),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: LinkTone.progressTrack(context),
              valueColor: const AlwaysStoppedAnimation(NexoraColors.cyan),
            ),
          ),
        );
      },
    );
  }
}

enum AuthMode { register, login }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  AuthMode mode = AuthMode.login;
  bool agree = true;
  bool loading = false;
  bool obscurePassword = true;
  String? errorText;
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  late final AnimationController ambientController;

  bool get isRegister => mode == AuthMode.register;

  @override
  void initState() {
    super.initState();
    ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    ambientController.dispose();
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submitAuth() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final name = nameController.text.trim();

    if (email.isEmpty || password.isEmpty || (isRegister && name.isEmpty)) {
      setState(() => errorText = 'Please fill all required fields.');
      return;
    }
    if (isRegister && !strongPassword(password)) {
      setState(
        () => errorText =
            'Use 8+ characters with uppercase, lowercase, a number, and a symbol.',
      );
      return;
    }
    if (isRegister && !agree) {
      setState(() => errorText = 'Please accept the community standards.');
      return;
    }

    setState(() {
      loading = true;
      errorText = null;
    });

    try {
      if (isRegister) {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);
        await credential.user?.updateDisplayName(name);
        if (credential.user != null) {
          await sendNexoraEmailVerification(credential.user);
          await syncAuthenticatedUser(credential.user!, fallbackName: name);
          await queueWelcomeEmail(credential.user!);
          await createNotification(
            'Welcome to Nexora',
            'Your student opportunity network is ready.',
          );
        }
      } else {
        final credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);
        if (credential.user != null) {
          await syncAuthenticatedUser(credential.user!);
        }
      }
    } on FirebaseAuthException catch (error) {
      setState(() => errorText = authMessage(error));
    } catch (error, stack) {
      if (!kIsWeb) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: false);
      }
      setState(() => errorText = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> syncAuthenticatedUser(User user, {String? fallbackName}) async {
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      if (user.displayName?.trim().isNotEmpty == true ||
          fallbackName?.trim().isNotEmpty == true)
        'displayName': cleanText(
          user.displayName?.trim().isNotEmpty == true
              ? user.displayName!
              : fallbackName!,
          maxLength: 80,
        ),
      if (user.email != null) 'email': user.email,
      if (user.photoURL != null) 'photoUrl': user.photoURL,
      'emailVerified': user.emailVerified,
      'lastLoginAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await registerDeviceForPushNotifications();
  }

  Future<void> openForgotPasswordDialog() async {
    final seededEmail = emailController.text.trim();
    final email = await showDialog<String>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .72),
      builder: (dialogContext) => AuthResetDialog(initialEmail: seededEmail),
    );
    if (email == null || email.trim().isEmpty) return;

    setState(() {
      loading = true;
      errorText = null;
    });
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
      if (!mounted) return;
      showActionMessage(
        context,
        'Password reset link sent to ${email.trim()}.',
        kind: ActionMessageKind.info,
      );
    } on FirebaseAuthException catch (error) {
      setState(() => errorText = authMessage(error));
    } catch (error, stack) {
      if (!kIsWeb) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: false);
      }
      setState(() => errorText = 'Could not send the reset link. Try again.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> signInWithAuthProvider(String providerName) async {
    setState(() {
      loading = true;
      errorText = null;
    });

    try {
      if (providerName == 'Google') {
        await signInWithGoogle();
        return;
      }
      if (providerName == 'Apple') {
        await signInWithApple();
        return;
      }

      await signInWithGithub();
    } on FirebaseAuthException catch (error) {
      setState(() => errorText = authMessage(error));
    } catch (error, stack) {
      if (!kIsWeb) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: false);
      }
      setState(
        () => errorText =
            '$providerName sign-in failed. Make sure this sign-in method is enabled.',
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> signInWithGoogle() async {
    UserCredential credential;
    if (kIsWeb) {
      final provider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile');
      credential = await FirebaseAuth.instance.signInWithPopup(provider);
    } else {
      final googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize(
        serverClientId:
            '1029757734625-c3jm2aj54t77r11k7qi1pqdure6k6hkr.apps.googleusercontent.com',
      );
      final googleUser = await googleSignIn.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final googleAuth = googleUser.authentication;
      if (googleAuth.idToken == null) {
        throw FirebaseAuthException(
          code: 'missing-google-token',
          message: 'Google did not return an ID token.',
        );
      }
      final firebaseCredential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      credential = await FirebaseAuth.instance.signInWithCredential(
        firebaseCredential,
      );
    }

    if (credential.user != null) {
      await syncAuthenticatedUser(credential.user!);
    }
  }

  Future<void> signInWithGithub() async {
    final provider = GithubAuthProvider()
      ..addScope('read:user')
      ..addScope('user:email');

    final credential = kIsWeb
        ? await FirebaseAuth.instance.signInWithPopup(provider)
        : await FirebaseAuth.instance.signInWithProvider(provider);
    if (credential.user != null) {
      await syncAuthenticatedUser(credential.user!);
    }
  }

  Future<void> signInWithApple() async {
    final provider = OAuthProvider('apple.com')
      ..addScope('email')
      ..addScope('name');

    final credential = kIsWeb
        ? await FirebaseAuth.instance.signInWithPopup(provider)
        : await FirebaseAuth.instance.signInWithProvider(provider);
    if (credential.user != null) {
      await syncAuthenticatedUser(credential.user!);
    }
  }

  String authMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'This email already has an account. Try signing in.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Use 8+ characters with uppercase, lowercase, a number, and a symbol.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      case 'account-exists-with-different-credential':
        return 'This email already exists with another sign-in method.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled yet.';
      case 'too-many-requests':
        return 'Too many attempts for now. Please wait a little and try again.';
      case 'missing-google-token':
        return 'Google sign-in could not complete. Try again or use email login.';
      case 'popup-closed-by-user':
        return 'Sign-in popup was closed before completion.';
      case 'web-context-cancelled':
      case 'canceled':
        return 'Sign-in was cancelled. Try again when ready.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          AuthAmbientBackground(animation: ambientController),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(30, 20, 30, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthLogoLockup(),
                  const SizedBox(height: NexoraSpace.xxxl),
                  Text(
                    isRegister ? 'Create your\nproof.' : 'Build your\nproof.',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      height: 1.04,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.sm),
                  Text(
                    isRegister
                        ? 'Create your account to discover, track,\nand prove your growth.'
                        : 'Sign in to discover, track,\nand prove your growth.',
                    style: const TextStyle(
                      color: Color(0xFFB6B8C1),
                      fontSize: 14,
                      height: 1.32,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: NexoraSpace.xxxl),
                  SocialAuthButton(
                    label: 'Continue with Google',
                    icon: Icons.g_mobiledata_rounded,
                    onTap: loading
                        ? () {}
                        : () => signInWithAuthProvider('Google'),
                  ),
                  const SizedBox(height: NexoraSpace.sm),
                  SocialAuthButton(
                    label: 'Continue with Apple',
                    icon: Icons.apple_rounded,
                    onTap: loading
                        ? () {}
                        : () => signInWithAuthProvider('Apple'),
                  ),
                  const SizedBox(height: NexoraSpace.lg),
                  const AuthDivider(),
                  const SizedBox(height: NexoraSpace.lg),
                  if (isRegister) ...[
                    AuthField(
                      label: '',
                      hint: 'Full name',
                      icon: Icons.person_outline_rounded,
                      controller: nameController,
                    ),
                    const SizedBox(height: NexoraSpace.sm),
                  ],
                  AuthField(
                    label: '',
                    hint: 'Email address',
                    icon: Icons.mail_outline_rounded,
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: NexoraSpace.sm),
                  AuthField(
                    label: '',
                    hint: 'Password',
                    icon: Icons.lock_outline_rounded,
                    controller: passwordController,
                    obscure: obscurePassword,
                    trailing: IconButton(
                      onPressed: () =>
                          setState(() => obscurePassword = !obscurePassword),
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: const Color(0xFF9CA8C1),
                      ),
                    ),
                  ),
                  if (isRegister) ...[
                    const SizedBox(height: NexoraSpace.smd),
                    AuthAgreementRow(
                      agreed: agree,
                      onTap: () => setState(() => agree = !agree),
                    ),
                  ],
                  if (errorText != null) ...[
                    const SizedBox(height: NexoraSpace.md),
                    Text(
                      errorText!,
                      style: const TextStyle(
                        color: NexoraColors.danger,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  AuthPrimaryButton(
                    label: loading
                        ? 'Please wait...'
                        : isRegister
                        ? 'Create account'
                        : 'Continue',
                    onTap: loading ? () {} : submitAuth,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      if (!isRegister)
                        NexoraPressable(
                          onTap: loading ? null : openForgotPasswordDialog,
                          child: const Text(
                            'Forgot password?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      if (!isRegister) const Spacer(),
                      NexoraPressable(
                        onTap: () => setState(() {
                          mode = isRegister
                              ? AuthMode.login
                              : AuthMode.register;
                          errorText = null;
                        }),
                        child: Text(
                          isRegister ? 'Login instead' : 'Create account',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: NexoraSpace.xxxl),
                  const AuthPolicyFooter(),
                  if (isRegister) ...[
                    const SizedBox(height: NexoraSpace.smd),
                    Center(
                      child: TextButton(
                        onPressed: () => openLinkPage(
                          context,
                          const EmailVerificationPage(),
                        ),
                        child: const Text('Verify student email'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthAmbientBackground extends StatelessWidget {
  const AuthAmbientBackground({super.key, required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final pulse = .08 + animation.value * .07;
        return Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Colors.black)),
            Positioned(
              top: 80,
              right: -26,
              child: Transform.rotate(
                angle: -.02,
                child: Opacity(
                  opacity: .075,
                  child: Image.asset(
                    LinkAssets.logoTransparent,
                    width: 235,
                    height: 235,
                    fit: BoxFit.contain,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Positioned(
              top: -230,
              left: -220,
              child: GlowBlob(
                color: NexoraColors.accentStrong.withValues(alpha: pulse * .72),
                size: 460,
              ),
            ),
            Positioned(
              right: -180,
              bottom: -170,
              child: GlowBlob(
                color: NexoraColors.cyan.withValues(alpha: .045),
                size: 380,
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-.35, -.28),
                    radius: .92,
                    colors: [
                      Color(0x1814212E),
                      Color(0x05091728),
                      Color(0xFF000000),
                    ],
                    stops: [0, .48, 1],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(LinkAssets.logoTransparent),
                    fit: BoxFit.none,
                    opacity: .018,
                    scale: 4.8,
                    alignment: Alignment.topLeft,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: .018),
                      Colors.transparent,
                      Colors.black.withValues(alpha: .52),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class AuthLogoLockup extends StatelessWidget {
  const AuthLogoLockup({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 34,
          height: 34,
          child: Image.asset(
            LinkAssets.logoTransparent,
            fit: BoxFit.contain,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: NexoraSpace.md),
        const Text(
          'N E X O R A',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 5.4,
          ),
        ),
      ],
    );
  }
}

class AuthGlassPanel extends StatelessWidget {
  const AuthGlassPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      decoration: BoxDecoration(
        color: const Color(0xFF07111F).withValues(alpha: .50),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: .10)),
        boxShadow: [
          BoxShadow(
            color: NexoraColors.accentStrong.withValues(alpha: .08),
            blurRadius: 34,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: .72),
            blurRadius: 24,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.controller,
    this.keyboardType,
    this.trailing,
  });

  final String label;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: NexoraSpace.sm),
        ],
        SizedBox(
          height: 54,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscure,
            cursorColor: NexoraColors.accentStrong,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: const Color(0xFFA3A8B3), size: 23),
              suffixIcon: trailing,
              filled: true,
              fillColor: const Color(0xFF15171C).withValues(alpha: .62),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),
              hintStyle: const TextStyle(
                color: Color(0xFF93959D),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(NexoraRadius.feature),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: .20),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(NexoraRadius.feature),
                borderSide: const BorderSide(
                  color: NexoraColors.accentStrong,
                  width: 1.4,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(NexoraRadius.feature),
                borderSide: const BorderSide(color: NexoraColors.danger),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(NexoraRadius.feature),
          gradient: const LinearGradient(
            colors: [Color(0xFF1778FF), Color(0xFF0057E8)],
          ),
          boxShadow: [
            BoxShadow(
              color: NexoraColors.accentStrong.withValues(alpha: .36),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(NexoraRadius.feature),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label),
              const SizedBox(width: 28),
              const Icon(Icons.arrow_forward_rounded, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.white.withValues(alpha: .24))),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 22),
          child: Text(
            'or',
            style: TextStyle(
              color: Color(0xFFB8BAC2),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(child: Divider(color: Colors.white.withValues(alpha: .24))),
      ],
    );
  }
}

class AuthPolicyFooter extends StatelessWidget {
  const AuthPolicyFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text.rich(
        TextSpan(
          text: 'By continuing, you agree to our ',
          children: [
            TextSpan(
              text: 'Terms of Service,\nPrivacy Policy,',
              style: TextStyle(color: Colors.white),
            ),
            TextSpan(text: ' and '),
            TextSpan(
              text: 'Cookie Use.',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Color(0xFF9A9CA4),
          fontSize: 14,
          height: 1.42,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class AuthAgreementRow extends StatelessWidget {
  const AuthAgreementRow({
    super.key,
    required this.agreed,
    required this.onTap,
  });

  final bool agreed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NexoraPressable(
      onTap: onTap,
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: agreed ? NexoraColors.accentStrong : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: agreed
                    ? NexoraColors.accentStrong
                    : Colors.white.withValues(alpha: .28),
              ),
            ),
            child: agreed
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                : null,
          ),
          const SizedBox(width: NexoraSpace.smd),
          const Expanded(
            child: Text(
              'I agree to student-safe community standards.',
              style: TextStyle(
                color: Color(0xFFA8B2C7),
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

class AuthSecurityFooter extends StatelessWidget {
  const AuthSecurityFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Icon(Icons.shield_outlined, color: NexoraColors.accentStrong, size: 32),
        SizedBox(height: NexoraSpace.smd),
        Text(
          'Protected by secure sign-in',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFA8B2C7),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Your data is secure and private',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF7F8AA4),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class AuthResetDialog extends StatefulWidget {
  const AuthResetDialog({super.key, required this.initialEmail});

  final String initialEmail;

  @override
  State<AuthResetDialog> createState() => _AuthResetDialogState();
}

class _AuthResetDialogState extends State<AuthResetDialog> {
  late final TextEditingController emailController;

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            Row(
              children: [
                const LogoMark(size: 38),
                const SizedBox(width: NexoraSpace.smd),
                const Expanded(
                  child: Text(
                    'Reset password',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: NexoraSpace.md),
            const Text(
              'Enter your email and we will send a secure reset link.',
              style: TextStyle(
                color: Color(0xFFA8B2C7),
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: NexoraSpace.xl),
            AuthField(
              label: 'Email',
              hint: 'Enter your email',
              icon: Icons.mail_outline_rounded,
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: NexoraSpace.xxl),
            AuthPrimaryButton(
              label: 'Send link',
              onTap: () => Navigator.pop(context, emailController.text.trim()),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthSwitch extends StatelessWidget {
  const AuthSwitch({super.key, required this.mode, required this.onChanged});

  final AuthMode mode;
  final ValueChanged<AuthMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF07111F).withValues(alpha: .62),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: .14)),
      ),
      child: Row(
        children: [
          Expanded(
            child: AuthSwitchItem(
              label: 'Login',
              active: mode == AuthMode.login,
              onTap: () => onChanged(AuthMode.login),
            ),
          ),
          Expanded(
            child: AuthSwitchItem(
              label: 'Register',
              active: mode == AuthMode.register,
              onTap: () => onChanged(AuthMode.register),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthSwitchItem extends StatelessWidget {
  const AuthSwitchItem({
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
    return NexoraPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  colors: [Color(0xFF1778FF), Color(0xFF0057E8)],
                )
              : null,
          color: active ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(NexoraRadius.feature),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: NexoraColors.accentStrong.withValues(alpha: .34),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : const Color(0xFFA8B2C7),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class LinkInput extends StatelessWidget {
  const LinkInput({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.controller,
    this.keyboardType,
    this.onChanged,
    this.readOnly = false,
    this.onTap,
  });

  final String label;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return NexoraField(
      controller: controller,
      label: label,
      hint: hint,
      keyboardType: keyboardType,
      onChanged: onChanged,
      readOnly: readOnly,
      onTap: onTap,
      obscureText: obscure,
      prefixIcon: Icon(icon, color: NexoraColors.accent, size: 21),
    );
  }
}

class PremiumButton extends StatelessWidget {
  const PremiumButton({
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
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white, size: 19),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NexoraRadius.control),
          ),
        ),
      ),
    );
  }
}

class SocialAuthButton extends StatelessWidget {
  const SocialAuthButton({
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
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(
          icon,
          color: icon == Icons.g_mobiledata_rounded
              ? const Color(0xFF4285F4)
              : Colors.black,
          size: icon == Icons.g_mobiledata_rounded ? 28 : 25,
        ),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black,
          backgroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withValues(alpha: .82)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NexoraRadius.feature),
          ),
        ),
      ),
    );
  }
}

class LinkShell extends StatefulWidget {
  const LinkShell({super.key});

  @override
  State<LinkShell> createState() => _LinkShellState();
}

class _LinkShellState extends State<LinkShell> {
  int index = 0;
  String discoverInitialFilter = 'For you';

  @override
  void initState() {
    super.initState();
    registerDeviceForPushNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      CarbonHomeScreen(
        onOpenDiscover: (filter) {
          setState(() {
            discoverInitialFilter = filter;
            index = 1;
          });
        },
        onOpenFreelance: () => setState(() => index = 2),
        onOpenTrack: () => setState(() => index = 3),
        onOpenProfile: () => setState(() => index = 4),
      ),
      CarbonDiscoverScreen(
        key: ValueKey(discoverInitialFilter),
        initialFilter: discoverInitialFilter,
      ),
      const CarbonFreelanceScreen(),
      const CarbonTrackScreen(),
      const CarbonProfileScreen(),
    ];

    return PopScope<void>(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && index != 0) {
          setState(() => index = 0);
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            const CarbonAppBackground(),
            SafeArea(
              child: Material(
                type: MaterialType.transparency,
                child: NexoraTabStage(index: index, children: pages),
              ),
            ),
          ],
        ),
        bottomNavigationBar: LinkBottomNav(
          index: index,
          onChanged: (value) => setState(() => index = value),
        ),
      ),
    );
  }
}

class MissionBackground extends StatelessWidget {
  const MissionBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: LinkTone.bg(context)),
      child: Stack(
        children: [
          Positioned(
            top: -140,
            left: -180,
            child: GlowBlob(
              color: NexoraColors.cyan.withValues(alpha: .18),
              size: 460,
            ),
          ),
          Positioned(
            top: -100,
            right: -180,
            child: GlowBlob(
              color: NexoraColors.accentStrong.withValues(alpha: .18),
              size: 420,
            ),
          ),
          Positioned(
            bottom: -140,
            right: -110,
            child: GlowBlob(
              color: NexoraColors.teal.withValues(alpha: .10),
              size: 360,
            ),
          ),
        ],
      ),
    );
  }
}

class GlowBlob extends StatelessWidget {
  const GlowBlob({super.key, required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class AnimatedMissionBackground extends StatefulWidget {
  const AnimatedMissionBackground({super.key});

  @override
  State<AnimatedMissionBackground> createState() =>
      _AnimatedMissionBackgroundState();
}

class _AnimatedMissionBackgroundState extends State<AnimatedMissionBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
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
        return Container(
          decoration: BoxDecoration(color: LinkTone.bg(context)),
          child: Stack(
            children: [
              Positioned(
                top: -190 + math.sin(controller.value * math.pi * 2) * 18,
                left: -230,
                child: GlowBlob(
                  color: NexoraColors.accentStrong.withValues(alpha: .18),
                  size: 520,
                ),
              ),
              Positioned(
                top: -150,
                right: -220 + math.cos(controller.value * math.pi * 2) * 20,
                child: GlowBlob(
                  color: NexoraColors.cyan.withValues(alpha: .12),
                  size: 470,
                ),
              ),
              Positioned(
                bottom: -160,
                right: -130,
                child: GlowBlob(
                  color: NexoraColors.teal.withValues(alpha: .08),
                  size: 380,
                ),
              ),
              CustomPaint(
                painter: CodeRainPainter(progress: controller.value),
                size: Size.infinite,
              ),
            ],
          ),
        );
      },
    );
  }
}

class CodeRainPainter extends CustomPainter {
  CodeRainPainter({required this.progress});

  final double progress;

  static const snippets = [
    '</>',
    '{}',
    '01',
    'run',
    'git',
    'AI',
    'UX',
    'api',
    'dev',
    'ship',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final linePaint = Paint()
      ..color = NexoraColors.cyan.withValues(alpha: .045)
      ..strokeWidth = 1;

    for (var i = 0; i < 9; i++) {
      final x = (size.width / 8) * i - 36;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height * .18, size.height),
        linePaint,
      );
    }

    for (var i = 0; i < snippets.length; i++) {
      final lane = i / snippets.length;
      final x = 18 + (size.width - 80) * ((lane * 1.73) % 1);
      final y = ((progress + lane) % 1) * (size.height + 80) - 40;
      final opacity =
          .06 + .07 * math.sin((progress + lane) * math.pi * 2).abs();
      textPainter.text = TextSpan(
        text: snippets[i],
        style: TextStyle(
          color: NexoraColors.cyan.withValues(alpha: opacity),
          fontSize: i.isEven ? 13 : 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x, y));
    }
  }

  @override
  bool shouldRepaint(covariant CodeRainPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class CircuitTracePainter extends CustomPainter {
  CircuitTracePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = NexoraColors.cyan.withValues(alpha: .18);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = NexoraColors.accentStrong.withValues(alpha: .05);

    for (var i = 0; i < 6; i++) {
      final angle = (i / 6) * math.pi * 2 + progress * math.pi * .5;
      final length = 130 + i * 20;
      final start = Offset(
        center.dx + math.cos(angle) * 96,
        center.dy + math.sin(angle) * 96,
      );
      final mid = Offset(
        start.dx + math.cos(angle) * length * .42,
        start.dy + math.sin(angle) * length * .42,
      );
      final end = Offset(
        mid.dx + math.cos(angle + math.pi / 2) * 34,
        mid.dy + math.sin(angle + math.pi / 2) * 34,
      );
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..lineTo(mid.dx, mid.dy)
        ..lineTo(end.dx, end.dy);
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, paint);
      canvas.drawCircle(
        end,
        3.4,
        Paint()..color = NexoraColors.cyan.withValues(alpha: .32),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CircuitTracePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
