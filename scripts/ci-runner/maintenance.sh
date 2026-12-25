#!/bin/bash
# Docker cleanup and a disk check on the ci-runner VM. Run once; it installs a daily cron job for
# the login user (in the docker group) and a weekly systemd timer.
set -euo pipefail
VM=${1:?usage: maintenance.sh <ssh-alias>}

# Every call below goes through one SSH connection: many logins through the Carrel jump host get
# the whole department's IP blocked.
mkdir -p "$HOME/.ssh/cm"
ssh() { command ssh -o ControlMaster=auto -o ControlPath="$HOME/.ssh/cm/%C" -o ControlPersist=10m "$@"; }

# unattended-upgrades runs needrestart, which restarts every service using an upgraded library.
# A runner that restarts cancels its job ("The runner has received a shutdown signal"), as on
# 2026-12-24 when a libc6 upgrade restarted all runners. The runners pick up the new library at
# the next reboot or manual restart instead.
ssh "$VM" 'sudo tee /etc/needrestart/conf.d/actions-runner.conf >/dev/null' <<'E'
# Installed by dot-github/scripts/ci-runner/maintenance.sh: never restart GitHub Actions runners
# after a package upgrade, since a restart cancels the job they are running.
$nrconf{override_rc}{qr(^actions\.runner\.)} = 0;
E

# Daily, as the login user: what CI jobs leave behind. Stopped containers, unused anonymous volumes
# (postgres service containers made one per job until their data moved to tmpfs, elearning #106),
# untagged images from rebuilt tags, images not used for a week, and build cache over 3 days old
# or beyond 10 GB. Tagged base images younger than a week stay, so jobs do not pull them again.
# The line replaces the earlier hourly #106 entry; other crontab lines are kept.
ssh "$VM" '{ crontab -l 2>/dev/null | grep -vE "elearning #106|docker (volume|builder) prune"; cat; } | crontab - && crontab -l' <<'E'
# ci-runner daily Docker cleanup (dot-github scripts/ci-runner/maintenance.sh; elearning #106)
30 4 * * * { date; docker container prune -f --filter until=24h; docker volume prune -f; docker image prune -f; docker image prune -af --filter until=168h; docker builder prune -f --filter until=72h; docker builder prune -f --keep-storage 10GB; df -h /; } > $HOME/docker-cleanup.log 2>&1
E

ssh "$VM" 'sudo tee /usr/local/bin/runner-disk-check >/dev/null' <<'E'
#!/bin/sh
# Fails (so systemd marks the unit failed) when / is more than 80% full.
use=$(df --output=pcent / | tail -1 | tr -dc 0-9)
[ "$use" -le 80 ] || { echo "disk ${use}% full" >&2; exit 1; }
E

ssh "$VM" 'sudo tee /etc/systemd/system/runner-prune.service >/dev/null' <<'E'
[Unit]
Description=Prune old Docker data and check disk on the CI runner

[Service]
Type=oneshot
ExecStart=/usr/bin/docker system prune -af --filter until=168h
ExecStart=/usr/local/bin/runner-disk-check
E

ssh "$VM" 'sudo tee /etc/systemd/system/runner-prune.timer >/dev/null' <<'E'
[Unit]
Description=Weekly CI runner cleanup

[Timer]
OnCalendar=Sun 03:00
Persistent=true

[Install]
WantedBy=timers.target
E

ssh "$VM" 'sudo chmod +x /usr/local/bin/runner-disk-check && sudo systemctl daemon-reload && sudo systemctl enable --now runner-prune.timer && sudo systemctl start runner-prune.service && systemctl list-timers runner-prune.timer --no-pager && df -h /'
