#!/usr/bin/env pwsh
<#
.SYNOPSIS
Lists a repository's recent review comments, review notes from PR descriptions, and fix commits as JSON, the evidence for what its reviews should look for.
.EXAMPLE
./Get-ReviewHistory.ps1 -Limit 200
#>
[CmdletBinding()]
param(
    [ValidateRange(1, 1000)]
    [int] $Limit = 200
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# Windows consoles can default to an older encoding, which garbles what git and gh return.
[Console]::OutputEncoding = [Text.UTF8Encoding]::new()

function Get-Page([string] $Resource, [int] $Page) {
    # REST, because cloud sessions block the GraphQL API that `gh pr` uses.
    $json = & gh api "repos/{owner}/{repo}/${Resource}&direction=desc&per_page=100&page=$Page"
    if ($LASTEXITCODE -ne 0) { throw "Could not read $Resource. Check that gh is signed in and this is a GitHub repository." }
    @($json | ConvertFrom-Json)
}

function Get-Recent([string] $Resource, [int] $Count) {
    $items = foreach ($page in 1..[math]::Ceiling($Count / 100)) {
        $batch = @(Get-Page $Resource $page)
        $batch
        if ($batch.Count -lt 100) { break }
    }
    @($items | Select-Object -First $Count)
}

function Test-Reply($Comment) {
    $null -ne $Comment.PSObject.Properties['in_reply_to_id']
}

function ConvertTo-Finding($Comment) {
    [ordered]@{
        pr   = [int]($Comment.pull_request_url -split '/')[-1]
        path = $Comment.path
        body = $Comment.body
    }
}

# Reviews run in a session leave no comments, only what the PR description says they found.
function ConvertTo-ReviewNote($PullRequest) {
    # A section runs to the next heading that is not deeper than its own, so findings under subheadings are kept.
    $pattern = '(?msi)^(#+) (?!review notes)[^\n]*\breview(s|ed)?\b.*?(?=^(?!\1#)#+ |\z)'
    $sections = @([regex]::Matches("$($PullRequest.body)", $pattern) | ForEach-Object { $_.Value.Trim() })
    if ($sections) { [ordered]@{ pr = $PullRequest.number; title = $PullRequest.title; notes = $sections } }
}

function Get-FixCommit([int] $Count) {
    $lines = & git log --no-merges '--format=%h%x09%s'
    if ($LASTEXITCODE -ne 0) { throw 'Could not read the git log.' }
    @($lines | Where-Object { $_ -match '\t(fix|revert|hotfix|bug)' } | Select-Object -First $Count | ForEach-Object {
            $sha, $subject = $_ -split "`t", 2
            [ordered]@{ sha = $sha; subject = $subject }
        })
}

[ordered]@{
    comments    = @(Get-Recent 'pulls/comments?sort=created' $Limit | Where-Object { -not (Test-Reply $_) } | ForEach-Object { ConvertTo-Finding $_ })
    reviewNotes = @(Get-Recent 'pulls?state=closed&sort=created' $Limit | ForEach-Object { ConvertTo-ReviewNote $_ })
    fixes       = @(Get-FixCommit $Limit)
} | ConvertTo-Json -Depth 4
