import 'package:flutter_test/flutter_test.dart';
import 'package:trade/listing.dart';

void main() {
  const mine = Listing('1', 'A', 'PlayStation', 'Camera', 3, 'active');
  const second = Listing('2', 'B', 'Laptop', ' PLAYSTATION ', 2, 'active');
  const third = Listing('3', 'C', 'Camera', 'Laptop', 1, 'active');
  const direct = Listing('4', 'D', 'Camera', 'PlayStation', 1, 'active');

  test('Ahmed gives PlayStation to Mohamed and receives Camera from Sara', () {
    // A, B and C are Ahmed, Mohamed and Sara in docs/fixtures.json.
    final listings = [mine, second, third];
    final sent = transfersFrom(mine, listings);
    final received = transfersFrom(third, listings);

    expect(sent, hasLength(1));
    expect(sent[0].giver, 'A');
    expect(sent[0].receiver, 'B');
    expect(sent[0].listingId, '1');
    expect(sent[0].version, 3);
    expect(sent[0].item, 'PlayStation');
    expect(received, hasLength(1));
    expect(received[0].giver, 'C');
    expect(received[0].receiver, 'A');
    expect(received[0].item, 'Camera');
  });

  test('matching ignores case and spacing but keeps the original item', () {
    const giver = Listing('5', 'A', 'Gaming Laptop', 'Book', 2, 'active');
    const receiver =
        Listing('6', 'B', 'Pen', '  GAMING   laptop ', 1, 'active');
    final sent = transfersFrom(giver, [receiver]);
    expect(sent, hasLength(1));
    expect(sent[0].item, 'Gaming Laptop');
    expect(transfersFrom(receiver, [giver]), isEmpty);
  });

  test('two blank names cannot create a transfer', () {
    const giver = Listing('5', 'A', '  ', 'Book', 1, 'active');
    const receiver = Listing('6', 'B', 'Pen', '', 1, 'active');
    expect(transfersFrom(giver, [receiver]), isEmpty);
  });

  test('a one-way chain has two transfers and no closing transfer', () {
    const last = Listing('7', 'C', 'Book', 'Laptop', 1, 'active');
    final chain = [mine, second, last];
    final firstStep = transfersFrom(mine, chain);
    final secondStep = transfersFrom(second, chain);
    expect(firstStep, hasLength(1));
    expect(firstStep[0].receiver, 'B');
    expect(secondStep, hasLength(1));
    expect(secondStep[0].receiver, 'C');
    expect(transfersFrom(last, chain), isEmpty);
    expect(findTrades(chain, 'A'), isEmpty);
  });

  test('both listings must be active and have different owners', () {
    const own = Listing('8', 'A', 'Camera', 'PlayStation', 1, 'active');
    const withdrawn =
        Listing('9', 'B', 'Camera', 'PlayStation', 1, 'withdrawn');
    const committed =
        Listing('10', 'C', 'Camera', 'PlayStation', 1, 'committed');
    expect(transfersFrom(mine, [own, withdrawn, committed]), isEmpty);
    expect(transfersFrom(withdrawn, [mine]), isEmpty);
    expect(transfersFrom(committed, [mine]), isEmpty);
  });

  test('one receiver can have two different matching listings', () {
    const other = Listing('11', 'B', 'Tablet', 'PlayStation', 1, 'active');
    final sent = transfersFrom(mine, [second, other, direct]);
    expect(sent, hasLength(3));
    expect(sent[0].to.id, '2');
    expect(sent[1].to.id, '11');
    expect(sent[2].to.id, '4');
  });

  test('preview receives IDs and versions in server transfer order', () {
    final trades = findTrades([mine, third, second, direct], 'A');
    expect(trades, hasLength(2));
    final cycle = trades.singleWhere((trade) => trade.length == 3);
    expect(cycle.map((p) => p.listingId), ['1', '2', '3']);
    expect(cycle.map((p) => p.listingVersion), [3, 2, 1]);
    expect(trades.singleWhere((trade) => trade.length == 2).last.userId, 'D');
  });

  test('unavailable listings and repeated traders cannot close a cycle', () {
    const repeated = Listing('5', 'B', 'Camera', 'Laptop', 1, 'active');
    const stale = Listing('6', 'C', 'Camera', 'Laptop', 2, 'withdrawn');
    const sold = Listing('7', 'D', 'Camera', 'PlayStation', 2, 'committed');
    expect(findTrades([mine, second, repeated, stale, sold], 'A'), isEmpty);
    expect(findTrades([mine, direct], 'outsider'), isEmpty);
  });

  test('normalization collapses extra spaces', () {
    expect(itemKey('  Gaming   Laptop '), 'gaming laptop');
  });
}
