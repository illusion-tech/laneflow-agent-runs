# laneflow-agent-runs

Public, redacted JSONL dataset of AI agent runs, effort distributions, and PR delivery telemetry for [`illusion-tech/laneflow`](https://github.com/illusion-tech/laneflow).

## Contract & Architecture

- **Normative contract**: [`docs/design/agent-run-telemetry.md`](https://github.com/illusion-tech/laneflow/blob/main/docs/design/agent-run-telemetry.md). Run events carry `schema_version = 2`.
- **Collector & validator CLI**: [`illusion-tech/agent-run-tracker`](https://github.com/illusion-tech/agent-run-tracker) `v0.4.0`, the version CI pins. Releases before `v0.3.0` write schema 1 records, which this dataset no longer accepts, and releases before `v0.4.0` reject the records of the sources `claude_code_otlp` and `minimax_code_session_jsonl` as unknown.
- **Zero cloud database**: pure append-only JSONL files are the sole source of truth; local SQLite (`telemetry.db`) is a `.gitignore`-d derived query cache rebuilt idempotently from JSONL.

## Layout

```text
data/v1/repos/laneflow/
├── runs/YYYY-MM/run_<26-char-lowercase-ulid>.jsonl
├── prs/<thousand-bucket>/pr-<number>.json
└── tasks/<thousand-bucket>/task-<number>.json
pricelists/YYYY-MM.json
schema/v1/event.schema.json
```

## Voluntary Community Contributions

External contributors are **never required** to upload run telemetry in order to contribute to LaneFlow. If you choose to share your redacted run records:

1. Fork this repository and add only your `data/v1/repos/laneflow/runs/YYYY-MM/<run_id>.jsonl` file(s).
2. Ensure all records pass `art validate .` (no prompts, no shell command arguments, no local absolute paths, no secrets, no `billed_actual` costs).
3. Open a pull request; CI automatically verifies schema compliance, redaction rules, and unique `ingest_event_id`.

## License

- **Dataset (`data/`, `pricelists/`, `snapshots/`)**: Creative Commons Attribution 4.0 International (**CC-BY-4.0**), see [`LICENSE-DATA`](LICENSE-DATA).
- **Schema & CI configuration (`schema/`, `.github/`)**: **Apache-2.0**, see [`LICENSE-CODE`](LICENSE-CODE).
