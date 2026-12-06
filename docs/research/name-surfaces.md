# Where variable names and restext keys appear

Research for Masterwork-Modules#43, under the map Masterwork-Modules#36 (readable variable and
restext key names). Measured against `origin/main` at `65e5c8f` (Masterwork-Modules) and
`release/1.1` at `51d2936` (Masterwork), 2026-12-06. Counts come from `grep`/`awk` over the files
named. The format rules come from Masterwork `docs/mws-format-latest.md` (cited as "spec §n") and
the code named.

## Answer in brief

- **Restext keys** appear as `Key=` lines in four restext files per scenario, as `restext://Key`
  URIs in passages, and as key names in generated comments and the translation artifacts.
  Restext URIs are the easy surface. The resolver matches `restext://([A-Za-z_][A-Za-z0-9_]*)`
  greedily (Masterwork `src/Masterwork.ModuleFormat/RestextResolver.cs:194`), so a whole-token
  regex replace, `restext://OLD(?![A-Za-z0-9_])` plus `^OLD=` in restext files, is safe in every
  field: display, expression or comment.
- **Variable names** need an expression-aware tool, not a text replace. They appear as YAML keys,
  `var:` targets, identifiers inside expressions, and `{expr}` placeholders in passage text and
  in every locale's restext values. A plain word-boundary replace hits YAML field names
  (FOTU has variables named `target` and `id`, ATOW one named `title`), passage IDs (`Devastation1`,
  `bar1`, `Martial1`, `Creature`, ...), string-literal values (`expr: '"jail"'` beside the variable
  `jail`) and prose (`round`, `players`, `winner`, ...).
- **Restext-key renames are save-neutral. Variable renames are what break saves.** `restext://`
  references are resolved to locale text at module load, before any expression is parsed
  (`RestextResolver.cs:8-11`). So a stored "key" is really the string's text at runtime, and a save
  never contains a key.
- **The map's counts are low.** There are **5,193** passage-numbered keys, not about 2,450.
  Variables run **208 / 274 / 292** per scenario, not about 190.

## Counts

### Restext keys

| Module | `en-US.restext` keys | of which passage-numbered (`_NNN`) | unnumbered | `en-US.overrides` keys | `fr.restext` keys | `fr.overrides` keys |
|---|---:|---:|---:|---:|---:|---:|
| a-time-of-war | 1,855 | 1,567 | 288 | 55 (11 numbered, all also in `en-US.restext`) | 1,649 | 55 |
| cost-of-disease | 2,163 | 1,792 | 371 | 58 | 1,920 | 58 |
| fear-of-the-unknown | 2,208 | 1,834 | 374 | 51 | 1,980 | 46 |
| my-fathers-work-template | 214 | 0 | 214 | none | 214 | none |
| mwf-common-assets | no restext | | | | | |

- Numbered keys total **5,193**: 1,567 + 1,792 + 1,834. The map's 758 / 794 / 898 / 6 is exactly
  what `^[A-Za-z]+_[0-9]{3}=` returns. That regex skips every prefix containing a digit or an
  underscore, such as `Fever3_002`, `_9note_001`, `DuelResolution1b_001` and `ATOWSabotageIntro2_002`.
  The numbered keys span 276 / 344 / 338 distinct passage prefixes.
- Every defined key is referenced from a passage, and every referenced key is defined. The only
  exceptions are one unused key each in ATOW and FOTU.
- **Dev-note keys:** 206 / 243 / 228 English keys have no French. They belong to the Cradle authors'
  note passages (`_9note`, `VariableList_ATOW`, `Extra_Code`, `NOTEforthissection`, ...), which
  reconcile and translate-verify skip by passage ID (`tools/translate-verify/TranslateVerify.psm1:127`;
  each `_reconcile-report.fr.md` says "211/243/228 keys used only by dev-note passages are left
  out"). That is about 13% of the numbered keys.
- All 288 / 371 / 374 unnumbered scenario keys are the curated names from `.source/en-US.common.restext`.
- 170 keys appear in two or more scenarios, and 51 template keys (`Scoring_*`, `Setup_*`, `Common_*`)
  also appear in scenarios. Today the same name means the same string in every module.

### Variables

| Module | `_variables.yaml` | `variables/*.yaml` | Distinct declared | Used somewhere | Also a passage ID | `_submitted` guards |
|---|---:|---:|---:|---:|---|---:|
| a-time-of-war | 190 | 26 (`template-players` 7, `template-scoring` 18, `source-fixes` 1) | 208 | 197 | `Martial1`, `MonarchReignIntro`, `Peace1` | 2 |
| cost-of-disease | 259 | 27 | 274 | 272 | `Devastation1`, `Hospital1`, `Prosperity1`, `University1`, `bar1`–`bar5` | 12 |
| fear-of-the-unknown | 275 | 25 | 292 | 289 | `Creature`, `Foreign`, `Privatized`, `journal1a`, `letter1a` | 21 |
| my-fathers-work-template | none | 34 (6 files) | 34 | 32 | none | 0 |

Only ATOW matches the map's "about 190", and only in `_variables.yaml`. The template's shared names
(`nameA`–`nameD`, `players`, `playtxt`, `townname`, `winner`, and in COD also `scoreA`–`scoreD`) are
**declared twice in every scenario**, once in `_variables.yaml` and once in `variables/template-*.yaml`.

**Let variables** are a separate set. They come from `let` nodes, not from the manifest: 56 / 100 / 123 / 11
names. Most are generated and passage-named: `_rnd_<Passage>_<n>`, `_rpl_<Passage>_<n>`, `_pick_*`.
Hand-authored ones include `ending_text`, `roundNum`, `nameGreeting` and `players_ranked`. ATOW's let
`title` shadows its session variable `title`.

## Surfaces

The verdicts are about **mechanical safety**. "Token regex" means a whole-token regex is enough.
"Parser" means the tool must at least tokenize expressions and skip string literals, YAML field
names and comments.

| # | Surface | Form names take | Rough count (ATOW / COD / FOTU / template) | Verdict |
|---|---|---|---|---|
| 1 | `{locale}.restext` and `{locale}.overrides.restext` keys, all locales (`fr` included) | `Key=` at line start | see table above | Token regex. Rename the key in all four files, and in ATOW in both `en-US.restext` and `en-US.overrides.restext` (11 keys are in both, the override wins) |
| 2 | Restext **values** that interpolate variables, all locales | `{var}`, and expressions like `{players+1}`, `{symp+4}` | placeholders in en-US: 373 / 599 / 505 / 10; fr: 332 / 543 / 484 / 10; identifiers referenced: 82 / 102 / 88 / 7 session vars plus generated lets | **Parser** for the inside of `{...}` (exclude `{icon:...}`). The en-US and fr placeholder sets are identical for every key in every module today, so `checktranslation`'s placeholder check gives a free post-rename verification |
| 3 | Restext comments | Prose naming keys and variables, e.g. the `en-US.overrides.restext` header naming `Common_YouHaveUnlockedEnding` and `{ending_text}`; `# origin:` lines carry no names | 2–4 key mentions per module | Token regex for keys; review by hand |
| 4 | Passages: display fields `value`, `label`, `title`, `subtitle`, `okay`, `cancel`, `display` | `restext://Key` | URIs in passages: 3,383 / 4,683 / 3,982 total occurrences | Token regex |
| 5 | Passages: computed display fields | `{cond ? "restext://A" : "restext://B"}` in `title` and `value`, plus inline `{var}` in non-restext text | 34 computed fields with restext; inline placeholders 86 / 69 / 201 / 26, of which 14 / 12 / 20 / 4 are expressions | Keys: token regex. Vars: **parser** |
| 6 | Passages: logic fields `expr`, `if`, `match`, `on`, `in`, `target: '${...}'` | identifiers; `restext://Key` inside string literals (compare-by-key) | var identifier refs (literals stripped): 1,600 / 1,756 / 2,261 / 102. Restext in logic: assign/let exprs 156 / 265 / 140 / 11, `if` 65 / 239 / 5 / 0, `match` 18 / 42 / 7 / 0, `target` 6 / 12 / 0 / 0; distinct keys 119 / 132 / 197 / 15. Array literals of keys: 35 / 69 / 70 / 6 | Keys: token regex. Vars: **parser**. String literals hold passage IDs and seed keys (612 `shuffled("X_n")` calls) that share spellings with variables |
| 7 | Passages: assignment and binding targets | `var:` on `assign`, `let`, `input`, `foreach`; `lets:` lists on `switch` | `var:` naming a session var: 824 / 951 / 1,142 / 81 | Parser, or at least field-aware: skip `let`/`foreach` locals that shadow a session name (ATOW `title`) |
| 8 | Passages: generated comments | `# ../en-US.restext:NNN \| "preview"`, and on logic lines `# ../en-US.restext:NNN \| Key \| "preview"` | 3,253 / 4,513 / 3,844 line pointers; 107 / 322 / 269 comments name a key | Token regex for the key. **Line numbers stay valid only if the restext keeps its line order** (a 60-line sample per scenario matched 98%, 88% and 97%). A rename must not re-sort `en-US.restext`, or else regenerate the pointers |
| 9 | `_variables.yaml`, `variables/*.yaml` | `name: 'type'` mapping keys; hand comments using shorthand (`scoreA-D`, `nameA-D`) | rows in the variables table above | Line-anchored regex on `^  name:`; shorthand comments by hand. A var must be renamed in both `_variables.yaml` and `template-*.yaml`, or two variables silently coexist |
| 10 | `mwf-common-assets/layouts/*.mws.yaml` | reads `_ProgressRound` (`expr: 'min(_ProgressRound + 1, 9)'` in 5 layouts), let `roundNum`; no restext keys | 5 | Shared by all four modules. A rename must land in lockstep, along with `scripts/apply-template.ps1`'s `Get-SharedProgressVariable` regex, Masterwork's extractor (`_ProgressRound` is emitted by `PassageBodyVisitor.cs:760` and `V2Serializer.cs:1394,1800`), the spec, and `progress-map.json`'s `_comment` |
| 11 | `manifest.yaml` (modules, asset pack, voice packs) | none today. Achievements (spec §9) would carry `restext://` labels and `record` ids, but none are declared | 0 | n/a |
| 12 | `scripts/apply-template.ps1` and template-shared names | Copies 11 `_Setup_*`/`_Scoring_*` passages and `variables/{players,scoring}.yaml` into each scenario (all byte-identical today). Merges referenced template keys into each scenario's `en-US.overrides.restext` **add-only**; `Common_Close`/`Common_Continue` are hard-coded (lines 286–287) | 11 passages, 25 vars and about 20 keys × 3 scenarios | Rename in the template, then re-run the script. The add-only merge then leaves old keys behind in `en-US.overrides.restext`, so delete them by hand. The `fr.overrides.restext` copies are not handled by the script. The shared vars are also **extracted scenario vars used all through scenario logic**, so renaming `townname` or `nameA` is a four-module rename, not a template one |
| 13 | `.source/en-US.common.restext` | `Key=Value`, curated names fed to `--common-restext` | 610 / 381 / 688 keys, of which 288 / 371 / 374 are used by the module | Token regex. Only matters for scratch re-extractions (extraction is frozen, ADR 0006) |
| 14 | `.source/_translate-report.fr*.md`, `_reconcile-report.fr.md` | Keys in headings and table cells (`` ### `Key` ``); quoted English and French text with `{var}` | translate report: about 1,690 / 1,978 / 2,024 / 215 keys; reconcile: about 441 / 591 / 515 | Generated history. Token regex works but is cosmetic; see "Not yet specified" in #36 |
| 15 | `.source/drafts.fr.json` | JSON object key | 1 each (`Common_YouHaveUnlockedEnding`, already semantic) | Token regex |
| 16 | `.source/terms.fr.yaml`, `tools/translate-verify/terms.fr.yaml` | keyed by English term (`en`, `source`, `target`), **no restext keys or variables** | 0 | Rename-neutral |
| 17 | `logic-lint.allowlist.yaml` (COD, FOTU) | `literals:` are passage IDs; `shared_keys:` would hold key pairs but is empty | 0 keys today | Token regex if any `shared_keys` exist at rename time |
| 18 | Voice packs, `audio-map.json`, `progress-map.json` | Narration slugs and map keys are **passage names**, not keys or variables | 0 (apart from the `_ProgressRound` comment) | Rename-neutral; passage IDs are out of scope |
| 19 | `tools/translate-verify` prompts and tests | Prompts cite `{nameA}` as a placeholder example; tests use synthetic keys (`Hall_001`, `Setup_Title`) | 2 | Leave as is. Editing a prompt changes every call hash and reruns everything |
| 20 | Module READMEs, `VIEW-REQUIREMENTS.md`, repo `CLAUDE.md` | Prose, including wildcard and slash shorthand: `Scoring_*`, `Setup_*`, `Countdown_Three/Two/One/Reveal`, `exposeA`, `_ProgressRound`, `demoWellVisits` | about 10 | By hand |
| 21 | Dev-note passages' own restext | `VariableList_ATOW_*` and friends document variables in prose, e.g. `{nameA}/B/C/D/E Player name` | 39 keys in ATOW alone | Placeholders follow surface 2. The `/B/C/D/E` shorthand needs a hand edit |

### Masterwork (code repo)

No Masterwork test or code loads the real module files. Tests use inline fixtures that borrow
module names (`sepinc1`, `nameA`, `warwinner`, `Number_Two_Lower`, `Gen1CreepyYes_001`, ...), so a
module rename breaks nothing there. The couplings that do exist:

| Where | What | Effect of a rename |
|---|---|---|
| `src/Masterwork.App.Shared/Pages/Play.razor:311` | `Variables.TryGetValue("townname", ...)` builds the default save name | Renaming `townname` silently falls back to "Session". This is the **only runtime coupling to a module variable** |
| `src/Masterwork.ModuleFormat/VariableManifest.cs:59` | Legacy `standard_variables:` list types `players` as int | Inert: no module uses `standard_variables:` |
| Extractor (`PassageBodyVisitor.cs:760`, `V2Serializer.cs:1394,1552,1800`, `CradleExtractor.cs`) | Emits `_ProgressRound` and `{var}_submitted` guards | Frozen. A scratch re-extraction would produce the old names (see Surprises) |
| `docs/mws-format-latest.md` (and frozen `v0.5`), `docs/extractor.md`, `docs/engine.md`, `docs/translation-checks.md`, `CLAUDE.md` | Real keys and vars as examples (`BattleTime_001`, `Fever1_017`, `Choice_Yes_Lower`, `Number_Two_Lower`, `warwinner`, `nameA`, `sepinc1`, `Martial1`, `_ProgressRound`, ...) | Illustrative only. Update the spec examples if they should match the shipped modules; leave the frozen v0.5 alone |
| Code comments (`FormattedTextExpander.cs:60` `Reign3_005`; `SpriteMapper.cs:152`; `RestextResolver.cs:193`) | Historical references | Cosmetic |
| `src/Masterwork.ModulePacker` compare-by-key lint, `checktranslation` | Key-agnostic; they read whatever keys the module has | Usable as verification after a rename (see below) |

The Masterwork-Design repo was not searched. It is reference-only since the move to issues.

## Hazards for a text replace

Each was measured, not guessed:

- **YAML field names:** FOTU's variables `target` and `id` and ATOW's `title` collide with field
  names used thousands of times (`target:` 2,580, `title:` 1,233).
- **Passage IDs:** the 17 variables listed above share a passage's name. Passage IDs appear in `target:`,
  in `# ./NNNNN-Id.mws.yaml` comments and as string literals in expressions
  (`'${round == 4 ? "Devastation1" : ...}'`, `["bar1", ..., "bar7"].shuffled(...)`).
- **String literals:** values identical to variable names, such as FOTU's `"jail"`, `"wall"`,
  `"witch"` and `"creature"` and COD's `"bar1"`–`"bar5"`.
- **Prose:** 26 / 33 / 32 variables are ordinary words in the English text outside placeholders
  (`round`, `players`, `winner`, `war`, `charity`, `build`, `target`, `test`, `them`, ...). The French
  prose doesn't use them, but the French placeholders do.
- **Prefixes:** 14 / 31 / 42 variables are a prefix of another (`bar` < `bar1`, `barin`, `barracks`).
  10 keys are a prefix of another key followed by `_` (`Focus_Biology` < `Focus_Biology_Period`).
  Whole-token matching handles both; substring matching does not.
- **Scopes:** let variables can shadow session variables (ATOW `title`), and record properties
  (`.player_name`, `.points`) are a third namespace.
- **Naming families:** `X_submitted` guards (2 / 12 / 21) pair with an input var by name; nothing in the
  engine enforces the pairing, so a rename must move both. The per-player families `xA`–`xE`
  (6 / 17 / 15 roots) and per-slot numbering (`bar1`–`bar5`) are structure a convention should keep.

## Verification already available

- `checktranslation` confirms that every locale's placeholder set matches English per key. Today all
  locales match exactly, so any variable left unrenamed in one locale shows up.
- The resolver logs a load-time warning for a missing key (spec §3), and the packer's compare-by-key
  lint fails on keys that stop matching.
- For keys, "every referenced key is defined and every defined key is referenced" holds today, apart
  from two unused keys. That makes a cheap before/after invariant.
- No checker exists for variables. The engine throws "Unknown variable" only when a passage is
  actually rendered, so a rename tool needs its own check that each identifier resolves to a declared
  variable or an in-scope let.

## Surprises

1. **The counts are off.** 5,193 numbered keys instead of about 2,450, and 208–292 variables
   instead of about 190 per scenario.
2. **About 675 numbered keys (205 / 243 / 227) belong to dev-note passages** the player never sees and translators skip.
   Whether they get renamed, stay numbered or go with the passages (#35) is a scope decision.
3. **Generated let variables are visible to translators.** `{_rnd_BattleStart_5}`,
   `{_rpl_Player1Statsfin_0}` and similar appear in the restext of every locale: 30 / 69 / 75
   distinct names in ATOW / COD / FOTU. They are named after passages like seed keys, but they are
   variables in translator-facing text. The map scopes out seed keys and passage IDs and doesn't say
   which side these fall on.
4. **Key renames don't break saves; variable renames do.** Restext is resolved at load, so a save
   holds text, not keys.
5. **The template's shared variables are also scenario-logic variables.** Renaming `townname` or
   `nameA` touches every scenario's extracted passages, plus the app's default save name.
6. **`apply-template.ps1` merges restext add-only.** Re-running it after a rename leaves the old keys
   behind and doesn't touch `fr.overrides.restext`.
7. **11,610 generated line-pointer comments** depend on `en-US.restext` line order.
8. **Re-extraction and reconcile stop lining up.** A future scratch extraction (for an extraction bug)
   would emit the old keys and variables, and `reconcile` pairs keys by name. Keeping the old→new
   rename map as a committed artifact keeps that workflow usable.
9. **A translate-verify rerun after a rename costs a full run.** Its agents see keys and each call is
   hashed over its prompt, so renamed keys invalidate every cached call. The last ATOW run reported
   $23.64.
