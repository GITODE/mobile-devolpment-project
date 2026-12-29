import 'package:flutter_test/flutter_test.dart';
import 'package:trade/listing.dart';

void main() {
  const ahmed = Listing('1', 'A', 'PlayStation', 'Camera', 3, 'active');
  const mohamed = Listing('2', 'B', 'Laptop', 'PlayStation', 2, 'active');
  const sara = Listing('3', 'C', 'Camera', 'Laptop', 1, 'active');
  const partner = Listing('4', 'D', 'Camera', 'PlayStation', 1, 'active');

  test('a direct swap appears once from either side despite duplicate rows',
      () {
    final rows = [partner, ahmed, partner, ahmed];
    final fromA = findTrades(rows, 'A');
    final fromD = findTrades(rows, 'D');
    expect(fromA, hasLength(1));
    expect(fromD, hasLength(1));
    expect(fromA.single.map((p) => p.listingId), ['1', '4']);
    expect(fromD.single.map((p) => p.listingId), ['4', '1']);
  });

  test('one cycle per viewer with the viewer first and giver order intact', () {
    final rows = [sara, mohamed, ahmed, mohamed, sara, ahmed];
    final fromA = findTrades(rows, 'A').single;
    final fromB = findTrades(rows, 'B').single;
    final fromC = findTrades(rows, 'C').single;
    expect(fromA.map((p) => p.listingId), ['1', '2', '3']);
    expect(fromB.map((p) => p.listingId), ['2', '3', '1']);
    expect(fromC.map((p) => p.listingId), ['3', '1', '2']);
    expect(fromB.map((p) => p.listingVersion), [2, 1, 3]);
    expect(fromB.map((p) => p.item), ['Laptop', 'Camera', 'PlayStation']);
  });

  test('distinct listing IDs keep every valid combination for the same owners',
      () {
    const otherA = Listing('5', 'A', 'PlayStation', 'Camera', 1, 'active');
    const otherB = Listing('6', 'B', 'Laptop', 'PlayStation', 1, 'active');
    final trades = findTrades([ahmed, otherA, mohamed, otherB, sara], 'A');
    expect(trades.map((trade) => trade.map((p) => p.listingId)), [
      ['1', '2', '3'],
      ['1', '6', '3'],
      ['5', '2', '3'],
      ['5', '6', '3'],
    ]);
  });

  test('the last transfer must close the exact starting listing', () {
    const otherA = Listing('5', 'A', 'Book', 'Camera', 1, 'active');
    const open = Listing('6', 'A', 'PlayStation', 'Phone', 1, 'active');
    expect(findTrades([open, mohamed, sara, otherA], 'A'), isEmpty);
    expect(
        findTrades([otherA, ahmed, mohamed, sara], 'A').single.first.listingId,
        '1');
  });

  test('reject repeated owners and cycles unrelated to the viewer', () {
    const alsoB = Listing('5', 'B', 'Camera', 'Laptop', 1, 'active');
    const unrelated = Listing('6', 'X', 'Pen', 'Book', 1, 'active');
    expect(findTrades([ahmed, mohamed, alsoB], 'A'), isEmpty);
    expect(
        findTrades([ahmed, mohamed, sara, partner, unrelated], 'X'), isEmpty);
  });

  test('a newer version supersedes an older row in either input order', () {
    const newer = Listing('1', 'A', 'PlayStation', 'Camera', 4, 'active');
    const closed = Listing('4', 'D', 'Camera', 'PlayStation', 2, 'withdrawn');
    final match = findTrades([newer, ahmed, partner], 'A').single;
    expect(match.first.listingVersion, 4);
    expect(findTrades([ahmed, partner, closed], 'A'), isEmpty);
    expect(findTrades([ahmed, closed, partner], 'A'), isEmpty);
  });
}
