---
name: feature
description: Design phase for a new feature. Runs grill-with-docs → PRD → issues → architecture review gate. Use at the start of any new feature before writing any code.
---

You are running the feature design process. Follow these phases in order. Do not skip phases or proceed past a gate without explicit user approval.

If the user hasn't described a feature yet, ask them to describe what they want to build before starting.

## Phase 1: Grill-With-Docs

Invoke the grill-with-docs skill on the feature the user wants to build. The goal is to reach shared understanding before writing anything down. Resolve all open questions, edge cases, and design decisions.

Do not move to Phase 2 until grill-with-docs has fully concluded and the user is satisfied.

## Phase 2: PRD

Draft a minimal PRD and save it to `docs/prd/FEATURE-SLUG.md` (derive the slug from the feature name, kebab-case).

PRD schema — exactly these sections, nothing more:
- **Problem:** one paragraph describing the problem being solved
- **User stories:** bulleted list
- **Acceptance criteria:** numbered list, precise and testable — these drive the per-ticket unit tests and the final e2e tests
- **Out of scope:** explicit exclusions

Present the PRD to the user. Incorporate any edits they request. **Do not proceed to Phase 3 until the user explicitly approves the PRD.**

## Phase 3: Issues

Break the approved PRD into **tracer-bullet** issues: vertical slices, each declaring the issues that block it. Save each as `docs/issues/NNN-title-slug.md` (zero-padded 3-digit number, continuing from the highest existing number in that directory).

Slicing rules:
- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests) — vertical, NOT a horizontal slice of one layer
- A finished slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring ("make the change easy, then make the easy change") is its own issue and goes first
- A wide mechanical refactor whose blast radius spans the codebase cannot be a vertical slice. Sequence it as expand–contract: an issue that adds the new form beside the old, migration issues in batches (each blocked by the expand), then an issue that removes the old form (blocked by every migration)

Issue schema — exactly these sections:
- **Title:** short imperative phrase
- **Context:** 1-2 sentences explaining why this issue exists
- **Blocked by:** issue numbers that must be done before this one can start, or "None"
- **Acceptance criteria:** numbered list, precise and testable (derived from the PRD)
- **Out of scope:** explicit exclusions for this issue

The issues form a task graph, not a list of steps: every issue with no open blockers is on the **frontier** and can be built now.

Present the full issues list to the user, including the blocking edges. Ask whether the granularity feels right (too coarse / too fine) and whether each issue is blocked only by what genuinely gates it. Incorporate any edits. **Do not proceed until the user explicitly approves the issues list.**

## Phase 3b: Architecture note

After the issues are approved, draft an architecture note and save it to `docs/prd/FEATURE-SLUG-architecture.md` (same slug as the PRD).

Architecture note schema — exactly these sections, nothing more:
- **Files changed:** table or list of every file that will be modified or created, with one line explaining what changes in each
- **New symbols:** new classes, functions, methods, or DB tables introduced, grouped by file
- **Dependency order:** the task graph from the issues' "Blocked by" fields, as a simple diagram or ordered list, with the frontier (issues buildable first) marked
- **Test seams:** the public boundaries where unit or fixture tests will be written (one per area where possible; prefer existing seams to new ones), each with a one-line note on what it catches and what it misses. Tests are written only at these seams
- **What is not changing:** explicit list of files, modules, or systems that will NOT be touched — reduces reviewer uncertainty

To write this accurately, read the relevant source files before drafting. Do not invent file paths or method names — verify them in the codebase.

Present the architecture note to the user. Incorporate any edits. **Do not proceed to Phase 4 until the user explicitly approves it.**

## Phase 4: Architecture Review Gate

Tell the user:

> The design phase is complete. Please review the PRD at `docs/prd/`, the architecture note at `docs/prd/FEATURE-SLUG-architecture.md`, and the issues in `docs/issues/` — this is the architecture review gate. When you're satisfied with the design, invoke the `feature-build` skill to start the build phase.

Do not spawn any coding agents. Your job ends here.
