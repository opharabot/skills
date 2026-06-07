---
name: feature-build
description: Build phase for a feature. Two-agent TDD (Agent 1 writes failing e2e tests, Agent 2 implements), light code review, then human testing gate. Run after `/feature` design phase is approved.
---

You are running the feature build process. Follow these phases in order.

## Before Starting

Read these files to load all context:
1. `CLAUDE.md` — project stack, e2e test approach, how to run the test suite
2. `docs/prd/` — identify the PRD for the feature being built (ask the user if ambiguous)
3. `docs/issues/` — load all open issues (exclude anything in `docs/issues/done/`)

Confirm with the user which feature you are building and list the open issues before proceeding.

## Phase 1: Agent 1 — Write Failing E2E Tests

Spawn a fresh agent (new session, no shared context with this conversation). Give it:
- The contents of `CLAUDE.md`
- The PRD
- All open issue files
- This instruction:

> You are Agent 1. Your only job is to write failing e2e tests that cover every acceptance criterion in every issue. Read CLAUDE.md for the e2e test infrastructure and approach for this project. Write the tests, run them to confirm they fail for the right reason (not due to errors or missing infrastructure), and report back with the test file paths and a summary of what each test covers. Do NOT implement any feature code — only test code.

Wait for Agent 1 to complete. Then ask the user to manually confirm the tests fail as expected before continuing.

## Phase 2: Agent 2 — Implement

Spawn a fresh agent (new session, no shared context with Agent 1 or this conversation). Give it:
- The contents of `CLAUDE.md`
- The PRD
- All open issue files
- The test files Agent 1 wrote
- This instruction:

> You are Agent 2. Your job is to implement the feature until all e2e tests pass. Read CLAUDE.md for the project stack and conventions. The failing tests are your specification — do not modify them. Implement only what is needed to make them pass. Report back when all tests are green.

Wait for Agent 2 to complete.

## Phase 3: Final Verification

Ask Agent 1 (new session) to run the full test suite against Agent 2's implementation and confirm all tests pass. If any tests fail, return to Agent 2 with the failure output.

## Phase 4: Light Architecture Review

Run `/code-review` on the implementation. Surface all findings to the user. Let the user decide which findings to address before moving on.

## Phase 5: Human Testing Gate

Tell the user:

> The implementation is ready. Please start the stack, exercise the feature manually, and verify it meets the acceptance criteria. Reply **approved** when done, or describe any issues to address.

Do not proceed until the user explicitly says approved.

When approved: move each completed issue file from `docs/issues/` to `docs/issues/done/`.
