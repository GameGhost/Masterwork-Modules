# The Cost of Disease

Extracted MWS module for *The Cost of Disease*, one of the scenario scripts for the boardgame
*My Father's Work* (Renegade Game Studios). This module's own content (passages, layout
chrome, assets) is project-internal to this repo. The `.source/` Cradle file it's extracted from is
CC BY-NC-SA 4.0 (derived from the original app's own scripts) — see the repo-level `CLAUDE.md` for
the full licensing boundary (never commit `.source/` or anything CC BY-NC-SA-derived to the
[Masterwork](https://github.com/GameGhost/Masterwork) code repo).

## Layout

| Path | Owner | Purpose |
|---|---|---|
| `manifest.yaml` | hand-maintained | Module id/title/description, thumbnail, player count/playtime, entry passage, `style` stylesheet reference |
| `passages/` | extracted, then hand-maintained | One `.mws.yaml` per passage. Extraction is frozen: fix or change a passage here, in place. The setup and scoring passages, tagged `template`, are copies of `my-fathers-work-template`'s: edit them there and run `scripts/sync-template.ps1`. `Intro_Preparations` and `Ending_Start` tie them to the story, and the 8 `END-*` endings carry an appended `game_complete` unlock popup |
| `layouts/` | Empty — every layout this module uses, including `narration`/`introduction`/`hub_early`/`hub_middle`/`hub_late` (roundNum already derived from `_ProgressRound`, this module's own extractor-synthesized rounds-completed count — see `progress-map.json` below), lives in `mwf-common-assets/layouts/` instead, reached via this module's own `dependencies:` entry. Would only need a local file if this module's own `--progress-map` extraction ever assigned a different progress variable name than the shared default | Layout-chrome files (`layouts/{layout_id}.mws.yaml}`) rendered around passages/popups sharing that `layout` value — see [`docs/mws-format-latest.md`](https://github.com/GameGhost/Masterwork/blob/main/docs/mws-format-latest.md) §8 |
| `assets/` | This module's own scenario-specific content only: `audio/bgm`/`fonts`/`images/{backgrounds,borders,inputs,popup,progress}`/`style.css`/shared `icons/` all moved to `mwf-common-assets/assets/` instead — what's left here is `icons/` entries unique to this scenario, loose files directly under `images/` (the `picture_tcod_*`/`scenario_tile_*`/`scenariobox3d_disease` scenario art), and `images/setup/` (card/token art). Narration isn't here: it ships in the `cost-of-disease-voices-en-US/` voice pack |
| `_variables.yaml` | extracted, then hand-maintained | The session variables extraction discovered, with their types and defaults. The template's are in `variables/template-*.yaml` |
| `en-US.restext` | extracted, then hand-maintained | English strings (`Key=Value`, one per line), including the template's `Setup_*` and `FinalScoring_*` |
| `.source/en-US.common.restext` | hand-maintained | Curated `Key=Value` file giving *stable* names to strings that would otherwise get an auto-renumbered `Common_NNN` id on every re-extraction (fed to `--common-restext`, note the `.source/` path — not the module root). Any hand-authored passage referencing a Common string should use one of these curated names, not a raw `Common_NNN` |
| `.source/TheCostofDisease_Eng_v10.cs` | extraction input | The Cradle 2.0.2.0 complete-class C# source this module is extracted from — CC BY-NC-SA, never commit to the code repo. This is the sole canonical copy re-extraction reads from |

373 passages: 361 extracted, and 12 hand-authored ones (the 11 from the template and
`Intro_Preparations`).

## Changes from the original

Where this module knowingly plays differently from the original app's script. The bugs were triaged
in [Masterwork-Modules#8](https://github.com/GameGhost/Masterwork-Modules/issues/8), which also lists
what was kept as shipped.

- **Sealed Envelope passwords** (`Gen2_Devastation_R1_SecretMeeting_03_PasswordCheck`) ignore case and spaces, each works once, and the
  French edition's passwords work whatever the text language. A reused password fails like a wrong
  one. The original took only the exact lower-case or capitalized English word, any number of times.
- **A wrong password** (`Gen2_Devastation_R1_SecretMeeting_02_PasswordEntry`) asks again. Extraction had lost the source's `else`, which left
  no way on.
- **The Gen I start player** (`Gen1_Fever_R1_Hub`) is drawn once. The original drew a new one every time the
  hub was shown before the first track visit.
- **The setup popups of the Hospital hubs** (`Gen2_Hospital_R1_Hub`, `Gen2_Hospital_R3_Hub`) show once, as on every other hub. In
  the original they came back after the Scientific Advances event, and in round 3 after The Secret to Immortality.
- **The Secret to Immortality** (`Gen2_Hospital_Infinity_01_PlayerSelect`) is once per player: a player who has had it isn't
  listed again, and the card goes once everyone has. The original let a player claim it again, which counted them as
  another immortal scientist.
- **The Church explanation** (`Shared_ChurchRules`) opens as a popup on the 14 hubs whose printed page has the Church that
  takes one of three amounts. The original has the passage but nothing leads to it.
- **Town-name secrets** "Rage" and "Kraven" (`Intro_03_DubiousBartering`) ignore case and spaces.
- **The Fraternity of Hunters** (`Gen3_Prosperity_R1_Hunt_01_Preparation`) no longer stops the game at every player count. It
  picks the two hunting pairs directly: a fixed pair for 2 players, and for 3 one player hunts twice.
- **"Still Wary"** (`Gen3_Prosperity_R1_Intro_03_Forgiveness`) lists only the Wolves allies. The original always added the first
  player too.
- **The Immortality Masterwork Upgrade** is now recorded when it's handed out
  (`Gen2_Hospital_Infinity_04_MasterworkUpdate`), so "Escaping the Curse" (`Gen2_Hospital_R3_GenerationEnd_05_RippedMasterwork`) tells its holder to discard
  it. The original never set that flag.
- **"A Return to Evil"** (`Gen3_Prosperity_R3_HubReturnOfEvil`) ends the Generation with the end-of-round popup, as
  `Gen3_Prosperity_R3_Hub` does. The original went straight to final scoring.
- **The timeline** has an entry for each hub, each screen where players choose or answer, and the first screen of a
  story passage, each with a title players can read. As extracted, it had half as many entries again, some named only by
  a passage ID.
- **Kept as shipped:** the Gen III Gloomy Gothic passages test `exposeA <= 1` (and B, C) where
  others test `> 0`. It looks inconsistent, but it's the same in every version of the source.

## Re-extracting

Run from [Masterwork](https://github.com/GameGhost/Masterwork) (the code repo, a sibling of this repo) after building the extractor:

```powershell
$base        = "<Masterwork-Modules>/cost-of-disease/.source"
$spritemap   = "<UnityProject>/Resources/TheCostOfDisease_ItemObtain.json"
$progressmap = "<Masterwork-Modules>/progress-map.json"
$modules     = "<Masterwork-Modules>"

dotnet run --project src/Masterwork.Extractor -- `
  "$base\TheCostofDisease_Eng_v10.cs" `
  "$modules\cost-of-disease\passages" `
  --variables-out "$modules\cost-of-disease" `
  --restext-out "$modules\cost-of-disease" `
  --module-title "The Cost of Disease" `
  --sprite-map $spritemap `
  --common-restext "$base\en-US.common.restext" `
  --progress-map $progressmap
```

Extraction is frozen, and all three outputs (`passages/`, `_variables.yaml`, `en-US.restext`) are
hand-maintained now, so point it at a scratch folder and merge by hand (repo-level `CLAUDE.md`). See
[`docs/extractor.md`](https://github.com/GameGhost/Masterwork/blob/main/docs/extractor.md) for the
full flag reference.

## `progress-map.json`

Lives at the repo root (`Masterwork-Modules/progress-map.json`, module-root-shared, not nested
under this module) since it's keyed by passage name and could in principle cover more than one
module. For Cost of Disease it
drives two things per hub passage, both derived from the original Unity project's `Main.unity`
scene's `PassageTracker` MonoBehaviour:

- **`layout`** — overrides tag-based layout inference with `hub_early`/`hub_middle`/`hub_late`
  (from `genHubEPassageList`/`genHubMPassageList`/`genHubLPassageList`), so each round of a
  generation gets its own hub chrome instead of one generic `hub` layout.
- **`progress`** (1-9) plus **`end_of_round_body`/`end_of_round_body2`** — at the
  `PassageTracker.instance.CheckProgress(...)` call site in the source, the extractor synthesizes a
  `layout: end_of_round` acknowledgement popup (matching the reference app's `ViewEndOfRound`) whose
  `onclose` sets a `_ProgressRound` session variable; `layouts/hub_early.mws.yaml` etc. turn that
  into the visible progress indicator. See the file's own `_comment` field and
  [`docs/mws-format-latest.md`](https://github.com/GameGhost/Masterwork/blob/main/docs/mws-format-latest.md)
  §8's timing note (in the Masterwork repo) for the full mechanism and the
  "rounds completed so far, not the round being played" semantics.

If this file goes missing, re-extraction still succeeds (`--progress-map` is optional) but every
hub passage falls back to the generic `hub` layout with no progress popup/variable at all — the
extractor logs a warning for every `CheckProgress` call site it can't find a matching entry for.
