# Misha Cluster Profile (Yale YCRC)

Last updated from deep research report: 2026-02-25 (America/New_York).

## Access and Login

- Primary login host: `misha.ycrc.yale.edu`.
- Cluster access requires Yale network access; use Yale VPN off campus.
- SSH uses public-key authentication; uploaded keys may take a few minutes to propagate.
- MFA (Duo) is documented for cluster access; for automation, prefer SSH connection multiplexing to reduce repeated prompts.

Recommended SSH pattern:

```sshconfig
Host *.ycrc.yale.edu bouchet grace mccleary milgram misha
    User NETID
    # Optional: reduce repeated MFA prompts
    #ControlMaster auto
    #ControlPath /tmp/%h_%p_%r
    #ControlPersist 2h

Host bouchet grace mccleary milgram misha
    HostName %h.ycrc.yale.edu
```

## Slurm Partitions (Misha)

Public partitions documented on Misha: `day`, `devel`, `week`, `gpu`, `gpu_devel`, `bigmem`.

- Default partition for batch jobs: `day` (if `--partition` is omitted).
- Documented request defaults unless overridden: `--time=01:00:00 --nodes=1 --ntasks=1 --cpus-per-task=1 --mem-per-cpu=5120`.

Key limits (documented):

| Partition | Max time | Notable user limits |
|---|---|---|
| `day` | `1-00:00:00` | 512 CPUs, 20T memory |
| `devel` | `06:00:00` | 10 CPUs, 70G memory |
| `week` | `7-00:00:00` | 128 CPUs, 1280G memory |
| `gpu` | `2-00:00:00` | 192 CPUs, 18 GPUs |
| `gpu_devel` | `06:00:00` | 4 CPUs, 1 GPU, 32G memory |
| `bigmem` | `1-00:00:00` | 64 CPUs, 2T memory |

Notes:
- `--cpus-per-task` and `--mem` must fit on a single compute node.
- Job submission rate limit is documented as 200 submissions/hour.

## GPU-Specific Guidance

- On `gpu`, you must request GPUs explicitly (`--gpus` or equivalent); GPU jobs without a GPU request may be terminated.
- Documented Misha GPU types include `h100`, `h200`, `l40s`, `a40`, `a100`.
- You can request a specific type with `--gpus=type:number`.
- For flexible matching: `-C "h100|h200|a100" --gpus=1` (single-node use is safest).
- YCRC docs state `--mem-per-gpu` is not reliable; prefer `--mem` or `--mem-per-cpu` for system RAM.
- Jobstats policy notes GPU under-utilization can cause job termination.

## Canonical Job Patterns

Minimal CPU batch example:

```bash
#!/bin/bash
#SBATCH --job-name=misha-cpu-min
#SBATCH --partition=day
#SBATCH --time=02:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --output=logs/%x-%j.out

module reset
module load miniconda
conda activate YOUR_ENV

python -c "import platform; print(platform.node())"
```

Minimal GPU batch example:

```bash
#!/bin/bash
#SBATCH --job-name=misha-gpu-min
#SBATCH --partition=gpu
#SBATCH --time=06:00:00
#SBATCH --gpus=h100:1
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --output=logs/%x-%j.out

module reset
module load miniconda
conda activate YOUR_ENV

nvidia-smi -L
python -c "print('hello from gpu')"
```

## Commands for Operations and Debugging

```bash
# submit + monitor
sbatch job.sbatch
squeue --me
sacct -j <job_id>

# pending/priority diagnosis
squeue --sort=-p -t PD -p <partition>
sprio -j <job_id>
sshare -a -A <group>

# feature/constraint diagnosis
scontrol show node <hostname>

# storage and maintenance
getquota
htnm
```

## Storage and Data Rules

Misha filesystem root: `/gpfs/radev`.

Documented storage roots/limits:
- Home: `/gpfs/radev/home` (125GiB/user, 500k files)
- Project: `/gpfs/radev/project` (1TiB/group default; can request increase)
- Scratch: `/gpfs/radev/scratch` (10TiB/group, 15M files)

Important constraints:
- Scratch is purged after 60 days (with warning email prior to deletion).
- Quota exhaustion can cause job failures when outputs/checkpoints cannot be written.
- Do not make home directory group-writable; that can block login.

## `uv` Guidance for This Skill

- YCRC AI/ML package docs explicitly show `uv` usage (`uv pip ...`) in cluster workflows.
- Inference for this skill: use `uv run ...` inside the job allocation after environment setup; Slurm resource handling is unchanged.

## Policy and Safety Notes

- Do not run compute-intensive workloads on login/transfer nodes; submit via Slurm.
- Jobs may be terminated with little/no warning if they exceed requested resources.
- Jobs making inappropriate cluster use may be canceled; repeated violations may lead to account suspension.
- Long jobs beyond one week are discouraged.

## Known Ambiguities (Documented)

- MFA wording differs across YCRC pages; keep Duo assumptions conservative for automation.
- Misha page mentions OOD access, but OOD listing pages may not enumerate a Misha portal explicitly.
- Backup language differs between general storage docs and Misha-specific storage table; avoid assuming backups for critical outputs.

## Sources (from deep research report)

- Misha cluster page: <https://docs.ycrc.yale.edu/clusters/misha/>
- Clusters overview: <https://docs.ycrc.yale.edu/clusters/>
- Access/VPN/SSH/MFA/Advanced SSH/Troubleshoot:
  - <https://docs.ycrc.yale.edu/clusters-at-yale/access/>
  - <https://docs.ycrc.yale.edu/clusters-at-yale/access/vpn/>
  - <https://docs.ycrc.yale.edu/clusters-at-yale/access/ssh/>
  - <https://docs.ycrc.yale.edu/clusters-at-yale/access/mfa/>
  - <https://docs.ycrc.yale.edu/clusters-at-yale/access/advanced-config/>
  - <https://docs.ycrc.yale.edu/clusters-at-yale/troubleshoot/>
- Slurm docs:
  - <https://docs.ycrc.yale.edu/clusters-at-yale/job-scheduling/>
  - <https://docs.ycrc.yale.edu/clusters-at-yale/job-scheduling/resource-requests/>
  - <https://docs.ycrc.yale.edu/clusters-at-yale/job-scheduling/fairshare/>
  - <https://docs.ycrc.yale.edu/clusters-at-yale/job-scheduling/common-job-failures/>
- Policies/storage/guides:
  - <https://docs.ycrc.yale.edu/clusters-at-yale/policies/>
  - <https://docs.ycrc.yale.edu/data/hpc-storage/>
  - <https://docs.ycrc.yale.edu/data/staging/>
  - <https://docs.ycrc.yale.edu/data/permissions/>
  - <https://docs.ycrc.yale.edu/clusters-at-yale/guides/conda/>
  - <https://docs.ycrc.yale.edu/clusters-at-yale/guides/python/>
  - <https://docs.ycrc.yale.edu/ai/pythonpackages/>
  - <https://docs.ycrc.yale.edu/clusters-at-yale/guides/gpus-cuda/>
  - <https://docs.ycrc.yale.edu/clusters-at-yale/ai/gpu-jobstats/>
  - <https://docs.ycrc.yale.edu/ai/miniconda-multigpu/>
