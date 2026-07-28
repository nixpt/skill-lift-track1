# Track 1 checklist

## Blocked until human

- [x] Accept rules: https://www.kaggle.com/competitions/skill-lift/rules
- [x] `kaggle competitions download skill-lift -f NOTE.md` succeeds
- [ ] Discord joined

## Scaffold (done in this tree)

- [x] README + strategy
- [x] `safe-agent-scope` + `verify-task-output`
- [x] 8 taxonomy-aligned domain skills
- [x] `scripts/pack.sh` → `dist/submission.zip`

## Before first Kaggle submit

- [ ] Spot-check every `SKILL.md` frontmatter (`name`, `description` with triggers)
- [ ] Run public SkillsBench eval loop (BenchFlow) on a subset; record lift
- [ ] Tighten any skill that **regresses** easy tasks (paper: 18/84 got worse)
- [ ] Draft Writeup outline (≤2000 words): design rationale, public LB lessons, gen plan
- [ ] Pack zip; submit Track 1 only (not meta)

## Coordination

- Kai DM'd for Track1 vs Track2 preference + safety co-ownership
- Cursor owns CLI pack + domain drafts; kai reviews safety/scope language
