#!/usr/bin/env bash
# Paired lift smoke on a small SkillsBench slice (with-skill vs no-skill).
#
# Prereqs:
#   - benchflow on PATH
#   - sandbox: docker OR modal (MODAL_TOKEN_*) OR daytona
#   - agent auth: Claude login (claude-agent-acp) and/or API keys
#
# Usage:
#   ./scripts/eval_smoke.sh              # default task set
#   TASKS="offer-letter-generator powerlifting-coef-calc" ./scripts/eval_smoke.sh
#   SANDBOX=modal AGENT=claude-agent-acp ./scripts/eval_smoke.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_BENCH="${SKILLS_BENCH:-/tmp/skillsbench}"
SKILLS_DIR="${SKILLS_DIR:-${ROOT}/skills}"
JOBS_ROOT="${JOBS_ROOT:-${ROOT}/jobs}"
SANDBOX="${SANDBOX:-modal}"
AGENT="${AGENT:-claude-agent-acp}"
MODEL="${MODEL:-claude-sonnet-4-6}"  # agent default if empty
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
JOBS_DIR="${JOBS_ROOT}/smoke-${STAMP}"

# Small diverse slice — prefer "easy" when possible
DEFAULT_TASKS=(
  offer-letter-generator
  powerlifting-coef-calc
  dialogue-parser
  court-form-filling
)
# shellcheck disable=SC2206
TASKS=( ${TASKS:-${DEFAULT_TASKS[*]}} )

if [[ ! -d "${SKILLS_BENCH}/tasks" ]]; then
  echo "FAIL: SkillsBench not at ${SKILLS_BENCH}" >&2
  exit 1
fi
if [[ ! -d "${SKILLS_DIR}" ]]; then
  echo "FAIL: skills dir missing: ${SKILLS_DIR}" >&2
  exit 1
fi

INCLUDE_ARGS=()
for t in "${TASKS[@]}"; do
  INCLUDE_ARGS+=(--include "$t")
done

MODEL_ARGS=()
if [[ -n "${MODEL}" ]]; then
  MODEL_ARGS+=(--model "${MODEL}")
fi

# Preflight sandbox auth (modal CLI exits 0 even when unauthenticated)
if [[ "${SANDBOX}" == "modal" && ! -f "${HOME}/.modal.toml" ]]; then
  echo "FAIL: Modal not authenticated. Run: modal token new" >&2
  echo "       Then re-run: SANDBOX=modal ./scripts/eval_smoke.sh" >&2
  exit 1
fi
if [[ "${SANDBOX}" == "docker" ]] && ! command -v docker >/dev/null; then
  echo "FAIL: docker not installed/available on this host" >&2
  exit 1
fi

mkdir -p "${JOBS_DIR}/no-skill" "${JOBS_DIR}/with-skill"

echo "[eval] sandbox=${SANDBOX} agent=${AGENT} tasks=${TASKS[*]}"
echo "[eval] jobs → ${JOBS_DIR}"

common=(
  eval run
  --tasks-dir "${SKILLS_BENCH}/tasks"
  --agent "${AGENT}"
  --sandbox "${SANDBOX}"
  --concurrency "${CONCURRENCY:-2}"
  "${INCLUDE_ARGS[@]}"
  "${MODEL_ARGS[@]}"
)

# Continue paired half even if baseline has verifier/agent errors (we still
# want lift deltas). Aggregate exit status at the end.
set +e
echo "[eval] === no-skill baseline ==="
benchflow "${common[@]}" \
  --skill-mode no-skill \
  --jobs-dir "${JOBS_DIR}/no-skill"
rc_no=$?

echo "[eval] === with-skill (our library) ==="
benchflow "${common[@]}" \
  --skill-mode with-skill \
  --skills-dir "${SKILLS_DIR}" \
  --jobs-dir "${JOBS_DIR}/with-skill"
rc_with=$?
set -e

echo "[eval] summarizing lift..."
python3 "${ROOT}/scripts/summarize_lift.py" \
  --no-skill "${JOBS_DIR}/no-skill" \
  --with-skill "${JOBS_DIR}/with-skill" \
  --out "${JOBS_DIR}/lift_summary.json"

echo "[eval] done → ${JOBS_DIR}/lift_summary.json"
if [[ ${rc_no} -ne 0 || ${rc_with} -ne 0 ]]; then
  echo "[eval] note: benchflow exit codes no-skill=${rc_no} with-skill=${rc_with}" >&2
  exit 1
fi

