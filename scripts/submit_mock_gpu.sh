#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<USAGE
Usage:
  $(basename "$0") --host HOST [--partition gpu] [--account ACCT] [--time HH:MM:SS]
USAGE
}

host=""
partition="gpu"
account=""
time="00:05:00"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --host) host="$2"; shift 2 ;;
    --partition) partition="$2"; shift 2 ;;
    --account) account="$2"; shift 2 ;;
    --time) time="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 1 ;;
  esac
done

[[ -n "$host" ]] || { usage; exit 1; }

remote_script='~/codex_mock_gpu.sbatch'
ssh_env="PARTITION=$(printf %q "$partition") ACCOUNT=$(printf %q "$account") TIME_LIMIT=$(printf %q "$time") SCRIPT_PATH=$(printf %q "$remote_script")"

ssh "$host" "$ssh_env bash -lc 'bash -s'" <<'REMOTE'
set -euo pipefail
partition="${PARTITION}"
account="${ACCOUNT}"
time_limit="${TIME_LIMIT}"
script_path="${SCRIPT_PATH}"

cat > "$script_path" <<EOT
#!/bin/bash
#SBATCH --job-name=codex-mock-gpu
#SBATCH --partition=$partition
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=$time_limit
#SBATCH --output=%x-%j.out
EOT

if [[ -n "$account" ]]; then
  echo "#SBATCH --account=$account" >> "$script_path"
fi

cat >> "$script_path" <<'EOT'
set -euo pipefail
echo "host=$(hostname)"
echo "date=$(date -Iseconds)"
command -v nvidia-smi
nvidia-smi -L
EOT

jid=$(sbatch --parsable "$script_path")
echo "JOB_ID=$jid"
squeue -j "$jid" -o "%.18i %.9P %.8T %.20R %.10M %.30j"
for _ in 1 2 3 4 5 6; do
  if squeue -h -j "$jid" >/dev/null; then
    sleep 5
  else
    break
  fi
done
sacct -j "$jid" --format=JobID,State,ExitCode,Elapsed,NodeList -n -P | sed -n '1,5p'
outfile="codex-mock-gpu-${jid}.out"
if [[ -f "$outfile" ]]; then
  echo "OUTPUT_FILE=$outfile"
  tail -n 20 "$outfile"
fi
REMOTE
