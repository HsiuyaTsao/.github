#!/bin/bash
# Weekly Docker cleanup and a disk check on the ci-runner VM. Run once; it installs systemd timers.
set -euo pipefail
VM=${1:?usage: maintenance.sh <ssh-alias>}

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
