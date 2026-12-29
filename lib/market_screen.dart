import 'package:flutter/material.dart';

import 'brand_widgets.dart';
import 'listing.dart';
import 'listing_store.dart';
import 'match_card.dart';
import 'proposals/proposal.dart';
import 'proposals/proposal_preview_screen.dart';
import 'proposals/proposal_repository.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({
    super.key,
    required this.store,
    required this.repository,
    required this.showMatches,
  });

  final Listings store;
  final ProposalRepository repository;
  final bool showMatches;

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  late Future<List<Listing>> data = widget.store.load();
  bool busy = false;
  bool mineOnly = false;

  Future<void> refresh() async {
    final next = widget.store.load();
    setState(() {
      data = next;
    });
    try {
      await data;
    } catch (_) {
      // The FutureBuilder displays a retry button.
    }
  }

  Future<void> change(Future<void> Function() save, String success) async {
    if (busy) return;
    setState(() => busy = true);
    var message = success;
    try {
      await save();
    } catch (_) {
      message = 'Could not save. Check the listing and your connection.';
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    await refresh();
    if (mounted) setState(() => busy = false);
  }

  Future<void> create() async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ListingDialog(onSave: widget.store.publish),
    );
    if (!mounted) return;
    if (saved == true) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Listing published')));
    }
    // Also after Cancel: a save that timed out may still have reached the server.
    await refresh();
  }

  Future<void> preview(List<TradeParticipant> trade) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ProposalPreviewScreen(
        participants: trade,
        currentUserId: widget.store.userId,
        repository: widget.repository,
      ),
    ));
    if (mounted) await refresh();
  }

  Widget matches(List<Listing> rows) {
    final trades = findTrades(rows, widget.store.userId);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: trades.isEmpty ? 1 : trades.length,
      itemBuilder: (context, index) {
        if (trades.isEmpty) {
          return const EmptyState(
            icon: Icons.swap_horiz,
            title: 'No matches yet',
            message: 'Publish a listing or pull down to refresh.',
          );
        }
        final trade = trades[index];
        return MatchCard(
          trade: trade,
          currentUserId: widget.store.userId,
          onReview: () => preview(trade),
        );
      },
    );
  }

  List<Widget> listings(List<Listing> rows) {
    final me = widget.store.userId;
    final visible = rows.where((row) =>
        mineOnly ? row.owner == me : row.status == 'active');
    return [
      FilledButton.icon(
        onPressed: create,
        icon: const Icon(Icons.add),
        label: const Text('New listing'),
      ),
      SwitchListTile(
        title: const Text('My listings'),
        value: mineOnly,
        onChanged: (value) => setState(() => mineOnly = value),
      ),
      if (visible.isEmpty) const Center(child: Text('No listings yet.')),
      for (final row in visible)
        Card(
          child: ListTile(
            title: Text('${row.have} for ${row.want}'),
            subtitle: Text(row.owner == me ? 'Your listing · ${row.status}' : 'Available'),
            trailing: row.owner == me && row.status == 'active'
                ? TextButton(
                    onPressed: () => change(
                      () => widget.store.withdraw(row),
                      'Listing withdrawn',
                    ),
                    child: const Text('Withdraw'),
                  )
                : null,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Listing>>(
        future: data,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: OutlinedButton(
              onPressed: refresh,
              child: const Text('Could not load listings. Retry'),
            ));
          }
          final rows = snapshot.requireData;
          return AbsorbPointer(
            absorbing: busy,
            child: RefreshIndicator(
              onRefresh: refresh,
              child: widget.showMatches
                  ? matches(rows)
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        if (busy) const LinearProgressIndicator(),
                        ...listings(rows),
                      ],
                    ),
            ),
          );
        },
      );
}

class ListingDialog extends StatefulWidget {
  const ListingDialog({super.key, required this.onSave});

  final Future<void> Function(String have, String want) onSave;

  @override
  State<ListingDialog> createState() => _ListingDialogState();
}

class _ListingDialogState extends State<ListingDialog> {
  final form = GlobalKey<FormState>();
  String have = '';
  String want = '';
  bool saving = false;
  String? error;

  Future<void> submit() async {
    // The flag is set before any await, so a second tap does nothing.
    if (saving || !form.currentState!.validate()) return;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await widget.onSave(have, want);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        saving = false;
        error = 'Could not confirm the save. Check your connection, '
            'and My listings, before trying again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !saving,
        child: AlertDialog(
          title: const Text('New listing'),
          scrollable: true,
          content: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  enabled: !saving,
                  decoration: const InputDecoration(labelText: 'I have'),
                  maxLength: 80,
                  onChanged: (value) => have = value.trim(),
                  validator: (_) => have.isEmpty ? 'Enter your item' : null,
                ),
                TextFormField(
                  enabled: !saving,
                  decoration: const InputDecoration(labelText: 'I want'),
                  maxLength: 80,
                  onChanged: (value) => want = value.trim(),
                  validator: (_) {
                    if (want.isEmpty) return 'Enter the item you want';
                    return itemKey(have) == itemKey(want) ? 'Choose a different item' : null;
                  },
                ),
                if (error case final message?)
                  Text(
                    message,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving ? null : submit,
              child: Text(saving ? 'Saving...' : 'Publish'),
            ),
          ],
        ),
      );
}
