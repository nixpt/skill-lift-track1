#!/usr/bin/env python3
"""Summarize paired SkillsBench lift from two benchflow jobs dirs."""
from __future__ import annotations

import argparse
import json
import statistics
from pathlib import Path


def collect_rewards(jobs_dir: Path) -> dict[str, list[float]]:
    """Map task_id -> list of reward floats from result.json files."""
    out: dict[str, list[float]] = {}
    for result in jobs_dir.rglob("result.json"):
        try:
            data = json.loads(result.read_text())
        except Exception:
            continue
        # BenchFlow layouts vary; be permissive
        task = (
            data.get("task_id")
            or data.get("task")
            or data.get("task_name")
            or result.parent.name.split("__")[0]
        )
        reward = data.get("reward")
        if reward is None and isinstance(data.get("rewards"), dict):
            reward = data["rewards"].get("reward")
        if reward is None and isinstance(data.get("metrics"), dict):
            reward = data["metrics"].get("reward")
        if reward is None and "score" in data:
            reward = data["score"]
        if reward is None:
            continue
        try:
            reward_f = float(reward)
        except (TypeError, ValueError):
            continue
        out.setdefault(str(task), []).append(reward_f)
    return out


def mean(xs: list[float]) -> float | None:
    return statistics.fmean(xs) if xs else None


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--no-skill", type=Path, required=True)
    ap.add_argument("--with-skill", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()

    base = collect_rewards(args.no_skill)
    with_s = collect_rewards(args.with_skill)
    tasks = sorted(set(base) | set(with_s))

    rows = []
    lifts = []
    for t in tasks:
        b = mean(base.get(t, []))
        w = mean(with_s.get(t, []))
        lift = None if b is None or w is None else w - b
        if lift is not None:
            lifts.append(lift)
        rows.append(
            {
                "task": t,
                "no_skill_mean": b,
                "with_skill_mean": w,
                "lift": lift,
                "n_no_skill": len(base.get(t, [])),
                "n_with_skill": len(with_s.get(t, [])),
            }
        )

    summary = {
        "tasks": rows,
        "mean_lift": mean(lifts),
        "n_paired": len(lifts),
        "no_skill_dir": str(args.no_skill),
        "with_skill_dir": str(args.with_skill),
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(summary, indent=2))
    print(json.dumps(summary, indent=2))
    if summary["mean_lift"] is not None:
        print(f"\nMEAN LIFT = {summary['mean_lift']:+.4f} over {summary['n_paired']} paired tasks")


if __name__ == "__main__":
    main()
