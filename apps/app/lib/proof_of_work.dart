part of 'main.dart';

// ---------------------------------------------------------------------------
// Verified Proof-of-Work — surfaces the tamper-proof credentials minted
// server-side (Cloud Functions) from real outcomes: freelance gigs delivered
// and tracker applications that reached "Offer". Read-only here; the student
// can never self-issue one. Each card is shareable as public proof.
// ---------------------------------------------------------------------------
class CarbonVerifiedProofSection extends StatelessWidget {
  const CarbonVerifiedProofSection({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: sharedAppStream(
        'credentials/$currentUid',
        () => currentUserDoc()
            .collection('credentials')
            .orderBy('issuedAt', descending: true)
            .snapshots(),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const LoadingList(count: 1);
        }
        final docs = snapshot.data?.docs ?? const [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  color: NexoraColors.accent,
                  size: 18,
                ),
                const SizedBox(width: NexoraSpace.xs),
                const Text(
                  'Verified proof',
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (docs.isNotEmpty)
                  CarbonBadge(label: '${docs.length} verified'),
              ],
            ),
            const SizedBox(height: NexoraSpace.sm),
            if (docs.isEmpty)
              const _VerifiedProofEmpty()
            else
              for (final doc in docs) _CredentialCard(data: doc.data()),
          ],
        );
      },
    );
  }
}

class _VerifiedProofEmpty extends StatelessWidget {
  const _VerifiedProofEmpty();

  @override
  Widget build(BuildContext context) {
    return CarbonGlassCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: NexoraColors.accent.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(NexoraRadius.control),
            ),
            child: const Icon(
              Icons.workspace_premium_outlined,
              color: NexoraColors.accent,
              size: 21,
            ),
          ),
          const SizedBox(width: NexoraSpace.smd),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No verified credentials yet',
                  style: TextStyle(
                    color: NexoraColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: NexoraSpace.xxs),
                Text(
                  'Deliver a freelance gig or move a tracked application to '
                  'Offer — a verified credential you can share with others lands '
                  'here automatically.',
                  style: TextStyle(
                    color: NexoraColors.muted,
                    fontSize: 13,
                    height: 1.4,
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

class _CredentialCard extends StatelessWidget {
  const _CredentialCard({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final title = (data['title'] ?? 'Verified credential').toString();
    final subtitle = (data['subtitle'] ?? '').toString();
    final source = (data['source'] ?? '').toString();
    final (IconData icon, String label) = switch (source) {
      'freelance' => (Icons.handshake_rounded, 'Freelance'),
      'tracker' => (Icons.emoji_events_rounded, 'Tracker'),
      _ => (Icons.verified_rounded, 'Verified'),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CarbonGlassCard(
        accent: NexoraColors.success,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: NexoraColors.success.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(NexoraRadius.control),
              ),
              child: Icon(icon, color: NexoraColors.success, size: 20),
            ),
            const SizedBox(width: NexoraSpace.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        color: NexoraColors.success,
                        size: 15,
                      ),
                      const SizedBox(width: NexoraSpace.xxs),
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: NexoraColors.text,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: NexoraSpace.xxs),
                  Row(
                    children: [
                      CarbonBadge(label: label),
                      if (subtitle.trim().isNotEmpty) ...[
                        const SizedBox(width: NexoraSpace.xs),
                        Flexible(
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: NexoraColors.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Share proof',
              visualDensity: VisualDensity.compact,
              onPressed: () => Share.share(
                '✅ Verified on Nexora — $title'
                '${subtitle.isEmpty ? '' : ' ($subtitle)'}. '
                'Building my proof of work at https://tonexora.com',
                subject: title,
              ),
              icon: const Icon(
                Icons.ios_share_rounded,
                color: NexoraColors.muted,
                size: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
