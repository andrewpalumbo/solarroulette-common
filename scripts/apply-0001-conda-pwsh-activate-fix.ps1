<#
Idempotent patch applier for Anaconda PowerShell wrapper (Conda.psm1)
- Fixes empty-command Invoke-Expression during `conda activate`
- Maps -n/--name/-p/--prefix/--stack to Enter-CondaEnvironment
#>
[CmdletBinding()]
param(
    [string]$CondaPsm1 = Join-Path $env:USERPROFILE 'anaconda3\\shell\\condabin\\Conda.psm1',
    [switch]$WhatIf
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $CondaPsm1)) {
    throw "Conda.psm1 not found: $CondaPsm1"
}

$original = Get-Content -LiteralPath $CondaPsm1 -Raw

if ($original -match 'Normalize common activate flags to Enter-CondaEnvironment params') {
    Write-Host "Patch already applied (marker found)."
    return
}

$backup = "$CondaPsm1.bak.$((Get-Date).ToString('yyyyMMdd-HHmmss'))"
if (-not $WhatIf) { Copy-Item -LiteralPath $CondaPsm1 -Destination $backup -Force }
Write-Host "Backed up to $backup"

# 1) Guard empty activate output before Invoke-Expression
$step1 = $original -replace "(Write-Verbose\s+\"\[conda shell\.powershell activate[\s\S]*?\";\s*?\r?\n\s*)(Invoke-Expression -Command \$activateCommand;)","`$1# If activate returns an empty string, there's nothing to evaluate.`r`n$2"  # temporary marker
$step1 = $step1 -replace "(# If activate returns an empty string, there's nothing to evaluate\.)\r?\n(\s*)(Invoke-Expression -Command \$activateCommand;)","`$1`r`n$2if (\$activateCommand.Trim().Length -eq 0) { return; }`r`n$2$3"

# 2) Replace activate branch to normalize flags
$activateNew = @'
"activate" {
    # Normalize common activate flags to Enter-CondaEnvironment params
    $Params = @{}
    $Name = $null
    $i = 0
    while ($i -lt $OtherArgs.Count) {
        $arg = $OtherArgs[$i]
        switch ($arg) {
            '--stack' { $Params.Stack = $true; $i++; continue }
            '-n' { if ($i + 1 -lt $OtherArgs.Count) { $Name = $OtherArgs[$i+1]; $i += 2; continue } else { $i++; continue } }
            '--name' { if ($i + 1 -lt $OtherArgs.Count) { $Name = $OtherArgs[$i+1]; $i += 2; continue } else { $i++; continue } }
            '-p' { if ($i + 1 -lt $OtherArgs.Count) { $Name = $OtherArgs[$i+1]; $i += 2; continue } else { $i++; continue } }
            '--prefix' { if ($i + 1 -lt $OtherArgs.Count) { $Name = $OtherArgs[$i+1]; $i += 2; continue } else { $i++; continue } }
            default {
                if (-not $Name -and $null -ne $arg -and $arg.Trim().Length -gt 0) { $Name = $arg }
                $i++; continue
            }
        }
    }
    if ($Name) { $Params.Name = $Name }
    Enter-CondaEnvironment @Params;
}
'@

$pattern = '(?ms)"activate"\s*\{[\s\S]*?\}\s*\r?\n\s*"deactivate"'
$step2 = [regex]::Replace($step1, $pattern, { param($m) "$activateNew`r`n            \"deactivate\"" })

if ($WhatIf) {
    Write-Host "--- DRY RUN ---"
    $diff = Compare-Object ($original -split "\r?\n") ($step2 -split "\r?\n") -SyncWindow 5 | Format-Table -AutoSize | Out-String
    Write-Output $diff
    return
}

Set-Content -LiteralPath $CondaPsm1 -Value $step2 -NoNewline
Write-Host "Patched: $CondaPsm1"
