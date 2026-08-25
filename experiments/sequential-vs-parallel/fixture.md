# Product Specification (Synthetic Fixture) — Round-Up Savings Nudge

**Status:** Draft for benchmark use only. Synthetic fixture for the sequential-vs-parallel
subagent benchmark (session 07). Does not describe a real product; not project documentation.

**Product area:** consumer banking app, generic fintech theme — unrelated to the
personalized-amount-chips product this repository otherwise documents.

## 1. Overview

### 1.1 Goal

Round-Up Savings Nudge ("the feature") rounds up a user's debit card purchases to the next
whole dollar and moves the difference into the user's linked savings account, to increase
automatic saving without changing spending habits.

### 1.2 Supported accounts

Available to checking accounts held in USD or EUR. Both currencies are in scope for v1.
Users may hold a savings account in either currency regardless of checking currency.

### 1.3 Out of scope

Credit cards, joint accounts, business accounts, and recurring/subscription transactions
are out of scope for v1.

## 2. Product scope and UX

### 2.1 Activation

The feature ships **opt-in**, toggle default **OFF**, enabled from Settings → Savings →
Round-Up. No other activation path exists in v1 — no in-app prompt, banner, or onboarding
step turns the toggle on.

### 2.2 Transaction confirmation screen

Once enabled, every completed debit card transaction shows a round-up summary (original
amount, rounded amount, amount saved) on the transaction confirmation screen. This must
render before the user can dismiss the confirmation screen.

### 2.3 Weekly digest

A weekly digest notification summarizes the total amount saved via round-up over the past
7 days.

### 2.4 Eligibility tiers

Round-up eligibility is based on checking account balance at time of transaction:

- Balance **$0–$500**: round-up applies normally.
- Balance **above $500**: round-up applies normally, no cap adjustment.

No behavior is defined for a balance below $0 (overdraft); the engine does not check
balance sign before initiating a transfer.

### 2.5 Transaction confirmation screen (restated)

To keep the confirmation screen uncluttered, round-up summaries must **never** appear on
the transaction confirmation screen — users only see round-up activity in the weekly
digest described in §2.3.

### 2.6 Round-up threshold and example

Round-up applies to purchases with a fractional remainder between $0.50 and $4.99 in the
account's local currency (USD). Example: a $3.20 purchase in a EUR checking account is
rounded up to €4.00, moving €0.80 to savings. No currency conversion step or exchange-rate
source is specified anywhere in this document.

### 2.7 Acceptance criteria — activation

- **AC-2.7a:** Feature must be reachable from Settings → Savings within 2 taps.
- **AC-2.7b:** 80% of eligible users must have round-up active by day 7 after release,
  measured with no in-app prompt shown to any user (per §2.1, there is no prompt).

## 3. Data and algorithm

### 3.1 Round-up computation

For an eligible transaction with amount `A`:

1. Let `cents = A mod 1.00`.
2. If `cents == 0` (already a whole-dollar amount), `roundup = ???` — behavior for exact
   whole-dollar transactions is not specified further in this document.
3. Otherwise, `roundup = 1.00 - cents`.
4. Transfer `roundup` from checking to the linked savings account.

### 3.2 Weekly cap

Total round-up transfers are capped at **$20 per calendar week** per user. When a
transaction's round-up would exceed the cap, the document does not state whether the
transfer is skipped entirely, reduced to remaining headroom, or deferred to next week.

### 3.3 Randomization unit

Users are assigned to Control or Treatment **per transaction**: each debit card
transaction independently rolls a 50/50 assignment, and Treatment transactions get the
round-up prompt experience while Control transactions do not.

### 3.4 Primary metric

Primary experiment metric: **Round-Up Adoption Rate**, defined as "count of users with
round-up enabled." No denominator is specified — not stated whether this is a share of
all app users, all eligible users, or only the Treatment group.

### 3.5 Secondary metric

**Weekly Active Saver Rate** is computed once per user per week: share of users with at
least one successful round-up transfer that week. Computed at the user level.

### 3.6 History window

Round-up decisioning uses the most recent 90 days of transaction history per account;
older transactions are excluded from eligibility calculations.

### 3.7 Currency handling in computation

All internal round-up math is performed in the transaction's local currency; there is no
shared USD-equivalent ledger across currencies. Per §1.2, users may hold EUR checking
accounts, but §3.1 and §2.6 describe thresholds only in USD terms.

## 4. Experiment design

### 4.1 Hypothesis

Enabling round-up increases Weekly Active Saver Rate among Treatment users relative to
Control.

### 4.2 Sample size and power

Powered to detect a **minimum detectable effect (MDE) of 1 percentage point** at 80%
power on Weekly Active Saver Rate, two-sided test, alpha = 0.05.

### 4.3 Duration and population

Runs for **2 weeks** with a Treatment group of **3,000 users**, drawn from app users who
opened the app at least once during the experiment window.

### 4.4 Guardrail metrics

Crash rate, support ticket volume, and checking account overdraft rate.

### 4.5 Stopping rule

May be stopped early if a guardrail metric moves adversely. No guardrail has a stated
threshold, direction of measurement, or owner who is notified.

## 5. Risk and delivery

### 5.1 Known risks

- Users may over-save and push checking into overdraft, since round-up does not check
  balance sign (§2.4) before transferring funds.
- Currency mismatch between checking and savings accounts could produce unexpected
  conversion amounts (§2.6, §3.7).
- Weekly cap ambiguity (§3.2) could cause inconsistent behavior between platforms if
  implemented independently.

### 5.2 Mitigations

No mitigation, guardrail, or balance-floor check is defined for the overdraft risk listed
in §5.1 — the risk is listed but not paired with a control.

### 5.3 Rollout plan

- **Phase 1:** iOS only, 10% of eligible iOS users.
- **Phase 2:** Android, following a successful Phase 1.

### 5.4 Phase 1 go/no-go criteria

Promotion to general availability requires meeting the **cross-platform adoption rate**
target defined in §5.6, plus no guardrail regressions.

### 5.5 Rollback

The feature will be rolled back "if needed" based on team judgment during rollout. No
metric, threshold, or automatic trigger is defined for when a rollback must occur.

### 5.6 Success metrics table

| Metric | Target | Platform scope |
|---|---|---|
| Weekly Active Saver Rate | +1pp vs Control | Treatment vs Control (§3.3 unit) |
| Cross-platform adoption rate | 15% of eligible users | iOS + Android combined |
| Support ticket volume | No increase > 5% | All platforms |

## 6. Glossary

**Round-up** — difference between a transaction amount and the next whole dollar.
**Treatment** — experiment arm that receives the round-up prompt experience.
**Control** — experiment arm that does not receive the round-up prompt experience.
**Guardrail metric** — a metric monitored to catch unintended harm during rollout.

*(End of fixture. This document intentionally contains defects for benchmark purposes.)*
