# =====================================================================================================
#  Data Bash 2026 - dress rehearsal WITH deploy, into a throwaway workspace
#  Closes what the local rehearsal could not check: rayfin connector add, rayfin up, the deployed app.
#
#    .\generalprobe.ps1 -Phase preflight     reads only: tools, sign-ins, workspace, model, capacity; writes local.env.ps1
#    .\generalprobe.ps1 -Phase workspace     CHANGES FABRIC: creates the throwaway workspace on the chosen capacity
#    .\generalprobe.ps1 -Phase run           CHANGES FABRIC: scaffold, spec, pages, preview, deploy, scan - with timings
#    .\generalprobe.ps1 -Phase cleanup       prints the commands that remove the app and the workspace (runs nothing)
#    .\generalprobe.ps1 -Phase run -DryRun   touches nothing in Fabric: tests the script itself; stops at step pages, as it must
#
#  Phases "workspace" and "run" are for a person with the Fabric sign-in. They ask before they start.
#  Names can be changed with the parameters below. IDs go to demo\local.env.ps1 (not in Git), never into the repo.
#  Windows PowerShell 5.1, UTF-8 with BOM, ASCII only.
# =====================================================================================================
param(
    [ValidateSet('preflight', 'workspace', 'run', 'cleanup')] [string]$Phase = 'preflight',
    [string]$ModelWorkspace  = 'Budapest BI Forum',
    [string]$ModelName       = 'Budapest BI Forum',
    [string]$TargetWorkspace = 'Data Bash Probe',
    [string]$Capacity        = '',                       # name as in: fab ls .capacities   (empty = ask in phase workspace)
    [string]$Item            = 'Data Bash 2026 Probe',
    [switch]$FreshExport,                                # take Downloads\mockup-spec.json instead of the rehearsed export
    [switch]$SkipScaffold,                               # the project in the work folder exists already
    [switch]$Yes,                                        # do not ask (only for a second run)
    [switch]$DryRun                                      # phase run without Fabric: no scaffold, no -Live, work folder demo\out\generalprobe-dry
)

$Demo    = if ($PSScriptRoot) { $PSScriptRoot } else { Join-Path $env:USERPROFILE 'Desktop\Data Bash 2026\demo' }
$DemoPs1 = Join-Path $Demo 'demo.ps1'
$EnvFile = Join-Path $Demo 'local.env.ps1'
$OutDir  = Join-Path $Demo 'out'
$Work    = Join-Path $env:USERPROFILE 'Desktop\fabric-apps\databash-probe'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
function say($Text, $Color = 'Green') { Write-Host $Text -ForegroundColor $Color }
function confirm-step($Text) {
    if ($Yes) { return $true }
    say $Text 'Yellow'
    return ((Read-Host 'Type yes to continue') -eq 'yes')
}
# fab prints JSON strings with quotes and sometimes a blank line first
function fab-value { $o = (& fab @args 2>$null | Out-String).Trim(); if ($LASTEXITCODE -ne 0) { return '' }; return $o.Trim('"') }

switch ($Phase) {

    # -------------------------------------------------------------------------------------------------
    'preflight' {
        say '--- Fabric CLI' 'Cyan'
        $auth = (& fab auth status 2>$null | Out-String)
        if ($auth -match 'Logged In:\s*True') { say 'ok    fab is signed in' } else { say 'MISS  fab auth login' 'Yellow' }
        say '--- Rayfin' 'Cyan'
        say '      not checked here. Right before phase run, inside a Rayfin project: npx rayfin login status' 'Gray'
        say '      It shows "Signed in" and when the sign-in expires. Sign in again if less than 30 minutes are left.' 'Gray'
        say '--- model' 'Cyan'
        $msId = fab-value get "$ModelWorkspace.Workspace" -q id
        $mId  = fab-value get "$ModelWorkspace.Workspace/$ModelName.SemanticModel" -q id
        if ($msId -and $mId) { say "ok    model '$ModelName' found in '$ModelWorkspace'" } else { say "MISS  model '$ModelName' in '$ModelWorkspace'" 'Yellow' }
        say '--- target workspace' 'Cyan'
        $wsId = fab-value get "$TargetWorkspace.Workspace" -q id
        if ($wsId) { say "ok    '$TargetWorkspace' exists" } else { say "      '$TargetWorkspace' does not exist yet: phase workspace creates it" 'Gray' }
        say '--- capacities (pick one for phase workspace; F2 throttles quickly)' 'Cyan'
        & fab ls .capacities -l 2>$null | ForEach-Object { $_ -replace '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}', '<id>' }
        # local file with the ids, for both terminals:  . .\local.env.ps1
        $lines = @(
            '# local only, not in Git. Load in every terminal of the demo:   . .\local.env.ps1',
            "`$env:DATABASH_MODEL_ID = '$mId'",
            "`$env:DATABASH_WS_ID    = '$wsId'      # target workspace '$TargetWorkspace' (empty until it exists)",
            "`$env:DATABASH_ITEM     = '$Item'",
            "`$env:DATABASH_WORK     = '$Work'"
        )
        [System.IO.File]::WriteAllLines($EnvFile, $lines, (New-Object System.Text.UTF8Encoding $true))
        say "Written: $EnvFile (ids stay on this machine)"
        . $EnvFile
        say '--- local' 'Cyan'
        & $DemoPs1 -Step check
    }

    # -------------------------------------------------------------------------------------------------
    'workspace' {
        if (fab-value get "$TargetWorkspace.Workspace" -q id) { say "'$TargetWorkspace' exists already, nothing to do."; break }
        if (-not $Capacity) {
            & fab ls .capacities 2>$null
            $Capacity = Read-Host 'Capacity name (without .Capacity)'
        }
        if (-not (confirm-step "This creates the workspace '$TargetWorkspace' on capacity '$Capacity' in Fabric.")) { say 'Stopped, nothing created.' 'Yellow'; break }
        & fab mkdir "$TargetWorkspace.Workspace" -P "capacityname=$Capacity"
        & $PSCommandPath -Phase preflight -ModelWorkspace $ModelWorkspace -ModelName $ModelName -TargetWorkspace $TargetWorkspace -Item $Item
    }

    # -------------------------------------------------------------------------------------------------
    'run' {
        if (-not (Test-Path $EnvFile)) { say 'Run phase preflight first.' 'Red'; break }
        . $EnvFile
        if ($DryRun) { $env:DATABASH_WORK = Join-Path $OutDir 'generalprobe-dry'; $SkipScaffold = $true; $Yes = $true; say 'Dry run: nothing goes to Fabric.' 'Yellow' }
        elseif (-not $env:DATABASH_WS_ID) { say "No target workspace id in local.env.ps1. Run phase workspace, then preflight." 'Red'; break }
        if (-not (confirm-step "This deploys the app '$env:DATABASH_ITEM' into '$TargetWorkspace' (rayfin connector add, rayfin up). Start the screen recording now.")) { say 'Stopped, nothing deployed.' 'Yellow'; break }
        New-Item -ItemType Directory -Force $OutDir | Out-Null
        $log = Join-Path $OutDir ('generalprobe-{0:yyyy-MM-dd-HHmm}.md' -f (Get-Date))
        $rows = @('| step | start | seconds | result |', '| --- | --- | --- | --- |')
        $steps = @()
        if (-not $SkipScaffold) { $steps += , @('scaffold', @()) }
        $specArgs = @(); if (-not $FreshExport) { $specArgs = @('-Rehearsed') }
        $steps += , @('spec', $specArgs)
        $live = @('-Live'); if ($DryRun) { $live = @() }
        $steps += , @('pages', $live)
        $steps += , @('preview', @())
        $steps += , @('deploy', $live)
        $steps += , @('scan', @())
        foreach ($s in $steps) {
            $name = $s[0]; $extra = @($s[1])
            $t = [Diagnostics.Stopwatch]::StartNew(); $at = Get-Date
            say "=== $name" 'Cyan'
            # no 2>&1: npm and rayfin write progress to stderr, PowerShell 5.1 would turn every line into an error record
            & powershell -NoProfile -ExecutionPolicy Bypass -File $DemoPs1 -Step $name @extra | Tee-Object -Variable o | Out-Host
            $all = ($o | Out-String)
            $res = if ($all -match 'exit code \d+|MISS|Stopped|Fallback:|is missing|No Rayfin project|Set \$env') { 'CHECK' } else { 'ok' }
            $rows += ('| {0} | {1:HH:mm:ss} | {2:N0} | {3} |' -f $name, $at, $t.Elapsed.TotalSeconds, $res)
            [System.IO.File]::WriteAllLines($log, $rows, (New-Object System.Text.UTF8Encoding $false))
            if ($res -ne 'ok' -and $name -in @('pages', 'deploy')) { say "Step $name needs a look. Stopping here, see the output above." 'Red'; $stopped = $true; break }
        }
        say "Timings: $log"
        if (-not $stopped) { say 'Now by hand: open the hosted URL, sign in, change Region, click a bar, dark mode, open the P&L. Note the seconds until the first page shows data.' }
    }

    # -------------------------------------------------------------------------------------------------
    'cleanup' {
        say 'Nothing runs here. When the rehearsal is done and the recording is saved:' 'Yellow'
        Write-Host "  fab ls `"$TargetWorkspace.Workspace`"                      # what is in there"
        Write-Host "  fab rm `"$TargetWorkspace.Workspace`" -f                   # removes the throwaway workspace with the app"
        Write-Host "  Remove-Item '$Work' -Recurse -Force                        # local project of the rehearsal (first: rmdir the node_modules junctions if any)"
        Write-Host '  Keep: Desktop\fabric-apps\databash-rueckfall (fallback scaffold for the talk)'
    }
}
