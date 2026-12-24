#!/bin/sh
# Arms the agent-cli-autoupdate user timer whenever this script's content
# changes (chezmoi run_onchange_). Armed on every box: the update script is a
# no-op where neither tool is installed, so installing one later needs
# no re-arm. Bump the version line to force a re-arm on every box.
# version: 1
set -u
command -v systemctl >/dev/null 2>&1 || exit 0
case "$(systemctl --user is-system-running 2>/dev/null)" in
  running|degraded|starting) ;;
  *) echo "chezmoi: no user systemd session — arm agent-cli-autoupdate.timer by hand later"; exit 0 ;;
esac
systemctl --user daemon-reload
if systemctl --user enable --now agent-cli-autoupdate.timer >/dev/null 2>&1; then
  echo "chezmoi: agent-cli-autoupdate.timer armed (hourly tries, one update a day)"
else
  # Failing keeps the script pending: chezmoi runs it again on the next pass,
  # and chezmoi-autoupdate pages about it.
  echo "chezmoi: could not arm agent-cli-autoupdate.timer — check: systemctl --user status agent-cli-autoupdate.timer"
  exit 1
fi
