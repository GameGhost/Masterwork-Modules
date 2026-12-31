# Writing a My Father's Work module: standard patterns

How the official scenarios handle the situations every *My Father's Work* module runs into. Each pattern has
a rule, the reason for it and a passage to copy from. The examples are in this template or in
[A Time of War](../a-time-of-war/).

The Cost of Disease and Fear of the Unknown don't follow all of this yet, so don't copy from them before Modules v1.0.

These are this game's conventions. The format's own rules are in Masterwork's docs:

- [`mws-format-latest.md`](https://github.com/GameGhost/Masterwork/blob/main/docs/mws-format-latest.md): every
  node type and expression
- [`naming-convention.md`](https://github.com/GameGhost/Masterwork/blob/main/docs/naming-convention.md): names
  for passages, keys, variables and seed keys, with this game's passage pattern in
  [the README](README.md#naming-passages)
- [`module-project.md`](https://github.com/GameGhost/Masterwork/blob/main/docs/module-project.md): the module
  checks named below
- [`passage-tests.md`](https://github.com/GameGhost/Masterwork/blob/main/docs/passage-tests.md): how to test a
  passage's logic

| When you need | See |
|---|---|
| Setup instructions the first time players reach a hub | [One-time setup](#one-time-setup-on-a-hub) |
| Something each player may do once | [Once-per-player events](#once-per-player-events) |
| To decide where players can step back to | [Timeline entries](#timeline-entries-and-labels) |
| To remember an outcome or a decision | [Choice values and records](#choice-values-and-records) |
| To remember which player did something | [Player letters](#player-letters) |
| To show a choice or a number as text | [Text maps](#text-maps) |
| Text that changes with the situation | [Whole sentences](#whole-sentences) |
| A random result | [Random draws](#random-draws) |
| To change a setup or scoring screen | [Template passages](#passages-tagged-template) |

## One-time setup on a hub

**Rule:** a hub's one-time work goes in one `conditional` at the top level of the passage, guarded by one done
flag. The block sets the flag first, then draws and stores what it needs, then shows the popup. The popup only
displays: nothing in its `content` or `onclose` changes a variable.

This is how a path's hub opens the Village Chronicle at the right page, moves the Suspicion Marker or hands
out tokens.

**Why:** players return to a hub many times in a round. Without the flag, the popup would show again and the
draws would change. Changes made inside a popup that stays on its page are lost when players step back and
then forward, which is what the `in-place-popup-write` check reports.

**Example:** [`Gen3_Peace_R2_Hub`](../a-time-of-war/passages/Gen3_Peace_R2_Hub.mws.yaml) draws the number of
Weapon tokens once and shows it.

- **One flag per hub**, a `bool` named for it, such as `peaceR2SetupDone`. No other passage sets it. A flag
  that already says the path has begun can serve, as `martialLawStarted` does in
  [`Gen2_Martial_R1_Hub`](../a-time-of-war/passages/Gen2_Martial_R1_Hub.mws.yaml).
- **What resets once per round** goes in the block too. The one in
  [`Gen2_Martial_R2_Hub`](../a-time-of-war/passages/Gen2_Martial_R2_Hub.mws.yaml) clears last round's
  `sabotagedPlayer`.
- **What is the same on every visit**, such as `round`, stays outside the block.
- **A hub reached in several rounds** needs its flag set back to `false` by the popup that ends the round and
  leads back to it. The official scenarios have no such hub: each round has its own, with its own flag.
- **A popup that should show on every arrival** has no flag, and a comment says why. In
  [`Gen3_Warning_R2_Hub`](../a-time-of-war/passages/Gen3_Warning_R2_Hub.mws.yaml), players only come back
  after a time shift, which always moves them to a new page.

**Test it** by arriving, going to another page and coming back. Pin each draw to two different results, so that
a second draw would show:
[`one-time-setup.mwtest.yaml`](../a-time-of-war/tests/one-time-setup.mwtest.yaml).

## Once-per-player events

**Rule:** an event each player may have once needs three things:

1. **A flag per player:** a map by player letter, such as `demoGuestBookSigned`. The event's outcome sets it,
   not the sign-in.
2. **A sign-in page** that lists only the players who haven't had the event.
3. **A link or card on the hub** that goes away once every player has had it. If the event can be reached from
   several hubs, do this on each of them.

**Why:** a player who can't have the event isn't offered it, so no page is needed to turn them away. A wrong
tap is undone by stepping back.

**Example:** the guest book in the Demo Module.

- [`Demo_Hub`](passages/Demo_Hub.mws.yaml) works out whether everyone has signed, and hides the link if so.
- [`Demo_GuestBook_01_SignIn`](passages/Demo_GuestBook_01_SignIn.mws.yaml) lists the players who haven't.
- [`Demo_GuestBook_02_Signed`](passages/Demo_GuestBook_02_Signed.mws.yaml) sets the player's flag.

Three things to decide first:

- **Is it once per player or once per game?** Read all of the event's text in play order: the setup that places
  its token, the hub card, the sign-in and every outcome. The text and the logic must agree on who may have it,
  when, and what happens to the token. "The first time **any** player" and "the first time **each** player" are
  different events. One that only the first player gets needs a single flag and no list: see the
  `weaponsBonusClaimed` card in [`Gen2_Martial_R1_Hub`](../a-time-of-war/passages/Gen2_Martial_R1_Hub.mws.yaml).
- **Does the outcome matter later?** Then store a [choice value](#choice-values-and-records) per player instead
  of a flag. Unset means "not yet".
- **Does the story want to turn a player away?** Then write a rejection page. This pattern doesn't forbid one.

**Test it** with two, three and four players, down to the last one:
[`demo.mwtest.yaml`](tests/demo.mwtest.yaml).

## Timeline entries and labels

**Rule:** a link or popup makes a timeline entry (`snapshot: true`) when it leads to:

- a hub, including coming back to it after an event
- a screen where players choose or type something
- the first screen of a chain

Everything else is `snapshot: false`: the later screens of a chain, and both ways on a page that players only
read before returning to the same hub.

**Why:** players step back to change a decision or find their place. An entry for every screen buries the ones
they want. From inside a chain, one step back returns to its start. Following this rule almost halved the
entries in a game of A Time of War, from about 102 to 56.

**Examples:**

- **A chain:** [`Gen2_Martial_R2_MilitaryBribe_01_Proposal`](../a-time-of-war/passages/Gen2_Martial_R2_MilitaryBribe_01_Proposal.mws.yaml)
  leads on without an entry.
  [`_02_Offer`](../a-time-of-war/passages/Gen2_Martial_R2_MilitaryBribe_02_Offer.mws.yaml) makes one, since
  players answer a question on the next screen.
- **A page players only read:** [`Gen2_Martial_OutpostRules`](../a-time-of-war/passages/Gen2_Martial_OutpostRules.mws.yaml),
  with no entry on the hub's link or on the way back.
- **An explanation can be a popup instead**, with no page to come back from: the Church card in
  [`Gen3_MonarchReign_R3_Hub`](../a-time-of-war/passages/Gen3_MonarchReign_R3_Hub.mws.yaml).

**Labels:** an entry shows the title of the passage it leads to, so give that passage a title. Where a header
wouldn't suit the screen, put a label on the link instead: `snapshot: 'restext://…_Timeline'`. The
`snapshot-label-fallback` check reports an entry with neither.

- **Two entries in a row never share a label.** When screens differ only by player, name the player:
  `Gen3_MonarchReign_RoyalAdvisor_01_SignIn_Timeline` is "Royal Decree - {titledName[player]}", used in
  [`Gen3_MonarchReign_RoyalAdvisor_01_SignIn`](../a-time-of-war/passages/Gen3_MonarchReign_RoyalAdvisor_01_SignIn.mws.yaml).
- **A round change needs no label of its own** when the hub it leads to names the round in its title or subtitle.
- **A screen for one player's eyes gets a neutral label and no title**, since either would give the secret away.
  [`Gen1_TakeSides_TownHall_01_Visit`](../a-time-of-war/passages/Gen1_TakeSides_TownHall_01_Visit.mws.yaml)
  labels the mayor's assistant "A Secret Conversation".
- **When one button can lead to an entry or past it**, give the other route a `goto` with its own `snapshot:`:
  [`Gen3_Warning_TimeShift_01_Shift`](../a-time-of-war/passages/Gen3_Warning_TimeShift_01_Shift.mws.yaml).

Passage tests can't see timeline entries, so review these in the diff and by playing.

## Choice values and records

**Rule:** a variable that remembers a decision or an outcome holds a word from a declared list, never the text
shown for it. A [text map](#text-maps) turns it into text where it's shown.

| To remember | Use |
|---|---|
| One of several outcomes | A choice value: `faction: { values: ['separatists', 'unifiedMonarchists'] }` |
| Yes or no | A `bool` |
| A count, page, space or round | An `int` |
| Which player | A [player letter](#player-letters) |
| Something players typed | A `string` |

**Why:** stored text belongs to one language, so logic that compares it breaks in another. A declared list also
lets the `variable-type` check catch a mistyped word, and `stored-text` catches text that slips into logic.

**Examples:** the types at the top of A Time of War's [`_variables.yaml`](../a-time-of-war/_variables.yaml).

**Use a record** when several values describe one thing and are used together. `duel` holds a duel's type,
science, loser and outcome:
[`Gen2_Martial_Duel_01_Rules`](../a-time-of-war/passages/Gen2_Martial_Duel_01_Rules.mws.yaml) writes
`duel.type`, and [`Gen2_Martial_Duel_04_Meeting`](../a-time-of-war/passages/Gen2_Martial_Duel_04_Meeting.mws.yaml)
reads it. Don't gather everything about a player in one record: keep a map for each value instead.

## Text maps

**Rule:** a choice, a number or a `bool` becomes text through a text map, read with double brackets where the
text is shown: `{FactionName[[winningFaction]]}`. Do this even when only one passage shows it.

```yaml
textMaps:
  FactionName:
    keyType: 'faction'
    values:
      separatists: 'restext://Faction_Separatists'
      unifiedMonarchists: 'restext://Faction_UnifiedMonarchists'
```

**Why:** the text for each value is written once, so no two passages can disagree. The `text-map` check also
finds a value that has no text, such as one added later.

- **Where it goes:** a scenario's text maps are in `variables/text-maps.yaml`, such as
  [A Time of War's](../a-time-of-war/variables/text-maps.yaml). The template's sit beside the variables they're
  for: `PlayerCountWord` is in [`players.yaml`](variables/players.yaml), and every scenario gets a copy.
- **One map for each form of the text**, named for the text it gives. The Cost of Disease shows a science as
  "Engineering" with `ScienceName`, as "engineering" with `DisciplineInSentence`, and as the people who practice
  it with `ScienceExperts`: [`text-maps.yaml`](../cost-of-disease/variables/text-maps.yaml).
- **One map for every variable of a type.** Its three spots, `spotABuilding` to `spotCBuilding`, all use
  `BuildingName`.
- **`default:` is only for a real fallback**, when players can get there with no value set.
  `InvestmentResultTitle` in A Time of War has one, for a game where nobody chose an investment. Otherwise give
  every value its own text, so the check can find a missing one.

**Examples:** in a sentence, `Gen2_Martial_WeaponsBonus_02_Reward_Narrative`, shown by
[`Gen2_Martial_WeaponsBonus_02_Reward`](../a-time-of-war/passages/Gen2_Martial_WeaponsBonus_02_Reward.mws.yaml).
As a title,
[`Gen2_TimeTravel_R2_InvestmentResult`](../a-time-of-war/passages/Gen2_TimeTravel_R2_InvestmentResult.mws.yaml).

**Choose the text in the passage instead when:**

- **It depends on more than one value.** `winnerText` is a player's name, or other wording after a shared win:
  [`Ending_LocalLegend`](../a-time-of-war/passages/Ending_LocalLegend.mws.yaml).
- **It's words or nothing**, such as `crownMoveLeftText` in
  [`Gen3_MonarchReign_RoyalAdvisor_03_Dilemma`](../a-time-of-war/passages/Gen3_MonarchReign_RoyalAdvisor_03_Dilemma.mws.yaml).
- **It's drawn at random.** A text map always gives the same text for the same value.
- **It's a [whole sentence](#whole-sentences) that belongs to that passage.** A `switch` or `conditional` keeps
  the story where it's read:
  [`Gen1_TakeSides_R1_VillageMeeting_03_InvestmentAnnounced`](../a-time-of-war/passages/Gen1_TakeSides_R1_VillageMeeting_03_InvestmentAnnounced.mws.yaml).

## Player letters

**Rule:** a player is stored as a letter, `A` to `D`, never as a name. The name is looked up where it's shown:
`{playerName[mayor]}`.

**The letter only says in which order the names were entered.** It isn't a seat, a color or a turn order, so
never use it to decide who goes first or who sits next to whom. Ask the players, or draw.

**Why:** a name is typed text, and can gain a title mid-game. A letter always stays the same, and
one loop replaces a branch per player.

The template declares the `player` type, `players` (the letters in this game) and `playerName` in
[`players.yaml`](variables/players.yaml).

- **A role** is a `player` variable named for the role: `saboteur`, not `saboteurName`. `""` means nobody, or a
  tie. If those two need different text, a second variable says which:
  [`Gen2_TimeTravel_R2_BlameGame_06_Reveal`](../a-time-of-war/passages/Gen2_TimeTravel_R2_BlameGame_06_Reveal.mws.yaml)
  sets `blamedPlayer` and `blameOutcome`.
- **`winner` is `""` after a shared win**, so every ending needs wording without a name:
  [`Ending_LocalLegend`](../a-time-of-war/passages/Ending_LocalLegend.mws.yaml).
- **A value for each player** is a map:
  `benevolentDecreeCount: { type: 'map', keyType: 'player', itemType: 'int' }`, read as
  `benevolentDecreeCount[player]`. It always has four entries, so loop over `players`, not over all the letters.
- **A sign-in list** is one `foreach` over `players`, and each link stores its own player:
  [`Gen2_Martial_Sabotage_02_SignIn`](../a-time-of-war/passages/Gen2_Martial_Sabotage_02_SignIn.mws.yaml). To
  leave someone out, put a `conditional` inside the loop:
  [`Gen2_Martial_Sabotage_03_PlayerSelect`](../a-time-of-war/passages/Gen2_Martial_Sabotage_03_PlayerSelect.mws.yaml).
- **A random player** is `players.shuffled("…")[0]`, whatever the player count:
  [`Gen1_TakeSides_R1_Hub`](../a-time-of-war/passages/Gen1_TakeSides_R1_Hub.mws.yaml).
- **A title or nickname** goes in a map of its own. `playerName` never changes after setup, since scoring and
  the endings show it. A Time of War fills `titledName` in
  [`Intro_Preparations`](../a-time-of-war/passages/Intro_Preparations.mws.yaml).

## Whole sentences

**Rule:** one string holds at least one whole sentence. When part of a sentence changes, write a whole sentence
for each case and choose between them. Everything players read is in the restext files.

**Why:** a translator can't reorder a sentence that was cut into pieces, and other languages need different
grammar in each case. Pieces also leave missing or doubled spaces.

**Example:** [`Gen1_TakeSides_R2_BarracksVote_03_Reaction`](../a-time-of-war/passages/Gen1_TakeSides_R2_BarracksVote_03_Reaction.mws.yaml)
has a whole instruction for each bonus, where it once added optional endings to one sentence.

- **A name or a number** can be a placeholder in the sentence. Anything that changes the words around it is a
  new sentence.
- **A sentence that ends in a link** may stay split, since the link is its second half. Its key ends in
  `_Fragment`, and the text keeps its own space before the link:
  [`Gen2_Martial_Duel_01_Rules`](../a-time-of-war/passages/Gen2_Martial_Duel_01_Rules.mws.yaml).

The `fragment-join` check finds joins that lack a space, and `literal-text` finds text outside the restext
files. Neither can tell that a well-joined sentence should have been whole, so look for that in review.

## Random draws

**Rule:** a draw sits in the passage where its result is first seen or used.

| The result should | So |
|---|---|
| Stay the same when players see it again | Draw it once and store it in a variable |
| Be new on every visit | Draw it in the passage, and store it only if a later step needs it |

**Why:** a draw far from its use is hard to follow, and is wasted when play goes another way. A passage draws
again on every visit, so an unstored result changes each time players come back.

**Examples:**

- **Stored:** [`Gen3_Peace_R2_Hub`](../a-time-of-war/passages/Gen3_Peace_R2_Hub.mws.yaml) draws the number of
  Weapon tokens in its one-time setup, because the round 3 hub hands out the same number.
- **New each time:** [`Gen3_Warning_TimeShift_01_Shift`](../a-time-of-war/passages/Gen3_Warning_TimeShift_01_Shift.mws.yaml)
  draws its scene again for every time shift.
- **Drawn early on purpose:** [`Intro_03_WarOnTheHorizon`](../a-time-of-war/passages/Intro_03_WarOnTheHorizon.mws.yaml)
  settles whether quartering is enforced, because a rumor in the Town Hall can give it away long before it is used.

Stepping back and trying again gives the same result. That's deliberate. Each draw has a seed key of its own,
named for its passage, so a draw that moves to another passage takes a new key.

## Passages tagged `template`

The setup and scoring screens are the same in every scenario. Each module holds a copy, tagged `template`. The
list is in [the README](README.md#keeping-the-scenarios-in-step).

**In the official scenarios**, never edit a copy. Change the passage, its text, translations or variables here
in the template, run `scripts/sync-template.ps1`, and commit the edit and the synced copies together. If one
scenario needs something different, give the template a variable, or a link to a passage the scenario owns.
[`Scoring_04_Ranking`](passages/Scoring_04_Ranking.mws.yaml) does the second: it leads to `Ending_Start`, which
each scenario writes for itself.

**In your own module**, the copies are yours to change. Two cautions:

- `Intro_Preparations` and `Ending_Start` must exist, since the template's passages lead to them.
- `scripts/sync-template.ps1` and `scripts/repack.ps1` treat every module folder in this repo as an official
  scenario. The first would overwrite your changes, and the second refuses to pack a changed copy. Keep a
  module with changed copies outside this repo's folder, or pack it with `ModulePacker` directly.

**Why:** a fix to a screen that every scenario shares is made and translated once.
