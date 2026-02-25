# Slurm Cluster Continuation Skill

A Codex skill for continuing local experiments on SSH-accessible Slurm clusters.

## What it does

- Sync local project code to a remote cluster workspace
- Submit Slurm jobs (CPU or GPU)
- Enforce `uv run` for experiment execution
- Provide a mock GPU validation workflow
- Include a concrete Misha cluster reference profile

## Contents

- `SKILL.md`: Core skill instructions and workflow
- `agents/openai.yaml`: UI metadata
- `scripts/setup_cluster.sh`: Prepare remote run directory and validate `uv`
- `scripts/sync_and_submit.sh`: Sync code and submit job via Slurm (`uv run`)
- `scripts/submit_mock_gpu.sh`: Submit and verify a mock GPU job
- `references/misha.md`: Misha-specific operational notes

## Usage

Use this skill when you want to continue a local run on a Slurm cluster over SSH.

Key rule: do not assume remote clone/run paths. Read repo agent instructions first (`AGENTS.md`, `.agents/`, run docs); if unclear, ask the user.

## License

No separate license file is currently included. Add one if required before wider distribution.
