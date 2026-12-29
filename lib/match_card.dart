import 'package:flutter/material.dart';

import 'proposals/proposal.dart';
import 'proposals/transfer_list.dart';

/// The matcher puts the signed-in user first. The last trader gives back to them.
class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,
    required this.trade,
    required this.currentUserId,
    required this.onReview,
  });

  final List<TradeParticipant> trade;
  final String currentUserId;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final direct = trade.length == 2;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onReview,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 8),
                  Icon(direct ? Icons.swap_horiz : Icons.groups_outlined,
                      color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      direct ? 'Direct exchange' : 'Three-person exchange',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                  const SizedBox(width: 8),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(width: 8),
                  Expanded(child: item(context, 'You give', trade.first.item)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: item(context, 'You receive', trade.last.item)),
                  const SizedBox(width: 8),
                ],
              ),
              const SizedBox(height: 12),
              TransferList(participants: trade, currentUserId: currentUserId),
            ],
          ),
        ),
      ),
    );
  }

  Widget item(BuildContext context, String label, String name) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.bodySmall),
        Text(name, style: text.titleMedium),
      ],
    );
  }
}
