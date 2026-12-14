# Which session variables hold text?

Research for [Which session variables hold text?](https://github.com/GameGhost/Masterwork-Modules/issues/101),
a ticket of the map [Module logic review and simplification](https://github.com/GameGhost/Masterwork-Modules/issues/35).
It feeds [Is an enum type worth adding to the format, and are record shapes declared too?](https://github.com/GameGhost/Masterwork-Modules/issues/108).
The goal comes from [Culture-invariant session variables](https://github.com/GameGhost/Masterwork/issues/50):
session variables hold only culture-invariant values, and text is resolved where it's shown.

Modules as of `main` at `8faa1e3`, analysed as they load: a `passages-override/` passage replaces the base
passage with the same ID, and `*.overrides.restext` entries replace main restext entries. Only live content
is counted: passages reached in a game of 2 to 4 players, without branch arms that never run, as found by
[What dead and unreachable content do the modules hold?](https://github.com/GameGhost/Masterwork-Modules/issues/98).
Variables that only dead content sets are counted apart.

## Answer in short

Each distinct session variable is counted once, by what live content assigns it.

| | A Time of War | The Cost of Disease | Fear of the Unknown | Template |
|---|---|---|---|---|
| Session variables | 208 | 274 | 292 | 34 |
| **Restext-derived text** | **20** | **76** | **24** | **2** |
| ...compared and displayed | 9 | 14 | 5 | 0 |
| ...compared, never displayed | 0 | 38 | 0 | 0 |
| ...displayed, never compared | 10 | 21 | 19 | 2 |
| ...set, never read | 1 | 3 | 0 | 0 |
| **Player text** (typed names and words, and copies of them) | **19** | **39** | **33** | **6** |
| ...that can also hold restext text | 16 | 1 | 3 | 1 |
| Literal identifiers (`"yes"`, `"visited"`, `"butcher"`) | 23 | 16 | 25 | 0 |
| Passage IDs (`*_next`, ending picks) | 10 | 13 | 23 | 0 |
| Numbers that stand for a choice (enum-like), in number variables | 10 | 14 | 8 | 0 |
| ...in string variables | 7 | 17 | 6 | 0 |
| Other numbers in string variables (deck arrays, sums) | 6 | 6 | 2 | 0 |
| 0/1 and boolean flags | 35 | 33 | 60 | 4 |
| Other numbers (counts, scores, rounds, thresholds, typed numbers and checkboxes) | 55 | 40 | 72 | 20 |
| Set only by dead content, or never used | 23 | 20 | 39 | 2 |
| `record` or `record_array` variables | 0 | 0 | 0 | 0 |

What a move to enum-like values touches, for the restext-derived variables alone:

| | A Time of War | The Cost of Disease | Fear of the Unknown | Template |
|---|---|---|---|---|
| Assignments | 65 | 221 | 69 | 4 |
| Comparisons (each `==`, `!=` or `switch` case) | 81 | 366 | 12 | 0 |
| Display references | 182 | 178 | 115 | 2 |

- **Restext-derived text is a closed set of keys.** Each of the 122 variables holds one of 1 to 14 known
  `restext://` keys, sometimes also `0`, `""`, a number or a literal. Only one, `newspaperName`, also holds
  typed text.
- **Literal identifiers are never displayed.** All 64 variables that hold literal strings have no display
  site. They are already culture-invariant.
- **The Cost of Disease stores logic flags as text.** 38 of its variables hold `YesNo_Yes`/`YesNo_No`,
  `Faction_*_Lower`, `Location_*_Lower` or similar keys and are only compared, never shown. They account
  for most of its 366 comparisons.
- **Player text is not all player text.** In A Time of War a regal title rewrites a player's name through
  restext, and 16 name variables can then hold language-dependent text. Name variables also hold restext
  stand-ins such as "No player" or "The family": 6, 1 and 3 in the scenarios, 1 in the template.
- **Names are used as identities.** 84, 108 and 158 comparisons test one name variable against another
  (`reigningPlayerName == playerNameA`).
- **Two live comparisons test a value nothing assigns**: Fear of the Unknown's
  `generationTwoOutcome == "witch"`, and A Time of War's `allegianceChanged == 1`, which nothing assigns at
  all. Every other such comparison is a fifth-player leftover. Apart from those leftovers, no comparison
  uses a restext key that its variable is never given.
- **Declared types are wrong for 55 variables.** Nine `int` variables hold names or restext text, and 46
  `string` variables hold numbers. Nothing checks this today.
- **No module declares a record type.** The only records are a `let` in the ranking passage, with the
  fields `player_name` and `points`.
- **`save_metadata` interpolates only `townName`**, which is player text. Its other entries are localized
  lists over numbers.

## How it was found

A throwaway C# tool compiled the code repo's `Masterwork.Engine`, `Masterwork.ModuleFormat` and
`Masterwork.Authoring` sources. It reuses the reachability walk from the dead-content research, so it
knows which passages and branch arms run in a game of 2 to 4 players. It then parses every expression with
the engine's `ExpressionParser` and records, for each variable:

- **Assignments:** every `assign` and `input`. Each assigned expression is reduced to the values it can
  produce: a `restext://` key, a literal, a number, a `rand_between` range, a copy of another variable, or
  something computed. Copies are followed through other session variables and array elements.
- **Comparisons:** `==`, `!=`, `<`, `>`, `contains` and each `switch` case, against a literal or a key.
  A comparison on a `let` that copies the variable (`townKey = townName.toLower()…`) counts for the
  variable.
- **Display:** a variable is displayed when it sits in a result position of a `{…}` placeholder in a
  display field or in the restext value a display field names. A variable used only as the test of a
  ternary inside a placeholder is not displayed. A `let` that carries it into a displayed placeholder
  counts once.
- **Flows:** an `assign` whose result can be another session variable.

Classes were then checked by hand. 34 variables were moved where the automatic class was wrong: for
example `winnerName`, whose value comes from a `let` record field, and The Cost of Disease's
`letterCardHolderName1`–`6`, declared `int` but holding names.

The layouts of the common asset pack read only `_ProgressRound`. None of them reads a text variable.

## How text gets into variables today

`RestextResolver`
([source](https://github.com/GameGhost/Masterwork/blob/main/src/Masterwork.ModuleFormat/RestextResolver.cs))
replaces every `restext://` reference with the session language's text once, at load, in display fields and
in expressions alike. So `assign winningFaction = "restext://Faction_Separatists"` stores "Separatists" in an
English session and the French text in a French one. The comparison `winningFaction ==
"restext://Faction_Separatists"` is resolved the same way, so logic agrees with itself within one language.
The compare-by-key rule in
[the spec](https://github.com/GameGhost/Masterwork/blob/main/docs/mws-format-latest.md) §3 *Comparing by
key*, and the `compare-by-key` module check, keep it that way.

Four routes put text into a session variable:

1. **A `restext://` key in an `assign`**, directly, through a ternary, or drawn from a shuffled array.
   This is how all 122 restext-derived variables get their values.
2. **A restext key whose value has placeholders.** The placeholders are filled when the assignment runs and
   the result is stored. Two cases: A Time of War's `PlayerName_WithRegalTitle_A` (`{regalTitle}
   {playerNameA}`) and Fear of the Unknown's `NewspaperName_TownAndTitle` (`The {townName}
   {_rnd_newspaperTitle}`, `{_rnd_newspaperTitle} {townName}` in French).
3. **An `input`.** No module uses an `input` with `options:`. Every input is a free text, number or checkbox
   field. Choices are made by links whose `onclick` assigns a value.
4. **A copy of another variable**, such as a player's name copied into a role (`mayorName = playerNameB`).

## Restext-derived text

Counts are assignments, comparisons and display references in live content.

### A Time of War (20)

Compared and displayed (9). These match the seed's list (`warwinner`, `crest`, `figure`, `bldg1` before the
renames) plus five more:

| Variable | Values | Assign / compare / display |
|---|---|---|
| `winningFaction` | `Faction_Separatists`, `Faction_UnifiedMonarchists` | 1 / 43 / 40 |
| `losingFaction` | the same two | 2 / 8 / 28 |
| `winningFactionCrest` | `Crest_Shield`, `Crest_Sickle` | 2 / 2 / 14 |
| `losingFactionCrest` | the same two | 2 / 3 / 28 |
| `afternoonTeaTarget` | `Building_Barracks`, `Building_Outpost` | 2 / 2 / 12 |
| `duelScience` | `Focus_Biology`, `_Chemistry`, `_Engineering`, `_Occult` | 1 / 6 / 8 |
| `duelType` | `DuelType_Pistols`, `DuelType_Science` | 2 / 7 / 1 |
| `sabotagedBuilding1` | `Building_Barracks`, `Building_LaborersUnion`, or `0` | 4 / 9 / 1 |
| `timeMachineRepairCountText` | `TimeMachineRepairCount_Zero`, `_One`, `_Two` | 3 / 1 / 1 |

Displayed, never compared (10): `choiceEffectText1` and `2` (14 `ReignHUB_ChoiceEffect_*` keys each, chosen by
the numbers in `choiceEffect1` and `2`), `crownMoveLeftText` and `crownMoveRightText` (a fragment key or `""`,
14 display references each), `playerCountText`, `sabotagedBuilding2`, `separatistBarracksIncentive1`–`3` and
`monarchistBarracksIncentive3` (two keys each).

Set, never read (1): `famineRelief` (`"meat"` or `Player_None`).

### The Cost of Disease (76)

Compared and displayed (14): `winningFaction` (the seed's `society`: `Faction_OrderOfStHubertus_Plain`,
`Faction_FraternityOfHunters_Plain`; 4 / 22 / 13), `wolvesAlignment` (`Alignment_Good`, `Alignment_Evil`;
4 / 39 / 1), `huntersAlignment` (4 / 13 / 1), `symposiumField` (three `Focus_*` keys; 3 / 5 / 17),
`masterworkCostKnowledgeA`–`E` (three `Focus_*` keys; 4 / 3 / 8 each) and `masterworkFocusA`–`E` (four
`Focus_*_Lower` keys; 4 / 3 / 1 each).

Compared, never displayed (38). These are logic state that happens to be stored as text:

| Variables | Values | Comparisons |
|---|---|---|
| `joinedFactionA`–`D` | `Faction_Hunters_Lower`, `Faction_Wolves_Lower`, or `0` | 112 |
| `hospitalVisitedA`–`D` | `YesNo_Yes` or `0` | 68 |
| `mayorsBuilding` (the seed's `building`) | `Location_Bank_Lower`, `Location_Library_Lower` | 16 |
| `creepyOfferAccepted` (the seed's `seedy`) | `YesNo_Yes`, `YesNo_No` | 12 |
| `achievedImmortalityA`–`D` | `YesNo_Yes` or `0` | 12 |
| `spotAInvestigatedByA` … `spotCInvestigatedByD` (12) | `YesNo_Yes` | 12 |
| `universityBuilt` | `YesNo_Yes`, `YesNo_No` | 8 |
| `vacationOfferAccepted` | `YesNo_Yes`, `YesNo_No`, `VacationOffer_Complete` | 4 |
| 10 more `YesNo` flags | `YesNo_Yes`, sometimes `YesNo_No` | 1 or 2 each |

Displayed, never compared (21): `spotABuilding`, `spotBBuilding`, `spotCBuilding` (five `Building_*` keys;
18, 18 and 14 display references), `investigatedBuilding`, `huntBeast` (eight `HuntBeast_*` keys; the seed's
`huntbeast`, no longer compared in live content), `masterworkCostResourceA`–`E`, `playerCountText`, and the
hunt rewards: `firstHuntRewardNorth`/`East`/`West`/`South`, the same four for the second hunt, and
`firstHuntChosenReward`, `secondHuntChosenReward`.

The hunt rewards come from `huntRewards`, an array of seven `HuntReward_*` keys and the literal `"$"`
([HuntersHUBcode](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00262-HuntersHUBcode.mws.yaml)).
So "$" is a literal that reaches the screen ("Both players gain 2 $").

Set, never read (3): `frenzyStarted`, `huntRewards` itself (read only through its copies), and
`refusalTokenPlaced`, which is declared `int` but assigned `YesNo_Yes`/`YesNo_No`
([DevastationIntro](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00086-DevastationIntro.mws.yaml)).

### Fear of the Unknown (24)

Compared and displayed (5): `wardenName` (`Warden_TheButcher`, `Warden_TheBloodsmith`; 2 / 2 / 36),
`apprenticeSuspect` (the seed's `wsuspect`: `Townsperson_ButchersApprentice`,
`Townsperson_BlacksmithsApprentice`; 2 / 4 / 12), `asylumProgram` (three `AsylumProgram_*` keys; 1 / 2 / 12),
`menagerieField` (four `Focus_*` keys) and `firstHexedLocation`.

Displayed, never compared (19): `newspaperName` (17 display references, see route 2 above), the hex locations
(`firstHexLocationA`–`E`, `secondHexLocationA`–`E`, `apprentice{First,Second,Last}HexLocation`,
`secondHexedLocation`), `junkPalaceOffer`, `junkPalacePenalty`, `did1` and `playerCountText`.

`junkPalaceOffer` holds two kinds of value: a `rand_between(2, 3)` number in `SmugEvent2A`, and one of four
restext keys in `JunkPalaceMeet1`. The seed's `them` is now `blamedPlayerLabel`, which only dead content sets.

### Template (2)

`playerCountText` (three `Number_*_Lower` keys) and `demoEnding` (one key), both displayed and never compared.
`playerCountText` is in all four modules. It repeats `playerCount` as a word, and a display-time `switch` on
`playerCount` would replace it.

## Player text

Player text is what the players type. It doesn't change with the language, so it is culture-invariant
in the sense [Culture-invariant session variables](https://github.com/GameGhost/Masterwork/issues/50) means.
It differs from restext-derived text in three ways: its values form no closed set, it cannot be converted
to restext at a display site, and comparing it against a fixed word compares with what a player typed, not
with a translation.

Free-text inputs:

- A Time of War (7): `playerNameA`–`D`, `townName`, `regalTitle`, `newMeatName`.
- The Cost of Disease (11): `playerNameA`–`D`, `townName`, `masterworkNameA`–`E`, `envelopePassword`.
- Fear of the Unknown (10): `playerNameA`–`D`, `townName`, `warriorNameA`–`D`, `menagerieName`.
- Template (5): `playerNameA`–`D`, `townName`.

The other player-text variables are copies of names into roles: 12, 28 and 23 in the three scenarios
(`reigningPlayerName`, `mayorName`, `featuredPlayerName`, `drawnPlayerName`…), and `winnerName` in the
template. Player text has 181, 422, 423 and 25 display references in the four modules: far more than
restext-derived text.

Where player text stops being invariant:

- **Regal titles (A Time of War).** [Reign7c](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00312-Reign7c.mws.yaml)
  assigns `playerNameA = "restext://PlayerName_WithRegalTitle_A"` (`{regalTitle} {playerNameA}`). From
  then on the player's name holds text built in the session's language. Ten name variables (the four names
  and six copies) can carry it, and so can the six below. A copy taken before the title no longer equals
  the name after it.
- **The newspaper name (Fear of the Unknown).** `newspaperName` stores the town name inside a restext
  template, once, in [FearoftheUnknownStart](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00002-FearoftheUnknownStart.mws.yaml).
  It is counted above as restext-derived.
- **Restext stand-ins in name variables** (6 in A Time of War, 1 each in The Cost of Disease and the
  template, 3 in Fear of the Unknown):
  - `blamedPlayerName`, `sabotagedPlayerName`: a name or `Player_None`. `sabotagedPlayerName ==
    "restext://Player_None"` is tested once.
  - `decreeBonusWinnerName`: a name or `DecreeBonusWinner_TiedNoPlayer`.
  - `duelWinnerName`, `duelLoserName`: a name, `DuelWinner_Tied` or `Player_None`.
  - `witchName`, `innocentAccusedName` (Fear of the Unknown): a player's name or an apprentice's
    (`Townsperson_*Apprentice`), from `apprenticeSuspect`.
  - `winnerName` (all four modules, the seed's tied-winner text): `FinalScoring_Winner_TheFamily` or the top
    name, set in the ranking passage
    ([_Scoring_04_Ranking](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/_Scoring_04_Ranking.mws.yaml)).
    Fear of the Unknown's `FOTU-End5` compares it with each player's name.

Comparisons with player text:

- **Names as identities:** 84, 108 and 158 comparisons test one name variable against another; none in the
  template. Two players with the same name are the same player to these tests.
- **Empty checks:** each name-entry passage tests `playerNameX == ""`.
- **Secret words in the town name.** A Time of War lower-cases `townName`, removes spaces, and tests it
  against `"paradox"` and `"destruction"` in four passages
  ([ATimeofWarIntro](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00002-ATimeofWarIntro.mws.yaml)
  among them). The Cost of Disease tests `"rage"` and `"kraven"` in
  [Dubious](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00068-Dubious.mws.yaml).
  Fear of the Unknown's `"Transylvania"` test is in dead content only (`NoteSpecialBonusName`).
- **The envelope passwords** in The Cost of Disease already accept English and French spellings
  (`['moon', 'lune']`, `['howl', 'hurlement']`…), and turn them into identifiers (`"w1"`–`"h3"`) at once.
  `usedEnvelopes` then stores only those identifiers
  ([Passcodechk](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00110-Passcodechk.mws.yaml)).
  This is the pattern the seed describes, and a precedent for its open question on secret town names.

## Literal identifiers and passage IDs

**Literal identifiers** (23, 16, 25, 0) hold strings players never see, and are compared by them:

- yes/no flags: `barracksBuilt`, `bribeSucceeded`, `releasedSchematicsA`–`D`, `timeMachineRepaired`,
  `wallBuilt`, `familyPlotGainedA`–`D`, `identifiedA`–`D`…
- one-word markers: `gentlemanVisited == "visited"`, `immortalityCardStatus == "none"`.
- real choices: `decreeBonusKind` (`good`, `evil`), `weaponReward` (`money`, `vp`), `monarchistBonusSide`
  (`win`, `lose`), `masterworkTypeA`–`E` (eight values), `panaceaChoice` (`publish`, `unleash`),
  `generationPath` (six `PE*` values), `killedTownsperson` (`butcher`, `blacksmith`), `liberalEventChoice`,
  `smugglingExperimentField` (`bio`, `chem`, `eng`), `tensionResult`, `revengePlot`, `generationTwoEnding`,
  `generationTwoOutcome`.

`generationPath` already shows the seed's pattern: it holds an identifier, and
[PEWitch3](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00215-PEWitch3.mws.yaml)
turns it into a restext title with a ternary where the title is shown.

Eleven of them are also reset to the number `0` (`crackedDownOnDemonstrations`, `identifiedA`,
`panaceaChoice`…), and so are 13 restext-derived variables (`sabotagedBuilding1`, and The Cost of
Disease's `joinedFaction`, `hospitalVisited` and `achievedImmortality` A–D). `0` is the Cradle script's
"unset" value. Two are set and never read: `_icon` and `universityField`, whose values carry
their own quotes (`"\"Biology\""`).

**Passage IDs** (10, 13, 23, 0) are the `*_next` variables, `VarEndingsPassage_next`, The Cost of Disease's
`huntDirection` and `deleteriousEffects`, and Fear of the Unknown's `assessmentQuestionPassage1`–`4`. A
`*_next` variable caches a random pick of the next passage. Its guard is `X_next == "" || X_next == 0`
([ParadoxFirst](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00093-ParadoxFirst.mws.yaml)
is one). With other unset tests such as `regalTitle != 0`, 51 string variables in the three scenarios are
compared with `0`. Six `*_next` variables in The Cost of Disease (`Diseases2_next`, `Gen1CreepyNo_next`…)
cache a `rand_between` number instead of a passage ID, and are copied into an outcome variable.

## Numbers that stand for a choice

These are numbers assigned only literals or a `rand_between` draw, and tested only for equality (`==`,
`!=`, or a `switch` case). Counts include numbers held in string variables.

- **A Time of War (17):** `advisorChoice` (1, 2), `advisorEvent` (1–4, 6–8), `barracksPenalty`
  (`rand_between(1, 5)`), `blameOutcome` (0–2), `blameVoteTurn` (1–5, a player turn), `choiceEffect1` and `2`
  (1–14), `competitiveBonusOption1` and `2` (1–3), `duelOutcome`, `generationTwoPath` (1, 2),
  `largestBribeBonus`, `peaceEventOutcome`, `peaceWeaponTokenCount`, `timeShiftPage` (17–22, a page number),
  `townHallPerson1` and `2` (1–6).
- **The Cost of Disease (31):** `cureOutcome`, `diseaseEventOutcome1` and `2`, `newMasterworkPlayerNumber`
  (1–5), `letterCardNumberA`–`E` (1–6), `spotA`/`B`/`CBuildingNumber` (1–5), `symposiumQuote`,
  `patronageOutcome`, `refusalOutcome`, `absentParentOutcome`, `angryMobStory`, `hospitalVisitReport`,
  `inheritedDiseaseOutcome`, the five `barventureStory*` draws and `barventureIntro`, and the six `*_next`
  number caches.
- **Fear of the Unknown (14):** `caravanPath` (0–2), `creatureRequestOutcome`, `donationOutcome`,
  `witchHuntOutcome`, `trialOutcome`, `essentialSaltsOutcome`, `smugglingConfessionOutcome`,
  `investigatedSuspect` (1–6), `assessmentQuestionNumber1`–`4` (1–9), `assessmentReport` and
  `assessmentReportShown` (1–5).
- **Template:** none.

They are drawn from shuffled "deck" arrays in several places: `advisorEvents`, `choiceEffects`,
`competitiveBonusOptions`, `townHallPeople`, `timeShiftPages`, `letterCardNumbers`, `buildingTileNumbers`,
`assessmentQuestionNumbers` and `unclaimedObsessions`. All nine are declared `string_array` and hold numbers.

**Flags** (35, 33, 60, 4) are 0/1 `int` variables (`hospitalSetupShown`, `weaponsBonusClaimed`…) and
`bool` variables (`winnerA`–`D`, and the `*_submitted` markers of prompt popups). The literal yes/no strings
above and the `YesNo_*` restext flags are flags too, by their use.

`playerCount`, `round` and `_ProgressRound` are positions compared with `<` and `>` as well as `==`, so they
are counted as numbers, not choices.

## Records

No module declares a `types:` block, and no session variable is declared `record` or `record_array`. The
only record values are built by a `let` in the ranking passage of all four modules:

```yaml
- type: 'let'
  var: 'playerScores'
  expr: '[{ player_name: playerNameA, points: scoreA + (winnerA ? 1 : 0) }, …]'
- type: 'let'
  var: 'rankedPlayers'
  expr: 'playerScores.toSorted("descending", "points")'
```

The fields used are `player_name` (displayed four times, and copied into `winnerName`) and `points` (sorted
on, and compared with `topScore`).

## `let` variables that hold text

`let` values don't persist, so they are listed only briefly. A `let` assigned a restext key, a literal or a
template appears 54 times in 34 passages of A Time of War, 62 times in 42 of The Cost of Disease, 70 times in
48 of Fear of the Unknown, and 6 times in the template. Most (33, 52, 62, 5) reach the screen, often as random
draws (`_rnd_*`). The rest hold passage IDs (`passageName`, `_rnd_caravanOrIsolation`) or identifiers
(`envelope`). One `let` is stored: `_rnd_newspaperTitle` goes into `newspaperName`.

## Save metadata

All four manifests declare the same `save_metadata`: `town` is `{townName}`, and `generation` and `round` are
localized lists of text chosen by `round` (or `demoRound`) and `_ProgressRound`. No restext-derived variable
reaches save metadata. The `town` value is player text, so it reads the same in every language.

## Would declaring allowed values catch mistakes?

What the facts show, without deciding it:

- **Comparisons with a value never assigned** (live content):
  - Fear of the Unknown: `generationTwoOutcome == "witch"`, twice
    ([IsoBricksRes](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00281-IsoBricksRes.mws.yaml),
    [WallCheck](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00283-WallCheck.mws.yaml)).
    It is assigned `creature`, `money` and `wall` only.
  - A Time of War: `allegianceChanged == 1`, five times
    ([AMessenger](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00022-AMessenger.mws.yaml)
    and others). It is declared `string` and nothing assigns it.
  - Fifth-player leftovers, which the planned deletion removes: `playerCount == 5` in all three; A Time of
    War's `releasedSchematicsE`; The Cost of Disease's `achievedImmortalityE`, `hospitalVisitedE`,
    `joinedFactionE`, `spotA`/`B`/`CInvestigatedByE`; Fear of the Unknown's `familyPlotGainedE`,
    `identifiedE`, `generationThreeTokenClaimedE` and `investigatedSuspect` case `5`.

  So in live content a "compared but never assigned" test finds the two real mistakes and nothing else,
  once it knows a variable's default and the Cradle `== 0` guard. Without that, 36 `*_next` guards would
  be reported too.
- **Restext comparisons are already consistent.** Outside the fifth-player leftovers, no live comparison
  uses a key its variable is never given. The compare-by-key check keeps assignments and comparisons on the
  same keys.
- **Declared types are often wrong**, and nothing reports it:
  - `int` holding names: `letterCardHolderName1`–`6` and `mostInvestigationsPlayerName` (The Cost of
    Disease, [Lettercode](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00071-Lettercode.mws.yaml)),
    `houseOnTheHillOwnerName` (Fear of the Unknown).
  - `int` holding restext text: `refusalTokenPlaced`.
  - `string` holding numbers: 13, 23 and 8 variables, arrays included, and Fear of the Unknown's
    `attackerStrength` and `defenderAgility`, which copy typed numbers.
  - One variable used for two things: `junkPalaceOffer`.

  These work because the engine compares `"3" == 3` numerically. A declared value set would make each
  one visible.
- **Values assigned but never tested** are not mistakes here. They take a `switch` default or the last arm
  of a ternary: `masterworkTypeA` = `ritual`, `generationPath` = `PEForeign` or `PELiberal`.
- **The sets are small and closed.** Every restext-derived variable holds between one and fourteen keys,
  every literal-identifier variable between one and eight values, every choice number between two and
  fourteen.
  The exceptions are the player-text variables, which have no closed set.

## Notes for other tickets

- [Is an enum type worth adding to the format, and are record shapes declared too?](https://github.com/GameGhost/Masterwork-Modules/issues/108):
  records occur once, as a `let`, so declared record shapes would describe one passage. Deck arrays of
  numbers are the other structure an enum would have to cover.
- The open question in [Culture-invariant session variables](https://github.com/GameGhost/Masterwork/issues/50)
  on exempting player text by type or by list: player text is never a closed set, but 21 player-text
  variables in the four modules also hold restext stand-ins or a title. An exemption by type would also
  exempt those.
- Names as identities (350 comparisons) suggests player indexes (A–D) as identities, with the name looked up
  where shown. That is an intent question for the review, not something this ticket decides.
- [Where is text built from fragments?](https://github.com/GameGhost/Masterwork-Modules/issues/99) counted
  151, 122 and 84 strings whose only fragment is a text-valued session variable. Those strings are among
  the display references counted here.
