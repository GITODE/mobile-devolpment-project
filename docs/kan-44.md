# KAN-44 · Who gives what to whom?

[Matching task](https://miuegypt-team-io7wz2z6.atlassian.net/browse/KAN-44) · [Listing rules](https://miuegypt-team-io7wz2z6.atlassian.net/browse/KAN-41) · [Dart code](../lib/listing.dart) · [Tests](../test/listing_test.dart)

A listing is a point in the exchange graph. A transfer is one arrow between two listings. Draw the arrow in the direction the item moves. Both listings must be active and their owners must be different. Compare the first listing's **Have** with the second listing's **Want**.

## Trace the demo by hand

Using the first three [demo rows](fixtures.json), read each row from left to right.

| Giver | Have | Receiver | Want | Item that changes hands |
| --- | --- | --- | --- | --- |
| Ahmed (A) | PlayStation | Mohamed (B) | PlayStation | Ahmed's PlayStation |
| Mohamed (B) | Laptop | Sara (C) | Laptop | Mohamed's laptop |
| Sara (C) | Camera | Ahmed (A) | Camera | Sara's camera |

Ahmed receives the camera from Sara. Asking Mohamed to supply the camera would miss a valid three-person exchange. Each arrow checks **one** direction. Change Sara's offer to a book and the first two arrows still exist, but Ahmed receives nothing. The app must show no completed swap for that chain.

## Walk through the code

Line numbers refer to the KAN-44 version of [lib/listing.dart](../lib/listing.dart) at commit `6b581e0`. For the current search from line 66 onward, see [KAN-47](kan-47.md). L means lecture. Lab 4 refers to the Layout Widgets deck. Slide numbers count the title slide as 1. The lectures supply the Dart techniques. The transfer rules come from Jira.

| Lines | What to explain | Course example |
| --- | --- | --- |
| 3–4 | The team's `itemKey` trims the ends, collapses whitespace and lowercases the comparison text. The original item stays available for display. | L5 slide 59 shows `trim` and `toLowerCase`. The existing whitespace expression implements B1. |
| 6–15 | Each listing stores its own ID, owner ID, offered item, requested item, version and status. The factory reads the database row. | L5 slide 12 covers model fields and `fromJson`. |
| 17–22 | The existing `participant` getter packages the owner's offered item and its listing ID and version for proposals. | L8 slides 10 and 27 cover models and getters. |
| 25–27 | `Transfer` represents one handoff. Its private constructor requires both endpoints. Code outside this library must use the checks below. | L1 slide 37 covers privacy. L2 slide 21 covers required named parameters. L8 slides 27 and 36 show a private constructor and a constant constructor. |
| 29–30 | `from` and `to` refer to the exact listings. `final` prevents reassignment. A user can have two matching listings, so an owner ID alone would lose information. | L2 slides 30–31 and L8 slide 10. |
| 32–33 | The two getters read the giver's and receiver's owner IDs. The arrow syntax returns the expression after `=>`. | L1 slide 37 and L8 slide 27. |
| 34–36 | The listing ID, version and item all come from the giver. The getters read the original values so there is no second copy to keep in sync. | L8 slides 10 and 27. |
| 39 | `_transferBetween` checks two positional arguments in order. `Transfer?` means the function can return a transfer or `null`. | L2 slide 16 and L8 slide 36. |
| 40–42 | `\|\|` means either condition is enough. Return `null` immediately if either status differs from `active`. | L7 slide 38 shows validation with `\|\|` and returns. L5 slide 37 uses `!=`. |
| 43–45 | Equal owner IDs reject a self-transfer, even between different listings. | Lab 4 slide 11 uses `if` with `==`. |
| 47–50 | Compare the normalized offer to the normalized request. Reject an empty comparison key so two blanks cannot match. | L5 slide 59 and L7 slide 38. |
| 51 | A valid pair reaches the constructor. The names `from` and `to` make the direction explicit. | L2 slides 17 and 21. |
| 54–56 | `transfersFrom` finds outgoing arrows for one giver. Every call starts with a fresh typed list. The list can grow while its variable stays `final`. | L5 slide 36 and L8 slide 31. |
| 57–60 | Visit each candidate, check the pair, and append the result only when it is non-null. | L5 slide 36 uses `for ... in` and `add`. L6 slides 30 and 42 show a null check and iteration. |
| 61–64 | Close the condition and loop, then return all accepted transfers. An empty list means no one in this input can receive this offer. | L5 slide 36 and L8 slide 18. |
| 66–77 | The team's existing `findTrades` separates my active listings from other owners' listings. It groups potential recipients by the normalized item they want. | L5 slide 12 covers maps and lists. L5 slide 36 covers loops. |
| 79–80 | Look up candidates using the giver's offer, use an empty list if the key is missing, and pass the candidates through the same transfer rules. | L4 slide 29 shows `??`. L1 slide 37 covers `=>`. |
| 82–86 | Follow one arrow from the starting listing. `firstStep.to` is the second listing. Test the reverse direction before the existing matcher emits a pair. | L5 slide 36 covers iteration. L6 slide 30 shows `!= null`. The closing rule belongs to KAN-47. |
| 88–91 | Follow the next arrow. Check whether that third listing can give to the original listing. Return participants in the order their items move. | Same loop and null-check examples. The three-person rule belongs to KAN-47. |

The integration branch already included the search and its `sync*` and `yield` syntax. These let the function produce one result at a time. Its `putIfAbsent` creates a list for a new wanted item. The existing `RegExp(r'\s+')` matches a run of whitespace. These details come from the team's code at `0d258a7`. The lecture examples cited above cover the Dart concepts used in the transfer checks. KAN-44 connects the existing search to the same checks for every handoff.

## How the tests prove direction

[Listing tests](../test/listing_test.dart) use the existing A, B, C and D listings. The three core rows correspond to the demo, with B's request deliberately capitalized and padded. The test data also supplies IDs, versions and status. No database connection is needed.

| Lines | What the test checks |
| --- | --- |
| 1–8 | Import the existing test tools and listing code. Define the reusable listings in the same order as the `Listing` constructor. |
| 10–26 | Call the function for A and C separately. Check the giver, receiver and item in each direction. A's listing is ID 1, version 3. A receiver's version would fail the test. |
| 28–36 | Ignore case and repeated spaces when comparing. Keep the original display name. Reversing these two listings produces nothing. |
| 38–42 | Reject names that both normalize to empty strings. |
| 44–55 | Verify A → B and B → C separately. C offers a book so C → A is missing. The complete trade list must be empty. |
| 57–66 | Check a second listing from the same owner and test withdrawn and committed listings as both giver and receiver. |
| 68–75 | Two of the three valid receiving listings belong to B. Verify that IDs 2, 11 and 4 survive in input order. |
| 77–97 | Existing tests guard participant order and versions, repeated owners, unavailable listings, unrelated accounts and whitespace handling. |

L2 slide 10 introduces the test folder. The project already uses `flutter_test`. A `test` gives a check a name and a function to run. `expect` compares actual and expected values. `hasLength(1)` checks for one result before reading element zero. `isEmpty` checks for no results. These exact testing calls come from the project's test setup.

## Questions for the oral exam

**Why compare Have with Want in that order?** Follow the item. Ahmed owns the PlayStation and Mohamed wants it. The reverse direction would require Mohamed's laptop to match Ahmed's request for a camera.

**Why does an edge need a version?** An offer may change after someone views it. An ID tells us which listing the owner offered. Its version identifies the revision seen at matching time. A later proposal can check whether that revision is still current.

**Why can two valid arrows fail to form a trade?** In the book example, Ahmed can give his PlayStation but no one gives him the camera. A complete swap must return to his starting listing.

**What happens if there are three candidates?** The loop checks each candidate once for this giver. It can return zero, one, two or three transfers. The search can narrow the candidates first by looking up the offered item.

## Verification

Run `flutter test --no-pub --reporter expanded test/listing_test.dart` after resolving the project's packages. The focused run on Flutter 3.50.3 produced the following output.

```text
00:00 +0: Ahmed gives PlayStation to Mohamed and receives Camera from Sara
00:00 +1: matching ignores case and spacing but keeps the original item
00:00 +2: two blank names cannot create a transfer
00:00 +3: a one-way chain has two transfers and no closing transfer
00:00 +4: both listings must be active and have different owners
00:00 +5: one receiver can have two different matching listings
00:00 +6: preview receives IDs and versions in server transfer order
00:00 +7: unavailable listings and repeated traders cannot close a cycle
00:00 +8: normalization collapses extra spaces
00:00 +9: All tests passed!
```
