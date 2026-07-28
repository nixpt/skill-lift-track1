# Decisions


## 2026-07-28T03:15:18-05:00 — [STRATEGIC] Track 1 static skills first; freeze ~2026-08-05

Reason:
Kai review + deadline 2026-08-13; measured public-bench lift before Kaggle submit (≤2/day). Track 1 is the durable path.

Rejected alternatives:
- **Jump to Track 2/AAP first**: weaker prior without Track 1 per-domain lift table


## 2026-07-28T03:15:18-05:00 — [TACTICAL] Default lift meter: Claude Sonnet 4.6 via claude-agent-acp on Modal

Reason:
Paired offer-letter-generator: Haiku 0→0, Sonnet 0→1 (+1.0), Opus 1→1 (0). Sonnet is the first clear skill lift; Haiku stuck on OOXML; Opus saturates baseline.

Rejected alternatives:
- **Haiku as default meter**: skills load but reward stays 0 on office OOXML
- **Opus as default meter**: solves without skills → lift 0 on easy tasks
- **Gemini CLI --acp**: deprecated; binary removed
- **cece-rs as BenchFlow agent**: not in registry; headless flownet works but no drop-in eval


## 2026-07-28T03:15:19-05:00 — [TACTICAL] Flownet models for BenchFlow Modal require public base URL

Reason:
Modal runs LiteLLM inside sandbox; 127.0.0.1:11451 is host-loopback-only. Path 2 (pi-acp + vllm/<model>) works with Cloudflare tunnel to flownet; 14/14 HTTP 200 then agent wall-clock timeout.

Rejected alternatives:
- **BENCHFLOW_PROVIDER_BASE_URL=http://127.0.0.1:11451/v1 on Modal**: Connection error 12/12
- **localhost.run tunnel**: empty replies / flaky

