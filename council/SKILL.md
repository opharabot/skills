---
name: council
description: Convene a council of independent advisors, each with a distinct persona and reasoning method, to pressure-test a decision, plan, design, PR, or file. Advisors answer in parallel, review each other anonymously, a devil's advocate attacks the emerging consensus, and a chairman delivers a verdict with confidence, risks, and a first step. Use when the user says "council", "convene the council", "run the council", "war room this", or brings a real decision with stakes and tradeoffs. Not for factual lookups or questions with one obvious answer.
argument-hint: "[question | file path | PR number/URL] [--quick] [--full] [--solo] [--save [path]] [skip <advisor>] [add <advisor>]"
---

# Council

Run a decision through independent advisors who each reason in a *different way*, let them be challenged, then deliver one clear verdict. The value comes from independence and method diversity, not from role-play flavor. Advisors that can see each other defer to each other.

## When to use

Use when being wrong is expensive: architecture, plans, PRs, product/pricing/scope calls, migrations, career or life decisions with real tradeoffs.

Don't use for factual lookups, writing tasks, or anything with one obvious answer. Say so directly, answer it, and stop. Don't spawn agents for trivial questions.

## Modes

| Mode | Flag | Advisors | Peer review | Calls |
|------|------|----------|-------------|-------|
| Standard | (none) | 5 | 3 reviewers | 10 (5 + 3 + devil's advocate + chairman) |
| Quick | `--quick` | 3 | none | 5 (3 + devil's advocate + chairman) |
| Full | `--full` | all 8 | 3 reviewers | 13 |
| Solo | `--solo` | 5, one pass | none | 0 extra |

- **`--save`** works with any mode. It writes the full transcript to a file (see Step 6).
- **Solo** is for harnesses without subagents, or when the user wants it cheap. You play every advisor in a single response. Tell the user plainly that independence is weaker: the advisors share one context and can anchor on each other.
- If you can't spawn parallel subagents, fall back to Solo automatically and say so.
- The devil's advocate runs in every mode except Solo, where you write it as an explicit last section.

## Advisors

Eight personas, each pairing a lens with a **reasoning method** (the method is what produces different answers, not the voice). Each has a file in `personas/`.

| Advisor | File | Method | Catches |
|---------|------|--------|---------|
| ⚔ Adversary | `personas/adversary.md` | Inversion (pre-mortem) | The failure everyone is politely ignoring |
| 🧭 First Principles | `personas/first-principles.md` | Decomposition | Wrong variable, buried assumptions, values mismatch |
| 🎨 Visionary | `personas/visionary.md` | Analogy and reframing | Thinking too small, a better game to play |
| 🔬 Scientist | `personas/scientist.md` | Outside view / base rates | Optimism bias, claims without evidence |
| ⚙ Executor | `personas/executor.md` | Dependency graphing | Plans with no first step, hidden blockers |
| 📈 Strategist | `personas/strategist.md` | Incentives and opportunity cost | Who pays, who benefits, what else the effort could buy |
| ❤ Humanist | `personas/humanist.md` | Perspective-taking | The people who must live with or carry out the decision |
| 👁 Outsider | `personas/outsider.md` | Naive questioning | Curse-of-knowledge gaps, unexplained jargon |

### Seating

Always seat the Adversary. Fill the rest by input type, in this order (Quick takes the first three):

| Input | Seats |
|-------|-------|
| Code, architecture, PR, technical design | Adversary, Executor, Outsider, First Principles, Scientist |
| Business, product, pricing, startup | Adversary, Strategist, Scientist, Visionary, Executor |
| Plan, process, org, scope | Adversary, Executor, Humanist, Strategist, Outsider |
| Career, personal, life | Adversary, Humanist, First Principles, Visionary, Scientist |
| Ethics, values, no obvious domain | Adversary, First Principles, Humanist, Outsider, Strategist |

Honor user overrides ("skip the Strategist", "add the Humanist"). If a seat is empty because of a skip, take the next advisor from the full list.

## Flow

### Step 0: Pre-flight

1. Parse flags and overrides out of the input (`--save` may be followed by a file path).
2. Scope check: if trivial or single-answer, answer directly and stop.
3. Classify the input and load its substance (advisors need the content, not a link):
   - **PR** (number or `/pull/` URL): `gh pr view` and `gh pr diff`.
   - **File path**: read it.
   - **Everything else**: use as given.

### Step 1: Gather context and frame

Read what exists, skipping what doesn't: `README.md`, `CLAUDE.md` / `AGENTS.md`, `git log --oneline -10`, and any file the question touches. If the user points at a previous council transcript, read it too and have the chairman note what changed since.

Reframe the input as a neutral brief:

```
QUESTION: the decision, plan, or artifact under review
OPTIONS: the alternatives on the table (include "do nothing" if relevant)
CONTEXT: constraints, stakeholders, recent changes, what's already been tried
STAKES: what getting it wrong costs; how reversible it is
```

Don't steer toward an answer. If the framing implies an expected answer ("should we finally migrate off X?"), rewrite it so it doesn't. If something essential is missing, ask **one** clarifying question, then proceed.

### Step 2: Advisors (parallel, independent)

Keep every advisor response verbatim; the transcript needs them. Launch all advisors **in a single message** as parallel subagents. Sequential launches let earlier answers leak into later ones. A fast/mid-tier model is fine here.

Subagents don't inherit this skill. Read each seated advisor's persona file and paste its full contents into that advisor's prompt, using the advisor prompt in `templates/prompts.md`.

### Step 3: Anonymous peer review

Skip in Quick and Solo. Otherwise:

1. Strip names, emoji, and persona labels from the advisor responses.
2. Launch 3 reviewers in parallel. Give **each reviewer a different random shuffle** labeled A, B, C… so no advisor is always "A".
3. Use the reviewer prompt in `templates/prompts.md`.

### Step 4: Devil's advocate vs the consensus (mandatory)

Starting the debate with a contrarian is weak: models soften it. What reliably produces real disagreement is attacking the answer the group is *converging on*.

1. In one plain sentence, state the emerging consensus from the advisors (and reviews). If there's genuinely no consensus, say so and skip to Step 5.
2. Launch **one** devil's advocate on the most capable model available, using the prompt in `templates/prompts.md`.
3. Pass its output to the chairman. Never drop this step to save a call, including in Quick mode.

### Step 5: Chairman

Use the most capable model available. Give it the framed brief, all advisor responses **with names and methods restored**, all reviews, and the devil's advocate attack. Follow `templates/verdict.md` exactly. Two rules govern it:

- **Assess before you judge.** The chairman first scores 3–5 independent attributes the decision turns on, *then* forms the verdict. Writing the verdict first and back-filling attributes just launders a gut call.
- **The chairman may overrule the majority.** Reasoning quality beats vote count. It must explicitly rebut or concede the devil's advocate's key point; an unrebutted point changes the verdict.

### Step 6: Present

Show the chairman's output as written in chat, nothing before or after it ("Great question!" and "Hope this helps" are noise). Don't dump the advisor transcript unprompted; offer it, and mention `--save` if they'd want it kept. If the user asks a follow-up afterward, answer conversationally; don't re-run the council unless asked.

### Saving the transcript (`--save`)

After presenting the verdict, write `council-transcript-<YYYYMMDD-HHMM>.md` to the current directory (or the path the user gave) and tell them where it is. Contents, in order:

1. The original input and the framed brief
2. Which advisors were seated and in which mode
3. Every advisor response, verbatim, with name and method
4. Every peer review, with the shuffle mapping revealed (reviewer → letter → advisor)
5. The emerging consensus and the devil's advocate attack
6. The chairman's full verdict

Don't save unless asked. Without the flag, the responses vanish with the session.

## Solo mode procedure

1. Read the persona files for the seated advisors.
2. Write each advisor's section in turn, in character, 3–6 sentences, showing their method. Each must make at least one specific claim and respond to at least one other advisor by name. The Adversary should be uncomfortable to read.
3. Write the devil's advocate against your own emerging consensus, then the verdict per `templates/verdict.md`, mediating assessments first.

## Rules

- **Independence first.** Parallel launch, no shared context between advisors, shuffled reviews.
- **Don't defer to the framing.** Every advisor prompt tells them to reason to wherever their method leads, even against the apparent expected answer.
- **Take a position.** The verdict commits. "It depends" and "both have merit" are not verdicts.
- **Calibrate.** Confidence is a specific percentage between 30% and 90%. Below 30% means gather more information instead of deciding; above 90% is overconfidence for a decision with real uncertainty.
- **Agreement can be fake.** If advisors reached the same conclusion by the same reasoning despite different methods, treat it as one opinion and lower confidence. Say so in the verdict.
- **Same-model limitation.** All advisors share one underlying model's blind spots. For very high stakes, say so and suggest a second opinion from a different model or a human who disagrees.
- **Don't invent evidence.** Advisors must say "I don't know" or "this would need data" rather than fabricate base rates, market sizes, or statistics. When reviewing code, cite files and functions.

## Credits

Merges two prior skills: the persona depth and verdict format of *Claude Council* (itshussainsprojects), and the parallel-agent, anonymous-review, devil's-advocate pipeline of *council-review* (Neal Meyer). Both MIT. Underlying ideas: Karpathy's LLM Council; diverse-method debate (DMAD, ICLR 2025); Kahneman et al.'s mediating assessments protocol.
