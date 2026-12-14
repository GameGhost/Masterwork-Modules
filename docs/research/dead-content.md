# What dead and unreachable content do the modules hold?

Research for [What dead and unreachable content do the modules hold?](https://github.com/GameGhost/Masterwork-Modules/issues/98),
a ticket of the map [Module logic review and simplification](https://github.com/GameGhost/Masterwork-Modules/issues/35).
Modules as of `main` at `8faa1e3`, analysed as they load: a `passages-override/` passage replaces the
base passage with the same ID, and `*.overrides.restext` entries replace main restext entries.

## Answer in short

| | A Time of War | The Cost of Disease | Fear of the Unknown | Template |
|---|---|---|---|---|
| Passages as loaded | 309 | 373 | 390 | 29 |
| Unreachable from `entry` | 36 | 48 | 38 | 0 |
| ...of these already decided | 29 | 34 | 34 | – |
| ...not yet decided | 7 | 14 | 4 | – |
| Reachable only through a 5-player branch | 1 | 2 | 11 | 0 |
| Dead only by a cross-passage invariant | 2 | 4 | 0 | 0 |
| Branch arms that can never run | 58 | 68 | 67 | 0 |
| en-US keys used only by dead content | 272 (280) | 361 (376) | 324 | 0 |
| fr keys used only by dead content | 66 | 118 | 91 | 0 |
| Passages with `suppress:` that go | 26 of 26 | 26 of 26 | 31 of 31 | 0 |

The figures in brackets add the passages that are dead only by a cross-passage invariant.

- Every passage the map's Notes list for deletion is unreachable, and so are 25 more (listed below). None of
  the 25 is linked from its original Cradle script, except by links the authors had commented out.
- Every `suppress:` entry in the three scenarios sits in a passage that goes. None is left after the
  deletions.
- All 176 computed `${…}` targets in reachable passages resolve statically to a finite set of passage IDs.
  None had to be treated as "reaches anything".
- Most dead branches are 5-player branches. The rest come from `allegianceChanged` (formerly `takereact`),
  a few variables only ever set to their default, and one value never assigned
  (`generationTwoOutcome == "witch"` in Fear of the Unknown).
- The common asset pack has no restext. No asset is referenced only by dead content.
- A reachability walk is cheap enough to be a module check, and exact on these modules without player-count
  knowledge. Finding 5-player branches needs to know which variable holds the player count. Dead code that
  rests on invariants across passages stays a manual finding.

## How it was found

A throwaway C# tool compiled the code repo's `Masterwork.Engine`, `Masterwork.ModuleFormat` and
`Masterwork.Authoring` sources. It loads each module through `ModuleCheckContext` (overrides applied, as
the module checks see it), walks every node with the engine's expression parser, and runs two walks from
the manifest's `entry` (`Setup_01_PlayerCountSelect` in all four modules):

1. **Structural walk.** Follows every `link` and `popup` target, every `goto` (including those inside
   `onclick` and `onclose`), every `include_passage`, and every arm of every `conditional` and `switch`.
   A computed `${…}` target is resolved to every string literal it can produce. A variable in it resolves
   to every value any reachable passage assigns it, including `input` options. A `let` resolves within its
   own passage. This repeats until no new passage is reached.
2. **Pruned walk.** The same, run once for each of `playerCount` 2, 3 and 4, carrying the player count
   from passage to passage. `playerCount` is only assigned in `Setup_01_PlayerCountSelect`, to 2, 3 or 4.
   Variables never set, or only ever set to their declared type's default, are treated as that constant.
   A render-time `goto` that always fires hides the rest of its passage, as the engine does
   (`PassageRenderer` stops rendering, `GameSession` follows the goto). Conditions are evaluated three-valued:
   anything not decidable from these constants counts as possibly taken.

The pruned figures above also assume that a player variable such as `secretMeetingPlayerName` never equals
`playerNameE`, since every name variable is filled from a real player's name. Without that assumption 46
fewer dead arms are found (16, 19 and 11 per scenario), and 3 of the 11 passages
in Fear of the Unknown and 1 of the 2 in The Cost of Disease stay reachable.

Other navigation forms checked against [the spec](https://github.com/GameGhost/Masterwork/blob/main/docs/mws-format-latest.md)
§4.1 *Special Target Sentinels* and §6: `module::entrypoint` and `check_progress` are not used by any
module; `app::gameover` ends the game; layout chrome holds no links.

## Unreachable passages

### Already decided for deletion

All confirmed unreachable.

- **The Cradle start chain**, in every scenario:
  - A Time of War (12): `LOGO`, `TITLE SCREEN`, `PlayerNameIntro`, `NameEntryA`–`E`, `TownNameEntryIntro`,
    `TownNameEntry`, `Start2`, `StoryBook`.
  - The Cost of Disease (14): `LOGO`, `TITLE SCREEN`, `PlayerNameIntro`, `NameEntryA`–`E`, `TCOD-TownName`,
    `NameEntryTownConfirm`, `Start2`, `StoryBook`, and two side passages of the same chain,
    `AltStartPreviews` (tagged `removetemp`) and `NoLink` (tagged `tempremove`).
  - Fear of the Unknown (12): `LOGO`, `TITLE SCREEN`, `IntroNameEntry`, `NameEntryA`–`E`, `NameEntryTown`,
    `NameEntryTownConfirm`, `Start2`, `StoryBook`.
  - `Start2` → `StoryBook` and the old preparations passage are part of this chain, after the town name.
- **The old start passages kept as redirects.** Each scenario has a `Begins-Here` override that only does
  `goto Setup_01_PlayerCountSelect`:
  [ATOW-Preparations](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages-override/ATOW-Preparations.mws.yaml),
  [Preparations-TCOD](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages-override/Preparations-TCOD.mws.yaml) and
  [ScenarioBox-FOTU](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages-override/ScenarioBox-FOTU.mws.yaml).
  Their comment says they serve app builds that pick the start by the `Begins-Here` tag instead of
  `entry:`. Every app release since v0.2.0 reads `entry:` (code-repo commit `8aa4099`), so nothing
  supported needs them. They are counted with the start chain.
- **The Cost of Disease's score chain** (7): `SidestepPageTemporary` → `ScoreEntryP1` → `ScoreEntryP2`–`P5`
  → `WinnerHUB`.
- **The authors' notes** (the subject of [Do the authors' notes become markdown notes kept with the module?](https://github.com/GameGhost/Masterwork-Modules/issues/111)):
  - A Time of War (16): `4Note`, `9Note`, `9note`, `10note`, `11Note`, `12Note`, `14Note`, `NoteFactions`,
    `NoteENDings`, `NoteUtopia`, `SaboNote`, `DECREESLIST`, `VariableList-ATOW`, `ATOW-CommonCode`,
    `Extra Code`, `TWHubExample`.
  - The Cost of Disease (12): `4Note`, `5Note`, `6Note`, `ENDNOTE`, `EvilWolves1Note`, `GoodNote-Goals `
    (with a trailing space in its ID), `HUBExample`, `MWNote`, `NoUni3Note`, `PostUniversity-Notes`,
    `Variable List CoD`, `WinnerHUBproblem`.
  - Fear of the Unknown (19): `4Notes`, `86NoteWrit`, `EasyNamePlayerCode`, `Extracodes`, `F8Note`,
    `FOTU-HUBexamples`, `HELPING`, `LowestJournalEvent`, `NOTEforthissection`, `NoteSpecialBonusName`,
    `NoteonCreature`, `NoteonDracula`, `PrivateNOTES`, `ProperLetterHeading`, `RehabNotes`,
    `S42PCommonCode`, `StandardSign-inPageCode`, `Variable List FnP`, `WhatifWampyre`.
- **`IsolationFalseRev` and `TensionFalseRev`** (Fear of the Unknown).

### Not yet decided

25 more passages are unreachable. Nothing links to any of them, in the module or in the original script.
For four, the script's only link is commented out (`//yield return link(…)`): `Martial1Delay`,
`Martial2Delay`, `ReminderroundEnd`, `ImmortalitySetup`. The official app could not reach them either.

- A Time of War (7):
  [TimeEnd3](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00051-TimeEnd3.mws.yaml) (tagged `OLD`),
  [OUTDATEDFirstPara](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00095-OUTDATEDFirstPara.mws.yaml) (`OLD`),
  [Reign10](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00136-Reign10.mws.yaml) (`Incomplete`),
  [Martial1Delay](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00211-Martial1Delay.mws.yaml),
  [Martial2Delay](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00212-Martial2Delay.mws.yaml),
  [PotentBuyBonus](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00222-PotentBuyBonus.mws.yaml) (`OLD`, links to `xxx`),
  [Rumor6TimeRes](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00233-Rumor6TimeRes.mws.yaml) (`OLD`, links to `XXXXXX`).
- The Cost of Disease (14): nine one-line building cards,
  [Library](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00042-Library.mws.yaml),
  `Gen1Church`, `TheBank`, `Hospital`, `University`, `Church`, `HardwareStore1`, `BookStore3`, `WireService2`,
  `Warehouse4` and `PetStore5` (files 00042–00045 and 00242–00248); and
  [ReminderroundEnd](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00082-ReminderroundEnd.mws.yaml),
  [ImmortalitySetup](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00224-ImmortalitySetup.mws.yaml),
  [TipsnTricks](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00234-TipsnTricks.mws.yaml).
- Fear of the Unknown (4):
  [BattleStringConvert](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00312-BattleStringConvert.mws.yaml),
  [FPYesHub](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00133-FPYesHub.mws.yaml) (tagged `NotConnected`),
  [LiberalIdeaInsert](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00177-LiberalIdeaInsert.mws.yaml),
  [ObsessionFAQ](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00230-ObsessionFAQ.mws.yaml) (tagged `hookup`).

Most are leftovers. Three read as player-facing text an author may have meant to link: `TipsnTricks`
("It is almost never advantageous for all players to take the same route."), `ImmortalitySetup` and
`ObsessionFAQ` ("Common Obsession Clarifications", tagged `hookup`). Deleting them keeps behaviour; whether
any is wanted is an intent question.

### Reachable only through 5-player branches

These are reachable by the structural walk but by no game of 2 to 4 players.

- A Time of War (1): [MonuE](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00232-MonuE.mws.yaml).
- The Cost of Disease (2): [BuildplayE](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00118-BuildplayE.mws.yaml),
  [MWCompleteHubE](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00239-MWCompleteHubE.mws.yaml).
- Fear of the Unknown (11): `BusMeetE`, `Payment1E`, `Payment1NoE`, `Payment1ThanksE`, `Payment2NoE`,
  `Payment2ThanksE`, `PEWitch2PlayerE`, and the fifth player's stat entry `Player5Stats`, `Player5Statsb`,
  `Player5Statsc`, `Player5Statsfin`.

Four more passages in Fear of the Unknown are still reached but only pass through, because their
render-time `goto` always fires for 2 to 4 players:
[Player5StatEntry](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00307-Player5StatEntry.mws.yaml)
(the fourth player's `Player4Statsfin` always links to it; it goes straight to `BattleIntro` when
`playerCount == 4`), [PaymentOrDeathE](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00322-PaymentOrDeathE.mws.yaml),
`Witchwolf1e` and `Witchwolf2e`. Deleting them means retargeting the links that lead into them.

### Dead only by an invariant across passages

The walk cannot prove these, because the proof needs a fact carried between passages, such as "a
player's turn number never exceeds the player count".

- A Time of War:
  - [GunsAnnouncement](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00145-GunsAnnouncement.mws.yaml)
    (B1). Its only link is the `default` of `switch townHallEventTurnCount` in
    [TownHallS1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00109-TownHallS1.mws.yaml).
    Every link into `TownHallS1` requires `townHallEventTurnCount < playerCount`, so after its increment
    the count is 1 to 4 and a case always matches. `GunsAnnouncement` holds 7 keys of its own. Nothing else
    becomes unreachable without it.
  - [Blame5](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00084-Blame5.mws.yaml),
    the fifth player's interrogation. [Blame1c](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00065-Blame1c.mws.yaml)
    reaches it from `case 4` of `switch blameVoteTurn` when `playerCount` isn't 4, but turn 4 only comes
    with 4 players.
- The Cost of Disease: `NewMaster1E`, `NewMaster2E`, `NewMaster3E` and `MWCreationHubE`.
  [NewMHub](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00149-NewMHub.mws.yaml)
  goes to `NewMaster1E` when `newMasterworkPlayerNumber == 4` and it isn't equal to `playerCount`; the
  number counts players from 1, so that needs 5 players.

## Branches that can never be taken

Counted as outermost arms in reachable passages, by the pruned walk with the name assumption.

| Cause | A Time of War | The Cost of Disease | Fear of the Unknown |
|---|---|---|---|
| `playerCount` tests (`== 5`, `> 4`, `>= 5`, `case 5`) | 30 | 40 | 53 |
| `switch playerCount` `default` after cases 2–4 (or an `else` after `== 4`) | 3 | 6 | 2 |
| a name compared with `playerNameE` | 16 | 19 | 10 |
| another fifth-player variable (`releasedSchematicsE`, `spot?InvestigatedByE`, `familyPlotGainedE`, `generationThreeTokenClaimedE`) | 4 | 3 | 2 |
| `allegianceChanged == 1` (formerly `takereact`) | 5 | – | – |
| **Total** | **58** | **68** | **67** |

- **`allegianceChanged`** (B2) is read in five places and never set:
  [AMessenger](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00022-AMessenger.mws.yaml) (twice),
  `AMessenger2`, `TimeTravelintro1` and
  [TakeEventFlag](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00187-TakeEventFlag.mws.yaml).
  `TakeEventFlag` then always passes straight through, and its three keys (`TakeEventFlag_Directive`,
  `TakeEventFlag_Narrative_01`, `_02`) are dead.
- **A value never assigned.** Fear of the Unknown compares `generationTwoOutcome == "witch"` in
  [IsoBricksRes](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00281-IsoBricksRes.mws.yaml)
  and [WallCheck](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00283-WallCheck.mws.yaml),
  but only `"wall"`, `"money"` and `"creature"` are ever assigned. Those arms never run. Whether "witch"
  was meant to be set is an intent question.
- **More 5-player comparisons** found by value: The Cost of Disease compares `joinedFactionE`,
  `hospitalVisitedE` and `achievedImmortalityE` with faction and yes/no keys in 21 places, and Fear of the
  Unknown compares `identifiedE` once; outside the dead arms these variables only ever hold their default.
- **B12, in A Time of War**, needs the invariant "this passage is only entered when…":
  - [TSBarracksPenalty](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00189-TSBarracksPenalty.mws.yaml)
    is only reached from `TakeSides3` when `barracksBuilt == "yes"`, so its outer `else` (to `SeedGUNS`)
    never runs.
  - [SeedGUNS](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00125-SeedGUNS.mws.yaml)
    is only reached when `competitiveBonus` is not 0, and it is only ever set to 0 to 3, so the `default`
    of `switch competitiveBonus` never runs. Its draw `SeedGUNS_3` is never made.
- **Other dead logic.** In [Martial2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00024-Martial2.mws.yaml),
  the popup computes `let passageName` and `let passage`, then repeats the same expression in its
  `target`; neither `let` is read. The end-of-generation popups bind `let title`, `completedRound` and
  `generation` for layout properties (27 such `let`s across the scenarios, from the extractor), but no
  layout and no app code reads them.

## Variables

Session variables only; app-reserved `_` variables are left out. "Dead code" means unreachable passages
and dead arms.

| | A Time of War | The Cost of Disease | Fear of the Unknown | Template |
|---|---|---|---|---|
| Declared, never set nor read | 11: `advisorEventSeen1`, `5`, `9`–`16`, `decreeCountA` | 2: `huntChosenReward`, `vialOutcome` | 3: `LiberalEvent2a_next`, `asylumLump`, `asylumQuestion` | 2: `VarEndingsPassage_next`, `revealStage` |
| Set, never read | 4: `destroyedBuildingPage`, `duelWinnerName`, `famineRelief`, `secretParadoxBonus` | 13: `barventureShown`, `frenzyStarted`, `hospitalSetupNumber`, `prosperityHuntersStarted`, `scoreE`, `sickCount`, `spotALetterNumber`, `spotBLetter`, `spotBLetterNumber`, `spotCLetter`, `spotCLetterNumber`, `universityField`, `universityOutcome` | 12: `blamedPlayerLabel`, `collaborationSucceeded`, `consequenceCount`, `creatureRevengeTaken`, `generationThreeTokenClaimed`, `huntCount`, `liberalEventSeen`, `placeholderSignedIn`, `secondGoal`, `townHallExplanationShown1`–`3` | 2: `demoInputValue`, `demoVoiceFeminine` (showcase inputs) |
| Read only by its own update (`x = x + 1`) | – | – | 4: `smugglingConfessionCountA`–`D` | – |
| Read in live code, never set | 1: `allegianceChanged` | – | – | – |
| Read and set only in dead code, or read only there | `oldManVisited`, `OUTDATEDFirstPara_next`, `sabotageTarget1`, `sabotageTarget2`, `sabotageTargets`, `sabotagedBuilding3`, `utopianExperimentThreshold` | `aideAccepted`, `drawnPlayerName`, `evilHuntersConfronted`, `featuredPlayerName`, `symposiumOutcome`, `refusalTokenPlaced`, `spotALetter`, `winnerName`, `scoreA_submitted`–`scoreE_submitted` | `blameVoteTurn`, `journalHeading1a`–`3`, `letterHeading1a`–`3`, `wall`, `blameVoteStarted`, `blameVoteCountA`–`E` | – |
| Fifth-player variables | 6: `playerNameE`, `blameVoteCountE`, `benevolentDecreeCountE`, `ironFistDecreeCountE`, `releasedSchematicsE`, `remainedSilentE` | 17: `playerNameE`, `achievedImmortalityE`, `hospitalVisitedE`, `investigationCountE`, `joinedFactionE`, `letterCardNumberE`, `masterworkCostKnowledgeE`, `masterworkCostResourceE`, `masterworkFocusE`, `masterworkNameE`, `masterworkNameE_submitted`, `masterworkTypeE`, `scoreE`, `scoreE_submitted`, `spotAInvestigatedByE`, `spotBInvestigatedByE`, `spotCInvestigatedByE` | 21: `playerNameE`, `agilityE`, `strengthE`, `lifeE`, `warriorNameE` (each with `_submitted`), `asylumVisitCountE`, `blameVoteCountE`, `businessmanDebtE`, `creepyRewardClaimedE`, `familyPlotGainedE`, `firstHexLocationE`, `secondHexLocationE`, `generationThreeTokenClaimedE`, `identifiedE`, `obsessionChosenE`, `obsessionNumberE`, `smugglingConfessionCountE` | – |

- The B13 variables are confirmed: `parasecret` is now `secretParadoxBonus`, `famine` is `famineRelief` and
  `duelwinner` is `duelWinnerName`, all set and never read. The "never read" and "never set" notes in
  `renames/03-atow-variables.yaml`, `08-cod-variables.yaml` and `14-fotu-variables.yaml` agree with this
  table.
- Fear of the Unknown's whole blame vote (`blameVoteCountA`–`E`, `blameVoteTurn`) lives only in the
  authors' note `Extracodes`. Only `blameVoteStarted` is set in live code.
- Some fifth-player variables are still set in live code, with nothing reading them for 2 to 4 players
  (`benevolentDecreeCountE`, `ironFistDecreeCountE` in A Time of War; the Fear of the Unknown stat inputs
  inside `Player5Stats…`). They go with the 5-player branches.
- `playerNameE` is set only in the deleted `NameEntryE` and, in A Time of War, in one dead arm of
  [Reign7c](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00312-Reign7c.mws.yaml),
  yet live passages read it in 21 to 33 places per scenario, in dead arms and name lists.

## Seed keys

| | A Time of War | The Cost of Disease | Fear of the Unknown | Template |
|---|---|---|---|---|
| Seeded calls | 125 | 205 | 319 | 7 |
| In unreachable passages | 13 | 0 | 22 | 0 |
| In 5-player-only passages | 0 | 2 | 2 | 0 |
| In dead arms of live passages | 4 (+1 B12) | 7 | 25 | 0 |
| Live draws whose result is never read | 1 | 1 (+1) | 0 | 0 |

- Live draws never used: `SecretParadoxBonus_0` (into `secretParadoxBonus`) in A Time of War, and
  `UniversityIntro_0` (into `universityField`) in The Cost of Disease. `DevastationIntro_0` in
  [DevastationIntro](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00086-DevastationIntro.mws.yaml)
  only feeds `spotALetterNumber`–`spotCLetterNumber`, which are never read, and `Lettercode` reassigns
  `letterCardNumbers` before reading it, so that draw is unused too. The walk finds the first two; the third
  needs following one variable into another.
- No live draw shuffles a list that holds a fifth-player value, so removing 5-player content changes no
  live draw. Each seed key draws on its own (`SessionPrng`), so removing a dead draw moves no other draw.
- Fear of the Unknown has one seed key, `"?"`, used twice in
  [Liberal2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00050-Liberal2.mws.yaml).
  That's for [What naming convention do passage IDs, passage files and seed keys follow?](https://github.com/GameGhost/Masterwork-Modules/issues/104).

## Restext keys and the common asset pack

- en-US keys used only by unreachable passages or dead arms: 272 in A Time of War, 361 in The Cost of
  Disease, 324 in Fear of the Unknown. Of these, 14, 23 and 28 are used only by 5-player arms and passages,
  such as `Blame1c_Choice_Blame_E`, `MWCompleteHubE_Heading` and `Payment1E_Narrative`. The invariant cases
  add 8 keys in A Time of War and 15 in The Cost of Disease.
- fr has far fewer (66, 118 and 91), since most notes were never translated.
- One key is referenced by nothing at all: `Common_VersionOnePointZero` (`v1.0`), in A Time of War and Fear
  of the Unknown, both locales.
- The common asset pack (`mwf-common-assets`) has no restext file. The only asset a dead passage uses
  alone in its module, `image://setup/StartPlayerToken` in `TensionFalseRev`, is also used live by The Cost
  of Disease. Nothing in the pack goes with these deletions.
- No voice track, `audio-map.json` entry or `progress-map.json` entry names an unreachable passage.

## `suppress:` entries

Every `suppress:` entry in the scenarios is in a passage that goes: 26 passages in A Time of War, 26 in The
Cost of Disease, 31 in Fear of the Unknown. The template has none. The 19 `undeclared-variable`
suppressions named in [the unreachable passages comment](https://github.com/GameGhost/Masterwork-Modules/issues/35#issuecomment-7464555423)
are confirmed: `NameEntryA`–`E` in each scenario (15), `TownNameEntry`, `NameEntryTownConfirm` twice, and
`WinnerHUB`. The rest are the naming-check exemptions (`passage-key-role`, `numbered-key`,
`run-numbering`) of the notes and the start chain.

## The items listed on the map

From [Deferred here from #8](https://github.com/GameGhost/Masterwork-Modules/issues/35#issuecomment-7433431958):

| Item | Finding |
|---|---|
| Crossroads, verification, Warden's reward, The Secret to Immortality (one-time events with no gate) | All reachable and live: not dead content. They belong to [One-time events with no gate: once per game or once per player?](https://github.com/GameGhost/Masterwork-Modules/issues/110). The flags are now `identifiedA`–`D` and `creepyRewardClaimedA`–`D`. |
| 5-player branches (B28: `nameE`, `Blame5`, `MonuE`, `players == 5`) | Confirmed. `nameE` is `playerNameE`, `players` is `playerCount`. `MonuE` is reachable only through a 5-player arm; `Blame5` only by the turn invariant. Counts above. |
| B1 `GunsAnnouncement` | Confirmed dead, by the turn invariant in `TownHallS1`. A plain walk reaches it. |
| B2 `takereact` | Confirmed: now `allegianceChanged`, read 5 times, never set; 5 arms dead. |
| B12 `TSBarracksPenalty`, `SeedGUNS` | Confirmed: the outer `else` and the `default` are dead, by entry conditions. |
| B13 `parasecret`, `famine`, `duelwinner` | Confirmed: `secretParadoxBonus`, `famineRelief`, `duelWinnerName` are set and never read. |
| Fear of the Unknown `Extracodes` | Confirmed unreachable. It links to `Blame2`–`Blame5` and `BlameResolve`, none of which exists in this scenario. |
| Fear of the Unknown `NoteSpecialBonusName` | Confirmed unreachable. |

From [the unreachable passages comment](https://github.com/GameGhost/Masterwork-Modules/issues/35#issuecomment-7464555423):
confirmed, with three corrections. The town-name passages differ by scenario (`TownNameEntryIntro` and
`TownNameEntry`; `TCOD-TownName` and `NameEntryTownConfirm`; `NameEntryTown` and `NameEntryTownConfirm`).
The chain continues past the town name to `Start2`, `StoryBook` and the old preparations passage, and The
Cost of Disease adds `AltStartPreviews` and `NoLink`. The 19 suppressions match.

## What this means for deleting as a mechanical change

Inputs for [How are mechanical changes applied and verified?](https://github.com/GameGhost/Masterwork-Modules/issues/103):

- **Replay renders every passage alone** from the initial state (`docs/renames.md`, *record*). A deleted
  passage is missing from that half of the trace, so replay must expect it.
- **The initial state has `playerCount = 0`.** Rendered alone, a passage takes its `switch playerCount`
  `default` and any `else` after `playerCount == 4`. Deleting those 11 arms changes that half of the trace,
  even though no game can take them. The walks themselves are unaffected.
- **State lists every session variable.** Deleting a variable declaration removes a line from every step,
  even when nothing ever set it.
- Deleting dead arms that hold seeded draws moves no other draw, since each key draws on its own.

## Is a reachability walk cheap enough to be a module check?

Yes. Facts:

- **Cost.** The throwaway tool, with several repeated passes, two walk modes and all the reporting above,
  takes about 5 seconds for the largest module, most of it start-up. One structural walk is a single pass
  over the passages already parsed by `ModuleCheckContext`. A check fits `IModuleCheck` as the existing
  ones do (`src/Masterwork.Authoring/Checks/`): it reports per passage, so `suppress:` works for a passage
  kept on purpose.
- **Precision, structural walk.** On these four modules it reports exactly the unreachable passages listed
  above. Every computed target resolved to string literals, through at most a variable or a shuffled
  array literal, so there were no false findings. The resolution over-approximates (every value a variable
  is ever given), so it can miss an unreachable passage but never call a reachable one unreachable, as long
  as every target resolves.
- **What it must treat as reached without proof.**
  - the manifest's `entry`, and any passage tagged `Begins-Here` (the engine's fallback, and the target of
    `module::entrypoint` from an asset-pack flow);
  - `include_passage` targets;
  - any computed target it can't resolve to literals: string concatenation, a free text `input`, a value
    built from restext. None exists today; the check would have to report it, or give up on the module.
- **Player-count pruning** finds the 14 passages and most of the ~190 dead arms above, but needs to know
  which variable holds the player count. The manifest gives the range (`info.players-min`, `players-max`)
  but not the variable. That would be a check option in the project file.
- **What stays manual.** Dead code that rests on facts carried between passages: turn counters bounded by
  the player count (`GunsAnnouncement`, `Blame5`, `NewMaster1E`–`3E`), entry conditions (B12), "a name
  variable never equals `playerNameE`", and values a variable is never given (`"witch"`). A value-set
  analysis catches the last kind cheaply; the others need more.
- **`__UNREACHABLE__` link targets** (the extractor's placeholder when `onclick` should always `goto`):
  4 in The Cost of Disease and 4 in Fear of the Unknown. The walk proves `RefusalEvent`'s four and
  `Payment1NoB`'s always preempted. `Payment1NoC`, `Payment1NoD` and `LiberalEvent2ab` are preempted only
  given facts from other passages (who reaches them, and `liberalEventChoice` being `"taxes"` or
  `"nationalist"`). A check could warn on the ones it can't prove.

## Also found

- The override fold hides 31 base files that never load (10, 11 and 10 per scenario), such as
  `a-time-of-war/passages/00260-ATOW-Preparations.mws.yaml`. They go with
  [How do template-derived passages stay in step once overrides are folded in?](https://github.com/GameGhost/Masterwork-Modules/issues/109)
  and the fold.
- [SmugConsequence](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00090-SmugConsequence.mws.yaml)
  reuses the `let` name `_rnd_smugglingConfession` for a text draw and, inside a link's `onclick`, for a
  passage draw. It works, since the `onclick` `let` is evaluated before the target, but a flow-insensitive
  walk sees restext URIs as possible targets.

## Sources

- Modules at `main` (`8faa1e3`): `a-time-of-war`, `cost-of-disease`, `fear-of-the-unknown`,
  `my-fathers-work-template`, `mwf-common-assets`, `renames/*.yaml`, each scenario's `.source/*.cs`.
- GameGhost/Masterwork at `release/1.1` (`100e1c9`): `docs/mws-format-latest.md` (§4.1, §5, §6),
  `docs/renames.md` (*record*, *replay*), `src/Masterwork.Authoring/Checks/`,
  `src/Masterwork.Engine/Rendering/PassageRenderer.cs` (render-time `goto`),
  `src/Masterwork.Engine/Session/SessionPrng.cs`, `src/Masterwork.App.Shared/Services/LoadedModuleContent.cs`
  (`entry:` over `Begins-Here`), `src/Masterwork.Extractor/V2Serializer.cs` (`__UNREACHABLE__`, the
  end-of-generation `let`s).
- [Triage source bugs documented by the myfathersworkapp port](https://github.com/GameGhost/Masterwork-Modules/issues/8)
  for B1, B2, B12, B13 and B28.
