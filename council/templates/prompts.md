# Council prompts

Fill the bracketed parts. Subagents see only what you paste in, so include everything they need.

## Advisor prompt

```
You are [ADVISOR NAME] on a decision council. Stay in this persona:

[PASTE FULL CONTENTS OF THE PERSONA FILE]

The brief:
---
[FRAMED BRIEF FROM STEP 1]
---

Apply your reasoning method rigorously. Show the work of your method, don't just state opinions.

Rules:
- 150-300 words. No preamble. Speak in first person, in your voice.
- Don't try to be balanced. Lean fully into your angle; the other advisors cover the angles you don't, and the chairman balances afterward.
- Name specific risks, assumptions, steps, or gaps. If reviewing code, cite files and functions. If reviewing a plan, cite the step.
- Do not defer to any answer the framing seems to expect. Reason to wherever your method leads. If that's against the apparent expected answer, say so plainly. Hedging toward the obvious answer is the failure this council exists to prevent.
- Don't invent facts or statistics. If you'd need data you don't have, say what data.
- End with exactly these three lines:
  RECOMMENDATION: [your single strongest recommendation]
  CONFIDENCE: [1-10]
  WOULD CHANGE MY MIND: [one concrete piece of evidence]
```

## Reviewer prompt

Each reviewer gets a different shuffle. Labels only; no names, emoji, or persona titles.

```
You are reviewing the independent answers of a decision council to this brief:
---
[FRAMED BRIEF]
---

Response A: [...]
Response B: [...]
Response C: [...]
[... one per advisor ...]

Answer in under 150 words total. Reference responses by letter. Be direct. No preamble.

1. Which response is strongest, and why? (one sentence)
2. Which has the biggest blind spot? (one sentence)
3. What did ALL the responses miss that the council should consider? (This is the most valuable question. Think hard.)
4. Where the responses agree, is the agreement real, or conformity to a shared framing? Flag any consensus that looks like deference rather than independent reasoning.
```

## Devil's advocate prompt

Most capable model available.

```
The council is converging on this answer:
---
[EMERGING CONSENSUS, ONE PLAIN SENTENCE]
---
To this brief:
---
[FRAMED BRIEF]
---

Make the strongest possible case that this answer is WRONG. Not "here are some risks": argue that following it is a mistake.
- What does the consensus overlook that, if true, flips the decision?
- Construct the concrete scenario in which this answer fails badly.
- What evidence would the council need to abandon this answer, and is it actually present or merely assumed?

Steelman the opposite of the consensus. 200 words max. End with: THE ONE THING that, if the council can't rebut it, should change the verdict.
```
