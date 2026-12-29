import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade/listing.dart';
import 'package:trade/listing_store.dart';
import 'package:trade/market_screen.dart';
import 'package:trade/proposals/proposal_preview_screen.dart';
import 'package:trade/theme.dart';

import 'proposals/fake_proposal_repository.dart';

const ahmed = Listing('1', 'A', 'PlayStation', 'Camera', 3, 'active');
const mohamed = Listing('2', 'B', 'Laptop', 'PlayStation', 2, 'active');
const sara = Listing('3', 'C', 'Camera', 'Laptop', 1, 'active');
const partner = Listing('4', 'D', 'Camera', 'PlayStation', 4, 'active');

class _MatchStore implements Listings {
  _MatchStore(this.userId, this.rows);

  @override
  final String userId;
  List<Listing> rows;
  Completer<List<Listing>>? pending;

  @override
  Future<List<Listing>> load() async => pending?.future ?? rows;

  @override
  Future<void> publish(String have, String want) => throw StateError('publish');

  @override
  Future<void> withdraw(Listing row) => throw StateError('withdraw');
}

void main() {
  late FakeProposalRepository repository;

  Future<void> openMatches(WidgetTester tester, _MatchStore store) async {
    repository = FakeProposalRepository();
    await tester.pumpWidget(MaterialApp(
      theme: tradeTheme(Brightness.light),
      home: Scaffold(
        body: MarketScreen(
          store: store,
          repository: repository,
          showMatches: true,
        ),
      ),
    ));
  }

  testWidgets('direct match shows both transfers before review and cancel',
      (tester) async {
    final store = _MatchStore('A', [partner, ahmed]);
    await openMatches(tester, store);
    await tester.pumpAndSettle();
    expect(find.text('You give'), findsOneWidget);
    expect(find.text('PlayStation'), findsOneWidget);
    expect(find.text('You receive'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('You give PlayStation to Trader 2'), findsOneWidget);
    expect(find.text('Trader 2 gives Camera to you'), findsOneWidget);

    await tester.tap(find.text('Direct exchange'));
    await tester.pumpAndSettle();
    final screen = tester.widget<ProposalPreviewScreen>(
      find.byType(ProposalPreviewScreen),
    );
    expect(screen.currentUserId, 'A');
    expect(screen.participants.map((p) => p.listingId), ['1', '4']);
    expect(screen.participants.map((p) => p.listingVersion), [3, 4]);
    store.rows = [ahmed];
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.createCalls, isEmpty);
    expect(find.text('No matches yet'), findsOneWidget);
  });

  testWidgets('one tap passes the loop in the signed-in user\'s order',
      (tester) async {
    await openMatches(tester, _MatchStore('B', [ahmed, sara, mohamed]));
    await tester.pumpAndSettle();
    expect(find.text('Three-person exchange'), findsOneWidget);
    expect(find.text('Laptop'), findsOneWidget);
    expect(find.text('PlayStation'), findsOneWidget);
    expect(find.text('You give Laptop to Trader 2'), findsOneWidget);
    expect(find.text('Trader 2 gives Camera to Trader 3'), findsOneWidget);
    expect(find.text('Trader 3 gives PlayStation to you'), findsOneWidget);

    await tester.tap(find.text('Trader 2 gives Camera to Trader 3'));
    await tester.pumpAndSettle();
    final screen = tester.widget<ProposalPreviewScreen>(
      find.byType(ProposalPreviewScreen),
    );
    expect(screen.currentUserId, 'B');
    expect(screen.participants.map((p) => p.userId), ['B', 'C', 'A']);
    expect(screen.participants.map((p) => p.listingId), ['2', '3', '1']);
    expect(screen.participants.map((p) => p.listingVersion), [2, 1, 3]);
    expect(repository.createCalls, isEmpty);
    repository.onCreate =
        () async => proposalOf(screen.participants, accepted: {'B'});
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(repository.createCalls.single.$1, ['2', '3', '1']);
    expect(repository.createCalls.single.$2, [2, 1, 3]);
  });

  testWidgets('on a narrow phone the second card opens its own proposal',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await openMatches(
        tester, _MatchStore('A', [ahmed, partner, mohamed, sara]));
    await tester.pumpAndSettle();
    expect(find.text('Direct exchange'), findsOneWidget);
    final loop = find.text('Three-person exchange');
    await tester.ensureVisible(loop);
    await tester.pumpAndSettle();
    await tester.tap(loop);
    await tester.pumpAndSettle();
    final screen = tester.widget<ProposalPreviewScreen>(
      find.byType(ProposalPreviewScreen),
    );
    expect(screen.participants.map((p) => p.listingId), ['1', '2', '3']);
    expect(repository.createCalls, isEmpty);
  });

  testWidgets('loading and retry recover from a failed request',
      (tester) async {
    final store = _MatchStore('A', [ahmed, partner]);
    store.pending = Completer<List<Listing>>();
    await openMatches(tester, store);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    store.pending!.completeError(Exception('Offline'));
    await tester.pumpAndSettle();
    store.pending = null;
    await tester.tap(find.text('Could not load listings. Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Direct exchange'), findsOneWidget);
  });

  testWidgets('pull to refresh removes stale offers and works when empty',
      (tester) async {
    final store = _MatchStore('A', [ahmed, partner]);
    await openMatches(tester, store);
    await tester.pumpAndSettle();
    expect(find.text('Direct exchange'), findsOneWidget);
    store.rows = [
      ahmed,
      const Listing('4', 'D', 'Camera', 'PlayStation', 5, 'withdrawn'),
    ];
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('Direct exchange'), findsNothing);
    expect(find.text('No matches yet'), findsOneWidget);
    store.rows = [ahmed, mohamed, sara];
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('Three-person exchange'), findsOneWidget);
  });
}
