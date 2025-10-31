# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Overview
A utilities repo for sharing local patches and idempotent scripts across projects. Each fix is tracked by a numeric ID and slug (e.g., 0001-conda-pwsh-activate-empty-command-fix) and consists of:
- notebooks/: reproducible problem description and validation notes
- patches/: a small, reviewable vendor-file diff plus a patch README
- scripts/: an idempotent applier to (re)apply the patch on target machines

The ID and slug are consistent across all three locations.

## Common commands
PowerShell is assumed (pwsh). All commands run from the repo root unless a full path is provided.

- Preview patch 0001 (dry-run):
  - pwsh -File scripts/apply-0001-conda-pwsh-activate-fix.ps1 -WhatIf
- Apply patch 0001:
  - pwsh -File scripts/apply-0001-conda-pwsh-activate-fix.ps1
- Apply to a specific Conda.psm1 path:
  - pwsh -File scripts/apply-0001-conda-pwsh-activate-fix.ps1 -CondaPsm1 "C:\\path\\to\\Conda.psm1"
- Validate after applying (reload module and test activate/deactivate):
  - Import-Module $env:USERPROFILE\anaconda3\shell\condabin\Conda.psm1 -Force
  - conda activate -n base; $Env:CONDA_PREFIX; conda deactivate
- Discover available patches/scripts:
  - Get-ChildItem patches
  - Get-ChildItem scripts -Filter *.ps1

Notes:
- The applier creates a timestamped backup of the target file and is idempotent (it detects an existing marker and exits).
- Re-run the script after vendor updates that overwrite patched files.

## Architecture and workflow
- Source of truth is the minimal diff under patches/<ID-...>/ with a README explaining scope, risk, and test plan.
- The script in scripts/ is the operational entrypoint; it applies the diff safely and repeatedly.
- The notebook in notebooks/ captures reproduction steps and post-apply validation to keep fixes auditable.
- Workflow when adding a new fix (summarized from README):
  1) Reproduce and document in notebooks/<ID>-<slug>.md
  2) Capture a clean, reviewable patch in patches/<ID>-<slug>/ with README.patch.md
  3) Provide an idempotent script in scripts/ to apply/reapply the patch
  4) Keep names/IDs consistent across notebook, patch, and script

## Contents specific to 0001 (Conda PowerShell activate)
- Problem: `conda activate -n <env>` threw an empty-command error in PowerShell.
- Patch behavior: guards empty `activate` output before Invoke-Expression and normalizes -n/--name/-p/--prefix/--stack into Enter-CondaEnvironment params.
- Script behavior: makes a backup, adds a detectable marker, supports -WhatIf and -CondaPsm1 overrides.
- Validation: after import, `conda activate -n base` sets CONDA_PREFIX; `conda deactivate` cleans up.

## Build/lint/tests
This repository contains patches and scripts; there is no build, lint, or test harness configured here.
