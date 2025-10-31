# Script: apply-0001-conda-pwsh-activate-fix.ps1

Purpose: Reapply the conda PowerShell wrapper fix on machines where `%USERPROFILE%\anaconda3\shell\condabin\Conda.psm1` may be overwritten by updates.

Usage:
```
# Preview changes
pwsh -File scripts/apply-0001-conda-pwsh-activate-fix.ps1 -WhatIf

# Apply changes
pwsh -File scripts/apply-0001-conda-pwsh-activate-fix.ps1

# Reload and test
Import-Module $env:USERPROFILE\anaconda3\shell\condabin\Conda.psm1 -Force
conda activate -n base; $Env:CONDA_PREFIX; conda deactivate
```

Environment notes to capture alongside patch application:
- OS: Windows (run `winver` or `systeminfo | findstr /B /C:"OS Name" /C:"OS Version"`).
- PowerShell: `$PSVersionTable.PSVersion`.
- Conda: `conda --version` and `conda info`.
- Relevant env vars: `CONDA_EXE`, `_CE_M`, `_CE_CONDA`, `CONDA_PREFIX`.

Expected resolution:
- No more `Cannot bind argument to parameter 'Command' because it is an empty string.` when activating.
- `conda activate -n <env>` maps correctly; `conda deactivate` exits cleanly.
