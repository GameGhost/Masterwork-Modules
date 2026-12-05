# Fear of the Unknown

MWS module for *Fear of the Unknown*, one of the scenario scripts for the boardgame *My Father's
Work* (Renegade Game Studios), extracted from the Cradle source in `.source/` and now maintained by
hand. See the repo-level `CLAUDE.md` for the module layout and the licensing boundary.

## Changes from the original

Where this module knowingly plays differently from the original app's script. The bugs were triaged
in [Masterwork-Modules#8](https://github.com/GameGhost/Masterwork-Modules/issues/8), which also lists
what was kept as shipped and what is deferred.

- **The Gen I tracker space** (`Mania`) is drawn once. The original drew a new one every time the hub
  was shown before its setup was done.
- **Retrieval of Property** (`AsylumMeet`) checks the visiting player's own visits. The original sent
  everyone to the completed version once any player had visited twice.
- **The Town Hall bonus in the Smuggler's event** (`SmugEvent2A`) goes only to players who have
  visited the Town Hall. The original gave it to the first player when nobody had.
- **The smuggling consequence letter** (`SmugConsequence`) is headed "name illegible". The original
  showed a name left over from an earlier passage, before the player had picked one.
- **"Conducting Business"** (`PrivatizedIntro`) is dated 9 August, 1892, matching the letter's "it is
  August". The original's heading said 9 February.
- **Naming the village "debug"** no longer prints a version number in the Gen III intros.
