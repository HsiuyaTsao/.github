# CI runner VM

Self-hosted GitHub Actions runners for my private repositories. They run on one VM in Carrel, so jobs do not use the GitHub-hosted minutes. Read the safety rule in the main README before pointing a repository at them.

## Rebuild the VM

Create it with the Carrel `machine_create` tool (or the equivalent in the Carrel UI):

| Setting | Value |
|---------|-------|
| name | `ci-runner` |
| image | `ubuntu-24.04` (`actions/setup-python` has no builds for Debian) |
| cpu / memory / disk | 4 vCPU, 6144 MiB, 40 GiB |
| packages | `docker.io` |

Add the SSH alias that Carrel returns to `~/.ssh/config`, then run the scripts from your own machine:

```sh
# Register runners. One runner runs one job at a time, so a repository that has parallel jobs gets several.
bash register.sh ci-runner.<tenant> HsiuyaTsao/elearning:ci-runner-elearning HsiuyaTsao/elearning:ci-runner-elearning-2 HsiuyaTsao/elearning-rag:ci-runner-rag

# Weekly Docker cleanup (7-day-old data) and a disk check that fails above 80%.
bash maintenance.sh ci-runner.<tenant>
```

Registering again with a name that already exists fails. Delete the old registration first with `gh api -X DELETE repos/<owner>/<repo>/actions/runners/<id>`; the ids come from `gh api repos/<owner>/<repo>/actions/runners`.

## Switch back to GitHub-hosted runners

Each repository reads the Actions variable `CI_RUNNER`. Unset, jobs use `["self-hosted","carrel"]`. Set it to `["ubuntu-latest"]` in the repository's Settings, Secrets and variables, Variables, and the next run uses hosted runners. No pull request is needed.
