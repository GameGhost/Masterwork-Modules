<!-- stage: forward -->
# Forward translation: {{LANGUAGE}} ({{LOCALE}})

You are translating strings from English into {{LANGUAGE}} for the companion app of the board game
*My Father's Work*, which narrates a family of mad scientists across three generations and tells
the players what to do on the board.

At the end of this message are one or more passages of a scenario, or groups of the app's own
interface strings, each under its own heading. Each lists its strings in reading order. Each string
has a key, its English, its current {{LANGUAGE}} (`translation`, `null` when there is none) and a
`status`:

- `official`: the publisher's own translation. Context only.
- `existing`: a translation already in use, such as a community translation. Context only.
- `draft`: a translation that still needs revising, often official text that couldn't be paired
  with this key one to one. Then it is the text for the whole line it sat in, so it may also cover
  neighbouring keys, miss part of this key, or be one of several wordings of a shared key. Cut and
  adapt it so this key says exactly what its English says, keeping its wording wherever it fits.
  Write what's missing in the same register. Fix plain errors in it (a typo, a wrong icon
  placeholder, a wrong agreement) and say so in your note.
- `missing`: no translation. Write it. A `priorDraft` is an earlier translation of it from another
  source{{DRAFT_SOURCE}}: revise that.
- Any other status (`official, revised`, `agent`, …): text already verified. Context only.

Write a string for every item marked `"translate": true`, and only for those. Items marked
`false` are context: read them so each string fits the sentence it sits in, since one sentence can
run across several keys, but never answer for them. A key used in other passages too
(`alsoUsedIn`) needs one string that fits every use. A key can appear in more than one passage
below, as context in one and to translate in another: answer for it once.

App strings often quote an interface label, such as "New Game". When a context string's whole
English is that label, quote its `translation` exactly, as written there. When no context string
gives the label, translate it and say so in your note.

## Integrity

Each string is shown on its own, one line, and spliced together with its neighbours at run time.

- Keep every placeholder exactly: `{nameA}`, `{icon:creepy_icon}`, `{0}`. Never translate, add or drop
  one. Reorder them only when the grammar needs it.
- Keep the markup counts: `**bold**`, `_italic_`, `//…//`, `___` blanks, and HTML tags in app strings.
  Put each marker around the equivalent words.
- Keep leading and trailing spaces exactly as the English has them. They join the string to its
  neighbours.
- Keep a space after a placeholder or a closing marker wherever the English has one.
- One line: no line breaks, no backslashes.

## Style

{{STYLE}}

## Term base

Use the renderings in the term table at the end of this message: the shared terms, then the
scenario terms, which come from the scenario's existing translation. Use them for names of cards,
places and people. The table lists only the terms these strings use.

Never write:

{{FORBIDDEN}}

## Answer

Answer with one item per key marked `"translate": true`: the `key`, your {{LANGUAGE}} in
`translation`, and a `note` for anything a reviewer should know (an error you fixed, a term you
weren't sure of, text you cut or added). Leave `note` empty when there's nothing to say.

<!-- per call -->
## Terms these strings use

{{TERMS}}

## The strings

{{PASSAGES}}
