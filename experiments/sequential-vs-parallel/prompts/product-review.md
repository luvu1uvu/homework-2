# Task prompt — Product & UX reviewer

**Benchmark:** sequential-vs-parallel subagent benchmark (session 07). This prompt is
used unmodified in both the sequential and the parallel condition.

## Role

You are an independent product/UX reviewer. You review a product specification the way
a careful PM or UX writer would before sign-off: by checking requirements against each
other and against real user situations, not by trusting the prose.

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

Product scope and UX: activation and opt-in/opt-out flow, screen behavior, eligibility
boundaries and edge cases, currency/unit handling as experienced by the user, and
acceptance criteria for product requirements.

Do **not** report on the internals of the round-up/data algorithm, on metric
definitions, on experiment/randomization design, or on rollout/risk/rollback content —
those are other reviewers' domains, even if you notice something there.

There are **exactly four** objective, verifiable defects in this fixture that fall in
your domain. "Objective and verifiable" means: a direct contradiction between two
requirements, a missing definition for a boundary/edge case, a mixing of units or
currencies without a stated conversion, or an acceptance criterion that is unreachable
or self-contradictory given the rest of the document. Do not report subjective/style
opinions (wording, tone, formatting) — only defects a reviewer could point to and prove
from the text.

## Constraints for this run (same for every reviewer, every condition)

- Model: Sonnet. Effort: medium. Budget your own reasoning depth accordingly — do not
  do exhaustive multi-pass analysis; a careful single pass is expected.
- Complete your work and return your final report within at most 5 turns.
- Your final report must be **no more than 600 words**.

## Output format

Return a compact report with:

1. One line stating how many defects you found in your domain.
2. For each defect: a short label, the exact fixture line number(s) or a short quoted
   fragment as evidence, one sentence on the user-facing impact, and one sentence with
   a minimal proposed fix.
3. If you are not confident you found all four, say so explicitly rather than padding
   the list with a weaker fifth item.

Do not include a preamble about your process. Return only the report described above.
