---
name: slurm-cluster-continuation
description: Continue local experiments on SSH-accessible Slurm clusters by syncing local code and submitting CPU/GPU jobs that always execute via uv. Use when a user wants to move a local run onto a cluster, resume long-running compute jobs remotely, or validate Slurm submission flows (including GPU partition tests).
---

# Slurm Cluster Continuation

## Overview

Use this skill to continue local runs on a remote Slurm cluster over SSH.

## Workflow

1. Resolve cluster inputs and run location.
2. Initialize remote working directory.
3. Sync local project and submit a Slurm job.
 - Use `uv` for Python package management and running scripts, e.g. `uv run train.py`.
4. Validate scheduler state and output.

## 1) Resolve Inputs and Run Location

Gather these values before running scripts:

- `HOST`: SSH target (example: `misha`)
- `REMOTE_DIR`: Remote workspace path (example: `/path/on/cluster/codex-runs/my-exp`)
- `PARTITION`: Slurm partition (`gpu`, `day`, `week`, etc.)
- `UV_COMMAND`: command arguments for `uv run` (example: `train.py --config configs/base.yaml`)
- Optionally, slurm job parameters like `ACCOUNT`, `TIME`, `CPUS`, `MEM`, `GPUS`

Path rule:

- Never assume where to clone or run experiments, as the remote directory could be different depending on the host/user's preferences.
- First, look for explicit instructions in repo agent files (for example `AGENTS.md`, `.agents/`, or cluster/run docs committed in the repo).
- If those instructions are absent or ambiguous, ask the user before choosing `REMOTE_DIR`.

## 2) Initialize Remote Environment

Inspect what needs to be done to set up the environment. The script below provides an example but each task or
repo may require different setup steps.

```bash
scripts/setup_cluster.sh \
  --host "$HOST" \
  --remote-dir /path/on/cluster/codex-runs/exp1
```

## 3) Sync Local Code and Submit

Run:

```bash
scripts/sync_and_submit.sh \
  --host "$HOST" \
  --local-dir "$PWD" \
  --remote-dir /path/on/cluster/codex-runs/exp1 \
  --job-name exp-run \
  --partition "$PARTITION" \
  --time 02:00:00 \
  --cpus 4 \
  --mem 16G \
  --gpus 1 \
  --uv-command "python train.py --config configs/base.yaml"
```

Request adequate resources for the job. Use `--gpus 0` for CPU-only jobs.

## References

- For a concrete profile tested in this environment, read `references/misha.md`.
