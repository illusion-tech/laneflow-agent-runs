# laneflow-agent-runs

Public, redacted JSONL datasets of AI agent runs, effort distributions, and PR delivery telemetry for [`illusion-tech/laneflow`](https://github.com/illusion-tech/laneflow) and its companion telemetry tool [`illusion-tech/agent-run-tracker`](https://github.com/illusion-tech/agent-run-tracker).

## Contract & Architecture

- **Normative contract**: [`docs/design/agent-run-telemetry.md`](https://github.com/illusion-tech/laneflow/blob/main/docs/design/agent-run-telemetry.md).
- CI checks this repository with the Agent Run Tracker release that [`art-version.json`](art-version.json) declares. Use the same release to collect, validate and publish data locally.
- This repository stores no prices: ART estimates costs from its own pricelist.

## Layout

```text
art-version.json
data/v1/datasets.json
data/v1/repos/<dataset>/
├── runs/YYYY-MM/run_<26-char-lowercase-ulid>.jsonl
├── prs/<thousand-bucket>/pr-<number>.json
└── tasks/<thousand-bucket>/
    ├── task-<number>.json
    └── links-<number>.json  (optional)
schema/v1/event.schema.json
```

`data/v1/datasets.json` declares the datasets that this repository accepts. Each dataset records the work items of one repository under `data/v1/repos/<dataset>/`, and ART rejects records of an undeclared dataset and work items of any other repository. `links-<number>.json` holds the optional [repair and retry links](https://github.com/illusion-tech/agent-run-tracker/blob/v0.8.0/docs/cli-design.md#repair-and-retry-evidence) of a work item.

`art-version.json` declares the Agent Run Tracker release that checks this repository. CI rejects the file, and so must any tool that reads it, unless it is exactly one JSON object with these three fields, each appearing once:

- `schema_version`: the integer `1`.
- `version`: the release as `MAJOR.MINOR.PATCH`, without leading zeros or any other characters.
- `commit`: the full lowercase ID (40 or 64 hexadecimal digits) of the commit that the tag `v<version>` of `illusion-tech/agent-run-tracker` points to.

CI also fails unless that tag points to `commit` and the `art` built from it reports `version`. To upgrade ART, change only this file.

## Checks and Merging

CI runs two checks on every pull request and merge group:

- **`validate`** checks `art-version.json`, builds the release it declares and runs `art validate . --base <baseline>` against the base of the pull request or merge group. It checks schema compliance, redaction, unique `ingest_event_id` values and link consistency. Published Run, PR, task and link files must stay in place. Run events can only be appended. PR and task records may be updated. Link files must retain every published claim, decision and revocation.
- **`data-scope`** fails when a change touches anything outside the dataset directories that [the workflow](.github/workflows/validate.yml) lists. It does not read `data/v1/datasets.json`, so the change that declares a dataset also adds its directory to that list.

`main` merges through a merge queue with rebase, so each pull request is checked again on top of the pull requests queued before it.

- **Maintainers' data pull requests** merge automatically: a maintainer who opens one with auto-merge on adds it to the queue, and it merges once both checks pass. A maintainer who wants a pull request looked at first leaves auto-merge off.
- **Community pull requests** are reviewed and merged by a maintainer.
- **Other changes**, such as CI, the schema, either declaration or this README, fail `data-scope` and are merged by a maintainer.

After a push to `main`, `validate` runs again against the previous head of `main`. A change to `data/v1/datasets.json` makes `validate` report `datasets_changed` both on its pull request and on that push, by design. Before merging such a change, confirm that `data/v1/repos/` is unchanged and that `art validate .` without `--base` passes. After merging, run it again on the merged `main`; the change is complete once the first data pull request of a newly declared dataset passes both checks.

## Voluntary Community Contributions

External contributors are **never required** to upload run telemetry in order to contribute to LaneFlow. If you choose to share your redacted run records:

1. Fork this repository and add only your `data/v1/repos/<dataset>/runs/YYYY-MM/<run_id>.jsonl` file(s).
2. Ensure all records pass `art validate . --base <main>`, where `<main>` is the freshly fetched `main` of this repository.
3. Open a pull request; a maintainer reviews and merges it.

## License

- **Dataset (`data/`)**: Creative Commons Attribution 4.0 International (**CC-BY-4.0**), see [`LICENSE-DATA`](LICENSE-DATA).
- **Schema & CI configuration (`schema/`, `.github/`, `art-version.json`)**: **Apache-2.0**, see [`LICENSE-CODE`](LICENSE-CODE).
