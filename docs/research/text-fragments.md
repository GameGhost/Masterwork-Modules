# Where is text built from fragments?

Research for [Where is text built from fragments?](https://github.com/GameGhost/Masterwork-Modules/issues/99),
a ticket of the map [Module logic review and simplification](https://github.com/GameGhost/Masterwork-Modules/issues/35).
Modules as of `main` at `8faa1e3`, analysed as they load: a `passages-override/` passage replaces the base
passage with the same ID, and `*.overrides.restext` entries replace main restext entries. Only live content
is counted: passages reached in a game of 2 to 4 players, as found by
[What dead and unreachable content do the modules hold?](https://github.com/GameGhost/Masterwork-Modules/issues/98),
without keys used only by dead arms. Passages dead only by an invariant (`GunsAnnouncement`, `Blame5`,
`NewMaster1E`–`3E`, `MWCreationHubE`) are left out and named where they matter.

## Answer in short

| | A Time of War | The Cost of Disease | Fear of the Unknown | Template |
|---|---|---|---|---|
| Text-node chains (adjacent text nodes, `switch`, `conditional`, literal text) | 55 in 40 passages | 45 in 36 | 61 in 46 | 2 in 2 |
| `let` or draw chains (a restext string put into another by `{…}`) | 23 in 20 passages | 33 in 32 | 37 in 32 | 2 in 2 |
| Keys removed per locale by one string per case | 48 | 34 | 60 | 2 |
| Per-player and per-count sets (same shape, other placeholders) | 13 sets; 32 keys removable | 18 sets; 48 | 12 sets; 36 | 0 |
| Text followed or preceded by an inline link | 56 in 33 passages | 71 in 32 | 90 in 44 | 2 in 1 |
| Strings with a text-valued session variable and no other fragment | 151 in 74 passages | 122 in 40 | 84 in 51 | 0 |
| Broken joins players can see | 3 | 3 | 2 | 2 |
| Chains in narrated passages | 2 | 0 | 0 | 0 |

- **The engine adds nothing at a join.** Adjacent text nodes render as inline elements with no space between
  them, and a `{…}` value is put in place as it is. A missing edge space shows ("developedunder"). A doubled
  space does not, because HTML collapses it. A space before a full stop shows ("Jail .").
- **Ten broken joins**, eight of them new. Both known ones (Sabotage1Now, AsylumInterviewBegin) are still
  broken. None is in a narrated passage. The list is [below](#broken-joins).
- **French matches English at every edge.** All 421 live keys with an edge space have the same edge space
  in French, because the `edge-whitespace` translation check enforces it. French breaks differently only
  inside strings: one missing space before a placeholder (CommemorativeOTHER, English) and one quote carried
  across a join (RefusalReveal, French).
- **French has every live key**, so each per-locale figure holds for `en-US` and `fr` alike.
- **Joining saves few keys.** One whole string per case removes 142 keys per locale across the scenarios.
  Many chains would need more strings than they have keys now, because their cases multiply.
  Per-player sets save about as much (116), mostly by one string with a name placeholder.
- **Narrated passages hold two chains**, both player-count text: WarningEvent's "another scientist" /
  "two other scientists" / "three other scientists", and TimeTravelIntro2's `{playerCountText}`.
- **A join check can run mechanically** over the passages and the restext together, as a module check. On
  these modules it found 42 join sites. 16 are the ten real breaks, 19 sit next to links whose padding hides
  the gap, and 7 are false: the scan can't see invariants that span variables.

## How the engine joins text

- `PassageRenderer` turns each `text` node into its own `RenderedText`, with its placeholders expanded. It
  adds no separator (code repo, `src/Masterwork.Engine/Rendering/PassageRenderer.cs`).
- `RenderedTextView` writes each one as `<div class="mws-text">`. `app.css` makes `.mws-text`
  `display: inline`, so neighbouring text nodes flow as one line. Razor writes no whitespace between them.
- A text node with an `align` is a block. A text node with a `style` is styled by module CSS; the scan counts
  it as a break.
- `RestextFile` keeps a value's leading and trailing spaces. `ExpandTemplate` puts a placeholder's value in
  place with no trimming. A string literal in an expression is expanded the same way, so a `let` holding a
  restext string with its own placeholders works.
- `white-space` is `normal` for text, so the browser collapses two spaces into one, even across elements.
  Doubled spaces are invisible. Missing spaces and a space before punctuation are visible.
- `**` emphasis is matched inside one text node only. No live text node has an unbalanced `**`, so no bold
  is split across a join.
- A plain `link` is an inline `<button>` with no padding in `app.css`. The common asset pack's `style.css`
  gives plain links and popup triggers `padding: 0 0.75em` and bracket images in the `narration`,
  `introduction` and `hub_*` layouts and in `reveal` popups. There, a missing space beside a link is hidden by
  the padding. Elsewhere it would show.

## How it was found

A throwaway C# tool compiled the code repo's `Masterwork.Engine`, `Masterwork.ModuleFormat` and
`Masterwork.Authoring` sources, loaded each module through `ModuleCheckContext`, and parsed every live passage
with `PassageYamlParser`. For each passage and each player count from 2 to 4 it:

1. Walked every path through `conditional` and `switch` arms, dropping arms that `playerCount` rules out.
   It carried `x == y` facts between sibling conditionals, so per-player arms (`witchName == playerNameA`,
   then `== playerNameB`) count as exclusive. A `goto` ends the path.
2. Split each path into inline runs at every `break`, aligned or styled text, image, input, popup, section
   and `include_passage`. Plain links stay inline.
3. Tracked the values of `let` and `assign` along the path, and of session variables across the module, so
   it knows which `{…}` placeholders hold restext strings.
4. Rendered every case of every run in `en-US` and in `fr`, marking each join, and read the characters on
   both sides of each mark.

A **chain** is a run where two pieces of text meet: two text nodes, or a placeholder whose value is a
restext string or literal text. Player names and numbers are values, not fragments. A **case** is one
sequence of keys a run can show. A **shape** is a case with its placeholders blanked; cases with one shape
can share one string. No path or alternative limit was reached.

Keys "only here" are keys no other live passage uses. A chain removes keys only if it has more such keys
than it needs strings. Module totals take each passage once, so keys shared by two chains in one passage
count once.

## Broken joins

Each is visible to players in both locales unless marked.

| Module | Passage | Join | Players see | When |
|---|---|---|---|---|
| A Time of War | [Sabotage1Now](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00213-Sabotage1Now.mws.yaml) (popup) | `Sabotage1Now_Directive` ends `**loses 3VP**{_rnd_sabotageDamage}.`; the drawn `Sabotage1Now_Directive_DiscardExperiment_Fragment` has no leading space | "loses 3VPand must discard"; fr "perd 3 PVet doit" | half the draws |
| A Time of War | [CommemorativeOTHER](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00168-CommemorativeOTHER.mws.yaml) | `CommemorativeOTHER_Narrative_01` ends `snear{_rnd_statueApproach}` with no space; both drawn `…_StatueApproach_1`/`_2` start "as I…" | "an ugly snearas I ventured" | English only; French has the space |
| A Time of War | [ATOW-End7](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00257-ATOW-End7.mws.yaml) | `ATOW_End7_Narrative_QuestionThree` and `…QuestionFour` have no `break` between them, only a `let` | "…in the 1890's?**4.** What was…"; fr "…années 1890 ?**4.** Quelle…" | always |
| The Cost of Disease | [Unicure](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00056-Unicure.mws.yaml) | `Unicure_Narrative_ScientificEstablishment_Fragment`, optional `…PensiveAboutLecture_Fragment`, `…ThrilledByDiscovery_Fragment`; only the middle one has edge spaces | "The scientific establishmentwas thrilled"; fr "L'autorité scientifiquefut aux anges" | when the University was built |
| The Cost of Disease | [Scoring](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00013-Scoring.mws.yaml) | `Scoring_Directive_04` and `_05`, each in its own conditional, no `break` between | "they **lose 5VP.**Check to make sure"; fr "il **perd 5 PV.**Vérifiez" | when Lycanthropic Strength and Immortality are both in play (not checked whether a game can have both) |
| The Cost of Disease | [RefusalReveal](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00183-RefusalReveal.mws.yaml) (popup) | `RefusalReveal_Narrative_Wolves*` + `RefusalReveal_Narrative_Hunters*`. English Hunters strings start `" ` (the Wolves speech's closing quote, then a space). French ones start `« ` with no space before | fr "**employés qualifiés**.« Ah, la Fraternité"; French also opens « twice and never closes it | French only, always |
| Fear of the Unknown | [AsylumInterviewBegin](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00361-AsylumInterviewBegin.mws.yaml) | as reported in [batch 19](https://github.com/GameGhost/Masterwork-Modules/issues/35#issuecomment-7667248199) | "developedunder"; fr "mis au pointsous" | when `businessmanCureAccepted` is "yes" |
| Fear of the Unknown | [PrivatetoJail](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00275-PrivatetoJail.mws.yaml) | `PrivatetoJail_Narrative_Opening_Fragment` ends "Jail " and `…Closing_Fragment` starts ". Hastily"; the optional `…CountReceivedMore_Fragment` between them | "the {town} Jail . Hastily built"; fr "la prison de {town} . Des bâtiments" | when `donationOutcome` isn't 2 |
| Template | [Demo_Well](https://github.com/GameGhost/Masterwork-Modules/blob/main/my-fathers-work-template/passages/Demo_Well.mws.yaml) | the drawn `{demoWellFlavor}` sentence and the encounter sentence are adjacent text nodes | "ice cold tonight.The bucket"; fr "glacée ce soir.Le seau" | always |
| Template | [VarEndingsPassage](https://github.com/GameGhost/Masterwork-Modules/blob/main/my-fathers-work-template/passages/02_Ending.mws.yaml) | `Ending_Winner` + `Ending_SharedGlory` | "has won the day.There were"; fr "l'a emporté.3 frères" | when `winnerCount > 1` |


### Hidden by link padding

These joins have no space next to a plain link. The bracket padding hides the gap in their layouts, so
players don't see it today.

- A Time of War: [MonarchReign3](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00069-MonarchReign3.mws.yaml),
  `Warning2` and `Warning3`: the link `MonarchReign3_Click_Church` ("Click here") is followed by
  `MonarchReign3_Directive_Church_Fragment` ("for an explanation…").
- The Cost of Disease: [Hospital1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00003-Hospital1.mws.yaml)
  and `Hospital2`: `Disease_PanaceaComplete_Lead` ("…completes the **Panacea**") is followed by the link
  `Click_HereForSpecialMessage_Ellipsis`.
  [Gen1-CreepyTrackRes](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00179-Gen1-CreepyTrackRes.mws.yaml):
  four choice links ("Accept the offer.") are followed by their result note ("(To gain $2.)").
- Template: `Showcase_Popup_Reveal` (the same choice pattern) and `Example_Entry` (the round links I-1 to
  III-3).

### What the scan raised that isn't a break

- **Invariants across variables** (3 sites). DevEventCure and Gen1Creepy-ConcealExpose name the Order
  when `wolvesAlignment` is evil and the Fraternity when `huntersAlignment` is evil. Exactly one is evil,
  so the two names never meet. A scan that doesn't know that sees "Order of St. HubertusFraternity".
- **A `switch` with no `default` whose cases always match** (1 site). Paradox3b puts a literal `.` after a
  `switch winningFaction` with two cases; with no match the period would follow a trailing space.
- **A deliberate suffix** (1 site). LiberalEvent3Resa joins "Estate Upgrade" and
  `LiberalEvent3Resa_Directive_FourOrMorePlayers_Fragment` ("s.") on purpose.
- **Spaces that depend on an input** (2 sites). ATOW-End7 adds a literal `' '` around
  `{newMeatName}` only when `newMeatName` is set. Without it, the empty name and the missing spaces cancel out.
- **Doubled spaces** (31 sites: 23, 3 and 5). All are invisible. Most are the Reign passages, where an empty
  `{crownMoveLeftText}` sits between "This will result in: " and " Gain".
- Without the `x == y` facts in step 1, per-player sibling conditionals raise many more: Fear of the Unknown
  went from 33 English findings to 3, mostly BattleEnd and WitchTensionResolution.

## Draws and alternatives that supply punctuation

The [batch 06](https://github.com/GameGhost/Masterwork-Modules/issues/35#issuecomment-7654714821) shape is
an alternative that carries the sentence's punctuation. Found:

- **Literal text nodes in the YAML**: 38 in live passages. They aren't in restext, so translators never see
  them.
  - A Time of War (23): 15 single spaces (`2PBlameGameEvent`, `ATOW-End5` ×2, `ATOW-End7` ×2, `AcceptDuel1`,
    `AfternoonTeab`, `CommemorativeOTHER`, `IntroMartial-Separatists`, `PeacetoRebuild`, `RoyalPriceisRight`,
    `Stickfun`, `TownHallOpposite`, `WarningIntro`, `WarningWarEnding`; two of them in the narrated
    `IntroMartial-Separatists` and `WarningIntro`) and 8 full stops (`Paradox1`, `Paradox2`, `Paradox3`,
    `Paradox3b`, `FigureontheTrackInb`, `NobodyFigures`, `ResolutionofEvent` ×2).
  - The Cost of Disease (4): full stops in `HospitalVisitCheck` and `2p-S5SpecialVoteALT2` ×2, and `', '`
    before a link in `SymposiumEvent3`.
  - Fear of the Unknown (11): full stops in `Foreign`, `Isolation2`, `Isolation3`, `LiberalEvent3Resa`; `'_._'`
    in `CheckW1` and `CheckW2`; 5 tab characters (`AsylumOpps`, `Payment1ThanksB`–`D`, `Payment2NoA`).
- **The full stop after optional or alternative fragments.** ResolutionofEvent and HospitalVisitCheck end
  a sentence of optional fragments with a literal `.`; the Paradox passages, FigureontheTrackInb and
  NobodyFigures end a reward `switch` with one; Foreign, Isolation2, Isolation3 and 2p-S5SpecialVoteALT2 end
  a sentence after a link with one.
- **An alternative that is only punctuation.** LiberalEvent3Resa: `playerCount >= 4` shows
  `…_FourOrMorePlayers_Fragment` ("s."), otherwise a literal `.`. The French fragment is ".", so both French
  cases read the same.
- **A draw that supplies the full stop.** letter1a draws `_rnd_letterPlace` from a literal `" "` or
  `letter1a_Heading_Romania_Fragment` ("Romania."), inside `letter1a_Heading_Closing_Fragment` (`_. {…}_`).
- **A variable that supplies its own space.** `crownMoveLeftText` and `crownMoveRightText` hold either ""
  or "Move the Crown token … " with a trailing space; 27 uses across the Reign passages.
- **Sabotage1Now** now has the batch 06 shape: the draw is "" or the clause, and the full stop is in the
  directive. Only the missing leading space is left.
- **A quote carried across a join**: RefusalReveal (above).

## Per-player and per-count sets

Keys used by one passage whose English values are equal once their placeholders are blanked. They can become
one string, with the per-player or per-count part in a `let` or variable. "Live" counts include fifth-player
keys the dead-content walk could not prove dead (arms compared with `warriorNameE` and similar); those go with
the 5-player deletions, so such a set saves one key less here.

| | A Time of War | The Cost of Disease | Fear of the Unknown |
|---|---|---|---|
| Sets | 13 | 18 | 12 |
| Live keys | 45 | 70 | 48 |
| Keys removed per locale | 32 | 48 | 36 |
| Sets of fragments (the rest are whole strings) | 0 | 2 | 5 |

- Most sets are whole sentences per player: `MonuRes_Directive_Gain3VP_A`–`E` ("{} gains 3VP."),
  `Character_DrNameA_Jr`–`E` ("Dr. {} Jr.", used by five passages).
- Two sets in BuildingsEnd (`…_SpotA_Thwarted`–`C`, `…_SpotA_Successful`–`C`) differ in French, so they stay.
- These overlap the chains for UniEvent2-UltimateDisease, CheckWitches1 and 2, BattleEnd and
  SymposiumEvent3. Don't add the two totals.

The full list is in the appendix.

## The items on the map

- **[The fragment note](https://github.com/GameGhost/Masterwork-Modules/issues/35#issuecomment-7654416697)'s
  example, GunsAnnouncement**: five fragments, but the passage is dead by the turn invariant (B1), so it goes
  with the dead content. Nothing to join.
- **[Batch 06](https://github.com/GameGhost/Masterwork-Modules/issues/35#issuecomment-7654714821),
  Sabotage1Now**: still broken in both locales. One string per case gives two strings for the two keys
  there now: no saving, but no draw into a placeholder either. The narrative half of the passage draws a whole
  sentence into `Sabotage1Now_Narrative_01`; one string per case there removes 1 key.
- **[Batch 12](https://github.com/GameGhost/Masterwork-Modules/issues/35#issuecomment-7661800100),
  UniEvent2-UltimateDisease**: confirmed. Five keys are live (opening, closing and the 2-, 3- and 4-player
  owners); `_FivePlayers_Fragment` and `_OtherPlayerCount_Fragment` are dead. One string with one `let`
  removes 4 live keys, 6 with the dead ones, as the comment says.
- **[Batch 16](https://github.com/GameGhost/Masterwork-Modules/issues/35#issuecomment-7665470142),
  CheckWitches1 and 2**: confirmed. Six keys per passage share one shape; one string each removes 10 keys.
  Folding in the two shared fragments (`Narrative_PhysicalCharmsFinancialPersuasion_Fragment`,
  `Narrative_LateOneEvening_Fragment`) gives one whole sentence per passage and removes 12.
- **[Batch 19](https://github.com/GameGhost/Masterwork-Modules/issues/35#issuecomment-7667248199),
  AsylumInterviewBegin**: confirmed in both locales. One string per case: 2 strings for 3 keys.

## Narrated passages

28 passages have an `audio_track` with `audio://vo/…`: 11, 9 and 8. Two hold a chain:

- [WarningEvent](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00053-WarningEvent.mws.yaml):
  `switch playerCount` puts `WarningEvent_Narrative_AnotherScientist_Fragment`, `…TwoOtherScientists_Fragment`
  or `…ThreeOtherScientists_Fragment` between `WarningEvent_Narrative_04` and `_05`. One string per player
  count gives 3 strings for 5 keys, with the wording unchanged. `…FourOtherScientists_Fragment` goes with the
  5-player content.
- [TimeTravelIntro2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00031-TimeTravelIntro2.mws.yaml):
  `TimeTravelIntro2_Narrative_02` holds `{playerCountText}`, a number word ("two" to "four") from a session
  variable.

The other narrated passages use conditionals only for logic. No broken join is in a narrated passage.

## Text variables and links

Two kinds of chain can't become one string per case without other work:

- **Text-valued session variables** in a sentence, such as `{winningFaction}`, `{losingFactionCrest}`,
  `{symposiumField}`, `{spotABuilding}`, `{wardenName}` and `{newspaperName}`. They hold restext text
  chosen earlier. 151, 122 and 84 strings use one and no other fragment. They belong to
  [Which session variables hold text?](https://github.com/GameGhost/Masterwork-Modules/issues/101).
  One more: A Time of War's `Reign7c` reassigns `playerNameA`–`E` to `PlayerName_WithRegalTitle_A`–`E`
  ("{regalTitle} {playerNameA}"), so a player-name variable holds restext text from then on.
- **Inline links** in a sentence, such as "Whenever a player reaches 10VP, [click here]" or "…, [Click to
  continue]". A link label is its own field, so the sentence can't be one string unless the format allows a
  link inside text.
- Ending popups all build "You have unlocked {endingTitle}" from `Common_YouHaveUnlockedEnding` and the
  ending's title in a `let` (24 uses). One string per ending would add a key per ending.

## Could a fragment-join check run mechanically?

Yes, over the passages and the restext together. Facts:

- **It needs both.** The passages say which strings meet and under which conditions. The restext says, per
  locale, which characters meet. Neither alone finds a join.
- **The restext alone** can only check edges. The `edge-whitespace` translation check already makes French
  edges match English: 0 differences across 421 live keys with an edge space. Comparing the character before
  each placeholder in English and French flags 5 keys: 1 real (CommemorativeOTHER) and 4 from French date
  order (CheckW1 and CheckW2 put the day first).
- **The passages and restext together**: the scan above. It fits `IModuleCheck` the way the existing checks
  do, since `ModuleCheckContext` holds the passages as loaded and every locale's restext. It takes about
  3 seconds per module, mostly start-up. It reports per passage, so `suppress:` works.
- **What it found**: 42 join sites. 16 are the ten real breaks. 19 are next to links. 7 are false.
- **What it would flag that isn't a problem:**
  - joins that need an invariant across variables (exactly one faction evil; a `switch` whose cases always
    match);
  - deliberate joins inside a word ("Upgrade" + "s.");
  - spaces added by a condition on an input being filled (`if: 'newMeatName'`);
  - joins next to a plain link, which are hidden or not depending on the layout's CSS. The check would need
    to know which layouts pad links, or treat a link as a break;
  - doubled spaces, unless it ignores them as the browser does;
  - per-player sibling conditionals, unless it tracks `x == y` the way step 1 does.
- **What it would miss:** joins across `include_passage` (counted as a break; every live include is
  followed by a `break` today), and anything a module's CSS changes, such as a `style` that makes text inline.
- **The player count** must be known to drop 5-player arms, as for the reachability check. It is a project
  file option there too.

## Sources

- Modules at `main` (`8faa1e3`): `a-time-of-war`, `cost-of-disease`, `fear-of-the-unknown`,
  `my-fathers-work-template`, `mwf-common-assets/assets/style.css`.
- GameGhost/Masterwork at `release/1.1` (`100e1c9`): `src/Masterwork.Engine/Rendering/PassageRenderer.cs`,
  `src/Masterwork.Engine/Expressions/ExpressionEvaluator.cs` (`ExpandTemplate`, string literals),
  `src/Masterwork.ModuleFormat/RestextFile.cs`, `src/Masterwork.ModuleFormat/RestextResolver.cs`,
  `src/Masterwork.App.Shared/Rendering/RenderedTextView.razor`, `NodeListView.razor`,
  `RenderedLinkView.razor`, `src/Masterwork.App.Shared/wwwroot/app.css` (`.mws-text`, `.mws-link`),
  `src/Masterwork.App.Shared/Services/FormattedTextExpander.cs` (emphasis per node),
  `docs/translation-checks.md` (`edge-whitespace`), `src/Masterwork.Authoring/Checks/`.
- [What dead and unreachable content do the modules hold?](https://github.com/GameGhost/Masterwork-Modules/issues/98)
  for the live passages and keys.

## Appendix: chains per passage

Text-node chains and `let` or draw chains, live only. "Keys" counts live keys; "Only here" those no other
passage uses; "Cases" the key sequences players can see; "Shapes" the cases left once placeholders are
blanked. "One string per case" says whether that needs no more keys than the passage's own; where shapes are
fewer than cases, one string with a `let` per shape is the alternative. "Keys removed" is the better of the
two, per locale, for that chain alone. A passage with several rows lists one row per separate run.

### A Time of War

| Passage | Narrated | Built by | Keys | Only here | Cases | Shapes | One string per case | Keys removed per locale |
|---|---|---|---|---|---|---|---|---|
| [00_Preparations](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00_Preparations.mws.yaml) |  | let | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [AcceptDuel1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00180-AcceptDuel1.mws.yaml) (popup content) |  | text nodes, text variable | 3 | 3 | 2 | 2 | yes | 1 |
| [AcceptDuel1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00180-AcceptDuel1.mws.yaml) (popup content) |  | link, literal text, text nodes | 2 | 1 | 1 | 1 | yes | 0 |
| [AfternoonTea](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00134-AfternoonTea.mws.yaml) |  | let | 3 | 1 | 2 | 2 | adds 1 | 0 |
| [ATOW-End1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00251-ATOW-End1.mws.yaml) |  | draw | 4 | 4 | 3 | 3 | yes | 1 |
| [ATOW-End1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00251-ATOW-End1.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [ATOW-End2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00252-ATOW-End2.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [ATOW-End3](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00253-ATOW-End3.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [ATOW-End4](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00254-ATOW-End4.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [ATOW-End5](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00255-ATOW-End5.mws.yaml) |  | literal text, text nodes | 5 | 5 | 4 | 4 | yes | 1 |
| [ATOW-End5](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00255-ATOW-End5.mws.yaml) |  | literal text, text nodes | 10 | 10 | 6 | 6 | yes | 4 |
| [ATOW-End5](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00255-ATOW-End5.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [ATOW-End6](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00256-ATOW-End6.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [ATOW-End7](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00257-ATOW-End7.mws.yaml) |  | literal text, text nodes | 3 | 3 | 1 | 1 | yes | 2 |
| [ATOW-End7](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00257-ATOW-End7.mws.yaml) |  | draw, text nodes, text variable | 11 | 2 | 9 | 9 | adds 7 | 0 |
| [ATOW-End7](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00257-ATOW-End7.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [ATOW-End8](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00258-ATOW-End8.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [ATOW-End8](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/00258-ATOW-End8.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [BarracksSimple1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00157-BarracksSimple1.mws.yaml) (popup content) |  | text nodes | 6 | 2 | 5 | 5 | adds 3 | 0 |
| [BarracksSimple1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00157-BarracksSimple1.mws.yaml) (popup content) |  | text nodes | 6 | 2 | 5 | 5 | adds 3 | 0 |
| [BarracksSimple2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00158-BarracksSimple2.mws.yaml) (popup content) |  | text nodes | 6 | 2 | 5 | 5 | adds 3 | 0 |
| [BarracksSimple2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00158-BarracksSimple2.mws.yaml) (popup content) |  | text nodes | 6 | 2 | 5 | 5 | adds 3 | 0 |
| [BarracksSimple3](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00159-BarracksSimple3.mws.yaml) (popup content) |  | text nodes | 6 | 2 | 5 | 5 | adds 3 | 0 |
| [BarracksSimple3](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00159-BarracksSimple3.mws.yaml) (popup content) |  | text nodes | 6 | 2 | 5 | 5 | adds 3 | 0 |
| [BenevolenceBonus](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00138-BenevolenceBonus.mws.yaml) |  | text nodes | 4 | 4 | 2 | 2 | yes | 2 |
| [CommemorativeOTHER](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00168-CommemorativeOTHER.mws.yaml) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [DuelResolution1b](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00184-DuelResolution1b.mws.yaml) |  | text nodes, text variable | 6 | 6 | 5 | 5 | yes | 1 |
| [DuelResolution1b](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00184-DuelResolution1b.mws.yaml) |  | text nodes, text variable | 7 | 7 | 5 | 5 | yes | 2 |
| [FigureontheTrackInb](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00199-FigureontheTrackInb.mws.yaml) (popup content) |  | literal text, text nodes, text variable | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [HowtoWar](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00071-HowtoWar.mws.yaml) |  | text nodes | 6 | 6 | 3 | 3 | yes | 3 |
| [HowtoWar](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00071-HowtoWar.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [Martial1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00023-Martial1.mws.yaml) (popup content) |  | text nodes | 2 | 0 | 1 | 1 | adds 1 | 0 |
| [Martial1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00023-Martial1.mws.yaml) (section) |  | text nodes, text variable | 4 | 4 | 2 | 2 | yes | 2 |
| [Martial2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00024-Martial2.mws.yaml) (section) |  | text nodes, text variable | 4 | 0 | 2 | 2 | adds 2 | 0 |
| [Martial3](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00036-Martial3.mws.yaml) (section) |  | text nodes, text variable | 4 | 0 | 2 | 2 | adds 2 | 0 |
| [MonarchReign2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00068-MonarchReign2.mws.yaml) (section) |  | text nodes | 4 | 0 | 2 | 2 | adds 2 | 0 |
| [MonarchReign3](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00069-MonarchReign3.mws.yaml) (section) |  | text nodes | 4 | 0 | 2 | 2 | adds 2 | 0 |
| [NobodyFigures](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00201-NobodyFigures.mws.yaml) (popup content) |  | literal text, text nodes, text variable | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [PackingHeat1a](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00128-PackingHeat1a.mws.yaml) (popup content) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [Paradox1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00029-Paradox1.mws.yaml) (section) |  | literal text, text nodes, text variable | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [Paradox2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00073-Paradox2.mws.yaml) (section) |  | text nodes | 4 | 1 | 2 | 2 | adds 1 | 0 |
| [Paradox2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00073-Paradox2.mws.yaml) (section) |  | literal text, text nodes, text variable | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [Paradox3](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00075-Paradox3.mws.yaml) (section) |  | text nodes | 4 | 0 | 2 | 2 | adds 2 | 0 |
| [Paradox3](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00075-Paradox3.mws.yaml) (section) |  | literal text, text nodes, text variable | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [Paradox3b](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00298-Paradox3b.mws.yaml) (section) |  | text nodes | 4 | 0 | 2 | 2 | adds 2 | 0 |
| [Paradox3b](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00298-Paradox3b.mws.yaml) (section) |  | literal text, text nodes, text variable | 3 | 0 | 3 | 3 | adds 3 | 0 |
| [ParadoxEvent](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00074-ParadoxEvent.mws.yaml) (popup content) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [Peace1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00044-Peace1.mws.yaml) (popup content) |  | text nodes | 2 | 0 | 1 | 1 | adds 1 | 0 |
| [Peace1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00044-Peace1.mws.yaml) (popup content) |  | text nodes | 2 | 1 | 1 | 1 | yes | 0 |
| [Peace2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00045-Peace2.mws.yaml) (popup content) |  | text nodes | 4 | 0 | 4 | 4 | adds 4 | 0 |
| [Peace3](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00046-Peace3.mws.yaml) (popup content) |  | text nodes | 4 | 0 | 5 | 5 | adds 5 | 0 |
| [PeaceStick](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00248-PeaceStick.mws.yaml) (popup content) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [PeacetoRebuild](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00242-PeacetoRebuild.mws.yaml) |  | literal text, text nodes | 4 | 4 | 3 | 3 | yes | 1 |
| [PeaceWar](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00239-PeaceWar.mws.yaml) (popup content) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [Player1BeenSabotaged](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00177-Player1BeenSabotaged.mws.yaml) (popup content) |  | link, text nodes | 3 | 3 | 1 | 1 | yes | 2 |
| [Player1BeenSabotaged](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00177-Player1BeenSabotaged.mws.yaml) (popup content) |  | link, text nodes | 3 | 2 | 1 | 1 | yes | 1 |
| [Reign1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00299-Reign1.mws.yaml) |  | draw | 4 | 4 | 3 | 3 | yes | 1 |
| [Reign1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00299-Reign1.mws.yaml) |  | draw | 4 | 4 | 3 | 3 | yes | 1 |
| [Reign1b](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00300-Reign1b.mws.yaml) |  | draw | 4 | 4 | 3 | 3 | yes | 1 |
| [Reign2b](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00311-Reign2b.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [Reign3b](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00307-Reign3b.mws.yaml) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [Reign4b](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00308-Reign4b.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [Reign6b](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00309-Reign6b.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [Reign8b](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00310-Reign8b.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [ResistSides](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00039-ResistSides.mws.yaml) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [ResolutionofEvent](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00021-ResolutionofEvent.mws.yaml) (popup content) |  | literal text, text nodes, text variable | 3 | 3 | 4 | 4 | adds 1 | 0 |
| [ResolutionofEvent](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00021-ResolutionofEvent.mws.yaml) (popup content) |  | literal text, text nodes, text variable | 3 | 3 | 4 | 4 | adds 1 | 0 |
| [RoyalDecreeExplain](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00156-RoyalDecreeExplain.mws.yaml) |  | draw | 10 | 1 | 20 | 20 | adds 19 | 0 |
| [RumorD](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00006-RumorD.mws.yaml) |  | draw | 5 | 5 | 4 | 4 | yes | 1 |
| [RumorD1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00008-RumorD1.mws.yaml) (popup content) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [RumorD4](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00012-RumorD4.mws.yaml) (popup content) |  | draw | 5 | 5 | 4 | 4 | yes | 1 |
| [Sabotage1Now](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00213-Sabotage1Now.mws.yaml) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [Sabotage1Now](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00213-Sabotage1Now.mws.yaml) (popup content) |  | draw, text variable | 2 | 2 | 2 | 2 | yes | 0 |
| [Setup_02_PlayerNameIntro](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/_Setup_02_PlayerNameIntro.mws.yaml) (popup content) |  | let | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [TowardsWar](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00014-TowardsWar.mws.yaml) |  | text nodes, text variable | 3 | 3 | 3 | 3 | yes | 0 |
| [UniGen3](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00226-UniGen3.mws.yaml) |  | text nodes | 3 | 3 | 1 | 1 | yes | 2 |
| [WarningEvent](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00053-WarningEvent.mws.yaml) | yes | text nodes | 5 | 5 | 3 | 3 | yes | 2 |
| [WarningWarEnding](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00203-WarningWarEnding.mws.yaml) |  | text nodes, text variable | 3 | 3 | 2 | 2 | yes | 1 |

### The Cost of Disease

| Passage | Narrated | Built by | Keys | Only here | Cases | Shapes | One string per case | Keys removed per locale |
|---|---|---|---|---|---|---|---|---|
| [00_Preparations](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/00_Preparations.mws.yaml) |  | let | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [2p-S5SpecialVoteALT2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00347-2p-S5SpecialVoteALT2.mws.yaml) |  | link, literal text | 1 | 1 | 1 | 1 | yes | 0 |
| [2p-S5SpecialVoteALT2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00347-2p-S5SpecialVoteALT2.mws.yaml) |  | link, literal text | 1 | 1 | 1 | 1 | yes | 0 |
| [3ExperimentsRes](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00249-3ExperimentsRes.mws.yaml) |  | text nodes, text variable | 5 | 5 | 4 | 4 | yes | 1 |
| [AngryMobStorybook](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00215-AngryMobStorybook.mws.yaml) (popup content) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [Barventures](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00027-Barventures.mws.yaml) |  | draw | 4 | 4 | 3 | 3 | yes | 1 |
| [BuildplayA](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00112-BuildplayA.mws.yaml) |  | draw | 3 | 1 | 2 | 2 | adds 1 | 0 |
| [BuildplayB](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00115-BuildplayB.mws.yaml) |  | draw | 3 | 1 | 2 | 2 | adds 1 | 0 |
| [BuildplayC](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00116-BuildplayC.mws.yaml) |  | draw | 3 | 1 | 2 | 2 | adds 1 | 0 |
| [BuildplayD](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00117-BuildplayD.mws.yaml) |  | draw | 3 | 1 | 2 | 2 | adds 1 | 0 |
| [CharityNegCons](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00175-CharityNegCons.mws.yaml) (popup content) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [DetEffectRandom](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00166-DetEffectRandom.mws.yaml) |  | draw | 4 | 4 | 3 | 3 | yes | 1 |
| [Devastation1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00004-Devastation1.mws.yaml) (popup content) |  | text nodes | 8 | 5 | 4 | 4 | yes | 1 |
| [Devastation2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00033-Devastation2.mws.yaml) (section) |  | link, text nodes | 3 | 0 | 1 | 1 | adds 1 | 0 |
| [Devastation3](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00032-Devastation3.mws.yaml) (section) |  | link, text nodes | 3 | 0 | 1 | 1 | adds 1 | 0 |
| [DevEventCure](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00101-DevEventCure.mws.yaml) |  | text nodes | 4 | 2 | 4 | 4 | adds 2 | 0 |
| [END-HunterGood1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/00019-END-HunterGood1.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [END-HuntersEvil1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/00017-END-HuntersEvil1.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [END-HuntersEvil2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/00332-END-HuntersEvil2.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [END-NoUniGood](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/00020-END-NoUniGood.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [END-NoUniGood](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/00020-END-NoUniGood.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [END-NoUniGood](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/00020-END-NoUniGood.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [END-UniGood](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/00318-END-UniGood.mws.yaml) |  | text nodes | 5 | 5 | 8 | 8 | adds 3 | 0 |
| [END-UniGood](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/00318-END-UniGood.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [END-WolvesEvil1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/00016-END-WolvesEvil1.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [END-WolvesEvil2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/00333-END-WolvesEvil2.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [END-WolvesGood1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/00018-END-WolvesGood1.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [EquitableValues](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00212-EquitableValues.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [EradicateDisease](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00160-EradicateDisease.mws.yaml) |  | text nodes | 5 | 5 | 3 | 3 | yes | 2 |
| [Fever3](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00030-Fever3.mws.yaml) (popup content) |  | text nodes | 4 | 3 | 2 | 2 | yes | 1 |
| [Gen1Creepy-ConcealExpose](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00294-Gen1Creepy-ConcealExpose.mws.yaml) (popup content) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [Gen1Creepy-ConcealExpose](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00294-Gen1Creepy-ConcealExpose.mws.yaml) (popup content) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [Gen1Creepy-ConcealExpose](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00294-Gen1Creepy-ConcealExpose.mws.yaml) (popup content) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [Gen1Creepy-ConcealExpose](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00294-Gen1Creepy-ConcealExpose.mws.yaml) (popup content) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [Gen1Creepy-ConcealExpose](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00294-Gen1Creepy-ConcealExpose.mws.yaml) (popup content) |  | text nodes | 4 | 2 | 4 | 4 | adds 2 | 0 |
| [GloomyGothic1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00171-GloomyGothic1.mws.yaml) (popup content) |  | text nodes | 2 | 1 | 1 | 1 | yes | 0 |
| [GloomyGothic1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00171-GloomyGothic1.mws.yaml) (popup content) |  | text nodes | 2 | 1 | 1 | 1 | yes | 0 |
| [Hospital1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00003-Hospital1.mws.yaml) (popup content) |  | text nodes | 3 | 1 | 2 | 2 | adds 1 | 0 |
| [Hospital1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00003-Hospital1.mws.yaml) (popup content) |  | text nodes | 2 | 1 | 1 | 1 | yes | 0 |
| [HospitalVisitCheck](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00130-HospitalVisitCheck.mws.yaml) |  | literal text, text nodes | 2 | 2 | 2 | 2 | yes | 0 |
| [HubertusHunters1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00106-HubertusHunters1.mws.yaml) (popup content) |  | draw | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [HubertusHunters1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00106-HubertusHunters1.mws.yaml) (popup content) |  | text nodes | 3 | 1 | 2 | 2 | adds 1 | 0 |
| [HubertusHunters2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00108-HubertusHunters2.mws.yaml) (popup content) |  | text nodes | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [HubertusHunters2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00108-HubertusHunters2.mws.yaml) (popup content) |  | draw | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [HubertusHunters3](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00109-HubertusHunters3.mws.yaml) (popup content) |  | draw | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [HubertusHunters3](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00109-HubertusHunters3.mws.yaml) (popup content) |  | text nodes | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [HubertusWolves1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00046-HubertusWolves1.mws.yaml) (popup content) |  | draw | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [HubertusWolves1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00046-HubertusWolves1.mws.yaml) (popup content) |  | text nodes | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [HubertusWolves2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00103-HubertusWolves2.mws.yaml) (popup content) |  | text nodes | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [HubertusWolves2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00103-HubertusWolves2.mws.yaml) (popup content) |  | draw | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [HubertusWolves3](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00105-HubertusWolves3.mws.yaml) (popup content) |  | draw | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [HubertusWolves3](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00105-HubertusWolves3.mws.yaml) (popup content) |  | text nodes | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [HunterConf3](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00350-HunterConf3.mws.yaml) |  | link, text nodes | 3 | 2 | 1 | 1 | yes | 1 |
| [HuntFail1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00278-HuntFail1.mws.yaml) |  | draw, text variable | 4 | 4 | 3 | 3 | yes | 1 |
| [HuntSuccess1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00277-HuntSuccess1.mws.yaml) |  | draw, text variable | 4 | 4 | 3 | 3 | yes | 1 |
| [HuntSuccess1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00277-HuntSuccess1.mws.yaml) (popup content) |  | draw | 4 | 4 | 3 | 3 | yes | 1 |
| [InfinityClick2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00095-InfinityClick2.mws.yaml) |  | draw | 7 | 7 | 8 | 8 | adds 1 | 0 |
| [MostInvestigated](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00119-MostInvestigated.mws.yaml) |  | let | 3 | 1 | 2 | 2 | adds 1 | 0 |
| [MWCompleteHubA](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00138-MWCompleteHubA.mws.yaml) |  | draw | 7 | 1 | 6 | 6 | adds 5 | 0 |
| [MWCompleteHubB](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00148-MWCompleteHubB.mws.yaml) |  | draw | 7 | 1 | 6 | 6 | adds 5 | 0 |
| [MWCompleteHubC](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00155-MWCompleteHubC.mws.yaml) |  | draw | 7 | 1 | 6 | 6 | adds 5 | 0 |
| [MWCompleteHubD](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00162-MWCompleteHubD.mws.yaml) |  | draw | 7 | 1 | 6 | 6 | adds 5 | 0 |
| [NoUni1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00011-NoUni1.mws.yaml) (popup content) |  | text nodes | 6 | 4 | 3 | 3 | yes | 1 |
| [Prosperity1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00352-Prosperity1.mws.yaml) (popup content) |  | text nodes | 2 | 1 | 1 | 1 | yes | 0 |
| [Prosperity1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00352-Prosperity1.mws.yaml) (popup content) |  | text nodes | 3 | 2 | 2 | 2 | yes | 0 |
| [RefusalReveal](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00183-RefusalReveal.mws.yaml) (popup content) |  | text nodes | 5 | 5 | 4 | 4 | yes | 1 |
| [S5HospA1No](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00100-S5HospA1No.mws.yaml) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [Scoring](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00013-Scoring.mws.yaml) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [Setup_02_PlayerNameIntro](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/_Setup_02_PlayerNameIntro.mws.yaml) (popup content) |  | let | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [SymposiumEvent2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00255-SymposiumEvent2.mws.yaml) |  | text nodes | 5 | 5 | 3 | 3 | yes | 2 |
| [SymposiumEvent3](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00061-SymposiumEvent3.mws.yaml) |  | link, literal text, text nodes | 4 | 4 | 2 | 1 | yes; one string with a let: 1 | 3 |
| [SymposiumFail](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00022-SymposiumFail.mws.yaml) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [SymposiumMiddle](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00231-SymposiumMiddle.mws.yaml) |  | text nodes | 4 | 4 | 3 | 3 | yes | 1 |
| [SymposiumSuccess](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00023-SymposiumSuccess.mws.yaml) |  | draw | 5 | 5 | 4 | 4 | yes | 1 |
| [Unicure](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00056-Unicure.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [UniEvent2-UltimateDisease](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00204-UniEvent2-UltimateDisease.mws.yaml) |  | text nodes | 5 | 5 | 3 | 1 | yes; one string with a let: 1 | 4 |
| [UniMayor](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00199-UniMayor.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [University1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00257-University1.mws.yaml) (popup content) |  | text nodes | 3 | 1 | 2 | 2 | adds 1 | 0 |

### Fear of the Unknown

| Passage | Narrated | Built by | Keys | Only here | Cases | Shapes | One string per case | Keys removed per locale |
|---|---|---|---|---|---|---|---|---|
| [00_Preparations](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/00_Preparations.mws.yaml) |  | let | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [AsylumInterviewBegin](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00361-AsylumInterviewBegin.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [AsylumMeet](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00152-AsylumMeet.mws.yaml) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [AsylumTestResults](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00378-AsylumTestResults.mws.yaml) |  | draw | 10 | 10 | 20 | 20 | adds 10 | 0 |
| [AsylumTreatmentB](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00180-AsylumTreatmentB.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [AsylumTreatmentB](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00180-AsylumTreatmentB.mws.yaml) |  | draw | 9 | 9 | 16 | 16 | adds 7 | 0 |
| [AsylumTreatmentB](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00180-AsylumTreatmentB.mws.yaml) |  | draw | 5 | 2 | 4 | 4 | adds 2 | 0 |
| [BankLibExplain](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00280-BankLibExplain.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [BattleEnd](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00227-BattleEnd.mws.yaml) |  | text nodes | 6 | 6 | 5 | 1 | yes; one string with a let: 1 | 5 |
| [BattleEnd](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00227-BattleEnd.mws.yaml) |  | text nodes, placeholder | 1 | 1 | 1 | 1 | yes | 0 |
| [BattleEnd](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00227-BattleEnd.mws.yaml) (popup content) |  | text nodes, placeholder | 1 | 1 | 1 | 1 | yes | 0 |
| [BattleStart](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00224-BattleStart.mws.yaml) |  | draw | 11 | 11 | 10 | 10 | yes | 1 |
| [BattleStart](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00224-BattleStart.mws.yaml) |  | draw | 14 | 14 | 13 | 13 | yes | 1 |
| [BattleStart](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00224-BattleStart.mws.yaml) |  | draw | 7 | 7 | 6 | 6 | yes | 1 |
| [BattleStart](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00224-BattleStart.mws.yaml) |  | draw | 10 | 10 | 18 | 18 | adds 8 | 0 |
| [BusBargain](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00156-BusBargain.mws.yaml) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [BusinessMeet](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00146-BusinessMeet.mws.yaml) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [BusMeetA](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00149-BusMeetA.mws.yaml) (popup content) |  | draw | 3 | 1 | 2 | 2 | adds 1 | 0 |
| [BusMeetB](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00148-BusMeetB.mws.yaml) (popup content) |  | draw | 3 | 1 | 2 | 2 | adds 1 | 0 |
| [BusMeetC](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00147-BusMeetC.mws.yaml) (popup content) |  | draw | 3 | 1 | 2 | 2 | adds 1 | 0 |
| [BusMeetD](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00150-BusMeetD.mws.yaml) (popup content) |  | draw | 3 | 1 | 2 | 2 | adds 1 | 0 |
| [BusNo](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00155-BusNo.mws.yaml) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [BusThanks](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00154-BusThanks.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [CheckW1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00079-CheckW1.mws.yaml) |  | draw, literal text, text nodes, text variable | 15 | 3 | 24 | 12 | adds 21; one string with a let: 12 | 0 |
| [CheckW2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00080-CheckW2.mws.yaml) |  | draw, text variable | 3 | 3 | 2 | 2 | yes | 1 |
| [CheckW2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00080-CheckW2.mws.yaml) |  | draw, literal text, text nodes, text variable | 15 | 3 | 24 | 12 | adds 21; one string with a let: 12 | 0 |
| [CheckWitches1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00073-CheckWitches1.mws.yaml) (popup content) |  | text nodes, text variable | 8 | 6 | 6 | 1 | yes; one string with a let: 1 | 5 |
| [CheckWitches2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00078-CheckWitches2.mws.yaml) (popup content) |  | text nodes, text variable | 8 | 6 | 6 | 1 | yes; one string with a let: 1 | 5 |
| [CommemorativeIntro](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00123-CommemorativeIntro.mws.yaml) (popup content) |  | text nodes | 2 | 1 | 1 | 1 | yes | 0 |
| [ConsequencesTense](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00084-ConsequencesTense.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [Creature](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00012-Creature.mws.yaml) (popup content) |  | text nodes | 4 | 3 | 2 | 2 | yes | 1 |
| [date1a](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00207-date1a.mws.yaml) |  | draw | 13 | 1 | 12 | 12 | adds 11 | 0 |
| [Expedition1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00049-Expedition1.mws.yaml) |  | draw, text nodes | 7 | 7 | 9 | 9 | adds 2 | 0 |
| [Foreign](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00011-Foreign.mws.yaml) (popup content) |  | text nodes | 2 | 0 | 1 | 1 | adds 1 | 0 |
| [Foreign](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00011-Foreign.mws.yaml) (popup content) |  | text nodes, text variable | 2 | 2 | 1 | 1 | yes | 1 |
| [Foreign](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00011-Foreign.mws.yaml) (section) |  | link, literal text, text nodes | 2 | 1 | 1 | 1 | yes | 0 |
| [Foreign](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00011-Foreign.mws.yaml) (section) |  | text nodes | 2 | 0 | 1 | 1 | adds 1 | 0 |
| [Foreign2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00039-Foreign2.mws.yaml) (section) |  | link, text nodes | 3 | 1 | 1 | 1 | yes | 0 |
| [Foreign2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00039-Foreign2.mws.yaml) (section) |  | text nodes | 2 | 1 | 1 | 1 | yes | 0 |
| [Foreign3](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00040-Foreign3.mws.yaml) (section) |  | text nodes | 2 | 0 | 1 | 1 | adds 1 | 0 |
| [FOTU-End1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/00209-FOTU-End1.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [FOTU-End2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/00210-FOTU-End2.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [FOTU-End3](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/00278-FOTU-End3.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [FOTU-End4](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/00279-FOTU-End4.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [FOTU-End5](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/00276-FOTU-End5.mws.yaml) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [FOTU-End5](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/00276-FOTU-End5.mws.yaml) |  | text nodes, text variable, placeholder | 2 | 2 | 1 | 1 | yes | 1 |
| [FOTU-End5](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/00276-FOTU-End5.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [FOTU-End6](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/00277-FOTU-End6.mws.yaml) (popup content) |  | let, text variable | 2 | 1 | 1 | 1 | yes | 0 |
| [FOTU-End7](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/00262-FOTU-End7.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [FOTU-End8](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/00263-FOTU-End8.mws.yaml) |  | text nodes, text variable | 4 | 4 | 2 | 2 | yes | 2 |
| [FOTU-End8](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/00263-FOTU-End8.mws.yaml) (popup content) |  | let | 2 | 1 | 1 | 1 | yes | 0 |
| [FP1OverBonus](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00140-FP1OverBonus.mws.yaml) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [Gen3Token2b](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00286-Gen3Token2b.mws.yaml) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [Gen3Token2SignIn](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00287-Gen3Token2SignIn.mws.yaml) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [Isolation2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00043-Isolation2.mws.yaml) (section) |  | link, literal text, text nodes | 2 | 0 | 1 | 1 | adds 1 | 0 |
| [Isolation2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00043-Isolation2.mws.yaml) (section) |  | text nodes | 7 | 7 | 6 | 6 | yes | 1 |
| [Isolation3](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00044-Isolation3.mws.yaml) (section) |  | link, literal text, text nodes | 2 | 0 | 1 | 1 | adds 1 | 0 |
| [JailEvent1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00174-JailEvent1.mws.yaml) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [journal1a](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00206-journal1a.mws.yaml) |  | draw, text nodes | 18 | 6 | 48 | 48 | adds 42 | 0 |
| [JunkPalaceMeet](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00315-JunkPalaceMeet.mws.yaml) (popup content) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [JunkPalaceMeet](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00315-JunkPalaceMeet.mws.yaml) (popup content) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [JunkPalaceSignIn](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00234-JunkPalaceSignIn.mws.yaml) |  | draw, text variable, placeholder | 3 | 3 | 3 | 3 | yes | 0 |
| [letter1a](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00205-letter1a.mws.yaml) |  | draw, text nodes | 20 | 8 | 96 | 96 | adds 88 | 0 |
| [Liberal2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00050-Liberal2.mws.yaml) (section) |  | text nodes, text variable | 2 | 0 | 2 | 2 | adds 2 | 0 |
| [Liberal3](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00051-Liberal3.mws.yaml) (section) |  | text nodes, text variable | 2 | 0 | 2 | 2 | adds 2 | 0 |
| [LiberalBonus](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00093-LiberalBonus.mws.yaml) |  | text nodes, text variable | 2 | 2 | 2 | 2 | yes | 0 |
| [LiberalEvent3Resa](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00261-LiberalEvent3Resa.mws.yaml) |  | text nodes | 5 | 5 | 4 | 4 | yes | 1 |
| [LiberalEvent3Resa](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00261-LiberalEvent3Resa.mws.yaml) (popup content) |  | literal text, text nodes | 2 | 2 | 2 | 2 | yes | 0 |
| [LiberalEvent3Resa](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00261-LiberalEvent3Resa.mws.yaml) (popup content) |  | text nodes, text variable | 2 | 1 | 2 | 2 | adds 1 | 0 |
| [LiberalReplace](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00270-LiberalReplace.mws.yaml) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [ManiaSpecial](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00139-ManiaSpecial.mws.yaml) (popup content) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [ManiaSpecial](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00139-ManiaSpecial.mws.yaml) (popup content) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [ManiaSpecial](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00139-ManiaSpecial.mws.yaml) (popup content) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [ManiaSpecial](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00139-ManiaSpecial.mws.yaml) (popup content) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [PrivateReward1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00291-PrivateReward1.mws.yaml) |  | text nodes, text variable | 4 | 4 | 2 | 2 | yes | 2 |
| [PrivatetoJail](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00275-PrivatetoJail.mws.yaml) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [Privatized](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00025-Privatized.mws.yaml) (popup content) |  | text nodes | 2 | 0 | 1 | 1 | adds 1 | 0 |
| [S4Foreign1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00015-S4Foreign1.mws.yaml) |  | link, text nodes | 4 | 3 | 1 | 1 | yes | 2 |
| [Setup_02_PlayerNameIntro](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/_Setup_02_PlayerNameIntro.mws.yaml) (popup content) |  | let | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [SmugEvent2A](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00095-SmugEvent2A.mws.yaml) (popup content) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [SmugEvent2B](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00096-SmugEvent2B.mws.yaml) (popup content) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [SmugEventA](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00089-SmugEventA.mws.yaml) |  | text nodes | 7 | 7 | 6 | 6 | yes | 1 |
| [SmugEventA](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00089-SmugEventA.mws.yaml) (popup content) |  | text nodes | 5 | 5 | 3 | 3 | yes | 2 |
| [SmugEventEnd](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00100-SmugEventEnd.mws.yaml) |  | text nodes | 4 | 4 | 3 | 3 | yes | 1 |
| [SmugEventEnd](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00100-SmugEventEnd.mws.yaml) (popup content) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [TenseEventBad2Yes](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00340-TenseEventBad2Yes.mws.yaml) (popup content) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [Tension](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00020-Tension.mws.yaml) (popup content) |  | text nodes | 3 | 3 | 2 | 2 | yes | 1 |
| [Tension](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00020-Tension.mws.yaml) (section) |  | text nodes | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [Tension2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00041-Tension2.mws.yaml) (section) |  | text nodes | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [Tension3](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00127-Tension3.mws.yaml) (section) |  | text nodes | 3 | 0 | 2 | 2 | adds 2 | 0 |
| [TensionBonus](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00092-TensionBonus.mws.yaml) |  | text nodes | 3 | 2 | 2 | 2 | yes | 0 |
| [TownHallExplanation](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00228-TownHallExplanation.mws.yaml) |  | text nodes | 2 | 1 | 1 | 1 | yes | 0 |
| [WallCheck](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00283-WallCheck.mws.yaml) |  | link, text nodes, placeholder | 3 | 1 | 1 | 1 | yes | 0 |
| [WitchIntro2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00121-WitchIntro2.mws.yaml) |  | text nodes, text variable | 2 | 2 | 1 | 1 | yes | 1 |
| [Witchres1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00072-Witchres1.mws.yaml) |  | draw | 3 | 3 | 2 | 2 | yes | 1 |
| [WitchTensionResolution](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00117-WitchTensionResolution.mws.yaml) |  | text nodes | 2 | 2 | 1 | 1 | yes | 1 |
| [Witchwolf1Hex](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00058-Witchwolf1Hex.mws.yaml) (popup content) |  | let | 4 | 1 | 3 | 3 | adds 2 | 0 |
| [Witchwolf2Hex](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00069-Witchwolf2Hex.mws.yaml) |  | let | 4 | 1 | 3 | 3 | adds 2 | 0 |

### Template

| Passage | Narrated | Built by | Keys | Only here | Cases | Shapes | One string per case | Keys removed per locale |
|---|---|---|---|---|---|---|---|---|
| [Demo_Ending](https://github.com/GameGhost/Masterwork-Modules/blob/main/my-fathers-work-template/passages/Demo_Ending.mws.yaml) (popup content) |  | let | 2 | 2 | 1 | 1 | yes | 1 |
| [Demo_Well](https://github.com/GameGhost/Masterwork-Modules/blob/main/my-fathers-work-template/passages/Demo_Well.mws.yaml) |  | let, text nodes, placeholder | 7 | 7 | 12 | 12 | adds 5 | 0 |
| [Setup_02_PlayerNameIntro](https://github.com/GameGhost/Masterwork-Modules/blob/main/my-fathers-work-template/passages/_Setup_02_PlayerNameIntro.mws.yaml) (popup content) |  | let | 4 | 4 | 3 | 3 | yes | 1 |
| [VarEndingsPassage](https://github.com/GameGhost/Masterwork-Modules/blob/main/my-fathers-work-template/passages/02_Ending.mws.yaml) |  | text nodes, text variable | 2 | 2 | 2 | 2 | yes | 0 |



## Appendix: per-player and per-count sets

"Live" counts the keys of the set that a 2- to 4-player game can show. A shape in «» is the English value with its placeholders blanked.

### A Time of War

| Passage | Keys | Live | Kind | Shape (en, placeholders blanked) | Keys removed per locale |
|---|---|---|---|---|---|
| [BenevolenceBonus](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00138-BenevolenceBonus.mws.yaml) | `BenevolenceBonus_Directive_BenevolentDecrees_A`–`E` | 4 | whole string | «{} : {} Benevolent decrees.» | 3 |
| [BenevolenceBonus](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00138-BenevolenceBonus.mws.yaml) | `BenevolenceBonus_Directive_IronFistDecrees_A`–`E` | 4 | whole string | «{} : {} Iron Fist decrees.» | 3 |
| [Blame1c](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00065-Blame1c.mws.yaml) | `Blame1c_Choice_Blame_A`–`E` | 4 | whole string | «To blame {}.» | 3 |
| [BlameOut2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00080-BlameOut2.mws.yaml) | `BlameOut2_Directive_A`–`E` | 5 | whole string | «{} remained silent and **discards 1 Resource** of any type from their Estate or **returns …» | 4 |
| [DuelResolution1sci](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00215-DuelResolution1sci.mws.yaml) | `DuelResolution1sci_Choice_SabotagedPlayer`, `DuelResolution1sci_Choice_Saboteur` | 2 | whole string | «{} had the most.» | 1 |
| [MonuRes](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00229-MonuRes.mws.yaml) | `MonuRes_Directive_Gain3VP_A`–`E` | 4 | whole string | «{} gains 3VP.» | 3 |
| [MonuRes](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00229-MonuRes.mws.yaml) | `MonuRes_Directive_GainCompulsion_A`–`E` | 4 | whole string | «{} gains a Compulsion.» | 3 |
| [MonuRes](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00229-MonuRes.mws.yaml) | `MonuRes_Directive_DrawUtopianExperiment_A`–`E` | 4 | whole string | «{} draws 1 Utopian Experiment and gains 1 {icon:creepy_icon}.» | 3 |
| [ParadoxTimeRandom](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00150-ParadoxTimeRandom.mws.yaml) | `ParadoxTimeRandom_Directive_FlipGiantMasterwork_A`–`E` | 4 | whole string | «{} must flip their Giant Masterwork face-down.» | 3 |
| [Reign1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00299-Reign1.mws.yaml) | `Reign1_Directive_BenevolentResult`, `Reign1_Directive_IronFistResult` | 2 | whole string | « This will result in: {} {}» | 1 |
| [Reign1b](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00300-Reign1b.mws.yaml) | `Directive_BenevolentChoiceEffect`, `Directive_IronFistChoiceEffect` | 2 | whole string | «{} {}» | 1 |
| [Reign7c](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00312-Reign7c.mws.yaml) | `PlayerName_WithRegalTitle_A`–`E` | 4 | whole string | «{} {}» | 3 |
| [ResistEnd2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00091-ResistEnd2.mws.yaml) | `ResistEnd2_Choice_LosingFaction`, `ResistEnd2_Choice_WinningFaction` | 2 | whole string | «The {}» | 1 |

Total: 13 sets, 32 keys per locale.

### The Cost of Disease

| Passage | Keys | Live | Kind | Shape (en, placeholders blanked) | Keys removed per locale |
|---|---|---|---|---|---|
| [BuildingsEnd](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00074-BuildingsEnd.mws.yaml) | `BuildingsEnd_Narrative_SpotA_Thwarted`, `BuildingsEnd_Narrative_SpotB_Thwarted`, `BuildingsEnd_Narrative_SpotC_Thwarted` | 3 | whole string | «The evil activities of the {} were **thwarted** by our efforts. Place the {} tile to the s…» | 0: the French strings differ |
| [BuildingsEnd](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00074-BuildingsEnd.mws.yaml) | `BuildingsEnd_Directive_ExposedThreat_A`–`E` | 4 | whole string | «{} gains 3VP for Exposing the threat.» | 3 |
| [BuildingsEnd](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00074-BuildingsEnd.mws.yaml) | `BuildingsEnd_Narrative_SpotA_Successful`, `BuildingsEnd_Narrative_SpotB_Successful`, `BuildingsEnd_Narrative_SpotC_Successful` | 3 | whole string | «The evil activities of the {} were **successful** because of our collective efforts to obs…» | 0: the French strings differ |
| [Devastation2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00033-Devastation2.mws.yaml), [Devastation3](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00032-Devastation3.mws.yaml) | `Investigate_A`–`E` | 3 | whole string | «Investigate {}» | 2 |
| [EvilConsequences](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00170-EvilConsequences.mws.yaml) | `EvilConsequences_Directive_GainCreepy_A`–`E` | 4 | whole string | «{} III gains 1 {icon:creepy_icon}.» | 3 |
| [Evilsforgive](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00230-Evilsforgive.mws.yaml) | `Evilsforgive_Directive_GainCreepy_A`–`E` | 5 | whole string | «{} III **immediately gains 1** {icon:creepy_icon}.» | 4 |
| [HelpingEvil](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00228-HelpingEvil.mws.yaml) | `HelpingEvil_Directive_FactionReward_A`–`E` | 4 | whole string | «{} III gains **4VP** and gains a {} token.» | 3 |
| [HospitalNegative](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00132-HospitalNegative.mws.yaml) | `HospitalNegative_Directive_LoseVPAndEstateUpgrade_A`–`E` | 4 | whole string | «Dr. {} Jr. must immediately lose 6VP and discard an Estate Upgrade of their choice.» | 3 |
| [HospitalVisitCheck](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00130-HospitalVisitCheck.mws.yaml), [Panacea](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00057-Panacea.mws.yaml), [Trigger3Experiments](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00123-Trigger3Experiments.mws.yaml), [YellowFeverCureSignin](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00241-YellowFeverCureSignin.mws.yaml) | `Character_DrNameA_Jr`–`E` form | 4 | whole string | «Dr. {} Jr.» | 3 |
| [ImmortalNoUni](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00098-ImmortalNoUni.mws.yaml) | `ImmortalNoUni_Directive_RetrieveCaretaker_A`–`E` | 5 | whole string | «{} III retrieves a Caretaker from lost.» | 4 |
| [InfinityClick1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00096-InfinityClick1.mws.yaml) | `InfinityClick1_Choice_A`–`E` | 4 | whole string | «Dr. {}» | 3 |
| [Lettercode](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00071-Lettercode.mws.yaml) | `Lettercode_Directive_CollectLetter_A`–`E` | 4 | whole string | «**{} collects letter number {}**.» | 3 |
| [LosingOrderAid](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00064-LosingOrderAid.mws.yaml) | `LosingOrderAid_Directive_GainServant_A`–`E` | 5 | whole string | «{} III **immediately gains 1 Servant from Lost and $1**.» | 4 |
| [MWCompleteName](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00143-MWCompleteName.mws.yaml), [MWTemp](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00142-MWTemp.mws.yaml) | `Character_NameA_III`–`E` form | 4 | whole string | «{} III» | 3 |
| [NoHospitalCons](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00235-NoHospitalCons.mws.yaml) | `NoHospitalCons_Heading_A`–`E` | 4 | whole string | «**Dr. {} III**» | 3 |
| [SymposiumEvent3](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00061-SymposiumEvent3.mws.yaml) | `SymposiumEvent3_Directive_Success_FivePlayers_Fragment`, `SymposiumEvent3_Directive_Success_FourPlayers_Fragment`, `SymposiumEvent3_Directive_Success_TwoOrThreePlayers_Fragment` | 2 | fragment | «**{}**» | 1 |
| [UniEvent2-UltimateDisease](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00204-UniEvent2-UltimateDisease.mws.yaml) | `UniEvent2_UltimateDisease_Narrative_StudyOwner_FivePlayers_Fragment`, `UniEvent2_UltimateDisease_Narrative_StudyOwner_FourPlayers_Fragment`, `UniEvent2_UltimateDisease_Narrative_StudyOwner_OtherPlayerCount_Fragment`, `UniEvent2_UltimateDisease_Narrative_StudyOwner_ThreePlayers_Fragment`, `UniEvent2_UltimateDisease_Narrative_StudyOwner_TwoPlayers_Fragment` | 3 | fragment | «{} » | 2 |
| [UniImmortal](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00097-UniImmortal.mws.yaml) | `UniImmortal_Directive_RetrieveCaretaker_A`–`E` | 5 | whole string | «{} retrieves a Caretaker piece from lost.» | 4 |

Total: 18 sets, 48 keys per locale.

### Fear of the Unknown

| Passage | Keys | Live | Kind | Shape (en, placeholders blanked) | Keys removed per locale |
|---|---|---|---|---|---|
| [BattleEnd](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00227-BattleEnd.mws.yaml) | `BattleEnd_Heading_WinningPlayer_Fragment_A`–`E` | 5 | fragment | «**{}**» | 4 |
| [BattleIntro](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00225-BattleIntro.mws.yaml) | `BattleIntro_Narrative_Combatant_A`–`E` | 4 | whole string | «{}'s {}.» | 3 |
| [CheckW1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00079-CheckW1.mws.yaml) | `CheckW1_Heading_YearEarly_Fragment`, `CheckW1_Heading_YearLate_Fragment` | 2 | fragment | «_{}_» | 1 |
| [CheckW2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00080-CheckW2.mws.yaml) | `CheckW2_Heading_YearEarly_Fragment`, `CheckW2_Heading_YearLate_Fragment` | 2 | fragment | «_{}_» | 1 |
| [CheckWitches1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00073-CheckWitches1.mws.yaml) | `CheckWitches1_Narrative_ApprenticeHexing_Fragment`, `CheckWitches1_Narrative_PlayerHexing_Fragment_A`, `CheckWitches1_Narrative_PlayerHexing_Fragment_B`, `CheckWitches1_Narrative_PlayerHexing_Fragment_C`, `CheckWitches1_Narrative_PlayerHexing_Fragment_D`, `CheckWitches1_Narrative_PlayerHexing_Fragment_E` | 6 | fragment | «**{} hexing the {}**» | 5 |
| [CheckWitches2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00078-CheckWitches2.mws.yaml) | `CheckWitches2_Narrative_ApprenticeHexing_Fragment`, `CheckWitches2_Narrative_PlayerHexing_Fragment_A`, `CheckWitches2_Narrative_PlayerHexing_Fragment_B`, `CheckWitches2_Narrative_PlayerHexing_Fragment_C`, `CheckWitches2_Narrative_PlayerHexing_Fragment_D`, `CheckWitches2_Narrative_PlayerHexing_Fragment_E` | 6 | fragment | «**{} hexing the {}**» | 5 |
| [IsoVerify](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00282-IsoVerify.mws.yaml) | `IsoVerify_Directive_Unverified_A`–`E` | 4 | whole string | «{} loses **4VP** and must discard an Estate Upgrade to the box.» | 3 |
| [JunkPalaceMeet](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00315-JunkPalaceMeet.mws.yaml) | `JunkPalaceMeet_Narrative_CreatureKilled`, `JunkPalaceMeet_Narrative_CreatureRequestMet` | 2 | whole string | «"It is good that you dine with me today, for I wish you to know the fate I have in store f…» | 1 |
| [Mobbed2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00083-Mobbed2.mws.yaml) | `Mobbed2_Directive_GainFamilyPlot_A`–`E` | 4 | whole string | «{} gains a **Family Plot** Estate Upgrade and must add it to their Estate immediately.» | 3 |
| [PEWitchEnding](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00217-PEWitchEnding.mws.yaml) | `PEWitchEnding_Directive_DeepenedObsession_A`–`E` | 4 | whole string | «{}, if you have Deepened your Obsession, you **gain 4VP**. Otherwise, you **lose 4VP**.» | 3 |
| [PrivateCreepPenalty](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00339-PrivateCreepPenalty.mws.yaml) | `PrivateCreepPenalty_Directive_SuffersPenalty_A`–`E` | 4 | whole string | «**{}** must suffer the penalty below.» | 3 |
| [SmugEvent2A](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00095-SmugEvent2A.mws.yaml) | `SmugEvent2A_Directive_LoseCreepy_A`–`E` | 5 | whole string | «{} loses **{}**{icon:creepy_icon}.» | 4 |

Total: 12 sets, 36 keys per locale.


