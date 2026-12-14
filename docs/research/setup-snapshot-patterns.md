# One-time setup and snapshot patterns in the modules

Research for [What one-time setup and snapshot patterns do the modules use?](https://github.com/GameGhost/Masterwork-Modules/issues/100),
part of [Module logic review and simplification](https://github.com/GameGhost/Masterwork-Modules/issues/35).
Seed: [Timeline snapshot cleanup and labelling — wayfinder seed](https://github.com/GameGhost/Masterwork-Modules/issues/37).

This note gives facts and what they suggest. It decides nothing.

## Method

- Sources: the four modules on `main` (A Time of War, The Cost of Disease, Fear of the Unknown, and the
  template), loaded as the app loads them: `passages-override/` replaces passages, and
  `*.overrides.restext` overrides restext. Engine behaviour comes from
  [`GameSession.cs`](https://github.com/GameGhost/Masterwork/blob/main/src/Masterwork.Engine/GameSession.cs),
  [`docs/engine.md`](https://github.com/GameGhost/Masterwork/blob/main/docs/engine.md) and
  [`docs/mws-format-latest.md`](https://github.com/GameGhost/Masterwork/blob/main/docs/mws-format-latest.md) §6.
- Live content only. The passages that
  [the dead-content research](https://github.com/GameGhost/Masterwork-Modules/blob/research/dead-content/docs/research/dead-content.md)
  found unreachable (36 / 48 / 38 / 0) are left out, as are dead branches of `if` arms. Passages that are
  only ever pulled in by `include_passage` are counted with the passage that includes them.
- A static pass used the engine's own parser. It walks every passage's nodes, inlines includes, and
  records each link, popup and goto: whether it snapshots, its label, and what its action writes or draws.
- A harness then played 200 random games per module on the real `GameSession`. It tested rewind
  (step back n, step forward n, compare state), stepping back over a round change, redraws on re-arrival,
  and the labels the timeline shows. All 800 walks finished with no engine error; 193 of 200 Fear of the
  Unknown walks and all others reached game over.
- The scripts were throwaway and are not in any repo.

"State-free" below means a snapshotting step whose action and landing render change no session
variable. "Hub" means a passage with a `hub` layout.

## The answer in short

- Every scenario uses the same setup shape: a **hub setup popup** that shows on arrival, guarded by a
  flag. 43 of 67 scenario hubs have one. Most flags are cleared again by an explanation page, so the popup
  re-shows on purpose.
- Nine of those popups write state and are **accepted in place**. The accept is not a timeline entry, so
  rewind across it is not exact (29 mismatches in 600 walks, all at these popups).
- B31 in TakeSides is fixed. One **B31-like redraw is still live**: Peace2 draws on every arrival, and
  Peace3 reads the value.
- About **two thirds of snapshot steps change nothing** (69% / 65% / 67% in play). Most show a single
  button. They form 112 runs of two or more such steps.
- **No module uses an explicit snapshot label.** 123 landing passages fall back to their raw passage ID,
  9 to 16% of timeline entries in play. Labels also repeat: 48 labels cover 118 different passages.
- **Rounds never get skipped** when stepping back. Each round has its own hub, and the round change is a
  snapshotting popup on the old hub.

## Counts per module

| | A Time of War | The Cost of Disease | Fear of the Unknown | Template |
|---|---|---|---|---|
| Live passages | 270 | 290 (+29 included-only) | 321 (+20 included-only) | 29 |
| Hubs | 24 | 22 | 21 | 4 |
| Live passages on a cycle | 182 | 194 | 261 | 20 |
| Edges (links, popups, gotos in actions) | 543 | 589 | 881 | 78 |
| Snapshot edges | 512 | 555 | 850 | 17 |
| Non-snapshot edges | 31 | 34 | 31 | 61 |
| Snapshot edges whose action writes | 213 | 264 | 503 | 4 |
| State-free snapshot edges | 299 | 291 | 347 | 13 |
| Hubs with a setup popup | 17 | 14 | 12 | 0 |
| In-place popups (all auto-display) | 23 | 56 | 24 | 0 |
| Explicit snapshot labels | 0 | 0 | 0 | 0 |
| Checkpoints | 0 | 0 | 0 | 1 |

The non-snapshot edges are the setup name chain, the countdown "Start Bidding" and "Start Voting" popups,
the `game_complete` popups, the scoring gotos, and two links in The Cost of Disease (see below). The
template's are mostly its demo links. Its one checkpoint is in
[Demo_Well](https://github.com/GameGhost/Masterwork-Modules/blob/main/my-fathers-work-template/passages/Demo_Well.mws.yaml).

## One-time setup: the variants

### 1. Hub setup popup, guarded by a flag

The main pattern. A popup with `auto_display` shows on the hub. Its content sets a flag, and the popup's
`if` tests that flag, so it shows once. Usually a loop page (an explanation the player opens from the
hub, which links back) clears the flag, so the popup shows again on the next arrival.

| | Hubs with one | Flag-guarded | Always shows | Other |
|---|---|---|---|---|
| A Time of War | 17 of 24 | 14 | 3 (TakeSides3, Warning2, Warning3) | |
| The Cost of Disease | 14 of 22 | 10 | 3 (GloomyGothic3, Prosperity3b, University1) | 1 depends on an event (University3) |
| Fear of the Unknown | 12 of 21 | 11 | 1 (Tension2) | |

Examples of flag and clearer:
[Peace1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00044-Peace1.mws.yaml)
sets `worldConquestStarted`;
[HowtoWar](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00071-HowtoWar.mws.yaml)
is the explanation page for the Peace hubs.
[Martial1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00023-Martial1.mws.yaml)
sets `martialLawStarted`.
In The Cost of Disease, Fever1 and Fever3 are cleared by the creepy-track and sanity-track pages. In Fear of
the Unknown,
[TownHallExplanation](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00228-TownHallExplanation.mws.yaml)
and its siblings clear the flags.

Loop pages, where every exit goes back to the hub that links to them:

- A Time of War: HowtoWar, ParadoxExReminder, UniGen3, OutpostExplain, ATimeMachineRepaired, ATOW-Church,
  Stasis, TriggerParadox, CrownCons, 1stCrownCons.
- The Cost of Disease: HereditaryDiseaseComplete, HospitalDefine, Barventures, MWTokenResolve,
  AngryMobStorybook, Trigger35Points.
- Fear of the Unknown: TownHallExplanation, BattleDomeExplanation, HuntExplanation, Guilt, 35Fortune,
  35Misfortune, and FOTU-Church.

Most loop pages write something, often just clearing a setup flag.

### 2. The same popup, accepted in place with writes

Nine of these hub popups write session state in their content and are accepted with Okay and no target.
They are A Time of War's Martial1 and Peace1; The Cost of Disease's
[Hospital1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00003-Hospital1.mws.yaml),
Devastation1, University1 and Prosperity1; and Fear of the Unknown's
[Foreign](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00011-Foreign.mws.yaml),
Creature and Privatized. Their `xStarted` flags come from the source scripts' passage-named variables
(see `renames/03-atow-variables.yaml` for A Time of War).

The engine commits an in-place accept without a snapshot or re-render. So the timeline entry for the hub
holds the state from before the accept. Stepping back and then forward re-renders the hub from that state:
the popup shows again and its writes are gone until the player accepts it again.

### 3. Draw once, with a draw-if-empty guard

A draw inside a guard that only runs while the target is still empty:

- [TakeSides](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00005-TakeSides.mws.yaml):
  `startPlayerName == ""`. This is the B31 fix
  ([c96e0c3](https://github.com/GameGhost/Masterwork-Modules/commit/c96e0c3)).
- [Fever1](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00002-Fever1.mws.yaml):
  `startPlayerName == ""` ([1060db9](https://github.com/GameGhost/Masterwork-Modules/commit/1060db9)).
- [Mania](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00005-Mania.mws.yaml):
  `suspicionMarkerSpace == 0` ([30b04d9](https://github.com/GameGhost/Masterwork-Modules/commit/30b04d9)).
- A related form is the `_next == ""` or `== 0` target guard, as in
  [Diseases2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00225-Diseases2.mws.yaml)
  and
  [Payment1Hub](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00164-Payment1Hub.mws.yaml).

All three draw-once guards were added as fixes after extraction.

### 4. Prompt popups shown once

An input popup that shows until its `x_submitted` flag is set, then loops back to its own passage with a
snapshot: 2 / 6 / 17.

### 5. Per-round resets on the hub

Top-level `assign`s on a hub that reset round state. They re-run on every arrival, not only once per round.
Examples: Martial2 and Martial3 `sabotagedPlayerName`, TakeSides2 `townHallEventActive`, TimeTravel
`blameOutcome`, Creature2 and Creature3 `businessmanBargained` and `ballAndChainBought`, Foreign
`blameVoteStarted`, and
[Tension](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00020-Tension.mws.yaml)
`tensionHubVisited`. Every hub also assigns a constant `round`.

Intro passages that reset flags once, off any cycle:
[PeaceIntro](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00042-PeaceIntro.mws.yaml),
TimeTravelintro1 and Hospitalintro.

### 6. Draws on entry

Own draws, not counting those pulled in by includes:

| | Render `assign` | ...on a hub | Render `let` |
|---|---|---|---|
| A Time of War | 50 | 7 | 21 |
| The Cost of Disease | 88 | 3 | 40 |
| Fear of the Unknown | 111 | 2 | 61 |
| Template | 0 | 0 | 7 |

In A Time of War, 20 of the 50 render assigns are on a cycle. It also has 29 draws in popup-content `let`s
and 6 in actions. Includes add 67 draws in The Cost of Disease and 1580 in Fear of the Unknown. The Fear of the Unknown ones
are cosmetic (letter, journal and date picks).

A draw re-runs whenever its passage renders on a new arrival, with a new draw number. On rewind it gives the
same value, because the engine restores the draw counts.

### Re-runs on re-render, rewind and hub revisit

- **Rewind is exact** for draws and assigns. In 600 scenario walks, 9,642 back-then-forward checks gave 29
  mismatches. All 29 were straight after an in-place setup popup (variant 2). The template had 0 of 985.
- **Hub revisit re-runs everything** on the hub. This is fine for guarded popups and per-round resets. It
  is not fine for an unguarded draw that a later passage reads.
- **[Peace2](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00045-Peace2.mws.yaml)
  is a live B31-like case.** It draws `peaceWeaponTokenCount = rand_between(1, 2, "Peace2_0")` on every
  arrival, with no guard.
  [Peace3](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00046-Peace3.mws.yaml)
  reads it. In the walks, Peace2 was re-entered 28 times in the same round, and the value changed 14 times.
- Event pages also redraw per visit, which looks intended:
  [Barventures](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00027-Barventures.mws.yaml)
  (changed on 12 of 18 re-entries),
  [HospitalVisitCheck2](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00131-HospitalVisitCheck2.mws.yaml)
  (9 of 13),
  [AngryMobStorybook](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00215-AngryMobStorybook.mws.yaml)
  (5 of 12), and Fear of the Unknown's S4Con3 (5 of 12). A Time of War's TownHallS1, the RumorD pages,
  TimeWarp and ReignHUB draw per visit too.

## Snapshots

### State-free steps

Of the state-free snapshot edges (299 / 291 / 347 / 13):

| | A Time of War | The Cost of Disease | Fear of the Unknown | Template |
|---|---|---|---|---|
| Single action on screen | 189 | 193 | 239 | 5 |
| Hub to loop page | 32 | 16 | 18 | 0 |
| Loop page back to hub | 12 | 6 | 6 | 0 |
| From a choice screen | 66 | 76 | 84 | 8 |
| Runs of 2+ single-action steps | 35 (117 steps) | 36 (107) | 41 (178) | 1 (2) |

The longest runs are The Cost of Disease's
[BuildingsEnd](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00074-BuildingsEnd.mws.yaml)
to
[LycanthropicMessage](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00128-LycanthropicMessage.mws.yaml)
(12 steps), Fear of the Unknown's
[S4Jail1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00027-S4Jail1.mws.yaml)
to
[PEExplanation2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00231-PEExplanation2.mws.yaml)
(10), and A Time of War's
[ResistSides](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00039-ResistSides.mws.yaml)
to
[PeaceDiscard](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00240-PeaceDiscard.mws.yaml)
(7).

In play:

| | A Time of War | The Cost of Disease | Fear of the Unknown | Template |
|---|---|---|---|---|
| Timeline entries per game (mean) | 89 | 98 | 120 | 9 |
| Snapshot steps that change nothing | 69% | 65% | 67% | 80% |
| ...of those, with one choice on screen | 8,417 of 12,187 | 8,300 of 12,596 | 10,248 of 15,851 | |
| Hub, page, same hub, all state-free | 560 (20 distinct) | 547 (13) | 697 (19) | |

### Labels

The default label is the landing passage's title and subtitle, else its raw passage ID. No passage uses an
explicit `snapshot:` label.

| | A Time of War | The Cost of Disease | Fear of the Unknown | Template |
|---|---|---|---|---|
| Live passages with no title | 47 | 56 | 49 | 5 |
| Snapshot landings labelled with a raw ID | 40 | 47 | 36 | 0 |
| Timeline entries with a raw-ID label, in play | 16% (2,888 of 17,755) | 14% (2,839 of 19,687) | 9% (2,236 of 24,027) | 0 |
| Labels shared by more than one passage | 15 over 33 passages | 14 over 30 | 19 over 55 | |
| Labels built from a template | 13 | 21 | 27 | |
| Consecutive entries with the same label, in play | 18 | 147 | 450 | |

Raw-ID examples: A Time of War's TownHallS1, RumorD1–6, Reign1–8, ReignHUB, Blame1–4 and Scoring. The Cost
of Disease's Buildplay A–D, NewMaster1A–D, the Hubertus and MW pages, and Scoring. Fear of the Unknown's
AsylumTest1, the Payment and PaymentOrDeath pages, the Witchwolf pages, and Scoring.

Shared-label examples: "Service Required" on
[BarracksSimple1](https://github.com/GameGhost/Masterwork-Modules/blob/main/a-time-of-war/passages/00157-BarracksSimple1.mws.yaml)
to 3; "BID" and "VOTE" three or four times each; "What Type of Glorious Creation" on NewMaster2A–D; "Agility
Confirmed" on
[Player1Stats](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00218-Player1Stats.mws.yaml)
to Player4Stats.

A hub's label also repeats within a round. About 99% of snapshot arrivals at a hub were the same hub again
in the same round (3,338 of 3,362; 4,132 of 4,154; 5,099 of 5,122).

### Rounds and stepping back

- Every scenario round has its own hub passage, with Early, Middle and Late variants. Each hub assigns a
  constant `round`.
- A round ends with an end-of-round popup or link on the hub. It snapshots and sets `_ProgressRound` in its
  `onclose`. The walks saw 1,800 / 1,800 / 1,788 round changes, none of them in place.
- A new round's hub is a new timeline entry, labelled with the new hub's title.
- Stepping back from a round's first screen always landed on the old round's hub, as it was before the
  end-of-round popup. **No round was ever skipped.**
- One exception, still in the old round: The Cost of Disease's
  [JoinedAlready](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00211-JoinedAlready.mws.yaml)
  links to Devastation2 and
  [Devastation3](https://github.com/GameGhost/Masterwork-Modules/blob/main/cost-of-disease/passages/00032-Devastation3.mws.yaml)
  with `snapshot: false`. So the arrival at that hub is in place, and back shows JoinedAlready (3 cases).
- The template's round-selector links use `snapshot: false` for the demo. There, back skipped rounds in
  702 of 1,076 cases. This is the template, not a scenario.

## What the facts suggest

These are leads for the grilling tickets, not decisions.

- **Snapshot rule.** Round skipping is not a problem in the scenarios, so a rule does not need to guard
  against it. The noise is volume: two thirds of entries change nothing, mostly single-button steps,
  hub-and-back loops, and runs up to 12 long. Marking these `snapshot: false` by hand is possible today. A
  rule such as "snapshot only when state changes or the player chooses" would need engine support, as would
  collapsing a run of passages into one timeline entry.
- **Labels.** Explicit labels exist in the format but are unused. Raw-ID fallbacks (123 passages) and shared
  labels (118 passages) could be fixed in content with titles or `snapshot:` strings. Repeated hub labels
  within a round may need a different display, not new content.
- **Standard setup pattern.** The modules already converge on two shapes. Shown-once explanations use a
  guarded `auto_display` popup. Values that must stay fixed use a draw into a session variable with a
  draw-if-empty guard, or a draw on an intro passage off any cycle. A "run once" format feature would
  replace the hand-written guards, but the guards work today.
- **In-place setup popups with writes** are the one place rewind is not exact. Either the content could
  give these popups a target that snapshots, or the engine could record an in-place accept.

### Possible new tickets

- Peace2 redraws `peaceWeaponTokenCount` on every arrival, and Peace3 reads it (like B31).
- Rewind is not exact across an in-place accept of a popup that writes (nine hubs).
- JoinedAlready reaches Devastation2 and Devastation3 with `snapshot: false`, so a hub arrival is not a
  timeline entry.
- No module uses explicit snapshot labels, and 123 landings show a raw passage ID.
