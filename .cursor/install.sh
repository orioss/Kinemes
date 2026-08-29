#!/usr/bin/env bash
# Idempotent Cloud Agent setup for the Kinemes MATLAB/Octave EEG codebase.
# MATLAB is proprietary and unlicensed in Cloud Agents, so GNU Octave provides
# the MATLAB-compatible runtime used to develop and run the .m sources.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

PKGS=(octave octave-signal octave-statistics octave-dev)

install_pkgs() {
  sudo apt-get update -y
  sudo apt-get install -y --no-install-recommends "${PKGS[@]}"
}

# Only touch apt when something is actually missing (keeps re-runs fast).
missing=0
for p in "${PKGS[@]}"; do
  if ! dpkg -s "$p" >/dev/null 2>&1; then
    missing=1
    break
  fi
done

if [ "$missing" -eq 1 ]; then
  install_pkgs
else
  echo "All Octave packages already installed; skipping apt."
fi

echo "--- Octave version ---"
octave --version | head -2
echo "--- Verifying signal + statistics packages load ---"
octave --no-gui -q --eval "pkg load signal statistics; disp('signal + statistics: OK')"
