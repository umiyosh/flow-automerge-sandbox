# flow-automerge-sandbox

A sandbox for trying the auto-merge reservation of [ubie-oss/flow](https://github.com/ubie-oss/flow) on a real repository.
The manifests are dummies.

- `main` requires the `check` workflow (about one minute), also for admins, and allows auto-merge.
- `harness/run.sh` starts flow locally and sends it one image event.
- `harness/inspect.sh` lists the rollout PRs that flow opened for a version.
