# translate-verify

Translates a scenario's strings, or the app's interface strings, from English into another
language and checks every one by round trip. It works the same for any language and any starting
point:

- **An official translation** (the first use: the French edition's text, reconciled by
  `Masterwork.Extractor reconcile`). It revises the drafts reconciliation left, writes the strings
  that have no official translation, and verifies the official ones.
- **A community translation**: a `<locale>.restext` written by hand, with or without
  `# origin:` comments. It verifies every string and fills the gaps.
- **Nothing**: it writes the whole locale from scratch, with each string verified the same way.

The process was decided in [GameGhost/Masterwork#23](https://github.com/GameGhost/Masterwork/issues/23).

## What it does

For one scenario (or the app), in this order:

| Stage | Who | What |
|---|---|---|
| terms | agent, once per scenario | Mines the scenario terms (cards, places, characters) from its existing translation into `.source/terms.<locale>.yaml`. |
| forward | agent, per group of passages | Translates every `draft` and missing string, whole passages at a time, given each passage's aligned translation. |
| checks | `checktranslation --fix` | Makes the mechanical fixes (typography, edge spaces, the space after a placeholder or closing marker, term casing), then runs the integrity and term checks. |
| back | agent, per group of passages | Translates the translation back into English, blind: it sees only the translation, its passages and the term base reversed. |
| judge | agent, per group of passages | Compares English, back-translation and translation. Verdict per string, with a minimal fix for every fail. |
| revision | checks, then agents | Typo and integrity fixes are re-checked deterministically only. Meaning and term fixes are back-translated and judged once more. |
| write | — | The locale file with `# origin:` comments, and the report. |

Every agent call is a separate headless `claude -p` call, with no tools and no project context.
A call sends a group of passages (or of app strings), filled in order up to `-GroupSize` strings,
each under its own heading. A passage is never split. Each call gets only the terms its strings
use: the forward agent and the judge get those whose `source` pattern matches the English of any
string sent, context included, and the back-translator those whose `target` pattern matches the
translation. The `forbidden` list is always sent whole. Every prompt starts with its fixed text
(instructions, integrity rules, style, forbidden list) and ends with what changes per call (the
round, the terms, the passages), so the fixed part is a prompt-cache read on every call after the
first.

Verdicts are `pass`, `fail: meaning`, `fail: typo`, `fail: term` and `fail: integrity`. Text a
person translated (official or existing) keeps its wording unless it fails, and a change of mood in
its narration fails on meaning. Agent-written text is held to the English fully. Any hard check
failure stops a string from passing.

After one revision round a string that still fails is **unresolved**. It ships its latest attempt
that passes the hard checks. If none does, the input is kept rather than ship a broken placeholder
or marker: a draft stays `draft` (so the next run picks it up again), and a missing string stays
missing, so the app falls back to English. Fix such strings by hand and run again.

## Before you run it

- PowerShell 7.2 or later.
- [Claude Code](https://claude.com/claude-code), signed in, with `claude` on the `PATH` (or pass `-Agent`).
- The .NET SDK and a [Masterwork](https://github.com/GameGhost/Masterwork) checkout beside this
  repo (or pass `-CodeRepoPath`). The runner builds its `Masterwork.ModulePacker`, whose
  `checktranslation` command runs the checks (`docs/translation-checks.md` there).
- `terms.<locale>.yaml` and `style.<locale>.md` for the target locale, here. See
  [A new language](#a-new-language).
- Optionally, the scenario's starting `<locale>.restext`: the official French from
  `Masterwork.Extractor reconcile` (`docs/extractor.md` in Masterwork), or a community translation.
  Without one every string is written from scratch.

## Running it

A scenario. Mine its scenario terms first and review them, since every later stage uses them:

```powershell
./tools/translate-verify/translate-verify.ps1 -Module a-time-of-war -Locale fr -StopAfter terms
# review and commit a-time-of-war/.source/terms.fr.yaml, then:
./tools/translate-verify/translate-verify.ps1 -Module a-time-of-war -Locale fr -StageModel @{ back = 'sonnet' }
```

Back-translation is blind and mechanical, so the recommended command gives it Sonnet. The other
stages keep the default model.

**Settle the drafts file and the term base before the forward stage.** Every call's prompt carries
the shared inputs (the style guide, the forbidden list, the drafts file's `description`), so
changing one changes every call's hash and reruns the whole stage: an edited drafts `description`
reruns every forward call. An edited term reruns only the calls whose strings use it.

The scenario terms are mined from strings a person translated: `official`, or with no origin comment.
With no starting translation there is nothing to mine, and the file is written empty.

The app's interface strings:

```powershell
./tools/translate-verify/translate-verify.ps1 -Resx <Masterwork>/src/Masterwork.App.Shared/Resources/AppStrings.resx -Locale fr
```

| Option | Effect |
|---|---|
| `-Locale` | Required. Needs `terms.<locale>.yaml` and `style.<locale>.md` here. |
| `-Model` | Passed to `claude` as `--model`, for every stage `-StageModel` doesn't name. Default: Claude Code's own default. |
| `-StageModel` | A model per stage, keyed `terms`, `forward`, `back` or `judge`: `@{ back = 'sonnet' }`. The revision round uses its first round's model. |
| `-GroupSize` | The most strings one call sends, context included. Default 40. A passage bigger than that goes alone. Changing it reruns every call. |
| `-Parallel` | Agent calls at once. Default 4. |
| `-StopAfter terms` / `forward` | Stop after mining the scenario terms, or after the drafts. |
| `-Drafts <json>` | Earlier translations from another source, revised for missing strings (below). Default: `.source/drafts.<locale>.json` if present. |
| `-WorkDir` | Stage outputs. Default `.translate-verify/<module>/<locale>/` (gitignored). |
| `-Report` | Default `<module>/.source/_translate-report.<locale>.md`, beside the reconciliation report. For the app, `report.md` in the work directory. |
| `-CodeRepoPath`, `-NoBuild` | The Masterwork checkout; skip rebuilding the packer. |
| `-Agent` | The agent command and leading arguments, instead of `claude`. |
| `-TimeoutMinutes` | How long one agent call may run before it's stopped and retried. Default 20. |
| `-WaitForReset` | At a usage limit, wait for the reset and carry on instead of stopping (below). It can hold the shell for hours. |
| `-DryRun` | Build every stage's calls but call no agent (below). |

### Dry run

`-DryRun` builds every stage's calls without calling an agent, and prints each stage's call count,
total and median prompt bytes, and the keys it asks for (their count and a digest), writing the key
lists to `dry-run.json` in the work directory. Each later stage is fed from the answers already in
the work directory, matched by key with their hashes ignored, so a dry run over a finished run's work
directory shows what a change to the prompts or the grouping would send, before paying for it. A key
with no stored answer is counted, and its later stages go without it. The checks still run; the
locale file, the scenario terms and the report are not written, and no agent needs to be installed.

An official scenario takes about 350 calls. A dry run of The Cost of Disease (1,978 strings) over
its first run's answers came to 56 forward, 99 back-translation and 99 judge calls, and 50 of each
in the revision round.

### Prior drafts

A drafts file gives earlier translations of strings the locale file lacks: the Unity app's French,
say, or an older community translation. The forward agent revises them instead of starting from
nothing.

```json
{
  "origin": "unity",
  "description": "the Unity app's French",
  "strings": { "Setup_Title": "Le village" }
}
```

A revised draft gets the origin `<origin>, revised`. The format spec lists the origins the app
knows (`docs/mws-format-latest.md` §3 in Masterwork); use one of those.

### Strings outside restext

A manifest's display metadata (`title`, `description`, `info.playtime`, voice track names) and a
label a stylesheet draws with `content:` aren't restext, but they are verified the same way. Write
them into an `en-US.restext` in a scratch folder under `.translate-verify/` (gitignored), with a
`manifest.yaml` giving just the package's `title`. Copy the package's `.source/terms.<locale>.yaml`
into the scratch folder's `.source/` before every run: the runner reads the scenario terms from the
folder it's given, and an old copy brings back term mistakes since fixed in the package. Then run the
runner on that folder with `-Report` pointing beside the package:

```powershell
./tools/translate-verify/translate-verify.ps1 -Module .translate-verify/_staging/mwf-common-assets -Locale fr -Report mwf-common-assets/.source/_translate-report.fr.md
```

For a module whose restext already has a report, name this one `_translate-report.<locale>.manifest.md`.
Name each key for where the string appears (`Manifest_Title`, `SetupPopup_HeaderLabel`), since
the agents see keys, not comments. Then copy each verified string into its manifest as a localized
list entry with an `# origin:` YAML comment, or into the stylesheet as a `:lang(<locale>)`
override. The report lists every string's English, so it is all a rerun needs.

### Adding or changing app strings

The app's interface strings live in Masterwork's `AppStrings.resx`, and each language in
`AppStrings.<locale>.resx` beside it. Masterwork's test suite fails until every English key has a
French entry, so translate a new or changed string in the same change that adds it:

1. Add the English key, or change its text. Never write the translation yourself: leave a new key
   out of the locale file, and delete the locale entry of a key whose English you rewrote. Text
   already in the file counts as a person's, and the judge only fails it for a real error, so a
   stale entry gets a minimal fix instead of a fresh translation.
2. When a string names a button or a setting, quote its label exactly as its own key's English
   says it, in straight double quotes: `"Save and Quit"`. Write a placeholder's part as `…`:
   `"Update to v…"` names `Update to v{0}`. The runner then sends that key's translation along as
   context, and the agents use it rather than guessing.
3. Keep each key prefix (`Help_`, `ManageModules_`) at 40 keys or fewer. A bigger group is split in
   two, which renumbers every later group and reruns all their calls.
4. Run the command above. It needs `claude` on the `PATH`; with Claude Code installed only as the
   VS Code extension, add the extension's `resources/native-binary` folder to the `PATH` rather than
   passing `-Agent`, since the agent command is part of every call's hash (see below).
5. Read the report (`report.md` in the work directory): each translator note, and every string
   with the game's name or another placeholder filled in. A placeholder hides grammar around it from
   the judge, such as French's `de` before a title that starts with an article.
6. Commit the locale file with the English. Commit a report for the strings you changed beside the
   resx's other reports in Masterwork's `docs/` (`translate-report.AppStrings.<locale>.<topic>.md`),
   noting any hand fixes.

### Stopping and resuming

Each agent answer is saved under the work directory with a hash of its exact request. Run the same
command again and finished calls are skipped, so an interrupted or failed run picks up where it
stopped. A call whose input changed (an edited string or term, a new forward draft) runs again, and
only that one: an unchanged translation keeps its back-translation. A call is a group of about 40
strings, so an edit reruns its whole group, not just its passage. A change to `-Model`, `-Agent`,
`-StageModel` or `-GroupSize` reruns every call it touches.

A failed call is retried once, then left with a `.err` file beside its answer's place. A usage
limit is different: when a call hits one, no further call starts, each call that hit it gets one
line in the output, and the run stops with the agent's message, which names the reset time. Calls
that finished are kept, and a call that hit the limit doesn't count as a try. Run the same command
again after the reset.

With `-WaitForReset` the run waits instead. It sleeps until a minute after the reset the message
gives (`resets 11:50pm (America/Edmonton)`, the next time that clock shows it), or 30 minutes when
the message gives no time it can read, such as a date. Then it tries one call alone: if it hits the
limit again it waits again, as often as it takes, and otherwise it carries on at full `-Parallel`. A
probe that fails for another reason counts as that call's try, like any failure.

The locale file and report are written only at the end. Running again after a finished run
verifies the written file afresh: every string is then in the verify bucket.

## Output

**Scenario:** `<locale>.restext`, rewritten in the English file's order with a `# origin:` line
above each key (the spec's String origin, `docs/mws-format-latest.md` §3 in Masterwork). A verified
string keeps the origin its input had:

| Input | Output origin |
|---|---|
| `official`, unchanged (a mechanical fix by the checks doesn't count) | `official` |
| `official`, fixed by the judge | `official, revised` |
| no origin comment (a community translation) | none, as before |
| `draft` | `official, revised` |
| missing, with a prior draft | `<origin>, revised` |
| missing | `agent` |

If a module has an `en-US.overrides.restext` (none here does), its keys go to
`<locale>.overrides.restext`, so each file checks cleanly against its English. Keys used only in dev-note passages are left alone.

**App:** `AppStrings.<locale>.resx`, changed values rewritten in place and missing keys added. Resx
has no origin comments.

**Report:** bucket counts (passed first time, revised, unresolved, input kept, mechanically
fixed), then every changed or failed string, unresolved first, then every string that passed
unchanged. Each shows its English, translation, back-translation, verdict and reason, check
results, any revision and the translator's notes. A string's check results name the mechanical
fixes the checks made to it (`typography`, `edge-whitespace`, `space-after-closer`, `term-case`, …).
That is the only trace of a fix to an official string, which keeps the origin `official`.

## Term base

Two layers, both used by the forward agent, the judge and the checks, and reversed for the
back-translator. Each agent call gets only the entries its strings use (above):

- `terms.<locale>.yaml` (here): the shared terms for one language. For French the official
  rulebook, *Le Secret de mon père* (Origames), comes first, then the Cradle French, then the
  Unity French.
- `<module>/.source/terms.<locale>.yaml`: the scenario terms, mined from the scenario's existing
  translation. It's written only when it doesn't exist; delete it to mine again. Review it like
  code.

Each entry has `en`, `translation` and an optional `note` for the agents, and `source`/`target`
patterns for `checktranslation`; `forbidden` patterns are hard failures. The format is in
`docs/translation-checks.md` in Masterwork. Keep one `key: value` per line: the runner reads the
agent fields itself.

## A new language

The prompts, the runner and the checks are language-neutral. A language needs two files here:

- `terms.<locale>.yaml`: the game's terms, from the publisher's edition in that language if there
  is one. Start from `terms.fr.yaml`'s English column.
- `style.<locale>.md`: register (how narration, instructions to players and buttons are written)
  and typography. It goes into the forward and judge prompts as is. `style.fr.md` is the
  example.

`checktranslation` checks any locale with neutral defaults, but normalizes typography only for a
locale with its own rules (fr today; `TranslationLocale` in Masterwork, see
`docs/translation-checks.md` there). The language name in the prompts comes from the locale.

## Tests

```powershell
./tools/translate-verify/tests/run-tests.ps1
```

They run the runner on a small fixture scenario with a scripted stand-in for `claude`
(`tests/fake-agent.ps1`) and the real `checktranslation`, so they need the Masterwork checkout but
no agent calls.
