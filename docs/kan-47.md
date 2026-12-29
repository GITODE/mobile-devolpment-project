# KAN-47 · Finding a complete swap

[Jira criteria](https://miuegypt-team-io7wz2z6.atlassian.net/browse/KAN-47) · [Matcher](../lib/listing.dart#L66) · [Tests](../test/matching_test.dart) · [Transfer rules](kan-44.md)

A transfer answers “Can Ahmed give this to Mohamed?” A swap must also answer “Who gives Ahmed what he asked for?” Follow each offer until it returns to the **same starting listing** in two or three steps.

## Trace the demo

| Start | Give | Next owner | What closes the swap? | IDs sent to preview |
| --- | --- | --- | --- | --- |
| Ahmed | PlayStation | Direct partner | The partner gives Ahmed a camera. | 1 → 4 |
| Ahmed | PlayStation | Mohamed | Mohamed gives Sara a laptop. Sara gives Ahmed a camera. | 1 → 2 → 3 |
| Mohamed | Laptop | Sara | Sara gives Ahmed a camera. Ahmed gives Mohamed a PlayStation. | 2 → 3 → 1 |

The last two rows show the same loop from two accounts. A search always puts the viewer first. For Ahmed, only 1 → 2 → 3 is possible. Sorting the IDs would put the wrong giver first for Mohamed.

## Line-by-line guide

The slide numbers count the title slide as 1. The course supplies the programming techniques. Jira specifies the exchange rules. The integration branch already had a two-step search and [KAN-44](kan-44.md) supplied the checks for each transfer.

| Listing code | What happens | Course reference |
| --- | --- | --- |
| 66–68 | The private helper takes a list and creates a map. Each key is a listing ID and its value is one listing. | Lecture 1 slide 37, Lecture 5 slides 10–12 |
| 69–72 | Read the previous row for this ID. Save the first occurrence or replace it with a higher version. The null check runs first so a missing row is safe. | Lecture 5 slide 36, Lecture 7 slides 14 and 38 |
| 73–76 | Finish the loop and collect the stored rows. The map keeps a single entry for each ID. | Lecture 5 slide 12, Lecture 8 slide 18 |
| 78–81 | Each inner list holds the participants of one swap in giving order. The outer list holds the swaps. Prepare a separate list for my offers and a map for other users. | Lecture 5 slides 12 and 36, Lecture 8 slide 18 |
| 82–85 | Ignore inactive rows after choosing the latest version. Put my active offers in `mine`. | Lab 4 slide 11, Lecture 5 slide 36 |
| 86–92 | Group other listings by normalized Want. Use the existing list or start an empty one, append the row and store the list under that key. | Lecture 4 slide 29, Lecture 5 slides 12, 36 and 59 |
| 94–95 | Look up the giver's Have in the Want map. Pass the candidates to `transfersFrom`. An absent key gives an empty list. | Lecture 1 slide 37, Lecture 4 slide 29, Lecture 2 slide 16 |
| 97–102 | Create the output list. For each of my listings follow each valid first transfer to its receiving listing. | Lecture 5 slide 36, Lecture 6 slide 42 |
| 103–105 | If the second listing can give back to the first, append the pair in giving order. Keep searching because a different offer can also complete a three-person swap. | Lecture 6 slide 30, Lecture 5 slide 36 |
| 106–107 | Follow the second person's outgoing transfers. The receiver cannot be the second owner because KAN-44 rejects self-transfers. My listings are absent from the candidate map. | Lecture 5 slide 36, Lab 4 slide 11 |
| 108–112 | Check the third offer against the exact first listing. Only a successful return transfer adds the three participants. Close the inner loops. | Lecture 6 slide 30, Lecture 5 slide 36 |
| 113–115 | Finish checking all my listings and return the list. An empty list means no valid swap. | Lecture 8 slides 18 and 31 |

[Market screen line 79](../lib/market_screen.dart#L79) and [listing test line 78](../test/listing_test.dart#L78) use the result directly. The matcher builds a list with `add`. This removes the need to copy the result using `toList()` at those call sites.

**Source detail.** Lecture 5 explains maps and key lookup. The assignment `latest[row.id] = row` stores a value by key. `latest.values` reads the stored listings, and `toList()` collects them. These are applications of the course's collection examples. The slides do not show this exact map update or a barter algorithm. The existing `itemKey` and test runner are explained in the KAN-44 notes.

## How to defend the result

**Why does each ordered trade appear once?** One row survives per listing ID. Each row enters exactly one group. Every valid cycle includes exactly one of my listings, so it has exactly one starting point in my search. Each following listing can be visited once for that path. This prevents duplicates without sorting away transfer direction.

**Why keep two listings with the same item and owner?** They have different IDs. In the test, two PlayStation listings and two laptop listings give four valid combinations with the same camera.

**Why check the version before the status?** If version 1 is active and version 2 is withdrawn, filtering out version 2 first would accidentally revive version 1. The helper assumes repeated rows with the same ID and version describe the same data.

**What if Ahmed has two listings?** Suppose he offers a PlayStation for a phone and a book for a camera. Sara's camera cannot complete the chain that started with his PlayStation, even though Ahmed wants a camera on the other listing.

## Unit tests

Lecture 2 slide 10 introduces the test folder. The checks use the team's existing Flutter test setup. `single` requires exactly one result. `map` reads each participant's fields in order, as in the collection example on Lecture 8 slide 18.

| Test lines | What the assertions establish |
| --- | --- |
| 1–8 | The four demo listings have distinct IDs and owners, with versions for the preview. |
| 10–19 | Duplicate input still gives a single pair, and each viewer sees their own listing first. |
| 21–31 | Each of the three viewers sees one correctly rotated loop. Mohamed's item names and versions follow the IDs. |
| 33–44 | Every distinct combination survives, even with repeated owners across separate results. |
| 46–53 | The loop must close at the exact starting listing. |
| 55–61 | A repeated owner within a loop and exchanges unrelated to the viewer produce no result. |
| 63–70 | The newest version wins even when the newer row arrives first. A withdrawal blocks the match in either input order. |

Run `flutter test --no-pub --reporter expanded test/matching_test.dart` for these six tests after package setup. The full run with `flutter test --no-pub --reporter expanded` ended with this line.

```text
00:10 +37: All tests passed!
```
