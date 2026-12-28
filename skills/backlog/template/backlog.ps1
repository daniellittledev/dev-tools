#Requires -Version 7.0
<#
.SYNOPSIS
Checks a backlog kept as one Markdown file per issue, and writes its INDEX.md.

.DESCRIPTION
Keep this in the backlog folder, beside backlog.json, which holds the id prefix and the areas. README.md explains the fields.

.EXAMPLE
./backlog.ps1
Checks every issue and writes INDEX.md.

.EXAMPLE
./backlog.ps1 -Check
Checks every issue and fails if INDEX.md is out of date. For CI.

.EXAMPLE
./backlog.ps1 -New 'Sign-in fails on Safari' -Area client -Readiness ready -Priority high
Files an issue under the next id.

.EXAMPLE
./backlog.ps1 -Finish ABC-12 -As wontfix
Marks an issue finished and moves it to closed/.
#>
[CmdletBinding(DefaultParameterSetName = 'Index')]
param(
    [Parameter(ParameterSetName = 'Check', Mandatory)] [switch] $Check,

    [Parameter(ParameterSetName = 'New', Mandatory)] [string] $New,
    [Parameter(ParameterSetName = 'New', Mandatory)] [string] $Area,
    [Parameter(ParameterSetName = 'New')] [string] $Readiness = 'needs-decision',
    [Parameter(ParameterSetName = 'New')] [string] $Priority = 'medium',

    [Parameter(ParameterSetName = 'Finish', Mandatory)] [string] $Finish,
    [Parameter(ParameterSetName = 'Finish')] [ValidateSet('closed', 'wontfix')] [string] $As = 'closed',

    [string] $Root = $PSScriptRoot
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$Unfinished = 'open', 'deferred'
$Finished = 'closed', 'wontfix'
$ReadinessValues = 'ready', 'needs-decision', 'needs-testing'
$Priorities = 'high', 'medium', 'low'
$ListKeys = 'after', 'refs'
$Keys = @('status', 'readiness', 'priority', 'area', 'milestone', 'opened') + $ListKeys

function Split-Lines([string] $Text) { $Text -replace "`r`n", "`n" -split "`n" }

function Split-Issue([string] $Text) {
    $lines = @(Split-Lines $Text)
    $end = [array]::IndexOf($lines, '---', 1)
    if ($lines[0] -cne '---' -or $end -lt 0) {
        return @{ Fields = @{}; Body = @(); Errors = @('must start with frontmatter between two --- lines') }
    }

    $fields = @{}
    $list = $null
    $errors = @(foreach ($number in 1..($end - 1)) {
        # A comment needs a space before its "#", so "a.md#anchor" keeps its anchor.
        $line = $lines[$number] -replace '(^|\s+)#.*$'
        if ($end -eq 1 -or -not $line.Trim()) { continue }

        if ($line -cmatch '^  - (.+)$') {
            if ($list) { $fields[$list] += $Matches[1].Trim() }
            else { "line $($number + 1): list item outside a list" }
            continue
        }
        if ($line -cnotmatch '^([a-z]+):(?: (.*))?$') { "line $($number + 1): expected 'key: value', got '$line'"; continue }

        $key = $Matches[1]
        $value = "$($Matches[2])".Trim()
        $list = $null
        if ($key -cnotin $Keys) { "unknown key '$key'"; continue }
        if ($fields.ContainsKey($key)) { "duplicate key '$key'"; continue }
        if ($key -cin $ListKeys) {
            if ($value) { "'$key' must be a list" }
            $fields[$key] = @()
            $list = $key
        }
        else { $fields[$key] = $value }
    })
    @{ Fields = $fields; Body = @($lines | Select-Object -Skip ($end + 1)); Errors = $errors }
}

function ConvertTo-Issue([string] $File, [string] $Text, $Config) {
    $idPattern = "^$($Config.prefix)-(\d+)$"
    $id = [IO.Path]::GetFileNameWithoutExtension($File)
    $parts = Split-Issue $Text
    $fields = $parts.Fields
    $isFinished = $fields['status'] -cin $Finished
    $isInClosed = $File.StartsWith('closed/')
    $after = @($fields['after'] | Where-Object { $_ })
    $heading = $parts.Body | Where-Object { $_.Trim() } | Select-Object -First 1

    $errors = if ($parts.Errors) { $parts.Errors } else {
        if ($id -cnotmatch $idPattern) { "file name must be $($Config.prefix)-<n>.md" }
        if ($fields['status'] -cnotin ($Unfinished + $Finished)) { "status must be one of $(($Unfinished + $Finished) -join ', ')" }
        elseif ($isFinished) {
            if ($fields.ContainsKey('readiness')) { "a $($fields['status']) issue has no readiness, remove the line" }
            if (-not $isInClosed) { "a $($fields['status']) issue belongs in closed/" }
        }
        else {
            if ($fields['readiness'] -cnotin $ReadinessValues) { "readiness must be one of $($ReadinessValues -join ', ')" }
            if ($isInClosed) { 'only closed and wontfix issues belong in closed/' }
        }
        if ($fields['priority'] -cnotin $Priorities) { "priority must be one of $($Priorities -join ', ')" }
        if ($fields['area'] -cnotin $Config.areas) { "area must be one of $($Config.areas -join ', '), or add it to backlog.json" }
        if ($fields['opened'] -cnotmatch '^\d{4}-\d{2}-\d{2}$') { 'opened must be a YYYY-MM-DD date' }
        $after | Where-Object { $_ -cnotmatch $idPattern } | ForEach-Object { "after: '$_' is not an issue id" }
        if ($heading -cnotmatch '^# \S') { "the body must start with a '# Title' line" }
        if (-not ($parts.Body -cmatch '^## Detail\s*$')) { "the body needs a '## Detail' section" }
    }

    [pscustomobject]@{
        Id         = $id
        Number     = if ($id -cmatch $idPattern) { [int] $Matches[1] } else { 0 }
        File       = $File
        Title      = "$heading" -replace '^#\s+'
        Status     = $fields['status']
        Readiness  = $fields['readiness']
        Priority   = $fields['priority']
        Area       = $fields['area']
        Milestone  = $fields['milestone']
        After      = $after
        IsFinished = $isFinished
        Errors     = @($errors | ForEach-Object { "${File}: $_" })
    }
}

function Get-StuckIssue([object[]] $Issues) {
    $ids = @($Issues.Id)
    $left = @($Issues | Where-Object { $_.After | Where-Object { $_ -cin $ids } })
    if ($left.Count -in 0, $Issues.Count) { $left } else { Get-StuckIssue $left }
}

function Get-LinkError([object[]] $Issues) {
    $Issues | Group-Object Id | Where-Object Count -gt 1 | ForEach-Object { "$($_.Name) exists twice: $($_.Group.File -join ' and ')" }

    $status = @{}
    $Issues | ForEach-Object { $status[$_.Id] = $_.Status }
    $open = @($Issues | Where-Object { -not $_.IsFinished })
    foreach ($issue in $open) {
        foreach ($id in $issue.After) {
            if (-not $status.ContainsKey($id)) { "$($issue.File): after: $id does not exist" }
            elseif ($status[$id] -ceq 'wontfix') { "$($issue.File): after: $id was decided against, so rethink this issue" }
        }
    }
    if ($open) { Get-StuckIssue $open | ForEach-Object { "$($_.File): after: can never start, it waits on a loop of issues" } }
}

function Get-NextId([object[]] $Issues, $Config) {
    $highest = $Issues | ForEach-Object Number | Sort-Object | Select-Object -Last 1
    "$($Config.prefix)-$([int] $highest + 1)"
}

function Format-Section([string] $Heading, [string] $Blurb, [object[]] $Issues, [string[]] $Extra = @()) {
    $columns = @('id') + $Extra + @('priority', 'area', 'milestone', 'title')
    $rows = @($Issues | Sort-Object { $Priorities.IndexOf($_.Priority) }, Number | ForEach-Object {
        $cells = @{
            'id' = "[$($_.Id)]($($_.File))"; 'readiness' = $_.Readiness; 'waits for' = $_.WaitsFor -join ', '
            'priority' = $_.Priority; 'area' = $_.Area; 'milestone' = $_.Milestone; 'title' = $_.Title -replace '\|', '\|'
        }
        "| $(($columns | ForEach-Object { $cells[$_] }) -join ' | ') |"
    })
    $table = if ($rows) { @("| $($columns -join ' | ') |", "|$('---|' * $columns.Count)") + $rows } else { 'None.' }
    @("## $Heading", '', $Blurb, '') + $table + ''
}

function Format-Index([object[]] $Issues, $Config) {
    $unfinishedIds = @($Issues | Where-Object { -not $_.IsFinished } | ForEach-Object Id)
    $listed = @($Issues | Where-Object { -not $_.IsFinished } | Select-Object *, @{ Name = 'WaitsFor'; Expression = { @($_.After | Where-Object { $_ -cin $unfinishedIds }) } })
    $open = @($listed | Where-Object Status -ceq 'open')
    # A decision can be made at any time, so it is never listed as waiting.
    $decisions = @($open | Where-Object Readiness -ceq 'needs-decision')
    $work = @($open | Where-Object Readiness -cne 'needs-decision')
    $startable = @($work | Where-Object { -not $_.WaitsFor })

    # No counts: two branches can each change one the same way, and git merges that cleanly into a wrong total.
    @(
        '<!-- Generated by backlog.ps1 from the issue files. Do not edit by hand. -->', ''
        '# Backlog', ''
        "Unfinished issues, by what they need. Finished ones are in [closed/](closed/). Next id: **$(Get-NextId $Issues $Config)**. [README.md](README.md) explains the fields.", ''
        Format-Section 'Ready' 'Settled, and can be checked by tests. Claude can take these start to finish.' @($startable | Where-Object Readiness -ceq 'ready')
        Format-Section 'Needs decision' 'A person decides first and the answer is recorded in the issue.' $decisions 'waits for'
        Format-Section 'Needs testing' 'Claude can build these, but a person has to try them before they close.' @($startable | Where-Object Readiness -ceq 'needs-testing')
        Format-Section 'Waiting' 'Cannot start until the issues they wait for are finished.' @($work | Where-Object { $_.WaitsFor }) 'readiness', 'waits for'
        Format-Section 'Deferred' 'Skip unless the trigger recorded in the issue has happened.' @($listed | Where-Object Status -ceq 'deferred') 'readiness'
    ) -join "`n"
}

function Format-NewIssue([string] $Title, [string] $Area, [string] $Readiness, [string] $Priority, [string] $Opened) {
    @('---', 'status: open', "readiness: $Readiness", "priority: $Priority", "area: $Area", "opened: $Opened", '---', '', "# $Title", '', '## Detail', '', '') -join "`n"
}

function Format-FinishedIssue([string] $Text, [string] $Status) {
    $lines = @(Split-Lines $Text)
    $end = [array]::IndexOf($lines, '---', 1)
    $frontmatter = $lines[0..$end] -cnotmatch '^readiness:' -creplace '^status:.*$', "status: $Status"
    (@($frontmatter) + @($lines | Select-Object -Skip ($end + 1))) -join "`n"
}

function Read-Config {
    $config = Get-Content (Join-Path $Root 'backlog.json') -Raw | ConvertFrom-Json
    if ($config.prefix -cnotmatch '^[A-Z][A-Z0-9]*$' -or -not $config.areas) { throw 'backlog.json needs a prefix in capitals, such as "ABC", and a list of areas.' }
    $config
}

function Read-Issues($Config) {
    foreach ($folder in '', 'closed/') {
        # Everything but the two documents counts as an issue, so a misnamed file is reported, not skipped.
        Get-ChildItem (Join-Path $Root $folder) -Filter *.md -File -ErrorAction Ignore |
            Where-Object { $folder -or $_.Name -cnotin 'INDEX.md', 'README.md' } |
            ForEach-Object { ConvertTo-Issue "$folder$($_.Name)" (Get-Content $_.FullName -Raw) $Config }
    }
}

function Assert-Valid([string[]] $Problems) {
    if (-not $Problems) { return }
    [Console]::Error.WriteLine("The backlog has $($Problems.Count) problem(s):`n  $($Problems -join "`n  ")")
    exit 1
}

function Get-Problem([object[]] $Issues) {
    $broken = @($Issues | ForEach-Object Errors)
    # A broken file has no links to trust, so links are only checked once every file is sound.
    if ($broken) { $broken } elseif ($Issues) { Get-LinkError $Issues }
}

function Write-Text([string] $File, [string] $Text) { [IO.File]::WriteAllText((Join-Path $Root $File), $Text) }

$Root = (Resolve-Path $Root).Path
$config = Read-Config
$issues = @(Read-Issues $config)
Assert-Valid @(Get-Problem $issues)

switch ($PSCmdlet.ParameterSetName) {
    'Index' {
        Write-Text 'INDEX.md' (Format-Index $issues $config)
        "Wrote INDEX.md from $($issues.Count) issues."
    }
    'Check' {
        $path = Join-Path $Root 'INDEX.md'
        $current = if (Test-Path $path) { (Split-Lines (Get-Content $path -Raw)) -join "`n" }
        Assert-Valid @(if ($current -cne (Format-Index $issues $config)) { 'INDEX.md is out of date: run backlog.ps1 and commit the result' })
        "The backlog is valid: $($issues.Count) issues."
    }
    'New' {
        $file = "$(Get-NextId $issues $config).md"
        $text = Format-NewIssue $New $Area $Readiness $Priority ([datetime]::Now.ToString('yyyy-MM-dd', [cultureinfo]::InvariantCulture))
        $updated = @($issues) + (ConvertTo-Issue $file $text $config)
        Assert-Valid @(Get-Problem $updated)
        Write-Text $file $text
        Write-Text 'INDEX.md' (Format-Index $updated $config)
        "Filed $file. Write its Detail section."
    }
    'Finish' {
        $issue = $issues | Where-Object { $_.Id -ceq $Finish -and -not $_.IsFinished }
        Assert-Valid @(if (-not $issue) { "$Finish is not an unfinished issue" })
        $target = "closed/$($issue.File)"
        $text = Format-FinishedIssue (Get-Content (Join-Path $Root $issue.File) -Raw) $As.ToLowerInvariant()
        $updated = @($issues | Where-Object Id -cne $Finish) + (ConvertTo-Issue $target $text $config)
        Assert-Valid @(Get-Problem $updated)
        New-Item -ItemType Directory -Force (Join-Path $Root 'closed') | Out-Null
        Write-Text $target $text
        Remove-Item (Join-Path $Root $issue.File)
        Write-Text 'INDEX.md' (Format-Index $updated $config)
        "Moved $($issue.File) to $target. Add a dated note to its Detail section saying how it ended."
    }
}
