# A Time of War

MWS module for *A Time of War*, one of the scenario scripts for the boardgame *My Father's Work*
(Renegade Game Studios), extracted from the Cradle source in `.source/` and now maintained by hand.
See the repo-level `CLAUDE.md` for the module layout and the licensing boundary.

## Changes from the original

Where this module knowingly plays differently from the original app's script. The bugs were triaged
in [Masterwork-Modules#8](https://github.com/GameGhost/Masterwork-Modules/issues/8), which also lists
what was kept as shipped and what is deferred.

- **The Gen I setup** (`Gen1_TakeSides_R1_Hub`) draws the tracker space and the start player once. The original
  drew new ones every time the hub was shown before the first Town Hall visit.
- **The end of the Village Meeting** (`Gen1_TakeSides_R1_VillageMeeting_03_InvestmentAnnounced`) announces the bonus the
  village will invest in, if one has been chosen, as the Mayor's assistant promises. The original has the
  passage but never shows it.
- **The Peace weapon tokens** (`Gen3_Peace_R2_Hub`) are drawn once, and round 3 hands out the same number. The
  original drew again every time the round 2 hub was shown.
- **The change of allegiance** after the Barracks vote is gone. The original's authors had disabled its draw, so it
  never happened.
- **Naming the village "Paradox" or "Destruction"** (the English names, in every language) sets the
  Gen II branch from the start (`Intro_02_FathersJournal`), so the early rumors agree with it, and ignores case
  and spaces. The original matched the exact word, and only from Gen I's end, missing one route.
- **Afternoon Tea's sabotage** (`Gen2_Martial_R2_AfternoonTea_04_Destroy`) records which building was destroyed and
  names its page in the Late setup, as the other sabotage outcomes do. When the Laborer's Union went
  earlier, the destroyed Outpost's page is 7, not 8.
- **The royal advisor** (`Gen3_MonarchReign_RoyalAdvisor_01_SignIn`) counts visits, so the first-visit text shows only once.
- **The 2-player Crown directions** (`Gen3_MonarchReign_R1_RulingStyle_02_Bid`) say Benevolence moves the Crown left and Iron Fist
  right, matching the vote and the decrees. The original had them swapped.
- **The Shadow bonus** (`Gen3_MonarchReign_R3_GenerationEnd_02_ShadowBonus`) treats a tie as a tie at 3 and 4 players. The original could
  still name the second or third player when they tied with an earlier one.
- **The paradox in Gen III** (`Gen3_Paradox_R1_Intro_01_BrighterFuture`) starts from "no mistake". The original drew one at the
  start, which the Gen III end used even when no paradox had happened.
- **The final Paradox hub** (`Gen3_Paradox_R3_HubAfterDisaster`) ends the round with the end-of-round popup, as `Gen3_Paradox_R3_Hub`
  does. The original linked straight on to final scoring.
- **The University in Gen III** (`Gen3_Shared_UniversityRules`) always says "pay $1", as the hubs do. The original left it
  out outside the Paradox rounds.
- **Pages 17 and 20 in the Warning hubs** (`Gen3_Warning_R2_Hub`, `Gen3_Warning_R3_Hub`) show the Church explanation, as
  Monarch Reign 3 does, since the printed pages carry its variable action. On all three hubs it opens as a
  popup, where the original had a page to return from.
- **The timeline** has an entry for each hub, each screen where players choose or answer, and the first screen of a
  story passage, each with a title players can read. As extracted, it had almost twice as many entries, some named only by
  a passage ID.
- **Text slips**: "against" no longer shows literal markup, "When the the round" and "{faction}'s noble
  cause" (on plural faction names) are corrected, and a missing space after the village
  name and after the Crown directions is restored. `Gen3_Paradox_R1_Intro_01_BrighterFuture` and `Gen3_Warning_R1_Intro_01_ModernFuture`, which share
  one narration, now show the same paragraphs: "steamer car, which" with its comma, and "However,
  when I spoke…" as the narration reads it.
- **Naming the village "debug"** no longer prints a version number in the Gen III intros.
