# Misha Cluster Profile (Yale YCRC)

## Verified Baseline

- SSH login host works via alias: `misha`
- Slurm commands are available when using login shell: `bash -lc 'sbatch ...'`
- `uv` is available on remote path and should be used for all experiment execution
- Verified on 2026-02-24 with completed tests including GPU mock jobs

## Slurm Notes

- List partitions:
  ```bash
  ssh misha "bash -lc 'sinfo -o \"%P %a %D %T %G\"'"
  ```
- GPU partitions observed: `gpu`, `gpu_devel`
- Non-GPU partitions observed: `day`, `week`, `bigmem`, `devel`

## Minimal Manual GPU Test

```bash
ssh misha "bash -lc 'cat > ~/quick_gpu_test.sbatch <<\"EOT\"
#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --time=00:05:00
#SBATCH --output=quick-gpu-%j.out
nvidia-smi -L
EOT
sbatch ~/quick_gpu_test.sbatch'
```

## Common Failure Modes

- `sbatch: command not found`:
  - Cause: non-login shell on SSH command.
  - Fix: run through `bash -lc`.
- Job stuck in `PENDING`:
  - Cause: insufficient resources, account/QOS limits, or partition saturation.
  - Fix: inspect `squeue -j <id>` and `sacct -j <id>` reason fields.
