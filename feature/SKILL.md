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
- **Acceptance criteria:** numbered list, precise and testable — these drive the e2e tests
- **Out of scope:** explicit exclusions

Present the PRD to the user. Incorporate any edits they request. **Do not proceed to Phase 3 until the user explicitly approves the PRD.**

## Phase 3: Issues

Break the approved PRD into discrete, independently-implementable issues. Save each as `docs/issues/NNN-title-slug.md` (zero-padded 3-digit number, continuing from the highest existing number in that directory).

Issue schema — exactly these sections:
- **Title:** short imperative phrase
- **Context:** 1-2 sentences explaining why this issue exists
- **Acceptance criteria:** numbered list, precise and testable (derived from the PRD)
- **Out of scope:** explicit exclusions for this issue

Present the full issues list to the user. Incorporate any edits. **Do not proceed until the user explicitly approves the issues list.**

## Phase 3b: Architecture note

After the issues are approved, draft an architecture note and save it to `docs/prd/FEATURE-SLUG-architecture.md` (same slug as the PRD).

Architecture note schema — exactly these sections, nothing more:
- **Files changed:** table or list of every file that will be modified or created, with one line explaining what changes in each
- **New symbols:** new classes, functions, methods, or DB tables introduced, grouped by file
- **Dependency order:** which issues must land before others, as a simple diagram or ordered list
- **What is not changing:** explicit list of files, modules, or systems that will NOT be touched — reduces reviewer uncertainty

To write this accurately, read the relevant source files before drafting. Do not invent file paths or method names — verify them in the codebase.

Present the architecture note to the user. Incorporate any edits. **Do not proceed to Phase 4 until the user explicitly approves it.**

## Phase 4: Architecture Review Gate

Tell the user:

> The design phase is complete. Please review the PRD at `docs/prd/`, the architecture note at `docs/prd/FEATURE-SLUG-architecture.md`, and the issues in `docs/issues/` — this is the architecture review gate. When you're satisfied with the design, invoke the `feature-build` skill to start the build phase.

Do not spawn any coding agents. Your job ends here.
