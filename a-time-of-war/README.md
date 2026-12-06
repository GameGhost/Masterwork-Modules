# A Time of War

MWS module for *A Time of War*, one of the scenario scripts for the boardgame *My Father's Work*
(Renegade Game Studios), extracted from the Cradle source in `.source/` and now maintained by hand.
See the repo-level `CLAUDE.md` for the module layout and the licensing boundary.

## Changes from the original

Where this module knowingly plays differently from the original app's script. The bugs were triaged
in [Masterwork-Modules#8](https://github.com/GameGhost/Masterwork-Modules/issues/8), which also lists
what was kept as shipped and what is deferred.

- **The Gen I setup** (`TakeSides`) draws the tracker space and the start player once. The original
  drew new ones every time the hub was shown before the first Town Hall visit.
- **Naming the village "Paradox" or "Destruction"** (the English names, in every language) sets the
  Gen II branch from the start (`ATimeofWarIntro`), so the early rumors agree with it, and every later
  check ignores case and spaces. The original matched the exact word, and only from Gen I's end,
  missing one route.
- **Afternoon Tea's sabotage** (`AfternoonTeaResolutionYAY`) records which building was destroyed and
  names its page in the Late setup, as the other sabotage outcomes do. When the Laborer's Union went
  earlier, the destroyed Outpost's page is 7, not 8.
- **The royal advisor** (`ReignIntro`) counts visits, so the first-visit text shows only once.
- **The 2-player Crown directions** (`_2PCoWEvent`) say Benevolence moves the Crown left and Iron Fist
  right, matching the vote and the decrees. The original had them swapped.
- **The Shadow bonus** (`ShadowBonus`) treats a tie as a tie at 3 and 4 players. The original could
  still name the second or third player when they tied with an earlier one.
- **The paradox in Gen III** (`ParadoxIntro`) starts from "no mistake". The original drew one at the
  start, which the Gen III end used even when no paradox had happened.
- **The final Paradox hub** (`Paradox3b`) ends the round with the end-of-round popup, as `Paradox3`
  does. The original linked straight on to final scoring.
- **The University in Gen III** (`UniGen3`) always says "pay $1", as the hubs do. The original left it
  out outside the Paradox rounds.
- **Pages 17 and 20 in the Warning hubs** (`Warning2`, `Warning3`) link the Church explanation, as
  Monarch Reign 3 does, since the printed pages carry its variable action.
- **Text slips**: "against" no longer shows literal markup, "When the the round" and "{faction}'s noble
  cause" (on plural faction names) are corrected, and a missing space after the village
  name and after the Crown directions is restored. `ParadoxIntro` and `WarningIntro`, which share
  one narration, now show the same paragraphs: "steamer car, which" with its comma, and "However,
  when I spoke…" as the narration reads it.
- **Naming the village "debug"** no longer prints a version number in the Gen III intros.
