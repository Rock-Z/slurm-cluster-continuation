#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<USAGE
Usage:
  $(basename "$0") --host HOST --remote-dir DIR

Example:
  $(basename "$0") --host misha --remote-dir /path/on/cluster/codex-runs/exp1
USAGE
}

host=""
remote_dir=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --host) host="$2"; shift 2 ;;
    --remote-dir) remote_dir="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 1 ;;
  esac
done

[[ -n "$host" && -n "$remote_dir" ]] || { usage; exit 1; }

ssh_env="REMOTE_DIR=$(printf %q "$remote_dir")"
ssh "$host" "$ssh_env bash -lc 'bash -s'" <<'REMOTE'
set -euo pipefail
remote_dir="${REMOTE_DIR}"
mkdir -p "$remote_dir"
command -v uv >/dev/null 2>&1 || {
  echo "uv is required on remote host but was not found in PATH" >&2
  exit 1
}
echo "remote_dir=$remote_dir"
echo "uv=$(command -v uv)"
REMOTE
