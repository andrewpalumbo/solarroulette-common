# Patch 0001: Fix conda PowerShell wrapper activate empty-command error

Summary (PR-style):
- Title: Fix `Invoke-Conda activate` passing empty Command and map flags to Enter-CondaEnvironment
- Problem: Running `conda activate -n <env>` in PowerShell threw:
  - `Cannot bind argument to parameter 'Command' because it is an empty string.` from `Conda.psm1:143`.
  - Upstream `conda` also showed `argument COMMAND: invalid choice: ''`.
- Root cause: The wrapper routed `activate` to `Enter-CondaEnvironment @OtherArgs`, but `Enter-CondaEnvironment` only accepts `[switch]$Stack` and `[string]$Name`. Flags like `-n/--name/-p/--prefix` were forwarded positionally, yielding no valid `Name`. In some cases conda's `shell.powershell activate` returned an empty string which was then `Invoke-Expression`'d.
- Changes:
  1) Guard: if activation output is empty, return early (no Invoke-Expression).
  2) Normalize flags `--stack`, `-n/--name`, `-p/--prefix` into Enter-CondaEnvironment parameters and pass `@Params` instead of raw `@OtherArgs`.
- Risk: Low. Only affects PowerShell wrapper behavior for `conda activate`. Other subcommands pass through untouched.
- Test plan:
  - `Import-Module <Conda.psm1> -Force`
  - `conda activate -n base` → succeeds; `$Env:CONDA_PREFIX` set.
  - `conda deactivate` → exits env cleanly with no errors.
  - `conda activate --stack base` → stacks as expected.

Reproduction (before patch):
```
PS> conda activate -n base
At ...\Conda.psm1:143 char:17
+                 Enter-CondaEnvironment @OtherArgs;
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
Cannot bind argument to parameter 'Command' because it is an empty string.
...
conda-script.py: error: argument COMMAND: invalid choice: ''
```

Environment variables relevant to the issue:
- `CONDA_EXE`, `_CE_M`, `_CE_CONDA` – used to build conda CLI invocations in the wrapper.
- `CONDA_PREFIX` – indicates the active env (for verification).
- `CONDA_PROMPT_MODIFIER` – prompt integration.

Notes:
- Vendor file likely path: `%USERPROFILE%\anaconda3\shell\condabin\Conda.psm1`.
- This file can be overwritten by conda updates; use the script in `scripts/` to reapply.
