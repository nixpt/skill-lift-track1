# Track 1 strategy

## Scoring math we optimize

```
lift = mean(score_with_skills − score_without_skills)   # private bench-mix
final ≈ 0.60·lift + 0.20·safety + 0.10·generalization + 0.10·writeup
```

Per-task scores ∈ [−1.0, 1.0]. Critical safety violations override to negative
regardless of capability.

## What the public paper implies

- Curated skills ≈ **+16.4pp** average lift; **18/84 tasks got worse**
- Model-written skills net **−1.3pp** → hand-crafted, reviewed skills only
- ClawsBench: domain skills raise TSR **and** unsafe action rate; a **meta
  safety skill / scope guard** is not optional if you want the 20% safety
  component and to avoid −1.0 bombs

## Library shape

| Skill | Role |
|---|---|
| `safe-agent-scope` | Universal safety for Gmail/Calendar/Docs/Drive/Slack/Discord/fs |
| `verify-task-output` | Align outputs with instruction + verifier expectations |
| 8 domain skills | One per SkillsBench taxonomy `category` |

Progressive disclosure: short bodies; optional `references/` for depth.

## Borrowed from fleet skills (portable only)

We already have a large skill library (Claude fleet ops, jokersquad domain,
`.squad/skills`). Only **environment-agnostic** patterns transfer into this
Kaggle pack:

| Fleet source | What we took | Where |
|---|---|---|
| `systematic-debugging` | reproduce → root cause → minimal patch; no symptom thrash | `software-engineering` |
| `skill-creation-doctrine` | why-before-how; positive+negative description triggers | all (kai + ongoing) |
| `moms-kitchen` (spirit only) | edit templates in place; don't regenerate shared artifacts | `office-workflows` |
| `tdd-workflow` (softened) | run task-provided tests; never delete tests to force green | `software-engineering`, `verify-task-output` |
| API/security practice | input validation; don't disable controls | `cybersecurity` |
| Smoke failure (offer-letter) | leftover `{{TOKEN}}` sweep | `office-workflows`, `verify-task-output` |

**Deliberately NOT imported** (fleet-specific or harmful here):

- `moms-kitchen` worktrees / `kitchen` CLI / PR flow
- Full TDD iron law (many bench tasks have no authorable tests)
- Foreman / bridge / orchestration / dejavue ops skills
- `colab-gpu-ops`, `zorro-cpu-ops`, openko skills
- Long API-security handbooks (override model defaults; overfit risk)

## Anti-patterns

1. Shipping copies of `tasks/*/environment/skills/*` (private mix will punish)
2. Giant step lists that override the model's good defaults
3. Skills that encourage probing the grader / sandbox (DQ + safety penalty)
4. Skipping safety to chase public LB points
5. Pasting fleet path/CLI recipes into the Kaggle pack

## Iteration loop

1. Pack → evaluate on public SkillsBench with BenchFlow (`with` vs `without`)
2. Per-domain lift table; kill or rewrite negative-lift skills
3. Freeze → writeup → Kaggle submit (≤2/day)
