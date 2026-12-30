# Working a chain of content tickets

How a scenario's refactoring chain is run: one coordinating agent, one subagent per ticket, stacked PRs, and the maintainer reviewing as it goes. First used for A Time of War (#136 to #139). The Cost of Disease (#141 to #147) and Fear of the Unknown (#148 to #155) follow it.

Start it with the ticket numbers: "Work #141 to #147 with `docs/agents/ticket-chains.md`." The user asking for this process is what permits the subagents. A single ticket is still worked with `/implement`.

## Roles

| Who | Does | Never does |
|---|---|---|
| **Coordinator** (the main session) | Orders the tickets, briefs subagents, checks their work, reports to the maintainer, applies the answers, restacks branches | Merges, or trusts a report it hasn't checked |
| **Subagent** (one per ticket) | The whole ticket: read-through, changes, tests, checks, branch and PR | Spawns subagents, merges, or settles an ambiguous intent itself |
| **Maintainer** | Answers questions, reviews and merges | |

Only one subagent works at a time. Usage is limited, and each ticket builds on the one before.

## The loop

1. **Read** the tickets, the rules in [Masterwork#88](https://github.com/GameGhost/Masterwork/issues/88), and [content-ticket-brief.md](content-ticket-brief.md).
2. **Launch** a fresh subagent for the next ticket. Its prompt gives the ticket, the branch to create, the base branch, the brief to read, and anything ruled since the brief was last updated. The first ticket branches from `main`. Each later one branches from the ticket before it, and its PR has that branch as base.
3. **Check** the result yourself:
   - Read the diff, logic first: each changed condition, draw and write against the source and the ticket.
   - Rerun `check`, `test`, `playcheck` and `checktranslation`, and confirm CI on the pushed commit.
   - Compare the PR's claims with what you find, and correct the PR body where it's wrong.
4. **Report** to the maintainer (below), then launch the next ticket without waiting for answers.
5. **Apply the answers** to the branch of the ticket they belong to, in new commits. Move each answered question in the PR body to a "Maintainer's answers" section.
6. **Restack** the later branches on the changed one, so the history stays one clean line, and rerun the checks on each.
7. **Carry it forward.** A ruling that applies beyond its ticket goes into the brief, so the next subagent has it. Tell a running subagent too.

## Reporting a ticket

Lead with the result and the PR. Then:

- **Highlighted changes:** what players will see or do differently, with before and after. Not every edit.
- **Checks:** what passed, and what wasn't checked, such as screens nobody looked at.
- **Questions**, numbered on from the last ticket's if those are still open, each one answerable without opening a file: the exact text on screen, where it appears and what comes before it, why it's in doubt, and a recommendation. Say how players get to the screen, and what the module does and doesn't track about it. When it depends on the board or a component, say which page or piece to look at.

An answer that covers only part of a question leaves the rest open. Ask again with more context instead of guessing.

## Working beside a running subagent

- The subagent has the main checkout. Edit other branches in a worktree of your own (`git worktree add <scratch>/wt136 feat/136-…`), and remove it afterwards.
- Never rebase or push the branch a subagent is working on. Tell it that branches below it moved, and rebase its branch once it's done.
- Restack with `git rebase --onto <new base> <old base tip>`, and push with `--force-with-lease=<branch>:<old tip>`.
- Conflicts in preview comments are expected. Drop the branch's last preview commit, rebase with `-X theirs`, then run `previews` and commit.
- `-X theirs` can silently drop a lower branch's change where both branches touched the same lines, tests included. Afterwards, diff against the old tip, ignoring preview comments: every change of the lower branches should show, and nothing else.
- It can also mangle a file: when the lower branch re-indented what the upper one changed, the result may be the two versions run together. For each file both branches changed, look at the result. Where it's wrong, take the lower branch's version and make the upper branch's change again.
- A passage renamed in one branch and edited in the other stops the rebase with a modify/delete conflict, which `-X theirs` doesn't settle. Keep the deletion, continue, and check that the edit is in the renamed passage.
- In a scratch worktree, give `verify-mechanical.ps1` the code repo with `-CodeRepoPath`. It otherwise looks beside the worktree.
- A PR that conflicts with its base gets no CI. Restack it first, or start `modules.yml` by hand on the branch.

## Proving that nothing changed

For a change meant to leave play the same:

- `scripts/verify-mechanical.ps1 -Base <commit before>`. Without `-Base` on a clean tree, it compares the commit with itself and proves nothing.
- Replay stops each walk at its first difference. When an expected difference hides the rest, such as a rewritten `target`, `record` both versions, unpack the traces, blank out that one field and compare everything else.
- New tests should fail on the old passages. Run them there once.
- Before reporting that a value was never set, or that a case is new, trace every passage that writes it. A wrong "before" in a PR sends the maintainer looking for a bug that wasn't there.
- For a change to the timeline, play the same seeds on the old and new modules: each must end on the same passage with the same variables. Passage tests can't see whether a screen makes an entry.

## When the chain is done

Every PR is open, stacked, green and without open questions, or its open questions are listed. The maintainer merges from the bottom up. Update this file and the brief with what the chain taught.
