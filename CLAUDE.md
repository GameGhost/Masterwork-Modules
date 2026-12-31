# Masterwork-Modules — Claude Instructions

## This Repository

Holds the playable MWS modules for the Masterwork project, their layout chrome, per-module assets
and packaged `.mwm` bundles. **Not the code repo.** The three official scenarios were extracted once
from their Cradle C# source and are now maintained by hand, like the hand-authored template:
extraction is frozen (`docs/adr/0006-extraction-freeze.md` in the code repo).

- Code repo: `<Masterwork>` (a sibling of this repo, checked out alongside it) — the extractor, engine, and app that read/write this repo's content.
- Extraction also reads sprite/progress data from the original Unity project's reference assets
  (a private local reference workspace, not tracked in any public repo — see `docs/extractor.md`'s
  `--sprite-map`/`--progress-map` options in the code repo). Every scenario now holds its own copy
  of the Cradle C# source it's extracted from directly in this repo (`.source/`, see Extraction
  below), so extraction no longer needs to reach outside this repo for source content at all —
  only for the Unity sprite/progress data above.

This repo used to be part of that private local reference workspace; it moved into its own git repo
once module content needed real version control independent of local design/reference material.
Canonical module building now happens entirely within this repo, including holding each module's
own copy of the Cradle source it's extracted from (`.source/`, see Module Layout below).

**All four modules are here and fully modularized** — the three official scenarios (each with its
own `.source/` Cradle copy) plus `my-fathers-work-template` (fully hand-authored, no Cradle
source; its `.source/` holds only translation output: term list and reports). Layout at the repo root:

```
Masterwork-Modules/
├── progress-map.json             — shared --progress-map input (see below), used by all three official scenarios
├── renames/                      — rename maps (`NN-<name>.yaml`, applied in order by `ModulePacker rename`) and `vocabulary.md`, the naming vocabulary every batch reads and adds to
├── a-time-of-war/                 ─┐
├── cost-of-disease/                │ one folder per module
├── fear-of-the-unknown/            │
├── my-fathers-work-template/      ─┘ (hand-authored, no extraction step)
├── mwf-common-assets/             — shared asset pack (.mwassets), depended on by all four modules above
├── a-time-of-war-voices-en-US/    ─┐ one English voice pack (.mwvoices) per official scenario: its
├── cost-of-disease-voices-en-US/   │ narration, tracks `male`/`female`; the scenario ships none itself
├── fear-of-the-unknown-voices-en-US/ ─┘
├── a-time-of-war.mwm              ─┐
├── cost-of-disease.mwm             │ packaged bundles (build artifacts, gitignored — built from
├── fear-of-the-unknown.mwm         │ each module, asset-pack or voice-pack dir, see Bundling below)
├── my-fathers-work-template.mwm    │
├── mwf-common-assets.mwassets      │
└── *-voices-en-US.mwvoices        ─┘
```

---

## Licensing

The official scenarios' text, art and audio come from Renegade Game Studios' community-resources
release for *My Father's Work*, or were converted from it. Each module's `.source/*.cs` file is the
release's own Cradle script. The release names no licence, so this project treats the material as
CC BY-NC-SA 4.0 as a working assumption: never write that RGS licensed it that way. `NOTICE.md` has the
citation, the reasoning and what is this project's own work. `LICENSE.md` licenses
only that own work: CC BY-NC-SA 4.0 for content, AGPL-3.0 for scripts and tools.

**Never commit `.source/*.cs`, or any other reference material, to the `Masterwork` code repo.** That
repo's own rule is narrower: only individual files it uses, each with a provenance note.

---

## Module Layout

Each module directory (e.g. `cost-of-disease/`) follows the same shape:

| Path | Owner | Purpose |
|---|---|---|
| `manifest.yaml` | hand-maintained | Module id/title/description, thumbnail, player count/playtime, entry passage, `style` stylesheet reference |
| `passages/` | extracted, then hand-maintained | One `.mws.yaml` per passage: named `<PassageId>.mws.yaml`; the naming pattern is in the template's README. Fix or change a passage here, in place, so the change shows as a plain diff. The ones tagged `template` are copies: edit them only in the template (see Template passages below) |
| `layouts/` | hand-authored | Layout-chrome files (`layouts/{layout_id}.mws.yaml`) rendered around passages/popups sharing that `layout` value — see `docs/mws-format-latest.md` §8 in the code repo. Normally **absent entirely** — every shared layout (`choice`, `note`, `prompt`, `ranking`, the score/setup popups, `narration`/`introduction`/`hub_early`/`hub_middle`/`hub_late` with roundNum already derived from `_ProgressRound`, ...) lives in `mwf-common-assets/layouts/` instead, reached via this module's own `dependencies:` entry. A file only appears here if this module's own `--progress-map` extraction assigns a *different* progress variable name than the shared default — none of the three official scenarios currently need this |
| `variables/` | hand-authored | Zero or more `.yaml` files declaring session variables beyond the extracted ones, in `_variables.yaml`'s format. In a scenario, `template-players.yaml` and `template-scoring.yaml` are copies of the template's `players.yaml` and `scoring.yaml` (see Template passages below). A scenario's text maps, the text shown for each value of a choice or number, are in `text-maps.yaml` (`docs/mws-format-latest.md` §2 *Text Maps* in the code repo; when to use one is in the template's `AUTHORING.md`). Declare each variable once: the loader lets a later file replace an earlier declaration without a word. See `docs/mws-format-latest.md` §9 in the code repo |
| `assets/` | hand-authored | This module's own scenario-specific content only — module-specific icons/images, `images/setup/`. No narration: an official scenario's VO is in its voice pack (see Bundling), and a file directly under `assets/audio/vo/` is never played. `style.css`, `fonts/`, shared icons/images, and `audio/sfx`/`audio/bgm` all moved to `mwf-common-assets/assets/` — the app only emits structural `layout-{value}`/`style-{value}` CSS class hooks, everything they actually look like lives in whichever of these two places actually has the file |
| `tests/` | hand-authored | Passage tests (`*.mwtest.yaml`): scripted checks of the module's logic, run in every locale by `ModulePacker test <module-dir> mwf-common-assets`. A change to a module's logic adds or updates one in the same PR; a text-only change doesn't. The format is in `docs/passage-tests.md` in the code repo, and `my-fathers-work-template/tests/demo.mwtest.yaml` is a sample. Never packaged |
| `{module}.mwcaptures.yaml` | hand-maintained | The passages worth looking through after a change, each with the state it needs. `scripts/capture-passages.cs` in the code repo screenshots them in the real app, in every locale and at a phone and a desktop size; the images are never committed. The format is in `docs/passage-captures.md` in the code repo. Never packaged |
| `_variables.yaml` | extracted, then hand-maintained | All session variables discovered during extraction, with inferred types/defaults |
| `en-US.restext` | extracted, then hand-maintained | English strings (`Key=Value`). The official French was reconciled against the extracted file (Masterwork-Modules#13). It has been edited since, so a fresh English extraction no longer reproduces it, and a `reconcile` re-run's output has to be reviewed by hand against `fr.restext` |
| `{locale}.restext` | translate-verify-owned | Translated strings, each with a `# origin:` comment. Started by `Masterwork.Extractor reconcile` (official French) or by hand (a community translation), then rewritten wholesale by `tools/translate-verify` (see Translation below) |
| `.source/terms.{locale}.yaml` | generated, then hand-reviewed | The scenario terms, mined once by `tools/translate-verify` from its existing translation |
| `.source/drafts.{locale}.json` | hand-maintained (optional) | Earlier translations from another source (the Unity app's French, say), with their origin; revised for strings the locale file lacks |
| `.source/_reconcile-report.{locale}.md`, `.source/_translate-report.{locale}.md` | generated | Reconciliation and translate-verify reports. A package's strings outside restext (manifest metadata, stylesheet labels) have their own report: `_translate-report.{locale}.manifest.md` beside a restext report, else `_translate-report.{locale}.md`. An asset pack keeps its report in `.source/` too |
| `NOTICE.md` | hand-maintained | Where the module's content comes from and its terms, for whoever has only the packaged bundle. Packed by convention, as `mwf-common-assets` and the voice packs' are; the repo-level one isn't. Font licences go beside the fonts as `.txt`, which is packed as an asset |
| `{module}.mwproj` | hand-maintained | The project file: which module checks packing and `ModulePacker check` run, and how strictly (`docs/module-project.md` in the code repo). The correctness checks `undeclared-variable`, `variable-type`, `stored-text` and `duplicate-seed-key` are at `error`. The text, timeline and upkeep checks (`fragment-join`, `literal-text`, `snapshot-label-fallback`, `in-place-popup-write`, `unreachable-passage`, `stale-preview` and `orphan-note`) are at `error` in the template too, and default to `warning` until a scenario's review raises them. The passage checks `passage-id-key-form` and `passage-file-name` are at `error` too. The five key and variable naming checks and `text-map-pascal-case` are at `error`, since the rename batches (`renames/`) finished every module; a new module starts them at `warning`, so their counts track its renames still to do. A passage exempts itself from a check with `suppress:`, with a comment saying why. Never packaged |
| `.source/*.cs` | extraction input | The canonical Cradle complete-class C# source this module is extracted from — from RGS's community-resources release, see Licensing above and `NOTICE.md` |
| `.source/en-US.common.restext` | hand-maintained | Curated `Key=Value` file giving *stable* names to strings that would otherwise get an auto-renumbered `Common_NNN` id (fed to `--common-restext`). Any hand-authored passage referencing a Common string should use one of these curated names. Lives in `.source/` because, like the Cradle source itself, it's an extraction *input*, not output — but unlike the `.cs` file it's hand-maintained, original content |

Extraction only ever writes `passages/`, `_variables.yaml`, and `en-US.restext`, and all three are
hand-edited now, so a re-run would overwrite real changes.

---

## Extraction

Extraction is frozen. Never re-extract into a module: write the output to a scratch folder and diff
and merge it by hand, which is also how `reconcile` uses a fresh extraction (see Translation below).
The commands below are kept for those cases and for an extraction bug found in real play.

Run from `<Masterwork>` (the code repo, a sibling of this one) after building the extractor. `$base`
points at this module's own `.source/` copy — canonical module building happens entirely within this
repo now. `<Masterwork-Modules>` below is the path to this repo's own local clone:

```powershell
$base        = "<Masterwork-Modules>/cost-of-disease/.source"
$spritemap   = "<path to a local copy of the Unity project's Assets/Resources/TheCostOfDisease_ItemObtain.json>"
$progressmap = "<Masterwork-Modules>/progress-map.json"
$audiomap    = "<Masterwork-Modules>/audio-map.json"
$modules     = "<Masterwork-Modules>"

# The Cost of Disease — passages go into the module's passages/ subfolder; _variables.yaml and
# en-US.restext go into the module root, next to manifest.yaml.
# --common-restext gives stable IDs to Common strings (cost-of-disease/.source/en-US.common.restext);
# --progress-map gives hub_early/hub_middle/hub_late layout overrides + end_of_round popups at the
# reference app's real progress-bar checkpoints (progress-map.json, see below); --audio-map
# synthesizes audio_track narration nodes (a plain audio://vo/<slug>) at this scenario's own intro passages
# (audio-map.json, shared by all three official scenarios — see its own header comment).
dotnet run --project src/Masterwork.Extractor -- `
  "$base\TheCostofDisease_Eng_v10.cs" `
  "$modules\cost-of-disease\passages" `
  --variables-out "$modules\cost-of-disease" `
  --restext-out "$modules\cost-of-disease" `
  --module-title "The Cost of Disease" `
  --sprite-map $spritemap `
  --common-restext "$base\en-US.common.restext" `
  --progress-map $progressmap `
  --audio-map $audiomap
```

`$base\TheCostofDisease_Eng_v10.cs` being inside `cost-of-disease/.source/` (not `passages-out-dir`)
is also why the "# {path}:{line}" source comments each passage carries resolve to
`../.source/TheCostofDisease_Eng_v10.cs` — a path valid within this repo, unlike a comment pointing
back to an external reference location.

Fear of the Unknown and A Time of War are fully modularized here too, following the identical
pattern (`{module}/.source/`, `--variables-out`/`--restext-out` pointed at the module root,
`{module}/passages` as the passages-out-dir) — see `docs/extractor.md` (code repo) for all three
scenarios' exact current commands side by side. Fear of the Unknown doesn't need `--sprite-map` (Cost
of Disease-only); A Time of War needs `--module-title` for the same auto-capitalization reason Cost
of Disease does.

See `docs/extractor.md` (code repo) for the full CLI flag reference, and
`docs/mws-format-latest.md` for the format spec.

### `progress-map.json`

Shared at the repo root (not nested under a single module) since it's keyed by passage name and
covers more than one module — all three official scenarios' hub passages are in it today, not just
Cost of Disease. Derived from the original Unity project's `Main.unity` scene's `PassageTracker`
MonoBehaviour (see `Masterwork.App.Theme.MyFathersWork/NOTICE.md` in the code repo for asset
provenance). Drives two things per hub passage:

- **`layout`** — overrides tag-based layout inference with `hub_early`/`hub_middle`/`hub_late`.
- **`progress`** (1-9) plus **`end_of_round_body`/`end_of_round_body2`** — at the matching
  `PassageTracker.instance.CheckProgress(...)` call site, the extractor synthesizes a
  `layout: end_of_round` acknowledgement popup (matching the reference app's `ViewEndOfRound`)
  whose `onclose` sets a `_ProgressRound` session variable; a module's `layouts/hub_early.mws.yaml`
  etc. turns that into the visible progress indicator.

See the file's own `_comment` field and `docs/mws-format-latest.md` §8's timing note (code repo)
for the full mechanism. If this file goes missing, re-extraction still succeeds (`--progress-map`
is optional) but every hub passage falls back to the generic `hub` layout with no progress
popup/variable — the extractor logs a warning for every `CheckProgress` call site left unmatched.

### Module overrides

The format lets a module keep replacement passages in a `passages-override/` folder and replacement
strings in `{locale}.overrides.restext`. No module here has either: they were folded into `passages/`
and the main restext (#123), since extraction is frozen and nothing overwrites those files any more.
Don't add them back. Edit the passage or the string itself.

---

## Template passages

The 11 setup and scoring passages (`Setup_01_PlayerCountSelect` to `Setup_07_TownNameEntry`,
`Scoring_01_ScoreEntry` to `Scoring_04_Ranking`) are the template's. Each scenario holds a copy, with its strings (`Setup_*`, `FinalScoring_*`, in every locale) and its variables
(`variables/template-*.yaml`). They carry the tag `template`, and `setup` or `scoring`.

- **Edit a `template`-tagged passage only in `my-fathers-work-template`**, its logic, text, translation
  and variables alike, then run `scripts/sync-template.ps1`. The edit and the synced copies are one
  commit, mechanical or intent by what the edit does. Review it in the template.
- **The scenarios make no local changes.** If one needs something different, the template gains a
  variable, or a link to a passage the scenario owns.
- **`scripts/sync-template.ps1 -Check`** changes nothing and fails on any difference. `repack.ps1` runs
  it before packing a scenario.
- **A key the passages share with others** (`Common_Close`) is added where it's missing and never
  overwritten. A different value is reported, to be settled by hand.
- **`Intro_Preparations` and `Ending_Start` belong to each scenario.** Template passages link to them,
  so rename them in all four modules together.
- A translate-verify run on a scenario covers these strings too. If it changes one, make the change in
  the template instead and sync.

---

## Mechanical changes

A **mechanical change** is one no player can see: renames, deleting what no game can reach, moving
text between files, regenerating previews, comments. Everything else is an **intent change**, and the
two never share a commit.

Before committing a mechanical change, run

```powershell
.\scripts\verify-mechanical.ps1               # the uncommitted changes, against HEAD
.\scripts\verify-mechanical.ps1 origin/main   # the whole branch
```

It records every module as it was at the base commit, in a temporary worktree, and replays the traces
on the working tree with the rename maps added to `renames/` since. Every module must replay
identically. **Quote its result in the pull request**, and name any difference the ticket expects. It
isn't a CI gate. It takes about a minute.

- A walk is compared only up to its first difference, so an expected one hides what comes after it.
  Undo it temporarily, or write it into the recorded trace, and replay again to see the rest.
- Rename and delete passages, keys and variables with a map in `renames/` and `ModulePacker rename`
  (`docs/renames.md` in the code repo). A new seed key moves its draws, so it's an intent change.
- After anything that moves restext lines, run `ModulePacker previews` on the module.

---

## Bundling (`.mwm`/`.mwassets`/`.mwvoices` packages)

`Masterwork.ModulePacker` (code repo) is the CLI that does the actual zipping, in four modes —
`scripts/repack.ps1` (`-Mode module|asset|standalone|voices`, see its own `Get-Help` for the full
parameter/example reference) is the normal way to invoke it from this repo:

- **module** (default) — `ModulePackage.WriteToBytes(moduleDir)` bundles a module folder's
  `passages/`, `layouts/`, `variables/`, `assets/`, `manifest.yaml`,
  `_variables.yaml`, and `{locale}.restext` files into a `.mwm` (excluding `.source/`, a root
  `README.md`, the `.mwproj` and the passage tests, none of which belongs in a distributable bundle). It runs the
  module's checks first (also in **standalone** mode): warnings print as one count per check, and an
  error stops the pack, naming the site. `ModulePacker check <module-dir> mwf-common-assets` lists
  every finding without packing. `dependencies:` is left exactly
  as declared — this is what a real release ships. `ModulePackage.ReadFromBytes(bytes)` is the
  inverse, returning a `ModulePackageContents` record the app loads via `ModuleLoader.LoadFromSources`.
- **asset** — `AssetPackPackage.WriteToBytes(sourceDir)` bundles an asset-pack directory (no
  passages, so its shape is narrower: `manifest.yaml`, an optional
  `_variables.yaml`, root-level `{locale}.restext` files, and `layouts/`/`assets/`) into a
  `.mwassets`.
- **standalone** — `ModulePackage.WriteStandaloneToBytes(moduleDir, assetPackDirs)` packs a module
  the same way **module** does, but also merges every listed asset pack's own `layouts/`/`assets/`/
  `_variables.yaml`/`{locale}.restext` directly into the same `.mwm` (a module-owned file wins on an
  exact path collision) and blanks `dependencies:` to `[]` in the packaged manifest. Loads correctly
  with nothing else installed — use it for manual-install testing, not for a real release artifact.
  `repack.ps1` resolves each module's declared dependency ids against this repo's own asset-pack
  directories automatically; it errors if a dependency's source isn't here to merge in.
- **voices** — bundles a voice-pack directory (`type: 'voices'`: `manifest.yaml`, `NOTICE.md` and
  `assets/audio/vo/<language>/<track>/<slug>.ogg`) into a `.mwvoices`, the same way as an asset pack.
  `repack.ps1` finds the module named by the pack's `for: id:` among this repo's module directories
  and passes it as `--module`, so the packer warns about files nothing plays and prints each track's
  coverage ("9 of 9 narrated passages"). The module never lists its voice pack in `dependencies:`;
  the pack's `for: min_version:` is the oldest module version whose slugs it matches, so raise it
  whenever a module release renames or adds narration the pack now relies on. Every scenario's
  narration is the `audio://vo/<slug>` named in `audio-map.json`. The `.ogg` files are encoded by
  `scripts/encode-voices.cs` (needs ffmpeg; `--help`) from the reference-archive clips and gains in
  `scripts/voice-sources.json`: to add or change a narration file, edit that map and re-run the
  script at `--quality 0`, rather than copying a clip into the pack.

### Checks on pull requests

`.github/workflows/modules.yml` runs `check` and `test` on every module for each pull request, with the
tools from the code repo branch its `TOOLS_REF` names. `check` fails on errors, not warnings.

It also runs `checktranslation` on each `{locale}.restext` a module has besides its default locale's, with
the shared and scenario term bases for that locale where they exist. A new language needs no workflow
change. Hard failures (a missing placeholder, an unknown key) fail the job; flags (`untranslated`,
`term-missing`) don't, so a partial translation can merge. It never rewrites a file: run
`checktranslation --fix` yourself (`docs/translation-checks.md` in the code repo).

### Signing

Packages are unsigned by default. Pass `-SignWith <path-to.pfx>` (password via `-SignPassword`, or
the `MASTERWORK_SIGNING_PASSWORD` environment variable) and every bundle that run produces is signed
in place afterwards, via the packer's own `sign` mode. An unsigned bundle still installs — the app
shows a one-time "unsigned content" prompt — so ordinary dev repacks need no key and nothing extra;
sign anything actually being distributed. `ModulePacker verify <package-file>` reports a bundle's
signature state (`Unsigned`/`Valid`/`Invalid`) and, when signed, the signer and thumbprint.

A release is packed and signed with `scripts/release.ps1 <tag>`, which also builds and signs the catalog,
checks every signature and publishes nothing. See `docs/release.md` in the code repo.

Every `.mwm`/`.mwassets`/`.mwvoices` at the repo root — including any `{name}.standalone.mwm` — is a build
artifact (gitignored, safe to regenerate any time from its source directory), not a hand-maintained
file. All four modules (three official scenarios plus `my-fathers-work-template`),
`mwf-common-assets` and the three voice packs ship this way; bundling never re-runs extraction (a scenario out of step
with the template stops it, see "Template passages"), so re-bundle after every content change you want reflected in the packaged file.

Each of the four modules declares `mwf-common-assets` as a `dependencies:` entry in its own
`manifest.yaml` (`id: 'renegade.mwf_common_assets'` + exact pinned `version`) and no longer keeps a
local copy of the content that moved there — a **module**-mode bundle only loads correctly once the
asset pack is installed too (or use **standalone** mode instead); until then `ModuleWarnings`'
`missing_dependency` note is the only symptom of it being absent, not a load failure.

---

## Translation (`tools/translate-verify/`)

`tools/translate-verify/translate-verify.ps1` is the agent translate-and-verify pass for any locale:
forward drafts, blind back-translation and a judge, with `checktranslation` (code repo)
between stages; each agent call covers a group of passages. It rewrites a scenario's
`{locale}.restext` with `# origin:` comments and writes
`.source/_translate-report.{locale}.md`. Its prompts and code are language-neutral: everything
specific to one language is in the shared terms and style guide beside it (`terms.{locale}.yaml`,
`style.{locale}.md`; French (`fr`) exists today), and each scenario's terms are mined into
`.source/terms.{locale}.yaml`. The input can be the reconciled official French, a
community translation or nothing at all. Stage outputs go to the gitignored `.translate-verify/` and
make runs resumable. See its `README.md`; its tests are `tools/translate-verify/tests/run-tests.ps1`.

---

## Documentation Cross-Reference

- `my-fathers-work-template/AUTHORING.md` — the standard patterns for writing a *My Father's Work* module, with examples
- `<Masterwork>/docs/mws-format-latest.md` — current authoritative MWS format spec
- `<Masterwork>/docs/passage-tests.md` — the passage test format and the `test` command
- `<Masterwork>/docs/passage-captures.md` — the list of passages to screenshot for review, and the script that does it
- `<Masterwork>/docs/engine.md` — session/timeline model, seeded randomness, popup sandbox transactions
- `<Masterwork>/docs/extractor.md` — extractor usage guide, including the full
  `--progress-map`/`--sprite-map`/`--common-restext` flag reference

---

## Agent skills

### Issue tracker

GitHub Issues in this repo, via `gh`. Work that spans Masterwork and Masterwork-Modules gets a parent issue in `GameGhost/Masterwork` with a child issue per repo. See `docs/agents/issue-tracker.md`.

### Triage labels

The default five-role vocabulary (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` and `docs/adr/` at the repo root, created lazily. See `docs/agents/domain.md`.
