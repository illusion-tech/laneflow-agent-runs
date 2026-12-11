# laneflow-agent-runs

Public, redacted JSONL dataset of AI agent runs, effort distributions, and PR delivery telemetry for [`illusion-tech/laneflow`](https://github.com/illusion-tech/laneflow).

## Contract & Architecture

- **Normative contract**: [`docs/design/agent-run-telemetry.md`](https://github.com/illusion-tech/laneflow/blob/main/docs/design/agent-run-telemetry.md). Run events carry `schema_version = 3`.
- **Collector & validator CLI**: [`illusion-tech/agent-run-tracker`](https://github.com/illusion-tech/agent-run-tracker) `v0.5.0`, the version CI pins. Releases before `v0.5.0` write schema 2 or earlier records, which this dataset no longer accepts.
- **Zero cloud database**: pure append-only JSONL files are the sole source of truth; local SQLite (`telemetry.db`) is a `.gitignore`-d derived query cache rebuilt idempotently from JSONL.

## Layout

```text
data/v1/datasets.json
data/v1/repos/laneflow/
├── runs/YYYY-MM/run_<26-char-lowercase-ulid>.jsonl
├── prs/<thousand-bucket>/pr-<number>.json
└── tasks/<thousand-bucket>/task-<number>.json
pricelists/YYYY-MM.json
schema/v1/event.schema.json
```

`data/v1/datasets.json` declares that the `laneflow` dataset records the work items of `gh:illusion-tech/laneflow`. A Run links each of its work items, written `gh:illusion-tech/laneflow#<number>`, in a `task_linked` record, and an ended Run links at least one. ART refuses records of an undeclared dataset and work items of any other repository.

## Checks and Merging

CI runs two checks on every pull request and merge group:

- **`validate`** runs `art validate . --base <baseline>`: schema compliance, redaction rules, unique `ingest_event_id`, and that the change only appends to published records. A Run file must keep the records it already holds, and no published Run, PR or task record may be removed or moved. The baseline is the published data the change builds on: the base branch of the pull request, or the parent commit of the merge group.
- **`data-scope`** fails when the change touches anything outside `data/v1/repos/laneflow/`.

`main` merges through a merge queue with rebase, so each pull request is checked again on top of the pull requests queued before it.

- **Maintainers' data pull requests** merge automatically: a maintainer who opens one with auto-merge on adds it to the queue, and it merges once both checks pass. A maintainer who wants a pull request looked at first leaves auto-merge off.
- **Community pull requests** are reviewed and merged by a maintainer.
- **Changes outside `data/v1/repos/laneflow/`**, such as CI, the schema, price lists, the dataset declaration or this README, fail `data-scope` and are merged by a maintainer.

After a push to `main`, `validate` runs again against the previous head of `main`.

## Voluntary Community Contributions

External contributors are **never required** to upload run telemetry in order to contribute to LaneFlow. If you choose to share your redacted run records:

1. Fork this repository and add only your `data/v1/repos/laneflow/runs/YYYY-MM/<run_id>.jsonl` file(s).
2. Ensure all records pass `art validate . --base <main>`, where `<main>` is the freshly fetched `main` of this repository (no prompts, no shell command arguments, no local absolute paths, no secrets, no `billed_actual` costs, no change to published records).
3. Open a pull request; CI runs the checks above, and a maintainer reviews and merges it.

## License

- **Dataset (`data/`, `pricelists/`, `snapshots/`)**: Creative Commons Attribution 4.0 International (**CC-BY-4.0**), see [`LICENSE-DATA`](LICENSE-DATA).
- **Schema & CI configuration (`schema/`, `.github/`)**: **Apache-2.0**, see [`LICENSE-CODE`](LICENSE-CODE).
