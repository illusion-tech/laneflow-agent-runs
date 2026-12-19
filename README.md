# laneflow-agent-runs

Public, redacted JSONL datasets of AI agent runs, effort distributions, and PR delivery telemetry for [`illusion-tech/laneflow`](https://github.com/illusion-tech/laneflow) and its companion telemetry tool [`illusion-tech/agent-run-tracker`](https://github.com/illusion-tech/agent-run-tracker).

## Contract & Architecture

- **Normative contract**: [`docs/design/agent-run-telemetry.md`](https://github.com/illusion-tech/laneflow/blob/main/docs/design/agent-run-telemetry.md). Run events carry `schema_version = 3`.
- [`art-version.json`](art-version.json) pins [**Agent Run Tracker v0.8.0**](https://github.com/illusion-tech/agent-run-tracker/releases/tag/v0.8.0) by its full commit ID, and CI checks out exactly that commit. Use the same version to collect, validate and publish data locally. Releases before `v0.5.0` wrote older Run schemas that this dataset no longer accepts.
- **Git** tracks Run events in JSONL and work item records in JSON. ART can rebuild the local SQLite query cache (`telemetry.db`) from these files.
- **Public reference pricelists**: Maintained centrally in `agent-run-tracker` (`agent-run-registry`, inspectable offline via `art registry pricelist`) rather than in this data repository. Report commands recompute `pricelist_recomputed` reference cost estimates read-only at query time without mutating Run JSONL files or v1 Task link bindings.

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

`data/v1/datasets.json` declares the datasets accepted by this repository, isolated under separate directories:

- `laneflow` records the work items of `gh:illusion-tech/laneflow` (`data/v1/repos/laneflow/`).
- `agent-run-tracker` records the work items of `gh:illusion-tech/agent-run-tracker` (`data/v1/repos/agent-run-tracker/`).

`art-version.json` declares the ART release that checks this repository:

```json
{
  "schema_version": 1,
  "version": "0.8.0",
  "commit": "0fc14f4f08566b9cb2ec466fd1ae0a1020ec7a9541f0098b4c5b471e6783f98f"
}
```

It holds exactly these three fields. `version` is the release as `MAJOR.MINOR.PATCH`, and `commit` is the full ID of its commit in `illusion-tech/agent-run-tracker`. CI checks out that commit and fails unless the `art` it builds reports `version`. Local tools compare an installed `art` with the same file instead of reading the workflow, and upgrading ART changes only this file.

A Run links each of its work items, written `gh:<owner>/<repo>#<number>`, in a `task_linked` record, and an ended Run links at least one. ART refuses records of an undeclared dataset and work items of any other repository.

Optional [repair and retry links](https://github.com/illusion-tech/agent-run-tracker/blob/v0.8.0/docs/cli-design.md#repair-and-retry-evidence) record verified associations for one work item. Existing Runs need no changes. With permission, use `art sync links` to record evidence or revoke a claim. Keep the input batch outside the dataset.

To preview a work item, refresh the local copy of `origin/main` and run `art --repo <dataset> --data-repo <root> publish --task <task-id> --via pr --dry-run` (where `<dataset>` is `laneflow` or `agent-run-tracker`) with the verified absolute path to this repository. Check the links file and every selected Run, including Runs shared with other work items. Obtain separate permission to publish the selected files. Publishing with `--run` omits the links file.

## Checks and Merging

CI runs two checks on every pull request and merge group:

- **`validate`** builds the ART release that `art-version.json` declares, confirms its version and runs `art validate . --base <baseline>` against the base of the pull request or merge group. It checks schema compliance, redaction, unique `ingest_event_id` values and link consistency. Published Run, PR, task and link files must stay in place. Run events can only be appended. PR and task records may be updated. Link files must retain every published claim, decision and revocation.
- **`data-scope`** fails when the change touches anything outside declared dataset paths (`data/v1/repos/laneflow/` and `data/v1/repos/agent-run-tracker/`).

`main` merges through a merge queue with rebase, so each pull request is checked again on top of the pull requests queued before it.

- **Maintainers' data pull requests** merge automatically: a maintainer who opens one with auto-merge on adds it to the queue, and it merges once both checks pass. A maintainer who wants a pull request looked at first leaves auto-merge off.
- **Community pull requests** are reviewed and merged by a maintainer.
- **Changes outside declared dataset paths (`data/v1/repos/laneflow/` and `data/v1/repos/agent-run-tracker/`)**, such as CI, the schema, the dataset declaration, the ART release declaration or this README, fail `data-scope` and are merged by a maintainer. Changing `data/v1/datasets.json` also triggers `datasets_changed` under `validate --base` by design; do not relax normal data PR gates for a declaration migration.

After a push to `main`, `validate` runs again against the previous head of `main`. For a `data/v1/datasets.json` migration, that first `main` push will also report `datasets_changed` rather than turning green automatically, so treat the migration as verified only after completing a full receipt:

1. **Pre-merge**: on the frozen base and PR head, confirm only governance/declaration files changed (`data/v1/repos/` has zero diff) and full `art validate .` (without `--base`) passes using the pinned ART version.
2. **Post-merge first `main` push**: verify `validate` reports only `datasets_changed` against the pre-merge `main` SHA and record its Actions run link separately.
3. **Post-merge acceptance**: run full `art validate .` (without `--base`) on the exact merged `main` SHA with the pinned ART version, then verify a first or synthetic data PR for the newly declared dataset based on the new `main` passes both `validate` (`--base`) and `data-scope` and record that green run link separately.

## Voluntary Community Contributions

External contributors are **never required** to upload run telemetry in order to contribute to LaneFlow. If you choose to share your redacted run records:

1. Fork this repository and add only your `data/v1/repos/<dataset>/runs/YYYY-MM/<run_id>.jsonl` file(s) (for `laneflow` or `agent-run-tracker`).
2. Ensure all records pass `art validate . --base <main>`, where `<main>` is the freshly fetched `main` of this repository (no prompts, no shell command arguments, no local absolute paths, no secrets, no `billed_actual` costs, no change to published records).
3. Open a pull request; CI runs the checks above, and a maintainer reviews and merges it.

## License

- **Dataset (`data/`, `snapshots/`)**: Creative Commons Attribution 4.0 International (**CC-BY-4.0**), see [`LICENSE-DATA`](LICENSE-DATA).
- **Schema & CI configuration (`schema/`, `.github/`)**: **Apache-2.0**, see [`LICENSE-CODE`](LICENSE-CODE).
