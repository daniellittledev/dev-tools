#!/usr/bin/env pwsh
<#
.SYNOPSIS
Describes the change on a branch as JSON: its base, commits, files, uncommitted work, and the instruction files it is held to.
.EXAMPLE
./Get-Change.ps1 -Base main
#>
[CmdletBinding()]
param(
    [string] $Base,
    [string] $Head = 'HEAD'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# Windows consoles can default to an older encoding, which garbles what git and gh return.
[Console]::OutputEncoding = [Text.UTF8Encoding]::new()

function Invoke-Git {
    $output = & git -c core.quotePath=false @args
    if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed." }
    $output
}

function Test-Ref([string] $Ref) {
    & git rev-parse --verify --quiet "$Ref^{commit}" *> $null
    $LASTEXITCODE -eq 0
}

function Resolve-Base([string] $Requested) {
    # Fully qualified, so HEAD~1 or a commit is never looked up under origin.
    $isRemoteBranch = $Requested -and (& git for-each-ref "refs/remotes/origin/$Requested")
    $candidates = $isRemoteBranch ? @("origin/$Requested") : $Requested ? @($Requested) : @('origin/HEAD', 'origin/main', 'origin/master', 'main', 'master')
    $found = $candidates | Where-Object { Test-Ref $_ } | Select-Object -First 1
    $found ?? $(throw "No base branch found. Tried: $($candidates -join ', '). Pass -Base.")
}

function ConvertTo-Commit([string] $Line) {
    $sha, $subject = $Line -split "`t", 2
    [ordered]@{ sha = $sha; subject = $subject }
}

function ConvertTo-File([string] $Line) {
    $added, $removed, $path = $Line -split "`t", 3
    [ordered]@{ path = $path; added = $added; removed = $removed }
}

function Test-InstructionFile([string] $Path) {
    $Path -match '(^|/)(CLAUDE|AGENTS|REVIEW|CONTRIBUTING)\.md$|(^|/)(adr|decisions)/[^/]+\.md$'
}

$baseRef = Resolve-Base $Base
# The merge base, not the base's tip, whose newer commits would read as reverted by this change.
$mergeBase = Invoke-Git merge-base $baseRef $Head | Select-Object -First 1
# Without a head, git compares against the working tree, so uncommitted edits count.
$diffRange = $Head -eq 'HEAD' ? @($mergeBase) : @($mergeBase, $Head)

[ordered]@{
    branch       = Invoke-Git rev-parse --abbrev-ref $Head | Select-Object -First 1
    base         = (Invoke-Git rev-parse --abbrev-ref $baseRef | Select-Object -First 1) ?? $baseRef
    mergeBase    = $mergeBase
    commits      = @(Invoke-Git log --reverse '--format=%h%x09%s' "$mergeBase..$Head" | ForEach-Object { ConvertTo-Commit $_ })
    files        = @(Invoke-Git diff --numstat --no-renames @diffRange | ForEach-Object { ConvertTo-File $_ })
    uncommitted  = @(Invoke-Git status --porcelain --untracked-files=all)
    instructions = @(Invoke-Git ls-tree -r --name-only $mergeBase | Where-Object { Test-InstructionFile $_ })
} | ConvertTo-Json -Depth 4
