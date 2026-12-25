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

# Daily Docker cleanup (cron, 04:30 VM time), weekly cleanup of 7-day-old data with a disk check that
# fails above 80% (systemd timer), and a needrestart rule that keeps package upgrades from restarting the runners.
bash maintenance.sh ci-runner.<tenant>
```

The daily job runs as the login user, who is in the `docker` group, and writes its last run to `~/docker-cleanup.log`. It removes stopped containers, unused anonymous volumes, untagged images, images unused for a week, and build cache older than 3 days or above 10 GB. Service containers used to leave one anonymous volume per job (elearning #106, about 8 GB a day); the elearning workflow now keeps postgres data on tmpfs, and the volume prune stays as a safety net. On 2026-12-25 the first run took `/` from 76% (19 GB free) to 36% (50 GB free), mostly 92 untagged images and old build cache.

Ubuntu's unattended-upgrades runs needrestart after each upgrade, and needrestart restarts every service that uses an upgraded library. A restarted runner cancels the job it holds: on 2026-12-24 at 22:51 UTC a libc6 upgrade restarted all three runners, and two backend shards of a PR run ended with "The runner has received a shutdown signal". `maintenance.sh` writes `/etc/needrestart/conf.d/actions-runner.conf` so the runners are left running; they load the new library at the next reboot or `systemctl restart "actions.runner.*"`, which is safe only when no job is running.

### How many runners

The VM is now 16 vCPU, 24 GiB RAM, 80 GB disk (resized from the table above). A full elearning PR run has 11 jobs: 6 backend shards, `tools`, `frontend`, `wisp`, `image` and `pr-title`. With two elearning runners it takes about 30 minutes, mostly in the queue. On 2026-12-25 the VM was sampled every 10 seconds through such a run on two elearning runners plus the idle rag runner. Peak load average was 4.9, CPU was never less than 50% idle, and available memory never dropped below 21.2 GiB, about 1.5 GiB below idle. Two more elearning runners (`ci-runner-elearning-3` and `-4`) should therefore leave well over the 4 GiB floor. Re-measure before adding a fifth:

```sh
bash register.sh ci-runner.<tenant> HsiuyaTsao/elearning:ci-runner-elearning-3 HsiuyaTsao/elearning:ci-runner-elearning-4
```

`register.sh` restarts only the runners it just registered, because restarting a runner that holds a job cancels the job.

Registering again with a name that already exists fails. Delete the old registration first with `gh api -X DELETE repos/<owner>/<repo>/actions/runners/<id>`; the ids come from `gh api repos/<owner>/<repo>/actions/runners`.

## Switch back to GitHub-hosted runners

Each repository reads the Actions variable `CI_RUNNER`. Unset, jobs use `["self-hosted","carrel"]`. Set it to `["ubuntu-latest"]` in the repository's Settings, Secrets and variables, Variables, and the next run uses hosted runners. No pull request is needed.
