#Requires -Version 7.0
<#
.SYNOPSIS
Prints the id of a successful run of a workflow that still holds the named artifact, or nothing.

.DESCRIPTION
For GitHub Actions, with GH_TOKEN set and the actions: read permission. A failed lookup is a warning, not an error, because the caller can always build for itself.

.EXAMPLE
./Find-Build.ps1 -Name "build-$(git rev-parse 'HEAD^{tree}')" -Workflow pr.yml
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $Name,
    [Parameter(Mandatory)] [string] $Workflow,
    [string] $Repository = $env:GITHUB_REPOSITORY,
    [int] $Attempts = 9,
    [int] $DelaySeconds = 10
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-GitHub([string] $Path) {
    $json = gh api "repos/$Repository/$Path"
    if ($LASTEXITCODE -ne 0) { throw "gh api $Path failed: $json" }
    $json | ConvertFrom-Json
}

function Get-CandidateRunId {
    (Get-GitHub "actions/artifacts?name=$([uri]::EscapeDataString($Name))&per_page=100").artifacts |
        Where-Object { -not $_.expired } |
        ForEach-Object { $_.workflow_run.id }
}

# Any workflow, and any fork, can upload an artifact with this name, so the run that made it decides.
function Test-Trusted($Run) {
    $Run.path -eq ".github/workflows/$Workflow" -and $Run.head_repository.id -eq $Run.repository.id
}

function Find-Run {
    foreach ($attempt in 1..$Attempts) {
        $runs = @(Get-CandidateRunId | ForEach-Object { Get-GitHub "actions/runs/$_" } | Where-Object { Test-Trusted $_ })
        $passed = $runs | Where-Object conclusion -EQ 'success' | Select-Object -First 1
        if ($passed) { return $passed.id }

        # A pull request can merge as soon as its check passes, seconds before the run is marked complete.
        $isPending = [bool]($runs | Where-Object status -NE 'completed')
        if (-not $isPending) { return }
        if ($attempt -lt $Attempts) { Start-Sleep -Seconds $DelaySeconds }
    }
}

try { Find-Run }
catch { Write-Host "::warning title=Build lookup failed::Building again, because $Name couldn't be looked up. $($_.Exception.Message -replace '\s+', ' ')" }

# A failed gh leaves its exit code behind, which would fail the step.
exit 0
