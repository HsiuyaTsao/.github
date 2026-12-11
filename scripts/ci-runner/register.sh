#!/bin/bash
# Register GitHub Actions runners on the CI runner VM and let the runner user use Docker.
# usage: register.sh <ssh-alias> <owner/repo>:<runner-name> [<owner/repo>:<runner-name> ...]
# Needs `gh` logged in with admin rights on each repository. The registration token goes through
# a pipe, so it is in no argument list and no log. Runner names must be unique per repository.
set -euo pipefail
VM=${1:?usage: register.sh <ssh-alias> <owner/repo>:<name> ...}
shift
[ "$#" -ge 1 ] || { echo "give at least one <owner/repo>:<name>" >&2; exit 2; }

for spec in "$@"; do
  repo=${spec%%:*}; name=${spec##*:}
  gh api -X POST "repos/$repo/actions/runners/registration-token" --jq .token |
    ssh "$VM" "f=\$(mktemp) && curl -fsSL https://carrel.winlab.tw/apps/v1/runner.sh -o \"\$f\" && sudo sh \"\$f\" --provider github --url 'https://github.com/$repo' --name '$name'"
done

# Jobs run as carrel-runner. It needs the docker group, then the runner services restart.
ssh "$VM" 'sudo usermod -aG docker carrel-runner && sudo systemctl restart "actions.runner.*"'
ssh "$VM" 'sudo -u carrel-runner docker ps >/dev/null && echo "docker ok for carrel-runner"'
