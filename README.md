# solarroulette-common

Version: {{VERSION}}

Common local tools, patches, and miscellaneous configs shared across projects.
Structure:
- patches/0001-conda-pwsh-activate-empty-command-fix/
  - Conda.psm1.patch.diff
  - README.patch.md
- scripts/
  - apply-0001-conda-pwsh-activate-fix.ps1
  - README.apply-0001-conda-pwsh-activate-fix.md
- notebooks/
  - 0001-conda-pwsh-activate-fix.md

Workflow (for each fix):
1) Reproduce and document in notebooks/<ID>-<slug>.md (include PR-style description).
2) Capture a clean, reviewable patch in patches/<ID>-<slug>/ with a README.patch.md.
3) Provide an idempotent script in scripts/ to apply/reapply the patch on target machines.
4) Keep names/IDs consistent across notebook, patch, and script.

Notes:
- Do not commit user-specific secrets or absolute paths from private machines.
- Some vendor files (e.g., Anaconda modules) may be overwritten by updates; reapply via scripts.
