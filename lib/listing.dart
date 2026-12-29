import 'proposals/proposal.dart';

String itemKey(String value) =>
    value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

class Listing {
  const Listing(this.id, this.owner, this.have, this.want, this.version, this.status);

  /// Reads a database row and rejects invalid data.
  factory Listing.fromJson(Map<String, dynamic> row) {
    String text(String column) {
      final value = row[column];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Listing $column is empty');
      }
      return value;
    }

    final have = text('have');
    final want = text('want');
    if (itemKey(have) == itemKey(want)) {
      throw const FormatException('Listing have and want must differ');
    }
    return Listing(
      text('id'), text('owner_id'), have, want,
      row['version'] as int, text('status'),
    );
  }

  /// The columns this model holds. Timestamps stay in the database.
  Map<String, dynamic> toJson() => {
        'id': id,
        'owner_id': owner,
        'have': have,
        'want': want,
        'version': version,
        'status': status,
      };

  final String id, owner, have, want, status;
  final int version;

  TradeParticipant get participant => TradeParticipant(
        userId: owner,
        listingId: id,
        listingVersion: version,
        item: have,
      );
}

/// One possible handoff. Keep both listings since an owner can list several items.
class Transfer {
  const Transfer._({required this.from, required this.to});

  final Listing from;
  final Listing to;

  String get giver => from.owner;
  String get receiver => to.owner;
  String get listingId => from.id;
  int get version => from.version;
  String get item => from.have;
}

Transfer? _transferBetween(Listing giver, Listing receiver) {
  if (giver.status != 'active' || receiver.status != 'active') {
    return null;
  }
  if (giver.owner == receiver.owner) {
    return null;
  }

  final offered = itemKey(giver.have);
  if (offered.isEmpty || offered != itemKey(receiver.want)) {
    return null;
  }
  return Transfer._(from: giver, to: receiver);
}

/// All outgoing edges for one listing, even if there is no return path.
List<Transfer> transfersFrom(Listing giver, List<Listing> candidates) {
  final List<Transfer> transfers = [];
  for (final receiver in candidates) {
    final transfer = _transferBetween(giver, receiver);
    if (transfer != null) {
      transfers.add(transfer);
    }
  }
  return transfers;
}

// Keep one row per ID before filtering, so a withdrawal beats an older offer.
List<Listing> _latestListings(List<Listing> listings) {
  final Map<String, Listing> latest = {};
  for (final row in listings) {
    final previous = latest[row.id];
    if (previous == null || row.version > previous.version) {
      latest[row.id] = row;
    }
  }
  return latest.values.toList();
}

/// Each trade starts at my listing and follows the direction items move.
List<List<TradeParticipant>> findTrades(List<Listing> listings, String me) {
  final mine = <Listing>[];
  final recipients = <String, List<Listing>>{};
  for (final row in _latestListings(listings)) {
    if (row.status != 'active') continue;
    if (row.owner == me) {
      mine.add(row);
    } else {
      final wanted = itemKey(row.want);
      final candidates = recipients[wanted] ?? <Listing>[];
      candidates.add(row);
      recipients[wanted] = candidates;
    }
  }

  List<Transfer> outgoing(Listing giver) =>
      transfersFrom(giver, recipients[itemKey(giver.have)] ?? const []);

  // Only the first listing belongs to me. Each ordered ID path therefore
  // has one starting point, even when several owners list the same item.
  final List<List<TradeParticipant>> trades = [];
  for (final first in mine) {
    for (final firstStep in outgoing(first)) {
      final second = firstStep.to;
      if (_transferBetween(second, first) != null) {
        trades.add([first.participant, second.participant]);
      }
      for (final secondStep in outgoing(second)) {
        final third = secondStep.to;
        if (_transferBetween(third, first) != null) {
          trades.add([first.participant, second.participant, third.participant]);
        }
      }
    }
  }
  return trades;
}
