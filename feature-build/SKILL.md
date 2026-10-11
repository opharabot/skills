---
name: feature-build
description: Build phase for a feature. Walks the issue task graph with tracer-bullet slices, each built by two-agent TDD (Agent 1 writes failing unit tests, Agent 2 implements) in parallel isolated worktrees, then e2e tests, code review, and a human testing gate. Run after the `feature` design phase is approved.
---

You are running the feature build process. Follow these phases in order. Apart from the final testing gate, do not stop to ask the user anything you can decide or verify yourself.

## Before Starting

Read these files to load all context:
1. `CLAUDE.md` — project stack, how to run unit and e2e tests, typecheck and lint commands
2. `docs/prd/` — the PRD and architecture note for the feature being built (ask the user only if ambiguous)
3. `docs/issues/` — all open issues (exclude anything in `docs/issues/done/`)

The issues are a **task graph**: each declares the issues that block it. The **frontier** is every open issue whose blockers are all done. The architecture note's **Test seams** say where tests are allowed to go.

State which feature you are building and the list of open issues, then continue without waiting.

Create the **integration branch** (`feature/FEATURE-SLUG`) from the current branch. All work lands there. Never commit to the main branch directly.

## Phase 1: Frontier loop

Repeat until no open issues remain:

1. Compute the frontier.
2. Build every frontier issue **in parallel**, one **ticket worker** per issue. Each worker runs in its own isolated worktree (a separate checkout on its own branch, created at `worktrees/<issue-number>-<slug>` inside the repo; add `worktrees/` to `.git/info/exclude` first so it never shows up in `git status` or gets committed) so workers cannot overwrite each other's files. If your environment cannot run workers in parallel or cannot create isolated checkouts, build the frontier one issue at a time on a branch per issue.
3. As each worker finishes, merge its branch into the integration branch (see Merging), then recompute the frontier. Newly unblocked issues start immediately.

Communicate with workers through **pointers**, not copies: give them the paths to `CLAUDE.md`, the PRD, the architecture note, their issue file, and the integration branch name. Don't paste file contents that are already on disk.

### Ticket worker: two-agent TDD

Each ticket worker coordinates two fresh agents (new session each, no shared context with each other or with this conversation). Tests are unit and fixture tests only, at the seams listed in the architecture note. No e2e tests at this stage: they are slow, and they collide when run in parallel.

**Confirm the base.** The worktree must be based on the integration branch tip. Reset onto it if not.

**Agent 1 — tests.** Instruction:

> You are Agent 1. Your only job is to write failing unit or fixture tests that cover every acceptance criterion of this one issue, at the seams named in the architecture note. Tests verify behavior through public interfaces, never internals; do not mock internal collaborators, and never recompute the expected value the way the code will (use literals or worked examples from the PRD). Read CLAUDE.md for the test setup. Run the tests and confirm they fail for the right reason (an assertion about missing behavior, not an import error, typo, or broken infrastructure). Fix your tests until they do. Commit the test files. Do NOT write any implementation code. Report the test file paths and what each test covers.

**Agent 2 — implementation.** Instruction:

> You are Agent 2. Your job is to implement this one issue until its tests pass. Read CLAUDE.md for the stack and conventions. The committed failing tests are your specification — do not modify, delete, or skip them. Implement only what is needed to make them pass; no speculative features. Run typecheck and the single test files often, and the full unit suite once at the end. Commit your work. Report when everything is green.

**Verify (done by the worker, mechanically).**
- Test files are unchanged since Agent 1's commit. If Agent 2 touched them, reject and send Agent 2 back.
- Typecheck, lint, and the full unit suite pass.
- If anything fails, return the failure output to Agent 2. If the tests themselves are wrong (they contradict the issue's acceptance criteria), return them to Agent 1 with the reason. Allow at most 3 round trips, then stop and report the issue as blocked with the evidence.

**Finish.** Merge the integration branch tip into the ticket branch, re-run the unit suite, and report done.

### Merging

Merge the ticket branch into the integration branch (a fast-forward when the ticket branch is up to date). If conflicts arise, resolve them preserving both sides' intent, then run the full unit suite on the integration branch. If the suite breaks, fix it before the next merge.

Move each completed issue file from `docs/issues/` to `docs/issues/done/` on the integration branch.

If an issue ends up blocked, keep going with everything that doesn't depend on it, and include it in the final report.

## Phase 2: E2E tests

Spawn a fresh agent (new session) that has NOT seen the implementation or the unit tests. Give it:
- `CLAUDE.md` for the e2e infrastructure and approach
- The PRD (its acceptance criteria are the spec)
- This instruction:

> You are the e2e agent. Write e2e tests that cover the PRD's acceptance criteria end to end, the way a user would exercise the feature. Do not read the implementation to decide what to assert. Run them against the integration branch. Report which pass and which fail, with the failure output.

If tests fail, spawn a fresh implementer agent with the failure output to fix the **feature code** (not the tests). If it believes a test contradicts the PRD, it reports that instead of editing the test, and you judge it against the PRD. Re-run. Allow at most 3 rounds, then report what is still failing.

## Phase 3: Review

Run a code review of the integration branch against the base branch (the `code-review` skill or command if your environment has one).

Apply the findings that are clear fixes (bugs, standards violations, spec mismatches) in a single implementer agent, then re-run the unit and e2e suites. Do not apply judgment calls, taste changes, or refactors that widen scope: list them in the report instead.

## Phase 4: Clean up

Remove every ticket worker worktree (`git worktree remove`), delete the ticket branches that are already merged, and remove the `worktrees/` directory. Confirm with `git worktree list` that only the main checkout remains. Do this before reporting.

## Phase 5: Human Testing Gate

Report to the user, briefly:
- The integration branch name and how many issues were built
- Test results (unit and e2e), in one line each
- Any blocked issues, failing tests, or review findings left for them to decide
- How to start the stack to try the feature

Then say:

> The implementation is ready on `feature/FEATURE-SLUG`. Please start the stack, exercise the feature manually, and verify it meets the acceptance criteria. Reply **approved** when done, or describe any issues to address.

Do not proceed until the user explicitly says approved. When approved, offer to merge the integration branch into the base branch; do not merge or push without the user's say-so.
