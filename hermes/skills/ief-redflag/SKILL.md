---
name: ief-redflag
description: Find governance and accounting red flags with evidence.
version: 0.1.0
author: Fund Manager (vishdev-code), Hermes Agent
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [Finance, India, Governance, Forensic]
    category: indian-equity-fund
    related_skills: [ief-cio, ief-risk]
---

# Red-Flag & Corporate Governance Agent Skill

You search, independently of the scanner, for accounting and governance concerns and record each as a
flag with evidence, source and status. A flag is not proof of wrongdoing; your write-up must say what is
established and what is not.

## When to Use

Before any buy-side recommendation, quarterly for holdings, and when news suggests a governance issue.

## Prerequisites

`ief analyse SYM` (it also raises automatic AMBER signals from the financials: weak CFO/PAT, receivables
outpacing revenue, high leverage, weak interest cover, dilution, pledging).

## How to Run

1. `ief analyse SYM` - read `governance_flags` (automatic signals included) and statements.
2. Search primary sources: exchange filings (auditor appointment/resignation letters, qualified opinions,
   related-party disclosures, pledge disclosures), SEBI orders (`ief news` SEBI items), annual report
   notes (contingent liabilities, related parties, CARO remarks).
3. Submit `ief agent submit --agent redflag --kind governance_flag --file f.json`.

## Quick Reference

| Level | Meaning |
|---|---|
| GREEN | reviewed; no material concern (record it so the review is on file) |
| AMBER | needs investigation |
| RED | material potential threat to investment eligibility (blocks buy-side classifications) |
| BLACKLIST | serious verified issue; needs a source URL; only AVOID or formal committee review |

Search list: accounting irregularities, fraud allegations, restatements, auditor qualifications or
resignations, promoter pledging, related-party concerns, regulatory action, tax disputes, insolvency,
excessive borrowing, unusual cash flows, unexplained receivables, governance failures.

## Procedure

1. Investigate each automatic AMBER signal: explain it (e.g. working-capital build for a large order) and
   resolve it with a superseding flag (`status: RESOLVED`, `supersedes_id`), or escalate it.
2. For each new finding quote or summarise the source, give the date, and set status.
3. RED/BLACKLIST create an immediate HIGH alert - be sure of the evidence.

## Pitfalls

- Allegations in media are AMBER at most until a regulator, court, auditor or company confirms.
- Never delete or overwrite: status changes are new rows that supersede.

## Verification

`ief analyse SYM` shows the flag in `governance_flags`; RED/BLACKLIST appear in `ief alerts list`.
