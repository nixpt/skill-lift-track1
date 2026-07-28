# Local BenchFlow patches (tool env)

Applied under `~/.local/share/uv/tools/benchflow/` for `benchflow 0.6.5` + `modal 1.5.3`.
Re-apply after `uv tool install --force 'benchflow[sandbox-modal]'`.

## 1. Modal ACP transport (`ModalProcess`)

**Symptom:** `'Sandbox' object has no attribute 'process'`

BenchFlow ACP runtime used DaytonaProcess for any non-docker backend. Modal
has no `.process` API. Added `ModalProcess` (Modal `sandbox.exec` line-buffered
stdio) and wired `environment == "modal"` in `acp/runtime.py`.

## 2. Modal exec timeout int cast

**Symptom:** verifier crashed: `'float' object cannot be interpreted as an integer`

`verifier.timeout_sec` is a float (`600.0`); Modal protobuf `timeout_secs`
requires int. Cast in `sandbox/modal_impl.py` before `exec.aio(...)`.
