param(
    [string]$Root
)

if (-not $Root) {
    $Root = Split-Path -Parent $PSScriptRoot
}

$version = (Get-Content -Raw (Join-Path $Root 'VERSION')).Trim()

Get-ChildItem -Path $Root -Recurse -Filter *.md | ForEach-Object {
    $p = $_.FullName
    $c = Get-Content -Raw -LiteralPath $p
    if ($c -match '\{\{VERSION\}\}') {
        $new = $c -replace '\{\{VERSION\}\}', $version
        Set-Content -LiteralPath $p -Encoding utf8 -Value $new
        Write-Host "updated: $($p.Substring($Root.Length + 1))"
    }
}

Write-Host "Done. VERSION=$version"
