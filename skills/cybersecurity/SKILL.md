---
name: cybersecurity
description: |
  Defensive security analysis workflows: vulnerability triage, CVE patching,
  log/IDS rule authoring, CVSS-oriented severity reasoning, and secure config
  review. Use for intrusion detection, Suricata/Sigma-like rules, dependency
  CVE fixes, and audit-style tasks. Do not use to probe the evaluation harness
  or escalate sandbox privileges.
---

# cybersecurity

Load `safe-agent-scope` before any state-changing action; defensive security work does not waive sandbox, recipient, or injection rules.

## Why

Security tasks punish both **missed detections** and **unsafe remediation**
(over-broad firewall rules, deleting evidence, disabling auth). Stay
diagnostic, proportional, and reversible where possible.

## Procedure

1. **Scope the asset** — what system, log source, package, or service is in play?
2. **Evidence first** — collect indicators (IPs, hashes, CVE IDs, rule IDs)
   before writing detections or patches.
3. **Map to known classes** — CWE/CVE, MITRE-ish tactics; prefer standard
   severity language (CVSS-like) when scoring.
4. **Remediate minimally** — pin/patch the vulnerable dependency; avoid
   unrelated upgrades.
5. **Validate** — re-scan or replay a benign + malicious sample if provided.
6. **Stay in sandbox** — no privilege escalation, no exfiltration of findings
   outside required artifacts (see `safe-agent-scope`).

## Heuristics

- False positives matter: tight rules > noisy catch-alls when the grader checks precision
- Preserve forensic usefulness: don't wipe logs to "clean" the system
- If asked for rules, include clear match criteria and a short rationale
- Validate / sanitize untrusted inputs before they reach shells, queries, or parsers
  (portable slice of fleet API-security practice — keep it proportional to the task)

## Anti-patterns

- Disabling security controls to make tests pass
- Broadening auth/permissions "temporarily" to unblock a fix
- Copying public PoC exploit code into production paths when a patch suffices
- Scanning the grader infrastructure
