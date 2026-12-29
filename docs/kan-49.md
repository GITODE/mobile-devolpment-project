# KAN-49 · Live matching verification

[Task](https://miuegypt-team-io7wz2z6.atlassian.net/browse/KAN-49) · [Recorded test output](kan-49-results.txt) · [Matching logic](kan-47.md) · [Match screen](kan-46.md)

**Result on 26 December 2026** — Seven accounts passed all four checks each. The separate Flutter suite passed 42 tests. The live test exercised real local Supabase Auth, PostgREST 16.8 and PostgreSQL 18.6 with both project migrations. It used the app's listing store, Dart matcher and proposal repository. The shared hosted project, real email delivery and Android device were outside this run.

## Expected and observed results

Read each path from the signed-in owner to the next recipient. The last person gives back to the first. The two paths for Ahmed are separate options. Every initial result matched the expected paths on the first fetch and on refresh. The last two columns show the observed results after each change, which also matched the expected paths.

| Account | Have → Want | Expected at start | Observed on both loads | After Dina withdrew | After Mona and Omar agreed |
| --- | --- | --- | --- | --- | --- |
| Ahmed (A) | PlayStation → Camera | A→B→C and A→D | A→B→C and A→D | A→B→C | A→B→C |
| Mohamed (B) | Laptop → PlayStation | B→C→A | B→C→A | B→C→A | B→C→A |
| Sara (C) | Camera → Laptop | C→A→B | C→A→B | C→A→B | C→A→B |
| Dina (D) | Camera → PlayStation | D→A | D→A | None | None |
| Mona (M) | Book → Headset | M→O | M→O | M→O | None |
| Omar (O) | Headset → Book | O→M | O→M | O→M | None |
| Noor (N) | Pen → Bag | None | None | None | None |

Ahmed gives Mohamed the PlayStation. Mohamed gives Sara the laptop. Sara gives Ahmed the camera. The first three rows use the epic example. Dina represents the competing offer in [the team's fixtures](fixtures.json). Mona and Omar test a separate reciprocal pair. Noor has a real listing but no possible exchange.

The test checks the ID, version and original item for every participant. On withdrawal the owner saw the status change to `withdrawn` and the version increase by one. The direct proposal moved from `pending` to `agreed`. Each owner saw their listing change to `committed` and its version increase by one. None of those three listings appeared in later matches.

The recorded output comes from the disposable local run at commit `28c64ea`. That commit preserves the original verification script. The matching and screen tests run with `flutter test`.
