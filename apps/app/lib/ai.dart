part of 'main.dart';

// ===========================================================================
// AI layer (Phase 3) — client side. All calls go through callAiFunction(),
// which attaches the Firebase ID token and hits the Gemini-backed Cloud
// Functions (aiCopilot / analyzeRejection / mockInterview / ingestOpportunity).
// Surfaces: Nexora Copilot (chat), Rejection Autopsy, Mock Interviewer, and
// the Winning Applications Vault.
// ===========================================================================

class AiLimitException implements Exception {
  const AiLimitException();
}

class ProRequiredException implements Exception {
  const ProRequiredException();
}

// AI features are gated to Pro (admin) accounts for now. Non-Pro users see an
// upgrade prompt instead of the feature.
Future<bool> currentUserIsAdmin() async {
  if (currentUid == 'signed-out-user') return false;
  try {
    final doc = await adminsCollection.doc(currentUid).get();
    return doc.exists;
  } catch (_) {
    return false;
  }
}

// Runs [onAllowed] for Pro (admin) users; shows the upgrade sheet otherwise.
Future<void> runProFeature(BuildContext context, VoidCallback onAllowed) async {
  final allowed = await currentUserIsAdmin();
  if (!context.mounted) return;
  if (allowed) {
    onAllowed();
  } else {
    showUpgradeToProSheet(context);
  }
}

void showUpgradeToProSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _UpgradeProSheet(),
  );
}

class _UpgradeProSheet extends StatelessWidget {
  const _UpgradeProSheet();

  @override
  Widget build(BuildContext context) {
    const perks = [
      ('Nexora Copilot', 'Chat that knows your profile and the live feed'),
      ('Mock interviews', 'Realistic, role-specific practice on demand'),
      ('Rejection Autopsy', 'Turn every rejection into a concrete next step'),
      ('Instant Capture', 'Paste any link and we build the tracked card'),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0F16),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(NexoraRadius.floating),
        ),
        border: Border(top: BorderSide(color: NexoraColors.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: NexoraColors.line,
                borderRadius: BorderRadius.circular(NexoraRadius.pill),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                color: NexoraColors.gold,
                size: 26,
              ),
              const SizedBox(width: NexoraSpace.sm),
              const Text(
                'Nexora Pro',
                style: TextStyle(
                  color: NexoraColors.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: NexoraColors.gold.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(NexoraRadius.pill),
                  border: Border.all(
                    color: NexoraColors.gold.withValues(alpha: .4),
                  ),
                ),
                child: const Text(
                  'Coming soon',
                  style: TextStyle(
                    color: NexoraColors.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Unlock the AI tools that do the hard parts for you.',
            style: TextStyle(
              color: NexoraColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: NexoraSpace.lg),
          for (final perk in perks)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: NexoraColors.accent,
                    size: 18,
                  ),
                  const SizedBox(width: NexoraSpace.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          perk.$1,
                          style: const TextStyle(
                            color: NexoraColors.text,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          perk.$2,
                          style: const TextStyle(
                            color: NexoraColors.muted,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              backgroundColor: NexoraColors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

Future<Map<String, dynamic>> callAiFunction(
  String name,
  Map<String, dynamic> body,
) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) throw Exception('not_signed_in');
  final token = await user.getIdToken();
  final res = await http
      .post(
        Uri.parse('$cloudFunctionsBaseUrl/$name'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      )
      .timeout(const Duration(seconds: 45));
  if (res.statusCode == 429) throw const AiLimitException();
  if (res.statusCode == 403) throw const ProRequiredException();
  Map<String, dynamic> data;
  try {
    data = jsonDecode(res.body) as Map<String, dynamic>;
  } catch (_) {
    throw Exception('bad_response');
  }
  if (res.statusCode != 200 || data['ok'] != true) {
    throw Exception((data['error'] ?? 'ai_error').toString());
  }
  return data;
}

// --------------------------------------------------------------------------
// Nexora Copilot — chat grounded (server-side) in the student's profile,
// saved opportunities and applications.
// --------------------------------------------------------------------------
class CarbonCopilotCard extends StatelessWidget {
  const CarbonCopilotCard({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: watchIsAdmin(),
      builder: (context, snapshot) {
        final isPro = snapshot.data ?? false;
        return CarbonGlassCard(
          accent: NexoraColors.accent,
          onTap: () => isPro
              ? openLinkPage(context, const NexoraCopilotPage())
              : showUpgradeToProSheet(context),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      NexoraColors.accent.withValues(alpha: .32),
                      NexoraColors.cyan.withValues(alpha: .16),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: NexoraColors.accent.withValues(alpha: .3),
                  ),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: NexoraColors.accent,
                  size: 24,
                ),
              ),
              const SizedBox(width: NexoraSpace.smd),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Ask Nexora Copilot',
                      style: TextStyle(
                        color: NexoraColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: NexoraSpace.xxs),
                    Text(
                      '“What should I apply to this week?”',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: NexoraColors.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: NexoraSpace.xs),
              if (isPro)
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: NexoraColors.accent,
                  size: 20,
                )
              else
                const _ProPill(),
            ],
          ),
        );
      },
    );
  }
}

class _ProPill extends StatelessWidget {
  const _ProPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: NexoraColors.gold.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(NexoraRadius.pill),
        border: Border.all(color: NexoraColors.gold.withValues(alpha: .4)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_rounded, color: NexoraColors.gold, size: 12),
          SizedBox(width: NexoraSpace.xxs),
          Text(
            'PRO',
            style: TextStyle(
              color: NexoraColors.gold,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: .5,
            ),
          ),
        ],
      ),
    );
  }
}

class ChatTurn {
  const ChatTurn({required this.from, required this.text});
  final String from; // 'user' | 'ai'
  final String text;
}

class NexoraCopilotPage extends StatefulWidget {
  const NexoraCopilotPage({super.key});

  @override
  State<NexoraCopilotPage> createState() => _NexoraCopilotPageState();
}

class _NexoraCopilotPageState extends State<NexoraCopilotPage> {
  final List<ChatTurn> _turns = [];
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _busy = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _turns.add(ChatTurn(from: 'user', text: text));
      _busy = true;
      _input.clear();
    });
    _scrollToEnd();
    try {
      final data = await callAiFunction('aiCopilot', {'message': text});
      setState(() {
        _turns.add(
          ChatTurn(from: 'ai', text: (data['reply'] ?? '').toString()),
        );
      });
    } on AiLimitException {
      setState(() {
        _turns.add(
          const ChatTurn(
            from: 'ai',
            text: "You've reached today's Copilot limit. Come back tomorrow.",
          ),
        );
      });
    } catch (_) {
      setState(() {
        _turns.add(
          const ChatTurn(
            from: 'ai',
            text: "I couldn't reach the assistant just now. Try again shortly.",
          ),
        );
      });
    } finally {
      if (mounted) setState(() => _busy = false);
      _scrollToEnd();
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return NexoraFixedPageShell(
      title: 'Nexora Copilot',
      child: Column(
        children: [
          Expanded(
            child: _turns.isEmpty
                ? const _CopilotEmpty()
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    itemCount: _turns.length,
                    itemBuilder: (context, i) => _ChatBubble(turn: _turns[i]),
                  ),
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Text(
                'Thinking…',
                style: TextStyle(color: NexoraColors.muted, fontSize: 12),
              ),
            ),
          _Composer(controller: _input, busy: _busy, onSend: _send),
        ],
      ),
    );
  }
}

class _CopilotEmpty extends StatelessWidget {
  const _CopilotEmpty();

  @override
  Widget build(BuildContext context) {
    const prompts = [
      'What should I apply to this week?',
      'Draft an intro for my next application',
      'What skills am I missing for an ML internship?',
    ];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            color: NexoraColors.accent,
            size: 40,
          ),
          const SizedBox(height: NexoraSpace.md),
          const Text(
            'Your career copilot',
            style: TextStyle(
              color: NexoraColors.text,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Grounded in your profile, saved opportunities and applications.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: NexoraColors.muted,
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          for (final p in prompts)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: NexoraColors.softBlue.withValues(alpha: .5),
                  borderRadius: BorderRadius.circular(NexoraRadius.control),
                  border: Border.all(color: NexoraColors.line),
                ),
                child: Text(
                  '“$p”',
                  style: const TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.turn});

  final ChatTurn turn;

  @override
  Widget build(BuildContext context) {
    final isUser = turn.from == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * .82,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? NexoraColors.accent.withValues(alpha: .18)
              : NexoraColors.softBlue.withValues(alpha: .6),
          borderRadius: BorderRadius.circular(NexoraRadius.feature),
          border: Border.all(
            color: isUser
                ? NexoraColors.accent.withValues(alpha: .35)
                : NexoraColors.line,
          ),
        ),
        child: Text(
          turn.text,
          style: const TextStyle(
            color: NexoraColors.text,
            fontSize: 14,
            height: 1.42,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.busy,
    required this.onSend,
    this.hint = 'Ask anything…',
  });

  final TextEditingController controller;
  final bool busy;
  final VoidCallback onSend;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        14,
        8,
        14,
        12 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF080D14),
        border: Border(top: BorderSide(color: NexoraColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: NexoraColors.muted),
                filled: true,
                fillColor: NexoraColors.softBlue.withValues(alpha: .5),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: NexoraColors.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: NexoraColors.line),
                ),
              ),
            ),
          ),
          const SizedBox(width: NexoraSpace.sm),
          NexoraPressable(
            onTap: busy ? null : onSend,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: NexoraColors.accent.withValues(alpha: busy ? .3 : 1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------------------
// Rejection Autopsy — paste a rejection, get likely reasons + next steps.
// --------------------------------------------------------------------------
class CarbonRejectionAutopsyButton extends StatelessWidget {
  const CarbonRejectionAutopsyButton({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => runProFeature(
        context,
        () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => _RejectionSheet(title: title),
        ),
      ),
      icon: const Icon(Icons.psychology_alt_outlined, size: 18),
      label: const Text('Analyze this rejection'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
        foregroundColor: NexoraColors.accent,
        side: BorderSide(color: NexoraColors.accent.withValues(alpha: .5)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NexoraRadius.control),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
    );
  }
}

class _RejectionSheet extends StatefulWidget {
  const _RejectionSheet({required this.title});
  final String title;

  @override
  State<_RejectionSheet> createState() => _RejectionSheetState();
}

class _RejectionSheetState extends State<_RejectionSheet> {
  final TextEditingController _text = TextEditingController();
  bool _busy = false;
  String? _analysis;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    if (_text.text.trim().isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final data = await callAiFunction('analyzeRejection', {
        'title': widget.title,
        'text': _text.text.trim(),
      });
      setState(() => _analysis = (data['analysis'] ?? '').toString());
    } on AiLimitException {
      if (mounted) {
        showActionMessage(
          context,
          "You've hit today's limit.",
          kind: ActionMessageKind.warning,
        );
      }
    } catch (_) {
      if (mounted) {
        showActionMessage(
          context,
          'Could not analyze right now.',
          kind: ActionMessageKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
        decoration: const BoxDecoration(
          color: Color(0xFF0A0F16),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(NexoraRadius.floating),
          ),
          border: Border(top: BorderSide(color: NexoraColors.line)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rejection Autopsy',
              style: TextStyle(
                color: NexoraColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: NexoraSpace.xxs),
            const Text(
              'Paste the rejection message — we\'ll suggest why and what to do next.',
              style: TextStyle(
                color: NexoraColors.muted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: NexoraSpace.smd),
            if (_analysis == null)
              TextField(
                controller: _text,
                maxLines: 5,
                maxLength: 4000,
                style: const TextStyle(
                  color: NexoraColors.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: 'Paste the email or message here…',
                  hintStyle: const TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: NexoraColors.softBlue.withValues(alpha: .5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(NexoraRadius.control),
                    borderSide: const BorderSide(color: NexoraColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(NexoraRadius.control),
                    borderSide: const BorderSide(color: NexoraColors.line),
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: NexoraColors.softBlue.withValues(alpha: .5),
                  borderRadius: BorderRadius.circular(NexoraRadius.control),
                  border: Border.all(color: NexoraColors.line),
                ),
                child: Text(
                  _analysis!,
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: NexoraSpace.md),
            ElevatedButton(
              onPressed: _busy
                  ? null
                  : _analysis == null
                  ? _run
                  : () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: NexoraColors.accent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(NexoraRadius.control),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              child: _busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(_analysis == null ? 'Analyze' : 'Done'),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------------------------
// Mock Interviewer (text mode) — a realistic, role-specific mock interview.
// --------------------------------------------------------------------------
class MockInterviewPage extends StatefulWidget {
  const MockInterviewPage({super.key, required this.title});
  final String title;

  @override
  State<MockInterviewPage> createState() => _MockInterviewPageState();
}

class _MockInterviewPageState extends State<MockInterviewPage> {
  final List<ChatTurn> _turns = [];
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _turn(); // interviewer opens
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _turn() async {
    setState(() => _busy = true);
    try {
      final data = await callAiFunction('mockInterview', {
        'title': widget.title,
        'messages': _turns
            .map((t) => {'from': t.from, 'text': t.text})
            .toList(),
      });
      setState(
        () => _turns.add(
          ChatTurn(from: 'ai', text: (data['reply'] ?? '').toString()),
        ),
      );
    } on AiLimitException {
      setState(
        () => _turns.add(
          const ChatTurn(
            from: 'ai',
            text: "You've reached today's interview limit.",
          ),
        ),
      );
    } catch (_) {
      setState(
        () => _turns.add(
          const ChatTurn(
            from: 'ai',
            text: 'Connection issue — try again shortly.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
      _scrollToEnd();
    }
  }

  Future<void> _answer() async {
    final text = _input.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _turns.add(ChatTurn(from: 'user', text: text));
      _input.clear();
    });
    _scrollToEnd();
    await _turn();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return NexoraFixedPageShell(
      title: 'Mock interview',
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              itemCount: _turns.length,
              itemBuilder: (context, i) => _ChatBubble(turn: _turns[i]),
            ),
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Text(
                'Interviewer is typing…',
                style: TextStyle(color: NexoraColors.muted, fontSize: 12),
              ),
            ),
          _Composer(
            controller: _input,
            busy: _busy,
            onSend: _answer,
            hint: 'Type your answer…',
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------------------
// Winning Applications Vault — browse outcome-verified successful applications
// and contribute your own (gated to those who reached an Offer).
// --------------------------------------------------------------------------
class WinningVaultPage extends StatelessWidget {
  const WinningVaultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return NexoraSubPageShell(
      title: 'Winning applications',
      eyebrow: 'Vault',
      subtitle:
          'Real applications from students who got in. Learn what worked.',
      trailing: IconButton(
        tooltip: 'Contribute',
        icon: const Icon(Icons.add_rounded),
        onPressed: () => _contribute(context),
      ),
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: sharedAppStream(
          'winning_applications',
          () => FirebaseFirestore.instance
              .collection('winning_applications')
              .orderBy('createdAt', descending: true)
              .limit(50)
              .snapshots(),
        ),
        builder: (context, snapshot) {
          final docs = snapshot.data?.docs ?? const [];
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(
                child: SizedBox.square(
                  dimension: 26,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
              ),
            );
          }
          if (docs.isEmpty) {
            return const Padding(
              padding: EdgeInsets.only(top: 20),
              child: NexoraStateCard(
                icon: Icons.emoji_events_outlined,
                title: 'No entries yet',
                body:
                    'Reached an Offer? Be the first to share the application '
                    'that worked and help the next student.',
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final d in docs) _VaultTile(data: d.data())],
          );
        },
      ),
    );
  }

  Future<void> _contribute(BuildContext context) async {
    final apps = await applicationsCollection()
        .where('status', isEqualTo: 'Offer')
        .limit(1)
        .get();
    if (!context.mounted) return;
    if (apps.docs.isEmpty) {
      showActionMessage(
        context,
        'Reach an Offer on a tracked application to contribute.',
        kind: ActionMessageKind.info,
      );
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ContributeSheet(
        offerTitle: (apps.docs.first.data()['title'] ?? '').toString(),
      ),
    );
  }
}

class _VaultTile extends StatelessWidget {
  const _VaultTile({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final title = (data['title'] ?? 'Application').toString();
    final oppType = (data['oppType'] ?? '').toString();
    final text = (data['text'] ?? '').toString();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NexoraColors.softBlue.withValues(alpha: .45),
        borderRadius: BorderRadius.circular(NexoraRadius.feature),
        border: Border.all(color: NexoraColors.line),
      ),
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
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.verified_rounded,
                color: NexoraColors.success,
                size: 15,
              ),
              const SizedBox(width: NexoraSpace.xxs),
              const Text(
                'Got in',
                style: TextStyle(
                  color: NexoraColors.success,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (oppType.isNotEmpty) ...[
            const SizedBox(height: 6),
            CarbonBadge(label: oppType),
          ],
          const SizedBox(height: NexoraSpace.sm),
          Text(
            text,
            style: const TextStyle(
              color: NexoraColors.muted,
              fontSize: 13,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContributeSheet extends StatefulWidget {
  const _ContributeSheet({required this.offerTitle});
  final String offerTitle;

  @override
  State<_ContributeSheet> createState() => _ContributeSheetState();
}

class _ContributeSheetState extends State<_ContributeSheet> {
  late final TextEditingController _title = TextEditingController(
    text: widget.offerTitle,
  );
  final TextEditingController _type = TextEditingController();
  final TextEditingController _text = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _type.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_text.text.trim().isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      await FirebaseFirestore.instance.collection('winning_applications').add({
        'oppType': cleanText(_type.text, maxLength: 60),
        'title': cleanText(_title.text, maxLength: 160),
        'text': cleanText(_text.text, maxLength: 5000),
        'anonymized': true,
        'authorUid': currentUid,
        'verifiedByOffer': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        Navigator.of(context).pop();
        showActionMessage(context, 'Shared — thank you for helping others.');
      }
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        showSaveError(context, error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
        decoration: const BoxDecoration(
          color: Color(0xFF0A0F16),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(NexoraRadius.floating),
          ),
          border: Border(top: BorderSide(color: NexoraColors.line)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Share your winning application',
              style: TextStyle(
                color: NexoraColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: NexoraSpace.smd),
            _field(_title, 'Opportunity', 'e.g. GSoC 2026'),
            const SizedBox(height: NexoraSpace.sm),
            _field(_type, 'Type', 'Internship / Hackathon / Scholarship'),
            const SizedBox(height: NexoraSpace.sm),
            _field(
              _text,
              'Your application (essay, pitch, cover note)',
              'Paste what got you in…',
              lines: 6,
            ),
            const SizedBox(height: NexoraSpace.xs),
            const Text(
              'Shared anonymously. Remove any personal details you don\'t want public.',
              style: TextStyle(
                color: NexoraColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: NexoraSpace.md),
            ElevatedButton(
              onPressed: _busy ? null : _submit,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: NexoraColors.accent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(NexoraRadius.control),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              child: _busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Share to vault'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label,
    String hint, {
    int lines = 1,
  }) {
    return TextField(
      controller: c,
      maxLines: lines,
      style: const TextStyle(
        color: NexoraColors.text,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: NexoraColors.muted, fontSize: 13),
        hintText: hint,
        hintStyle: const TextStyle(color: NexoraColors.muted, fontSize: 13),
        filled: true,
        fillColor: NexoraColors.softBlue.withValues(alpha: .5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NexoraRadius.control),
          borderSide: const BorderSide(color: NexoraColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NexoraRadius.control),
          borderSide: const BorderSide(color: NexoraColors.line),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------------------
// Admin: AI usage — aggregate Gemini call volume across all users. Reads the
// admin-gated `aiUsageSummary` function (server sums users/{uid}/ai_usage/*).
// Entry: Settings → Admin previews → AI usage. Custom bars, no chart deps.
// --------------------------------------------------------------------------
class AiUsagePage extends StatefulWidget {
  const AiUsagePage({super.key});

  @override
  State<AiUsagePage> createState() => _AiUsagePageState();
}

class _AiUsagePageState extends State<AiUsagePage> {
  bool _busy = true;
  String? _error;
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final data = await callAiFunction(
        'aiUsageSummary',
        const <String, dynamic>{},
      );
      if (!mounted) return;
      setState(() {
        _data = data;
        _busy = false;
      });
    } on ProRequiredException {
      if (!mounted) return;
      setState(() {
        _error = 'Admin access required.';
        _busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load usage right now.';
        _busy = false;
      });
    }
  }

  static int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

  static String _featureLabel(String key) {
    switch (key) {
      case 'copilot':
        return 'Copilot';
      case 'rejection':
        return 'Rejection Autopsy';
      case 'mock_interview':
        return 'Mock Interview';
      case 'ingest':
        return 'Capture / Ingest';
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    return NexoraSubPageShell(
      title: 'AI usage',
      eyebrow: 'Admin',
      subtitle: 'Gemini calls across all users. Paid — Vertex AI billing.',
      trailing: IconButton(
        tooltip: 'Refresh',
        icon: const Icon(Icons.refresh_rounded),
        onPressed: _busy ? null : _load,
      ),
      child: _busy
          ? const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(
                child: SizedBox.square(
                  dimension: 26,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
              ),
            )
          : _error != null
          ? Padding(
              padding: const EdgeInsets.only(top: 20),
              child: NexoraStateCard(
                icon: Icons.error_outline_rounded,
                title: 'Usage unavailable',
                body: _error!,
              ),
            )
          : _content(),
    );
  }

  Widget _content() {
    final data = _data ?? const <String, dynamic>{};
    final today = _int(data['today']);
    final month = _int(data['month']);
    final activeUsers = _int(data['activeUsers']);
    final monthLabel = (data['monthLabel'] ?? '').toString();
    final features = (data['features'] as List?) ?? const [];
    final topUsers = (data['topUsers'] as List?) ?? const [];
    final series = (data['dailySeries'] as List?) ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _UsageStat(
                label: 'Today',
                value: '$today',
                icon: Icons.today_rounded,
              ),
            ),
            const SizedBox(width: NexoraSpace.smd),
            Expanded(
              child: _UsageStat(
                label: 'This month',
                value: '$month',
                icon: Icons.calendar_month_rounded,
              ),
            ),
            const SizedBox(width: NexoraSpace.smd),
            Expanded(
              child: _UsageStat(
                label: 'Active users',
                value: '$activeUsers',
                icon: Icons.group_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: NexoraSpace.xxl),
        _sectionTitle('By feature', monthLabel.isEmpty ? null : monthLabel),
        const SizedBox(height: NexoraSpace.smd),
        if (features.isEmpty)
          _muted('No AI calls recorded yet this month.')
        else
          ...features.map((f) {
            final m = f as Map;
            final maxCalls = features
                .map((x) => _int((x as Map)['calls']))
                .fold<int>(1, (a, b) => b > a ? b : a);
            return _UsageBarRow(
              label: _featureLabel((m['feature'] ?? '').toString()),
              calls: _int(m['calls']),
              max: maxCalls,
            );
          }),
        const SizedBox(height: NexoraSpace.xxl),
        _sectionTitle('Last 30 days', null),
        const SizedBox(height: NexoraSpace.smd),
        if (series.isEmpty)
          _muted('No activity in the last 30 days.')
        else
          _UsageSparkline(
            series: [for (final s in series) _int((s as Map)['calls'])],
          ),
        const SizedBox(height: NexoraSpace.xxl),
        _sectionTitle('Top users', 'this month'),
        const SizedBox(height: NexoraSpace.smd),
        if (topUsers.isEmpty)
          _muted('No users yet.')
        else
          ...topUsers.map((u) {
            final m = u as Map;
            final maxCalls = topUsers
                .map((x) => _int((x as Map)['calls']))
                .fold<int>(1, (a, b) => b > a ? b : a);
            return _UsageUserRow(
              uid: (m['uid'] ?? '').toString(),
              calls: _int(m['calls']),
              max: maxCalls,
            );
          }),
        const SizedBox(height: NexoraSpace.xxl),
      ],
    );
  }

  Widget _sectionTitle(String title, String? trailing) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: NexoraColors.text,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: NexoraSpace.xs),
          Text(
            trailing,
            style: const TextStyle(
              color: NexoraColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  Widget _muted(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: NexoraColors.muted,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _UsageStat extends StatelessWidget {
  const _UsageStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NexoraColors.softBlue.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(NexoraRadius.feature),
        border: Border.all(color: NexoraColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: NexoraColors.accent, size: 18),
          const SizedBox(height: NexoraSpace.sm),
          Text(
            value,
            style: const TextStyle(
              color: NexoraColors.text,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: NexoraColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _UsageBarRow extends StatelessWidget {
  const _UsageBarRow({
    required this.label,
    required this.calls,
    required this.max,
  });

  final String label;
  final int calls;
  final int max;

  @override
  Widget build(BuildContext context) {
    final frac = max <= 0 ? 0.0 : (calls / max).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: NexoraColors.text,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$calls',
                style: const TextStyle(
                  color: NexoraColors.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(NexoraRadius.pill),
            child: LinearProgressIndicator(
              value: frac,
              minHeight: 8,
              backgroundColor: NexoraColors.line,
              valueColor: const AlwaysStoppedAnimation<Color>(
                NexoraColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UsageSparkline extends StatelessWidget {
  const _UsageSparkline({required this.series});

  final List<int> series;

  @override
  Widget build(BuildContext context) {
    final maxV = series.fold<int>(1, (a, b) => b > a ? b : a);
    return Container(
      height: 96,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: NexoraColors.softBlue.withValues(alpha: .4),
        borderRadius: BorderRadius.circular(NexoraRadius.feature),
        border: Border.all(color: NexoraColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final v in series)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: Container(
                  height: (v / maxV * 64).clamp(2.0, 64.0),
                  decoration: BoxDecoration(
                    color: NexoraColors.accent.withValues(
                      alpha: v == 0 ? .18 : .8,
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _UsageUserRow extends StatelessWidget {
  const _UsageUserRow({
    required this.uid,
    required this.calls,
    required this.max,
  });

  final String uid;
  final int calls;
  final int max;

  @override
  Widget build(BuildContext context) {
    final frac = max <= 0 ? 0.0 : (calls / max).clamp(0.0, 1.0);
    final shortId = uid.length > 10 ? '${uid.substring(0, 10)}…' : uid;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              shortId,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: NexoraColors.text,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: NexoraSpace.sm),
          Expanded(
            flex: 5,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(NexoraRadius.pill),
              child: LinearProgressIndicator(
                value: frac,
                minHeight: 7,
                backgroundColor: NexoraColors.line,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  NexoraColors.cyan,
                ),
              ),
            ),
          ),
          const SizedBox(width: NexoraSpace.sm),
          SizedBox(
            width: 34,
            child: Text(
              '$calls',
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: NexoraColors.muted,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
