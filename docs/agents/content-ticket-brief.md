# Brief for a subagent working one content ticket

You work one ticket, alone, as part of a chain ([ticket-chains.md](ticket-chains.md)). Your prompt names the ticket, your branch and its base. The tools come from the sibling code repo, `<Masterwork>`. Don't change that repo.

## Read first

1. The ticket with its comments, and "Rules for every content ticket" in [Masterwork#88](https://github.com/GameGhost/Masterwork/issues/88).
2. The resolution comments of the decision tickets it links to. They win over any summary.
3. This repo's `CLAUDE.md`, and `docs/passage-tests.md` in the code repo.
4. [`my-fathers-work-template/AUTHORING.md`](../../my-fathers-work-template/AUTHORING.md): the standard patterns, with examples to copy.
5. The PRs before yours in the chain, for their style and the maintainer's answers.

## Rules

- **Mechanical and intent changes never share a commit.** Order: logic, text, then one last commit of regenerated previews.
- **Wording stays as written**, apart from typos and obvious errors. Unusual period wording is the narrator's style.
- **French changes with the English.** Joining or trimming official French stays by hand. New or rewritten French goes through `tools/translate-verify`, on a scratch set of only this ticket's strings.
- **Narration:** a passage with an `audio_track` must still match its recording.
- **Passages tagged `template`** are edited in the template, then synced.
- **Evidence for an intent change:** the printed game, then the script's evident intent (`.source/`), then the official app.
- **The app tracks only part of the game.** Tokens, the board and the players track the rest, so an instruction about something the app doesn't know isn't a bug.
- **Anything ambiguous stays as it is** and goes on the list of questions.
- **Passage tests are what the maintainer reads** to accept a behaviour change: name each for the behaviour it shows, and keep it short and in play order.
- Never mention local-only repos or how a decision was reached in comments.

## Simple expressions

Authors have little code experience, and a visual editor may show this logic later. One simple step per expression; more lines are fine.

- Build a list with one `conditional` per item that appends to it, not with spreads and ternaries inside the array.
- To leave a known item out of a list, use `except`, not a loop: `players.except(panaceaCreator)`.
- One ternary at most in an expression, and never mixed with a random draw.
- To choose the next passage, set a `nextPassage` let in `onclick` or `onclose`, and use `target: '${nextPassage}'`. That keeps the choice and its draw at the click.
- Two or more conditions in order: the `conditions:` list. One value with several cases: `switch`.
- `switch` tests a plain variable. For a record's field, set a let to the field first.

## Rulings that apply to every scenario

- "a Resource" in a reward names the kind of reward, not the amount.
- "Yay" is what the printed components say.
- "The … Years of the … Generation have ended", with "have".
- "The player(s) with the most … gain", with "gain".
- "Bid" only when players bid coins or resources. For a vote or a choice, say so.
- A printed name on the board or a component wins over the app's.
- A Location can be named after a person: "Farmer's Apprentice" and "Blacksmith's Apprentice" are printed on the Village Chronicle.
- A picture for flipping a Flag token shows the side that should be face up.
- A warning about a penalty shows on every card the penalty applies to.
- After a shared win, an ending names nobody.
- The Angry Mob token "overtakes" a player when it reaches the player's space. In French, "rejoint", not "dépasse".
- Where two players bid instead of voting, the result screen doesn't mention votes.

## Checks

Build the packer once, then run the built program, not `dotnet run`. Run the four checks at the same time, each to its own log:

```sh
PK=<Masterwork>/src/Masterwork.ModulePacker/bin/Debug/net10.0/Masterwork.ModulePacker   # .exe on Windows
$PK check <module> mwf-common-assets
$PK test <module> mwf-common-assets
$PK playcheck <module> mwf-common-assets
$PK checktranslation <module>/en-US.restext <module>/fr.restext \
  --termbase tools/translate-verify/terms.fr.yaml --termbase <module>/.source/terms.fr.yaml
```

- `checktranslation` needs both term bases. With one, it reports false failures.
- Don't edit the module while a check reads it.
- Run `scripts/verify-mechanical.ps1` for each mechanical commit, with `-Base` set to the commit before it.

## Screen captures

- Take each capture's variables from a state reached in play, not from guesses. Set `lastDate` for passages that use `Shared_NextMonth`, and the `_submitted` flags where a prompt would cover the screen.
- To save time, capture from a copy of the module in which the passages that aren't captured or included have `nodes: []`. Each capture then takes about 5 seconds instead of 25.
- Run at most two captures at once, and nothing heavy while they start.

## Traps

- An unknown key in a node, such as `branches:` for `conditions:`, passes `check`, and the `else` always shows. Only a passage test catches it.
- Adding or removing a restext line shifts the preview comments of most passages.
- Many passage files start with a byte order mark. A script that rewrites them must keep it.
- `hides:` treats a placeholder as a wildcard, so a string with one can match its own variant. Use `shows:` for the variant instead.
- Numbered keys must be read in order. Give a string shared by two branches a name instead of a number.
- When stripping trailing spaces, keep the one before a link.
- A popup that opens with the screen can change what the screen's text describes. Check the order before calling a text wrong.
- translate-verify removes anything the English doesn't say, including useful advice in the official French. Put it back from the official text.
- On a phone, a title of three lines or a subtitle under a two-line title covers the first lines of the text. Keep titles short, and put a journal's heading in the text, in bold.
- Look at the pictures of a card or token in the module before asking what is printed on it.
- A setup popup shows its "SETUP" heading only beside a picture. Taking the picture away takes the heading too.
- A title or subtitle is evaluated even when the passage goes straight on to another, so a variable that isn't set yet fails the play check there.
- When a title takes two lines in either language, give the player's name in a timeline label instead of a subtitle.

## Branch and PR

- Assign the ticket to yourself. Create your branch from the base in your prompt; the PR's base is that branch.
- The PR body: summary, a table of behaviour changes (passage, before and after, intent and evidence, test), text changes, questions, evidence with real numbers, and what wasn't checked. End with `Closes #<n>. Part of GameGhost/Masterwork#88.`
- Wait for CI and report its result. Never merge, and leave the working tree clean.

## Final report

PR and branch, commits, passages read, each logic change with its evidence and test, notable text and French changes, exact check results, each acceptance criterion as met or not, every question with its exact on-screen text and your recommendation, and anything skipped or uncertain.
