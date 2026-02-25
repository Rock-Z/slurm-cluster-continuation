#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<USAGE
Usage:
  $(basename "$0") --host HOST --local-dir DIR --remote-dir DIR --job-name NAME --partition PART --uv-command CMD
                 [--time HH:MM:SS] [--cpus N] [--mem SIZE] [--gpus N] [--account ACCT]

Notes:
  - This script always executes experiments with: uv run <CMD>
  - --command is accepted as a backward-compatible alias for --uv-command
USAGE
}

host=""
local_dir=""
remote_dir=""
job_name=""
partition=""
uv_command=""
time="02:00:00"
cpus="4"
mem="16G"
gpus="0"
account=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --host) host="$2"; shift 2 ;;
    --local-dir) local_dir="$2"; shift 2 ;;
    --remote-dir) remote_dir="$2"; shift 2 ;;
    --job-name) job_name="$2"; shift 2 ;;
    --partition) partition="$2"; shift 2 ;;
    --uv-command) uv_command="$2"; shift 2 ;;
    --command) uv_command="$2"; shift 2 ;;
    --time) time="$2"; shift 2 ;;
    --cpus) cpus="$2"; shift 2 ;;
    --mem) mem="$2"; shift 2 ;;
    --gpus) gpus="$2"; shift 2 ;;
    --account) account="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 1 ;;
  esac
done

[[ -n "$host" && -n "$local_dir" && -n "$remote_dir" && -n "$job_name" && -n "$partition" && -n "$uv_command" ]] || {
  usage
  exit 1
}

remote_src="${remote_dir%/}/src"
remote_sbatch="${remote_dir%/}/${job_name}.sbatch"

ssh "$host" "mkdir -p '$remote_src'"

rsync -az --delete \
  --exclude '.git' \
  --exclude '.venv' \
  --exclude '__pycache__' \
  --exclude '*.pyc' \
  "$local_dir/" "$host:$remote_src/"

sbatch_tmp="$(mktemp)"
{
  echo "#!/bin/bash"
  echo "#SBATCH --job-name=$job_name"
  echo "#SBATCH --partition=$partition"
  echo "#SBATCH --time=$time"
  echo "#SBATCH --cpus-per-task=$cpus"
  echo "#SBATCH --mem=$mem"
  if [[ -n "$account" ]]; then
    echo "#SBATCH --account=$account"
  fi
  if [[ "$gpus" != "0" ]]; then
    echo "#SBATCH --gres=gpu:$gpus"
  fi
  echo "#SBATCH --output=%x-%j.out"
  echo
  echo "set -euo pipefail"
  echo "cd '$remote_src'"
  echo "command -v uv >/dev/null 2>&1"
  echo "uv run $uv_command"
} > "$sbatch_tmp"

scp "$sbatch_tmp" "$host:$remote_sbatch" >/dev/null
rm -f "$sbatch_tmp"

jid="$(ssh "$host" "bash -lc 'sbatch --parsable \"$remote_sbatch\"'")"
echo "JOB_ID=$jid"
ssh "$host" "bash -lc 'squeue -j $jid -o \"%.18i %.9P %.8T %.20R %.10M %.30j\"'"
