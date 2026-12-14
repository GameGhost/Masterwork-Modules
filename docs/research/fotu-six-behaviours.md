# Fear of the Unknown: six behaviours the other port changed

Research for [Fear of the Unknown: verify six behaviours the other port changed](https://github.com/GameGhost/Masterwork-Modules/issues/41),
under the map [Module logic review and simplification](https://github.com/GameGhost/Masterwork-Modules/issues/35).

The other fan port ([vdepagter/myfathersworkapp](https://github.com/vdepagter/myfathersworkapp), CC BY-NC 4.0)
lists six Fear of the Unknown behaviours it changed from the original script. This note checks each one
against the Cradle script and against our passages as they load. It decides nothing. For each item it
says what the facts suggest in the map's terms: an **intent change** (the design intent is evident and
the script or the extraction contradicts it), behaviour to keep, or dead content.

## Method

- **Source:** [FearoftheUnknown_Eng_v15.cs](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs)
  (the Cradle script), read at the lines cited.
- **Our passages** at `main`, with the current renamed variable names. No passage in these six items
  has an override in `passages-override/`, so the passages are as they load.
- **Engine checks:** a throwaway harness over `Masterwork.Engine` and `Masterwork.Authoring` loads the
  module in `en-US`, starts a session at a chosen passage with a chosen state, and clicks through. It
  ran 1,000 seeds for the Essential Salts choice and 500 battles per stat set. It isn't committed.
- **Round numbers.** Each era has its own three round numbers. Generation III runs Isolation (10–12)
  or Tension (13–15) after the Foreigners, and Privatized (16–18) or Liberal (19–21) after the
  Creature. So round 21 is the last round of the Liberal path.

## Summary

| Item | Our passages match the source? | Reported behaviour real? | What the facts suggest |
|---|---|---|---|
| 1. Essential Salts, everybody refuses | Yes | Yes: about half the time, play jumps to the round-21 hub | Intent change |
| 2. The Expedition after the last round | Yes | Yes: round 21 says another expedition is coming | Intent change |
| 3. The Obsession penalty in Tension | Yes | Yes: the final penalty shows when the family did *not* steal | Intent change |
| 4. TenseConfirm with no overtake | Yes | Yes, and worse: the "move the mob" text never shows at all | Intent change |
| 5. The battle | **No**: an extraction mistake | Yes in the source; ours is worse: the battle is one attack | Intent change, details for the maintainer |
| 6. Dead witch branches | Yes | Yes: `"witch"` is never assigned, in the source or ours | Dead content, already in the unreachable-content ticket |

## 1. Essential Salts, everybody refuses

**Where.** [ExpYes](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00052-ExpYes.mws.yaml)
leads to [EssentialSalts](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00112-EssentialSalts.mws.yaml)
when the creature is killed at the end of round 19 or 20. That leads to
[EssentialSalts1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00336-EssentialSalts1.mws.yaml),
where the players choose.

**Source.** "If all players refuse" picks once per game, at random, between `EssentialSaltsNo` and
`Liberal3` ([L35369](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L35369)).
`EssentialSaltsNo` then routes by round: round 19 to `LiberalEvent3`, otherwise to `LiberalEvent` or
`LiberalTaxes` ([L35440](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L35440)).
`Liberal3` is the round-21 hub.

**Ours.** The same: `EssentialSalts1_next2` draws `["EssentialSaltsNo", "Liberal3"]`, and
[EssentialSaltsNo](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00337-EssentialSaltsNo.mws.yaml)
routes as the source does.

**Engine.** Clicking "If all players refuse" over 1,000 seeds:

| Round | `EssentialSaltsNo`, then the round's event | `Liberal3` (sets round 21) |
|---|---|---|
| 19 | 518 (to `LiberalEvent3`) | 482 |
| 20 | 518 (249 to `LiberalEvent`, 269 to `LiberalTaxes`) | 482 |

**What the jump skips.** From round 19 it skips the rest of round 19's event chain
(`LiberalEvent3` to `LiberalEvent3Resa`), the whole round-20 hub
([Liberal2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00050-Liberal2.mws.yaml))
and its event. From round 20 it skips round 20's event. Either way the app shows the Late Years hub
while the table is in an earlier round. The players also miss `EssentialSaltsNo`, which is a reward
(lose 1 Creepy, gain 1 Ingredient) and the only refusal text.

**Facts suggest.** An intent change. The script's own `EssentialSaltsNo` shows the intended
continuation by round, and the jump puts the app out of step with the table. The other port keeps the 50/50
and lets the no-reward half continue the story. Whether the no-reward half should stay at all is a
detail the maintainer settles.

## 2. The Expedition after the last round

**Where.** [ExpNo](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00053-ExpNo.mws.yaml),
after a failed hunt. Expeditions follow round 16 on the Privatized path, and rounds 19, 20 and 21 on
the Liberal path while the creature lives
([Liberal3](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00051-Liberal3.mws.yaml)
sends round 21 to `Expedition1`).

**Source.** The popup text branches on `round == 16` only
([L8288](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L8288)).
Round 16 gets "return all Hunt tokens to the Scenario box". Every other round, 21 included, gets
"place the tokens again … there will be another expedition at the end of this round"
([L8446](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L8446)).
The navigation already treats round 21 apart: it goes to `LiberalBonus`, the ending.

**Ours.** The same. Both popups also carry the source's dead target arms (the round-16 popup tests 19
and 20; the other tests 16).

**Engine.** ExpNo at round 21 shows the "another expedition" text and then lands on `LiberalBonus`.
Rounds 19 and 20 show the same text and go on to the next round's event, which is right for them.

**Facts suggest.** An intent change. The script already holds the right text for the case where no
expedition follows (round 16, and `ExpYes`'s "Collect and return all Hunt tokens"). Round 21 is the last
round, and the target already ends the game there.

## 3. The Obsession penalty in Tension

**Where.** In the Tension era,
[ConsequencesTense](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00084-ConsequencesTense.mws.yaml)
counts three outcomes into `tensionBadOutcomeCount` and `tensionGoodOutcomeCount`. (A fourth count sits
in `86NoteWrit`, which is unreachable.) More bad than good is the bad path, so the bad count is 2 or 3
there and 0 or 1 on the good path. On the bad path,
[TenseEventBad2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00118-TenseEventBad2.mws.yaml)
draws `obsessionPenaltyVP` (4–6), and the players vote to steal.
[TenseEventBad2b](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00314-TenseEventBad2b.mws.yaml)
and [2PTenseEvent1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00345-2PTenseEvent1.mws.yaml)
both say the consequence of **stealing** is the penalty.

**Source.** Three places use the bad count:
- The steal choice in `TenseEventBad2Res` sets it to 0 ([L36005](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L36005)).
  The 2-player steal choice doesn't ([L36300](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L36300)).
- The round-15 hub shows an "Obsession Penalty" card when it is 0 ([L15313](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L15313)).
- The final Obsession resolution shows the penalty when it is above 1 ([L25348](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L25348)).

**Ours.** The same, in [TenseEventBad2Res](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00342-TenseEventBad2Res.mws.yaml),
[2PTenseEvent2](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00346-2PTenseEvent2.mws.yaml),
[Tension3](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00127-Tension3.mws.yaml)
and [PEWitchEnding](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00217-PEWitchEnding.mws.yaml).

**Engine.** Driven through the vote, then rendering Tension3 and PEWitchEnding with the result:

| Case | Tension3 card | PEWitchEnding penalty line |
|---|---|---|
| 3–4 players, voted to steal | shown ("lose 6VP") | **not shown** |
| 3–4 players, voted against | not shown | **shown** |
| 2 players, chose to steal | **not shown** | shown |
| 2 players, chose not to steal | not shown | **shown** |
| Good path, 0 bad outcomes (no vote, no draw) | **shown, "lose 0VP"** | not shown |
| Good path, 1 bad outcome | not shown | not shown |

So the final penalty is inverted for 3–4 players, and always applies for 2 players. The hub card
agrees with the vote text for 3–4 players, but misses the 2-player steal and wrongly shows on an
all-good path, with a penalty that was never drawn (the source prints its unset variable there; ours
prints 0).

**Facts suggest.** An intent change. The vote text in both player-count versions states the intent:
stealing brings the penalty. The other port ties the penalty to a "stole" flag. A flag set by both
steal choices would serve both places; the shape is an implementation detail.

## 4. TenseConfirm at the end of the Early Years

**Where.** The round-13 hub [Tension](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00020-Tension.mws.yaml)
has a card: if the Angry Mob ever overtakes the Romani token, click to resolve the Special Event. Its
end-of-round popup goes to [TenseConfirm](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00128-TenseConfirm.mws.yaml)
until the event is resolved (`tensionConfirmed == 0`), else to `ConsequencesTense`.

**Source.** TenseConfirm sets `ten = 1` and branches on `eor`
([L15385](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L15385)):
- `eor == 0`: "Remove the Romani token. The Mob Marker stays where it is until the end of the round",
  then return to the hub.
- otherwise: "Move the Mob Marker to the Romani token's space, then remove the token", then
  `ConsequencesTense`.

`eor` is set to 1 only by the hub, and only once `ten == 1`
([L4033](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L4033)).
Every way into TenseConfirm requires `ten == 0`. So TenseConfirm always runs with `eor == 0`.

**Ours.** The same, with `tensionConfirmed` and `tensionHubVisited`.

**Engine.** Both cases take the same path: Tension → TenseConfirm (remove the token; the mob stays until
the end of the round) → Tension → End of Round again → ConsequencesTense. With no overtake, the players
press End of Round, are told the mob stays put "until the end of the round" that just ended, go back to
the hub, and press End of Round a second time. The "move the mob to the Romani token" text never shows.

The other port describes this as a second click before the "move the mob" branch. In our passages, and
by the reading above in the source too, that branch is never reached at all. It is dead by an
invariant across passages, which is why the unreachable-content walk didn't list it.

**Facts suggest.** An intent change. The two branches' texts and targets show the intent plainly: an
overtake mid-round freezes the mob and returns to the hub; reaching the end of the round without one
moves the mob onto the token and goes on to the consequences.

## 5. The battle

**Where.** The Privatized path ends in the Battledome:
[ENTERTHEBATTLEDOME](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00176-ENTERTHEBATTLEDOME.mws.yaml),
stat entry, [BattleIntro](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00225-BattleIntro.mws.yaml),
then [BattleChecks](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00226-BattleChecks.mws.yaml)
and [BattleStart](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00224-BattleStart.mws.yaml)
in a loop, to [BattleEnd](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00227-BattleEnd.mws.yaml).
[BattleDomeExplanation](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00232-BattleDomeExplanation.mws.yaml)
tells players that only one warrior will exit and the last one remaining gains 9VP.

**Source.**
- BattleIntro sets the end condition: `battlecount = players - 1`
  ([L26011](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L26011)).
- BattleChecks lists **every** warrior, shuffles, and takes the first as attacker and the second as
  defender. The lines that would drop destroyed warriors are commented out
  ([L26066](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L26066)).
- BattleStart counts an elimination whenever the defender is hit and its life is 0 or less, including
  a warrior already destroyed. The battle ends when the count reaches `battlecount`
  ([L25921](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L25921)).
- BattleEnd names the last attacker as the winner, whatever its life.
- Warrior names get a `_1`…`_5` suffix ([L25686](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L25686)),
  so two players can give the same name.

**Ours differs from the source in two ways, both from extraction:**
- BattleIntro has `battleWarriorLimit = battleWarriorLimit - 1`, not `playerCount - 1`. Nothing else
  sets `battleWarriorLimit`, so it is `-1`, and `eliminatedWarriorCount >= battleWarriorLimit` is true
  after the first attack. This is in the initial extraction. It is the only assignment in the three
  scripts where `int.Parse` reads a different variable from the one assigned.
- The warrior name input stores the name with no suffix. Two warriors with the same name both match
  the first `warriorName` comparison.

**Engine.** 500 battles per row, 3 players unless noted. "Source's limit" sets the limit as the source
would, to show the source's own behaviour through our passages.

| Stats | Limit | Attacks | Winner is the first attacker | Winner already destroyed | 2+ warriors still standing |
|---|---|---|---|---|---|
| A 10/6/12, B 5/4/8, C 0/3/5 (agility/strength/life) | as shipped | always 1 | 500 | 0 | 500 |
| same | source's (2) | 2–11, mean 5.2 | 0 | 66 | 312 |
| C entered with 0 life | as shipped | always 1 | 500 | 155 | 500 |
| same | source's (2) | 2–11, mean 4.4 | 0 | 81 | 289 |
| 2 players, both strength 0 | as shipped | always 1 | 10 of 10 | 0 | 10 of 10 |
| same | source's (1) | never ends (stopped at 300) | – | – | – |

With duplicate names, BattleEnd reads "AnnBob's Journal … RexRex emerged …" and "AnnBob gains 9VP".

So, as shipped, the battle is one random attack, and whoever attacks first wins, even a warrior entered
with 0 life. In the source the battle runs, but the winner is often already destroyed, it often ends
with two or more warriors still standing, and a battle where nobody can deal damage never ends.

**Facts suggest.** An intent change. The players' own text states the intent: the last warrior
standing wins. What isn't evident from the script, and so is the maintainer's call:
- whether a warrior entered with 0 life fights at all (the other port says not, citing a rules line we
  haven't checked; [BattlePreparation](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00219-BattlePreparation.mws.yaml)
  only says to enter 0);
- what ends a battle no one can win (the other port gives it to the most HP after a step limit);
- who wins when no warrior has life.

## 6. Dead witch branches

**Where.** [IsoBricksRes](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00281-IsoBricksRes.mws.yaml)
(start of Isolation) and [WallCheck](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00283-WallCheck.mws.yaml)
(start of Tension) each test `generationTwoOutcome == "witch"`.

**Source.** `Gen2fate` is set to `"wall"`, `"money"` and `"creature"`
([L3410](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L3410),
[L3495](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L3495),
[L4781](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L4781))
and only ever compared with `"witch"` ([L31364](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L31364),
[L31537](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/.source/FearoftheUnknown_Eng_v15.cs#L31537)).
The three values it is given are never read.

**Ours.** The same. The `"witch"` arms never run; the `else` arms go straight on.

**A fact for the intent question.** Isolation and Tension are reached only from the end of the
Foreigners, where [S4IsoBrick](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00035-S4IsoBrick.mws.yaml)
picks one of two endings at random:
- [S4Foreign1](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00015-S4Foreign1.mws.yaml)
  sets `"wall"` and runs a brick count.
- [S4Foreign3](https://github.com/GameGhost/Masterwork-Modules/blob/main/fear-of-the-unknown/passages/00081-S4Foreign3.mws.yaml),
  "Protected Against Witchcraft", branches on the witch hunt's outcome and sets nothing, so the value
  stays empty.

The dead arms' text fits S4Foreign3's two outcomes. IsoBricksRes's arm says the family invested in the
wall (S4Foreign3's "wall built" path leads to Isolation). WallCheck's arm says the donations went to a
Memorial instead (S4Foreign3's "Memorial" path leads to Tension), and then runs the brick count that
S4Foreign3, unlike S4Foreign1, never ran. That points to S4Foreign3 as where `"witch"` might have been
meant to be set. It doesn't settle it: WallCheck's arm would also set `wallBuilt` again, which the
round-4 wall vote already set.

**Facts suggest.** Dead content whose intent is open. It is already an item of
[Which unreachable content was meant to be reachable?](https://github.com/GameGhost/Masterwork-Modules/issues/113);
the S4Foreign3 fit above is new evidence for it.

## Also found

- **The battle's end condition is an extraction mistake** (item 5), not a script one. It makes the
  shipped battle a single attack.
- **Warrior names lost their suffix** in extraction (item 5), so equal names collide.
- **TenseConfirm's "move the mob" branch is dead** by an invariant the reachability walk can't see
  (item 4).
- **`86NoteWrit`** holds a fourth tension count but is unreachable, so the tension outcome rests on three
  counts.
