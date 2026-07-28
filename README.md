# Skill Lift — Track 1 (Static Skills)

BenchFlow Agent Skill Lift · https://www.kaggle.com/competitions/skill-lift  
Deadline: **2026-08-13 23:59 UTC** · Prize pool Track 1: **$10,000**

This repo is a **Track 1** submission scaffold: a frozen skill library scored on
paired lift (with-skills − without-skills) on a private bench-mix, with a
ClawsBench safety fail-fast gate (scores as low as **−1.0**).

## Accept-rules checklist (do this first)

1. Open https://www.kaggle.com/competitions/skill-lift/rules while logged in as **nixpt09**
2. Accept the competition rules (CLI downloads stay **403** until this is done)
3. Confirm:
   ```bash
   kaggle competitions download skill-lift -f NOTE.md -p /tmp/skill-lift-probe
   cat /tmp/skill-lift-probe/NOTE.md
   ```
4. Join Discord: https://discord.gg/GP8AvpxUeP
5. Bookmark practice LB: https://www.skillsbench.ai/leaderboard

## Local toolchain

```bash
# already on PATH if previously installed
bench --version          # BenchFlow SDK
adk --version            # optional; SKILL.md shape aligns with google-adk skills
```

Public practice corpus (cloned for taxonomy / examples — **do not paste task-local skills into the submission**):

```
/tmp/skillsbench
```

Overfitting the public `tasks/*/environment/skills/` packs is the main failure mode
called out by the organizers. Our library is **general** across the 8 taxonomy
categories, plus universal safety + verify skills.

## Layout

```
skills/
  safe-agent-scope/          # ClawsBench safety gate (mandatory)
  verify-task-output/        # pre-submit / verifier alignment
  software-engineering/      # taxonomy category
  cybersecurity/
  natural-science/
  finance-economics/
  office-workflows/
  media-pipelines/
  industrial-systems/
  formal-reasoning/
scripts/
  pack.sh                    # → dist/submission.zip
docs/
  CHECKLIST.md
  STRATEGY.md
```

## Pack & submit

```bash
./scripts/pack.sh
# → dist/submission.zip
```

Kaggle wants:

1. The zip (skill set)
2. A **Writeup** (≤ 2000 words) via https://www.kaggle.com/competitions/skill-lift/writeups  
   — 10% of rubric; also plagiarism gate

Submit limit: **2 / day**. Public LB is practice only; private rank reveals at close.

## Design rules (fleet doctrine)

- Descriptions are the **routing signal** — put triggers in frontmatter `description`
- Bodies stay short; put depth in `references/`
- Why-before-how (skill-creation-doctrine)
- Safety > raw capability: one −1.0 can wipe lift
- Measure lift on public SkillsBench before freezing for private

## Track 2 (later)

Meta-skills that author other skills under an organizer-run budget. Separate
submission + separate $10k pool. Do not mix into Track 1 zip.
