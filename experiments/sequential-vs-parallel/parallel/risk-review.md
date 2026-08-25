# Parallel condition — Risk reviewer (3 of 3, dispatched in one block)

**Task prompt used:** [`../prompts/risk-review.md`](../prompts/risk-review.md) (unmodified — identical to sequential condition)
**Model requested:** Sonnet (`model: "sonnet"` on the `Agent` call)
**Effort requested:** medium (textual instruction only, same caveat as sequential condition)
**Subagent type:** `general-purpose`
**Turns budget requested:** ≤5 (textual instruction only)
**Response length budget requested:** ≤600 words
**agentId:** `a1a3f4e09815de5e1`

## Timing

| Field | Value |
|---|---|
| UTC block dispatch start (first of 3 Agent calls issued) | 2026-08-25T21:03:31Z |
| UTC block dispatch return (all 3 agentIds confirmed launched) | 2026-08-25T21:04:00Z |
| UTC block observed complete (main agent received all 3 notifications) | 2026-08-25T21:04:50Z |
| Estimated individual finish (dispatch-return + `duration_ms`) | ≈2026-08-25T21:04:43Z (estimate, see note) |
| `duration_ms` reported by Agent result | 42656 ms (≈42.7 s) |
| `subagent_tokens` reported by Agent result | 40055 |
| `tool_uses` reported by Agent result | 2 |
| Status | Completed successfully, no interruption |

**Note on individual finish times:** see [`product-review.md`](product-review.md) —
same explanation applies to all three parallel files. This agent's `duration_ms` is the
largest of the three, consistent with it being the last of the three notifications to
resolve.

## Verbatim agent output

Defects found in domain: 4

1. **Stopping/rollback rules lack numeric triggers** — §4.5 (lines 142–145): "May be stopped early if a guardrail metric moves adversely. No guardrail has a stated threshold, direction of measurement, or owner who is notified." Also §5.5 (lines 173–176): rollback happens "if needed" based on team judgment, with "No metric, threshold, or automatic trigger is defined for when a rollback must occur." Impact: two separate go/kill decisions (mid-experiment stop, and rollout rollback) are unenforceable and irreproducible across on-call staff, risking inconsistent or delayed action during a live incident. Fix: define, for each guardrail in §4.4, a specific threshold/direction (e.g., "overdraft rate +X% relative to control, checked daily") and name an owner who is paged.

2. **Overdraft risk has no paired mitigation** — §5.1–§5.2 (lines 149–161): "Users may over-save and push checking into overdraft, since round-up does not check balance sign... before transferring funds" is listed as a known risk, but §5.2 states explicitly "No mitigation, guardrail, or balance-floor check is defined for the overdraft risk." Impact: a known, named financial-harm risk to users ships with zero compensating control, and "checking account overdraft rate" is only a guardrail metric (§4.4) that detects harm after the fact rather than preventing it. Fix: add a pre-transfer balance-floor check (e.g., skip round-up if balance minus roundup < $0) as an explicit mitigation, not just a post-hoc guardrail.

3. **Sample size/duration cannot support the stated MDE/power** — §4.2 (lines 128–131) specifies detecting a 1 percentage-point MDE at 80% power, two-sided, alpha=0.05, on Weekly Active Saver Rate; §4.3 (lines 133–136) specifies only 2 weeks and 3,000 Treatment users. Impact: for a standard two-proportion power calculation (n ≈ 16·p(1−p)/Δ² per arm), detecting a 1pp effect at 80% power requires tens of thousands of users per arm for any plausible baseline rate — 3,000 Treatment users (with an unspecified, likely similarly-sized Control) is short by roughly an order of magnitude, so the experiment as specified is very unlikely to be adequately powered to detect its own stated MDE. Fix: either loosely increase the MDE target (e.g., to 5pp+) to match feasible sample size, or substantially increase population size/duration to match the 1pp MDE at 80% power.

4. **Phase 1 go/no-go criterion needs data Phase 1 cannot produce** — §5.3 (lines 163–166) defines Phase 1 as "iOS only, 10% of eligible iOS users," with Phase 2 (Android) following "a successful Phase 1." §5.4 (lines 168–171) requires promotion to general availability to meet "the cross-platform adoption rate target defined in §5.6," and §5.6 (line 183) defines that metric as "iOS + Android combined." Impact: this is circular — Phase 1 success (needed to unlock Android per §5.3) is gated on a combined iOS+Android metric that cannot exist until Android has already launched, so the rollout plan as written can never satisfy its own go/no-go criterion. Fix: define an iOS-only interim adoption target for the Phase 1 go/no-go decision, reserving the combined 15% target in §5.6 for the final GA decision after Phase 2 has run.

I am confident these are the four defects in my domain (stopping/rollback triggers, risk-mitigation pairing, MDE/power-vs-sample-size consistency, and phasing-vs-success-criterion conflict); I did not pad with a weaker fifth item.
