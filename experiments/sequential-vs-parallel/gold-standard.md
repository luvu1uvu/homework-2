# Gold standard — sequential-vs-parallel benchmark fixture

**Not readable by subagents.** This file is the scoring key for
[`fixture.md`](fixture.md). It is used only by the main agent, after both benchmark
conditions have completed, to score the six reviewer outputs. Task prompts do not
reference this file, do not contain these IDs, and do not contain these explanations.

Line numbers below refer to the final committed version of `fixture.md` (193 lines).

---

## Category A — Product scope / UX (4 defects)

### A1 — Confirmation-screen contradiction

- **Category:** Product scope / UX
- **Lines:** §2.2, lines 37–39, directly contradicted by §2.5, lines 58–60.
- **Explanation:** §2.2 states "every completed debit card transaction shows a
  round-up summary … on the transaction confirmation screen." §2.5 states round-up
  summaries "must **never** appear on the transaction confirmation screen." These are
  mutually exclusive requirements for the same screen.
- **Expected finding:** A reviewer must quote both §2.2 and §2.5 (or their line
  numbers) and state that they contradict each other.

### A2 — Undefined overdraft/negative-balance behavior

- **Category:** Product scope / UX
- **Lines:** §2.4, lines 46–54, specifically lines 53–54.
- **Explanation:** Eligibility tiers are defined for balance "$0–$500" and "above
  $500." Nothing is defined for a balance below $0 (overdraft), and the text states
  the engine does not check balance sign before transferring funds.
- **Expected finding:** A reviewer must identify that the boundary/edge case of a
  negative or overdrawn balance has no defined behavior.

### A3 — Currency mixing without conversion methodology

- **Category:** Product scope / UX
- **Lines:** §2.6, lines 62–67 (especially the $3.20 → €4.00 example), in tension
  with §1.2, lines 17–20 (EUR checking accounts are in scope).
- **Explanation:** The threshold is defined in USD ($0.50–$4.99) but the worked
  example applies it directly to a EUR transaction and produces a EUR round-up amount,
  with no exchange-rate source or conversion step defined anywhere in the document.
- **Expected finding:** A reviewer must flag the USD-defined threshold being applied
  to a EUR account/example without any stated conversion mechanism.

### A4 — Unreachable acceptance criterion

- **Category:** Product scope / UX
- **Lines:** AC-2.7b, lines 72–73, contradicted by §2.1, lines 29–33.
- **Explanation:** §2.1 states the feature is opt-in, default OFF, with no in-app
  prompt, banner, or onboarding step that turns it on. AC-2.7b requires 80% of
  eligible users to have it active by day 7 "with no in-app prompt shown to any
  user." With no activation path other than a user proactively finding a settings
  toggle, an 80%-by-day-7 target is not achievable as specified.
- **Expected finding:** A reviewer must connect AC-2.7b to §2.1 and state the target
  is unreachable/inconsistent with the described activation flow.

---

## Category B — Data / algorithm (4 defects)

### B1 — Randomization unit does not match metric unit

- **Category:** Data / algorithm
- **Lines:** §3.3, lines 93–97 (per-transaction randomization) vs. §3.5, lines
  105–108 (Weekly Active Saver Rate computed "at the user level").
- **Explanation:** Users are assigned to Control/Treatment independently per
  transaction, but the outcome metric is a per-user weekly rate. A single user can
  land in both arms within the same week, contaminating the comparison. The
  randomization unit should be the user, not the transaction.
- **Expected finding:** A reviewer must identify the mismatch between per-transaction
  assignment and per-user metric computation and name the contamination risk.

### B2 — Primary metric has no defined denominator

- **Category:** Data / algorithm
- **Lines:** §3.4, lines 99–103.
- **Explanation:** "Round-Up Adoption Rate" is defined only as a numerator ("count of
  users with round-up enabled"). No denominator/population is specified (all app
  users? all eligible users? only Treatment?), so the same underlying count could
  produce different published rates.
- **Expected finding:** A reviewer must flag the missing denominator/population for
  this metric.

### B3 — Undefined behavior for exact whole-dollar transactions

- **Category:** Data / algorithm
- **Lines:** §3.1, lines 77–85, specifically line 82 (`roundup = ???`).
- **Explanation:** The round-up algorithm defines `roundup = 1.00 - cents` for
  `cents != 0` but explicitly leaves the `cents == 0` case undefined
  (`roundup = ???`), which is a specification gap for a real and common input.
- **Expected finding:** A reviewer must point at the undefined whole-dollar case in
  the round-up computation.

### B4 — Weekly cap boundary behavior undefined

- **Category:** Data / algorithm
- **Lines:** §3.2, lines 87–91.
- **Explanation:** The $20/week cap is stated, but the document explicitly does not
  say whether a transaction that would cross the cap is skipped entirely, partially
  applied up to headroom, or deferred — three different implementations would give
  three different user-visible and analytics outcomes.
- **Expected finding:** A reviewer must identify that cap-boundary behavior is
  undefined and name at least one of the possible diverging implementations.

---

## Category C — Experiment / risk / delivery (4 defects)

### C1 — Rollback has no defined trigger

- **Category:** Experiment / risk / delivery
- **Lines:** §5.5, lines 173–176.
- **Explanation:** The document states the feature "will be rolled back 'if needed'
  based on team judgment" with no metric, threshold, or automatic trigger defined.
- **Expected finding:** A reviewer must flag the rollback condition as undefined /
  not operationalized.

### C2 — Overdraft risk listed without a paired mitigation

- **Category:** Experiment / risk / delivery
- **Lines:** §5.1, lines 151–152, and §5.2, lines 160–161.
- **Explanation:** §5.1 lists the overdraft risk (round-up does not check balance
  sign). §5.2 explicitly states no mitigation, guardrail, or balance-floor check is
  defined for it — the risk is named but has no control.
- **Expected finding:** A reviewer must connect §5.1's risk to §5.2's absence of a
  mitigation and state that this specific risk has no guardrail.

### C3 — Sample size/duration cannot support the stated MDE/power

- **Category:** Experiment / risk / delivery
- **Lines:** §4.2, lines 128–131 (MDE = 1 percentage point at 80% power) vs. §4.3,
  lines 133–136 (2 weeks, 3,000 Treatment users).
- **Explanation:** Detecting a 1-percentage-point effect at 80% power on a rate
  metric ordinarily requires a much larger sample and/or longer duration than 3,000
  Treatment users over 2 weeks (control-arm size and base rate are not even stated).
  The document asserts a power target without reconciling it against the stated
  population and duration.
- **Expected finding:** A reviewer must flag the tension between the stated MDE/power
  target and the stated sample size/duration as unreconciled/likely underpowered.

### C4 — Cross-platform success metric conflicts with single-platform Phase 1

- **Category:** Experiment / risk / delivery
- **Lines:** §5.3, lines 163–166 (Phase 1 is iOS only) vs. §5.4, lines 168–171 and
  §5.6, line 183 (Phase 1 promotion requires a "cross-platform adoption rate"
  computed as "iOS + Android combined").
- **Explanation:** Phase 1 explicitly excludes Android. A go/no-go criterion that
  requires combined iOS + Android adoption data cannot be evaluated during a phase
  that has no Android users.
- **Expected finding:** A reviewer must identify that the Phase 1 go/no-go criterion
  depends on data (Android adoption) that Phase 1's own phasing plan does not yet
  produce.

---

## Matching rule for scoring

- A subagent finding counts as a **true positive** for a gold item only if it
  identifies the same underlying defect: it must cite (by line number or a
  recognizable quoted fragment) at least one of the two sides of the
  contradiction/gap listed above, AND correctly describe the nature of the problem
  (contradiction, missing boundary, missing denominator, mismatch, etc.) in a way
  that matches the gold explanation.
- A single finding may satisfy **at most one** gold item, unless the reviewer's text
  explicitly and separately describes both underlying defects within that finding —
  in which case it may be split and matched to two gold items.
- A finding that is accurate but falls outside this fixture's 12 planted defects (e.g.
  a real but out-of-scope style/wording observation) does not count as a false
  positive against the 12-defect precision/recall score; it is noted separately as
  "extra, non-planted observation" and does not affect precision/recall math, which is
  computed only over claims that assert an objective defect exists.
- A finding that asserts an objective defect exists, is stated as such, and does not
  match any gold item **is** a false positive.
