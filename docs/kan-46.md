# KAN-46 · From a match to a proposal

[Match requirements](https://miuegypt-team-io7wz2z6.atlassian.net/browse/KAN-46) · [Proposal contract](https://miuegypt-team-io7wz2z6.atlassian.net/browse/KAN-51) · [Flutter preview with demo data](kan-46.png)

## Trace a tap

Sign in as Mohamed in the [three-person example](kan-47.md). His listing offers a laptop for a PlayStation. The matcher orders the participants starting with him.

| Position | Who gives | Item | Who receives | Listing ID | Version |
| --- | --- | --- | --- | --- | --- |
| First | Mohamed | Laptop | Sara | 2 | 2 |
| Second | Sara | Camera | Ahmed | 3 | 1 |
| Last | Ahmed | PlayStation | Mohamed | 1 | 3 |

The summary reads **You give Laptop** and **You receive PlayStation**. The card shows all three transfers. Tapping anywhere on it opens a review with Mohamed as the initiator. Only **Confirm** calls the repository with IDs `[2, 3, 1]` and versions `[2, 1, 3]`. Each version stays at the same position as its listing ID. **Cancel** returns without writing.

The listing rows supply owner IDs. The shared proposal component labels the other participants Trader 2 and Trader 3 when names are unavailable. These labels refer to positions in the selected exchange.

## Walk through [match_card.dart](../lib/match_card.dart)

Slide numbers count the title slide as 1. Lab 4 is the Layout Widgets deck.

| Lines | How to explain the code | Course reference |
| --- | --- | --- |
| 1–4 | Import the Flutter widgets, the team's participant model and its transfer display. | Lecture 1 slide 19 shows the Material import. |
| 6–13 | A stateless widget renders the data its parent passes in. The constructor requires the ordered trade, signed-in ID and review action. | Lecture 1 slide 33, Lecture 2 slide 21 |
| 15–17 | The three fields are final. A `VoidCallback` is a function the card can call without arguments. The parent already knows which trade belongs to the card. | Lecture 2 slides 30–31, Lecture 7 slide 11 |
| 19–24 | Flutter calls `build`. Two participants mean a direct exchange. KAN-47 returns only pairs and triples. The card takes its styles from the shared app theme. | Lecture 1 slides 22–23, Lab 4 slide 11 |
| 25–30 | `InkWell` makes the entire card tappable. Passing `onReview` without parentheses defers execution until a tap. Padding separates the content from the border. | Lab 4 slide 7, Lab 3 pages 5–10 |
| 31–46 | A row holds the exchange icon, title and chevron. The condition picks the icon and text. `Expanded` gives the title the remaining width. | Lecture 7 slide 15, Lab 3 pages 5–10 |
| 47–58 | Two expanded columns share the row. The first participant gives the user's item. The last participant gives back to the user. | Lab 3 pages 5–10, Lecture 7 slide 15, KAN-47 ordering |
| 59–66 | Pass the entire ordered list and the same user ID to the team's `TransferList`. The proposal preview uses that component too. | Lecture 2 slide 21 covers named parameters. |
| 68–78 | The `item` helper returns a left-aligned column with a small label and a larger item name. Both halves of the summary use it. | Lecture 2 slide 16, Lab 3 pages 6–10 |

## Walk through [market_screen.dart](../lib/market_screen.dart)

| Lines | What happens | Course reference |
| --- | --- | --- |
| 28–42 | The screen stores the pending load. Refresh starts a new load and replaces the future in `setState`. | Lab 5 slides 17–18, Lecture 8 slide 31 |
| 68–77 | Push the team's review screen with the selected participants, user ID and repository. When the route returns, refresh if the screen is still mounted. | Lab 4 slide 12, Lecture 8 slide 32 |
| 79–85 | Call `findTrades` for this user. Build cards as they scroll into view. Even an empty result has one row for the empty message. | Lab 4 slides 3–4, Lecture 4 slide 41 |
| 86–93 | Return the empty message before reading an index. Otherwise read the trade at the requested index. | Lab 4 slide 4, Lecture 5 slide 12 |
| 94–101 | Pass the selected list into the card. The callback `() => preview(trade)` remembers this particular list. Calling `preview(trade)` directly during build would open it immediately. | Lecture 1 slide 37, Lecture 7 slide 11, Lab 4 slide 7 |
| 139–151 | The existing `FutureBuilder` shows progress while waiting, offers Retry on error, and reads the rows on success. A failed request and zero matches are different outcomes. | Lab 5 slides 17–18 |
| 152–168 | The refresh control wraps whichever list the tab needs. Always-scrollable physics lets users pull down even with zero matches. The matcher checks the latest version and active status again. | Lecture 8 slide 43, KAN-47 |

The app already supplied the [listing store](../lib/listing_store.dart), [transfer diagram](../lib/proposals/transfer_list.dart), [preview and Confirm action](../lib/proposals/proposal_preview_screen.dart#L40), theme and refresh handling. The slides teach the layout, callbacks and data flow. The exact team components and test APIs come from the repository.

## Verification and oral questions

[Widget tests](../test/matches_screen_test.dart) use an in-memory listing store and a fake repository. Lecture 2 slide 10 introduces the test folder. The tests exercise the real widgets without a Supabase session.

| Lines | What the check proves |
| --- | --- |
| 1–52 | Prepare the demo listings and a request that can be delayed or failed. Render the real market screen with the project theme. |
| 53–79 | A direct card shows both directions. Cancel sends nothing and returning removes an unavailable match. |
| 80–108 | Tapping the middle transfer opens the correct three-person preview. Confirm sends exactly one ordered request. |
| 109–130 | At 320 × 640, selecting the second card passes its own listing IDs. |
| 131–144 | A pending load shows progress. A failed request offers Retry, which recovers with fresh results. |
| 145 onward | Pulling down removes a withdrawn offer and can bring a new result back from the empty state. |

**Why use the last item for You receive?** Every giver hands an item to the next participant. The last gives to the first. In a three-person swap the second person's item goes to the third.

**Why keep the callback in the parent?** The parent owns navigation, the signed-in account and the repository. The card only displays one result and reports a tap.

**Does refreshing guarantee a proposal is still valid?** No. A listing can change after refresh. That is why the review passes the version for every ID and the backend checks them when the user confirms.

Run `flutter test --no-pub --reporter expanded test/matches_screen_test.dart` after package setup. The full suite ran with `flutter test --no-pub --reporter expanded` and finished with the following output.

```text
00:10 +42: All tests passed!
```
