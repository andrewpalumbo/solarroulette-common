# Notebook note: Reproducing PowerShell conda activate issue and fix (0001)

Problem statement:
- `conda activate -n <env>` in PowerShell failed with an empty-command error from `Conda.psm1`.

Repro steps (before patch):
```
Import-Module $env:USERPROFILE\anaconda3\shell\condabin\Conda.psm1 -Force
conda activate -n base
```
Observed:
```
Cannot bind argument to parameter 'Command' because it is an empty string.
conda-script.py: error: argument COMMAND: invalid choice: ''
```

Fix summary (PR-style):
- Guarded empty activation output before `Invoke-Expression`.
- Normalized `-n/--name/-p/--prefix/--stack` for `Enter-CondaEnvironment`.

Validation (after patch):
```
Import-Module $env:USERPROFILE\anaconda3\shell\condabin\Conda.psm1 -Force
conda activate -n base; $Env:CONDA_PREFIX
conda deactivate
```
Expected: activation succeeds, `CONDA_PREFIX` set during activation, deactivation clean.

Notes:
- See `patches/0001-conda-pwsh-activate-empty-command-fix/` and `scripts/apply-0001-conda-pwsh-activate-fix.ps1`.
