# My Father's Work — Template

A design workbench, **not a playable scenario**. It exists to exercise every layout and popup
shape the app needs to support, styled for real, so the "look and feel" can be iterated on and
screenshotted in a running app before being copied into real scenario modules — and, eventually,
pulled out into a shared asset-pack dependency (see the `dependencies: []` TODO in every module's
`manifest.yaml`).

**Writing a module?** [AUTHORING.md](AUTHORING.md) has the standard patterns every scenario follows, each with
an example to copy.

## Viewing it

```powershell
dotnet run --project src/Masterwork.App.Web
```

from the code repo ([Masterwork](https://github.com/GameGhost/Masterwork), a sibling of this repo), then install `my-fathers-work-template.mwm`
(rebuild it first with `..\Masterwork-Modules\scripts\repack.ps1 -Module my-fathers-work-template`
if you've changed anything) via the app's "Upload Module" flow. Play through 2-player setup —
any names/town will do — and you'll land on the **Layout Showcase**, a hub screen linking to one
demo passage per layout below, plus a "Demo Module" section (see below) that's a separate,
self-contained scenario rather than another layout demo. Each layout demo links back to the
showcase; the showcase's own last link continues into the real scoring flow
(`Scoring_01_ScoreEntry.mws.yaml` etc.), which is itself part of the catalog.

## Naming passages

A passage's file is `<PassageId>.mws.yaml`. The general rules for IDs, chains, player letters and seed
keys are in the naming convention linked below. This is the pattern a *My Father's Work* scenario fills
them with:

```text
<Part>_<Path>_<Round>_<Name>
```

| Segment | Values |
|---|---|
| **Part** | `Gen1`, `Gen2` or `Gen3`; `Intro` for the scenario's introduction and prologue; `Ending`; `Shared` for a passage reached from more than one generation |
| **Path** | The generation's path, such as `Hospital`. A generation with a single thread uses that thread's name (`Fever`). A passage reached from more than one path of its generation uses `Shared` |
| **Round** | `R1` to `R3`, only for a passage reached in a single round. A generation's intro, played before its first hub, is `R1` |
| **Name** | What the passage is. A round's hub is `Hub`. The script's suffixes (`b`, `c`, `c2`) become real names |

A segment that doesn't apply is left out: a passage reached in several rounds has no round, and `Intro`
and `Ending` passages have neither path nor round. The ID never names the scenario.

| Script's name | Passage ID | Why |
|---|---|---|
| `Hospital2` | `Gen2_Hospital_R2_Hub` | The second round's hub on Generation 2's Hospital path |
| `TakeSides` | `Gen1_TakeSides_R1_Hub` | The first round's hub in Generation 1 |

- **A chain** is `<Chain>_<NN>_<Step>` after the segments above, and steps at the same depth share a
  number: `…_Duel_01_Rules`, `…_Duel_02_Denounce`, `…_Duel_03_Accept`, `…_Duel_03_Decline`.
- **A passage per player** ends in the player letter, `_A` to `_D`.
- **A seed key** is `<PassageId>_<What>`: `Demo_Well` picks its line with `Demo_Well_Flavor`.
- **A next-passage variable** follows its passage: `Ending_Start` reads `Ending_Start_next`.

This module isn't a scenario, so its own parts are `Showcase` and `Demo`. The passages every module
shares are the `Setup` and `Scoring` chains, `Intro_Preparations` and `Ending_Start`.

`scripts/draft-passage-names.cs` drafts the part, path and round of a scenario's passages from the way
play reaches them, and flags the ones to place by hand. The names are frozen once a module is released,
since saves hold them.

## Naming keys and variables

Restext keys and variable names follow the naming convention in Masterwork's
[`docs/naming-convention.md`](https://github.com/GameGhost/Masterwork/blob/main/docs/naming-convention.md).
Packing checks them: this module's project file, `my-fathers-work-template.mwproj`, sets the naming
checks to `error`, so a name that breaks the convention stops the pack. The word
choices the convention leaves open, such as `playerCount` or `townName`, are in this repo's
`renames/vocabulary.md`.

## Layout catalog

| Layout | Demo passage(s) | Reference |
|---|---|---|
| `narration` | `Showcase_NarrationShort`, `Showcase_NarrationLong` | Parchment scroll, title bar, round-tracker footer. The long variant is the scroll-behavior test |
| `introduction` | `Showcase_Introduction` | Same shape as `narration`, distinct border accent |
| `event` | `Showcase_Event` | Full-bleed dramatic passage, no card frame |
| `hub_early` / `hub_middle` / `hub_late` | `Showcase_HubEarly` (2 cards), `Showcase_HubMiddle` (3 cards), `Showcase_HubLate` (5 cards — scroll test) | Vertical stack of bordered `section` cards; border color is the only difference between the three (green/amber/red) |
| `player_setup` | The real `Setup_0N_*.mws.yaml` passages | Not separately demoed — already exercised by normal play. One shared, template-only layout for player-count/name/town-entry chrome (Intro_Preparations, the "get ready to play" bridge passage, uses `narration` instead — confirmed against the real reference screenshot, not a separate layout). Named `player_setup`, not `setup` — that name is reserved for the real popup below |
| `note` / `note_clear` (popup) | `Setup_0N_*` passages' own popups | Torn-paper note — the one popup layout that was already fully styled before this module existed |
| `setup` (popup) | Layout Showcase hub's own "Setup" pair | The real, widely-used-across-modules instructional icon popup — brought across from `cost-of-disease`, not template-specific, so this layout_id has to stay exactly `setup` (reference: Module-04). Modernized this round to the current border-image/fixed-footer/font-size-reset approach every other popup here uses |
| `end_of_round` / `end_of_generation` (popups) | Layout Showcase hub's own pairs | Parchment note with a clock-icon title, single Confirm — the two layouts share identical sizing (reference: Module-08/12) |
| `prompt` (popup) | Layout Showcase hub's own pair | Bracket-cornered card + a fixed-size numeric input (reference: Module-11) |
| `choice` (popup) | Layout Showcase hub's own trigger | Downgraded from a bespoke radio-select dialog to a generic bordered popup (reference: General-Standalone-Select-Dialog) — its real job is exercising the checkbox input style scoring needs |
| `countdown_instructions` / `countdown_action` (popups, nested) | `Showcase_Countdown` | Replaces the reference app's bespoke bidding/voting component — see below. Kept as its own demo passage since the nesting needs room a hub-inlined trigger doesn't have |
| `score_panel` | `Scoring_01_ScoreEntry`, `Scoring_02_TieBreaker1`, `Scoring_03_TieBreaker2` | Purple leather background, parchment score card, section-wrapped highlighted rows |
| `ranking` | `Scoring_04_Ranking` | Leather background, `panel_ranking.png` table with baked-in row dividers |
| `game_complete` (popup) | `Ending_Start`'s own popup | Pinned collage image + text + real close-button okay |

`voting`/`bidding` are intentionally absent — the engine renders those two names through a bespoke
`VotingPopupContent` component (see `RenderedPopupView.razor`), so no `layouts/` chrome or module
CSS for them has any effect. `countdown_instructions`/`countdown_action` above replace what they
were used for.

### Replacing voting/bidding: a genuinely nested popup, no engine change needed

The reference app's `ViewBiddingSystem` (Module-09/10A/10B) is ONE continuous-looking parchment
note the whole time — the instructions text never disappears or changes; only a small dark
countdown pill appears over the button once clicked. An earlier pass tried to fake this with two
separate popups chained via a self-navigating passage (matching the pattern
`Setup_03_PlayerNameA.mws.yaml` uses for a different reason) — it worked, but looked like two
distinct popups swapping, not one continuous note, because the two stages had different content
and the close/reopen was a real (if fast) unmount/remount.

`Showcase_Countdown.mws.yaml` now does this with a real **nested popup** instead: a
`type: popup` node sitting directly inside another popup's own `content:` list. This isn't
special-cased anywhere — it falls out of the engine already treating node lists uniformly:
- `PassageYamlParser.BuildNode` is a single recursive dispatcher; nothing stops a `content:` list
  from containing another `popup` node.
- `PassageRenderer.RenderPopup` renders a popup's `content:` through the same `RenderNodeList` entry
  point used for passage-level nodes, which dispatches back to `RenderPopup` for any nested one —
  its sandboxed clone naturally chains (the inner popup's sandbox is cloned from the outer's, which
  is cloned from the live store), so state composes correctly regardless of nesting depth.
- `GameSession.FindAction` resolves one level into any top-level popup's own `Actions` list — which
  already includes a nested popup as a direct member, since the inner popup registers itself into
  the `RenderContext` created for rendering the outer's own content, and the outer folds that into
  its own `Actions`. So a click on the inner popup's Okay button resolves correctly.
- `ClosePopupAsync` commits via a *full snapshot restore* of the accepted popup's own sandbox
  (`_store.RestoreSession(popup.Sandbox.SessionSnapshot())`) — which already reflects everything
  from every ancestor sandbox it was cloned from, so accepting the inner popup correctly carries
  forward anything the outer would have (nothing, in this demo — the outer is pure instructional
  content with no state effects of its own).

Concretely: `countdown_instructions` (the outer note) is click-triggered off the passage's own
link, holds the instructions text, and has **no `okay`/`cancel` of its own** — it's a pure
container, only ever carried away by the inner popup's own navigation. `countdown_action` (the
inner popup) sits at the end of the outer's `content:`; its own `label` ("Start Bidding") renders
as an ordinary trigger button *inline within the outer's content* — exactly where the reference's
green "START BIDDING" button sits. Clicking it opens the inner popup; its `mws-popup-okay` covers
the full viewport, invisibly (`position: fixed; inset: 0; background: none; color: transparent`),
staying `pointer-events: none` until a `steps(1)` keyframe animation on the same duration as the
visible countdown pill (`content: '3' → '2' → '1' → 'REVEAL'` on a `::before`, also `steps(1)` per
segment since text can't meaningfully cross-fade) flips it to `pointer-events: auto`. Nothing to
keep in sync with JavaScript or an engine timer — both animations share one fixed duration.

Verified via a scratch xUnit harness driving `GameSession` directly (find the outer popup on
`Showcase_Countdown`, find the inner nested inside its own `Actions`, accept it,
confirm it navigates) — passes. Visual confirmation against the real reference screenshots still
needs a real browser pass (`dotnet run --project src/Masterwork.App.Web`) — the CSS above is a
first cut, not yet screenshot-verified.

If you find a real gap in this mechanism while extending it further, that's worth raising as an
actual engine change — but nesting one level deep (which is all this needs) already works today.

## Demo Module (logic/expression showcase)

`Demo_Hub.mws.yaml` and the passages it leads to (`Demo_Well`, `Demo_Survey`, `Demo_SurveyResult`, `Demo_GuestBook_*`,
`Demo_Rumors`, `Demo_Ending`) are a separate, small, actually-playable scenario — not another entry
in the layout catalog above (they reuse the plain `narration` layout throughout, aside from the
popup layouts noted below). Reached from the Layout Showcase hub's own "Demo Module" section. Where
the layout catalog exercises *visual* chrome, this exercises MWS *logic and expression* capability:

- An evolving hub whose text is gated on a visit count (`demoWellVisitCount`).
- A random flavor line picked via `.shuffled(...)[0]`, and a `rand_between()` roll dispatched
  through `switch` (`Demo_Well`), plus a `checkpoint`.
- An `input` field collected inside a real `prompt`-layout popup (`Demo_Survey`), rather than
  inline on the passage — matching how every other input in this module is actually presented.
- A chain with one timeline entry: accepting the survey's popup is `snapshot: false`, so stepping back
  from `Demo_SurveyResult` returns to `Demo_Survey`, the chain's first screen. `Demo_Rumors` is a loop
  page: the links there and back make no entry either.
- Both popup shapes on `Demo_SurveyResult`: a generic no-layout popup, and the real 2-part vote
  pattern (an outer `countdown_instructions` popup — pure instructional container, no okay/cancel
  of its own — holding an inner `countdown_action` popup directly in its own content). This is the
  same nested-popup mechanism `Showcase_Countdown` demonstrates for bidding; see
  "Replacing voting/bidding" above — `voting`/`bidding` themselves are retired, no longer
  engine-special-cased, so this is the *only* correct way to build a reveal-countdown interaction
  now.
- A once-per-player event, the guest book (`Demo_GuestBook_01_SignIn`, `Demo_GuestBook_02_Signed`): the
  sign-in lists only the players who haven't signed, and the hub's link goes once everyone has. It's the
  example for that pattern in [AUTHORING.md](AUTHORING.md#once-per-player-events).
- A `.shuffled()` array iterated in full via `foreach` (`Demo_Rumors`).
- An intentionally-unresolved `{icon:...}` reference on `Demo_Hub` (shown as the engine's own
  fallback icon).
- A real terminal passage (`Demo_Ending`, reached only once `demoWellVisitCount >= 3`) mirroring
  `Ending_Start.mws.yaml`'s own real-ending pattern exactly: `narration` with title *and* subtitle, a
  `game_complete` popup naming the ending from a choice value (`demoEnding`), and an Okay resolving to the
  `app::gameover` sentinel target — this genuinely ends the playthrough (deletes the autosave,
  returns to the main menu), the same as any real scenario's true ending.

This set mirrors what the Masterwork app's own former built-in demo module exercised end-to-end,
before that app-level concept was retired in favor of real, playable module content — see
[`src/Masterwork.Tests/FixtureModuleTests.cs`](https://github.com/GameGhost/Masterwork/blob/main/src/Masterwork.Tests/FixtureModuleTests.cs)
in the Masterwork repo for the same coverage, ported to an inline test fixture. `scripts/sync-template.ps1` does **not** copy these passages into the
scenarios (only the ones tagged `template`) — they're template-only, same as the layout catalog itself.

## Font scaling / responsive design

Read the comment block at the top of `mwf-common-assets/assets/style.css` (moved out of this
module, see below) before adding rules. Short version: the
app's only font-scaling mechanism (`--mws-text-scale`, applied to `body`'s own font-size) does
**not** propagate to `rem`-sized descendants — only `em` does. This module's own rules use `em`
for anything sizing actual reading text, and `rem` only for chrome that should stay fixed
(borders, background-image-matched button dimensions). Screen size/aspect ratio reuses the app's
two existing breakpoints (`min-width: 48rem` / mobile) — no new ones were added.

## Keeping the scenarios in step

Every scenario holds a copy of the 11 setup and scoring passages (`Setup_01_PlayerCountSelect` to
`Setup_07_TownNameEntry`, and `Scoring_01_ScoreEntry` to `Scoring_04_Ranking`), tagged `template`
here and there, with their strings and variables. Edit and translate them only here, then sync:

```powershell
.\scripts\sync-template.ps1          # update every scenario
.\scripts\sync-template.ps1 -Check   # change nothing, fail if a copy differs
```

Commit the template's edit and the synced copies together. The scenarios make no local changes to
these passages: if one needs something different, the template gains a variable, or a link to a
passage the scenario owns. Two passages they link to are each scenario's own, so their IDs must
match in every module: `Intro_Preparations` (after setup) and `Ending_Start` (after the ranking).

Styles, fonts, shared icons and images, and the `layouts/` live in `mwf-common-assets/`, a real
`.mwassets` asset pack every module depends on through its manifest's `dependencies:`, so none of
that is copied.

Once you're happy with a module's version, bump and repack it:

```powershell
.\scripts\repack.ps1 -Module cost-of-disease -IncrementVersion minor
```

See `scripts/repack.ps1 -?` / `scripts/sync-template.ps1 -?` (or `Get-Help <script> -Full`) for
the full parameter reference.
