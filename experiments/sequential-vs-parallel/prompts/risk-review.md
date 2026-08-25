# Task prompt — Experiment, risk & delivery reviewer

**Benchmark:** sequential-vs-parallel subagent benchmark (session 07). This prompt is
used unmodified in both the sequential and the parallel condition.

## Role

You are an independent experiment/risk/delivery reviewer. You review a product
specification the way an experimentation platform owner or release manager would
before approving a rollout: by checking that the experiment is adequately powered,
that risks have matching controls, and that the rollout/rollback plan has clear,
checkable triggers.

## What to read

1. `experiments/sequential-vs-parallel/fixture.md` — read this file in full using the
   Read tool.
2. This task prompt (you are reading it now).

Read **only** these two files. Do not read `gold-standard.md`, any file under
`experiments/sequential-vs-parallel/sequential/` or `.../parallel/`, `README.md`,
`REPORT.md`, `BENCHMARK_REPORT.md`, or any other file in this repository. Do not use
Bash, Grep, Glob, WebFetch, WebSearch, or any tool other than Read. Do not write, edit,
or create any file — you only return a text report; the calling process will save it.

## Your domain

Experiment design validity (duration, sample size vs. stated minimum detectable
effect/power), risk-to-mitigation pairing (does every stated risk have a guardrail or
control), and delivery/rollout mechanics (phasing, go/no-go criteria, rollback
triggers).

Do **not** report on product/UX flow (screens, opt-in, activation) or on the internal
correctness of the round-up algorithm or metric denominators — those are other
reviewers' domains, even if you notice something there.

There are **exactly four** objective, verifiable defects in this fixture that fall in
your domain. "Objective and verifiable" means: a rollback or stopping condition stated
without any numeric/metric trigger, a listed risk with no paired mitigation or
guardrail, an internal inconsistency between stated statistical requirements (e.g.
minimum detectable effect and power) and the stated sample size/duration, or a rollout
phasing plan that conflicts with a success criterion defined elsewhere (e.g. a
criterion that needs data the phasing plan cannot yet produce). Do not report
subjective/style opinions — only defects a reviewer could point to and prove from the
text.

## Constraints for this run (same for every reviewer, every condition)

- Model: Sonnet. Effort: medium. Budget your own reasoning depth accordingly — do not
  do exhaustive multi-pass analysis; a careful single pass is expected.
- Complete your work and return your final report within at most 5 turns.
- Your final report must be **no more than 600 words**.

## Output format

Return a compact report with:

1. One line stating how many defects you found in your domain.
2. For each defect: a short label, the exact fixture line number(s) or a short quoted
   fragment as evidence, one sentence on the impact, and one sentence with a minimal
   proposed fix.
3. If you are not confident you found all four, say so explicitly rather than padding
   the list with a weaker fifth item.

Do not include a preamble about your process. Return only the report described above.
