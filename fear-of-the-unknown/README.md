# Fear of the Unknown

MWS module for *Fear of the Unknown*, one of the scenario scripts for the boardgame *My Father's
Work* (Renegade Game Studios), extracted from the Cradle source in `.source/` and now maintained by
hand. See the repo-level `CLAUDE.md` for the module layout and the licensing boundary.

## Changes from the original

Where this module knowingly plays differently from the original app's script. The bugs were triaged
in [Masterwork-Modules#8](https://github.com/GameGhost/Masterwork-Modules/issues/8), which also lists
what was kept as shipped and what is deferred.

- **The Gen I tracker space** (`Gen1_Mania_R1_Hub`) is drawn once. The original drew a new one every time the hub
  was shown before its setup was done.
- **Retrieval of Property** (`Gen2_Creature_AsylumVisit_02_ServantRetrieved`) checks the visiting player's own visits. The original sent
  everyone to the completed version once any player had visited twice.
- **The Town Hall bonus in the Smuggler's event** (`Gen3_Isolation_R2_ControlledExperiment_02_TownHallDestroyed`) goes only to players who have
  visited the Town Hall. The original gave it to the first player when nobody had.
- **The smuggling consequence letter** (`Gen3_Isolation_Smuggling_01_SignIn`) is headed "name illegible". The original
  showed a name left over from an earlier passage, before the player had picked one.
- **"Conducting Business"** (`Gen3_Privatized_R1_Intro_01_ConductingBusiness`) is dated 9 August, 1892, matching the letter's "it is
  August". The original's heading said 9 February.
- **The dates of letters, journals and reports** only move forward. The original drew each one on its own from its
  round's years, so a scene could span years and a letter could be older than the one before it. Now:
  - A round's first dated text falls in its first three years, or after the last one if that's later. Each one after
    it comes 1 to 6 months later.
  - Between generations, the dates written in the texts are followed too, and a letter without one comes a month
    after the last.
  - The screens of one event share a date: a player's crossroads, their inspection at the Town Hall, their visit to the
    Junk Palace, the battle, and the players' Obsession journals in Generation II.
- **Naming the village "debug"** no longer prints a version number in the Gen III intros.
- **The battle in the Battledome** (`Gen3_Privatized_R3_GenerationEnd_09_MainEvent` to `Gen3_Privatized_R3_GenerationEnd_12_BattleEnd`) goes on until one warrior is left, as
  the scenario tells the players. The original could end it with several standing, let destroyed
  warriors fight on and win, and never end when nobody could do damage. Now:
  - Only a warrior still standing attacks or is attacked. A roll of 40 always hits, and a warrior with
    0 Strength does 1 damage on half of its hits.
  - A warrior with 0 Life fights, and any hit destroys it. One with all three stats at 0 is left out.
    If that leaves one, it wins at once. If it leaves none, nobody gains the 9VP.
  - Two warriors can have the same name.
- **Refusing the essential salts** (`Gen3_Liberal_EssentialSalts_02_Choice`) always leads to `Gen3_Liberal_EssentialSalts_03_TooRisky` and then the
  round's event. The original jumped to the round-21 hub half the time, skipping up to a round.
- **A failed expedition after round 21** (`Gen3_Shared_Hunt_04_CreatureEscapes`), the last round, has the players return the Hunt
  tokens. The original told them to place the tokens for another expedition.
- **The Obsession penalty** (`Gen3_Tension_R3_Hub`, `Gen3_Shared_R3_ObsessionResolution`) applies only if the family stole. The
  original's final penalty applied when a family of 3 or 4 had *not* stolen, and always with 2 players.
- **Reaching the end of round 13 with no overtake** (`Gen3_Tension_R1_TownMeeting_01_CalmBeforeTheTempest`) moves the Angry Mob to the Romani
  token and goes on to the consequences. The original said the Mob stays where it is, and returned to
  the hub for a second End of Round.
- **What comes of smuggling** (`Gen3_Isolation_Smuggling_01_SignIn`) is drawn for the first player to smuggle and
  kept for the rest. The original kept it for every player but the third, who always had a new draw.
- **After a shared win** the endings name nobody, where each otherwise names the winner as its writer or subject.
- **The setup popups of the hubs** show once, on the first arrival. In the original some came back after a visit to
  another page.
- **Three events are once per player**: the verification of identity (`Gen3_Isolation_Verification_01_SignIn`), the
  warden's reward (`Gen3_Privatized_CreepyReward_01_SignIn`) and the crossroads (`Gen3_Tension_Crossroads_01_SignIn`). A player who
  has had one isn't listed again, and its card goes once everyone has. The original let a player have them again.
- **The brick rewards after "Protected Against Witchcraft"** (`Gen2_Foreign_R3_GenerationEnd_02_WitchHuntFate`) are given. The
  original has them, but that ending never led to them. Into *Walled City*, the bricks move the Suspicion Marker and
  the setup leaves it there. Into *Tensions Increase*, the players' bricks are counted, and the count replaces the
  vote on what was built.
- **The Obsession clarifications** (`Shared_ObsessionRules`) open as a popup on the 18 hubs from Generation II on. The
  original has the passage but nothing leads to it.
- **The Church explanation** (`Shared_ChurchRules`) opens as a popup, and also on the *Private Investors* and *Acceptance* hubs,
  whose printed pages have that Church too.
- **The timeline** has an entry for each hub, each screen where players choose or answer, and the first screen of a story
  passage, each with a title players can read. As extracted, it had nearly twice as many entries, some named only by a passage
  ID.
