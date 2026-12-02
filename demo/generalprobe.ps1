# =====================================================================================================
#  Data Bash 2026 - dress rehearsal WITH deploy
#  Closes what the local rehearsal could not check: rayfin connector add, rayfin up, the deployed app.
#  Target is the demo workspace itself ("DEMO DATA BASH 2026"). Everything the rehearsal creates is moved into
#  the folder "Probe" afterwards, so the talk can show it in the same workspace and the root stays empty for Saturday.
#
#    .\generalprobe.ps1 -Phase preflight     reads only: tools, sign-ins, workspace, model, capacity; writes local.env.ps1
#    .\generalprobe.ps1 -Phase workspace     CHANGES FABRIC: creates workspace and folder if they are missing (both exist since 1.12.2026)
#    .\generalprobe.ps1 -Phase run           CHANGES FABRIC: scaffold, spec, pages, preview, deploy, scan - with timings
#    .\generalprobe.ps1 -Phase tidy          CHANGES FABRIC: moves the items of the rehearsal into the folder (asks first)
#    .\generalprobe.ps1 -Phase cleanup       prints how to remove the rehearsal items again (runs nothing, never the workspace)
#    .\generalprobe.ps1 -Phase run -DryRun   touches nothing in Fabric: tests the script itself; stops at step pages, as it must
#
#  Phases "workspace" and "run" are for a person with the Fabric sign-in. They ask before they start.
#  Names can be changed with the parameters below. IDs go to demo\local.env.ps1 (not in Git), never into the repo.
#  Windows PowerShell 5.1, UTF-8 with BOM, ASCII only.
# =====================================================================================================
param(
    [ValidateSet('preflight', 'workspace', 'run', 'tidy', 'cleanup')] [string]$Phase = 'preflight',
    [string]$ModelWorkspace  = 'Budapest BI Forum',
    [string]$ModelName       = 'Budapest BI Forum',
    [string]$TargetWorkspace = 'DEMO DATA BASH 2026',
    [string]$Folder          = 'Probe',                  # folder in the target workspace for everything the rehearsal creates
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
# fab api prints { status_code, text }; parse from the first brace
function fab-json { $o = (& fab api @args 2>$null | Out-String); $i = $o.IndexOf('{'); if ($i -lt 0) { return $null }; return ($o.Substring($i) | ConvertFrom-Json) }
function folder-id($WsId) { $r = fab-json -X get "workspaces/$WsId/folders"; return @($r.text.value | Where-Object { $_.displayName -eq $Folder })[0].id }
# items the rehearsal created: the app item and what rayfin names after it (for example <Item>_connector)
function probe-items($WsId) {
    $stem = ($Item -replace '[^A-Za-z0-9]', '_')
    $r = fab-json -X get "workspaces/$WsId/items"
    return @($r.text.value | Where-Object { $_.displayName -eq $Item -or $_.displayName -like "$stem*" -or $_.displayName -like "$Item*" })
}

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
        # the model in the demo workspace wins (published there from Power BI Desktop), otherwise the original workspace
        $mWs = $TargetWorkspace
        $mId = fab-value get "$TargetWorkspace.Workspace/$ModelName.SemanticModel" -q id
        if (-not $mId) { $mWs = $ModelWorkspace; $mId = fab-value get "$ModelWorkspace.Workspace/$ModelName.SemanticModel" -q id }
        if ($mId) { say "ok    model '$ModelName' found in '$mWs'" } else { say "MISS  model '$ModelName' in '$TargetWorkspace' and in '$ModelWorkspace'" 'Yellow' }
        if ($mId -and $mWs -ne $TargetWorkspace) { say "      It is not in '$TargetWorkspace' yet: publish Budapest BI Forum.pbip from Power BI Desktop into it, then run preflight again." 'Gray' }
        say '--- target workspace' 'Cyan'
        $wsId = fab-value get "$TargetWorkspace.Workspace" -q id
        if ($wsId) { say "ok    '$TargetWorkspace' exists" } else { say "      '$TargetWorkspace' does not exist yet: phase workspace creates it" 'Gray' }
        if ($wsId) { if (folder-id $wsId) { say "ok    folder '$Folder' exists" } else { say "      folder '$Folder' is missing: phase workspace creates it" 'Gray' } }
        say '--- capacities (pick one for phase workspace; F2 throttles quickly)' 'Cyan'
        & fab ls .capacities -l 2>$null | ForEach-Object { $_ -replace '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}', '<id>' }
        # local file with the ids, for both terminals:  . .\local.env.ps1
        $lines = @(
            '# local only, not in Git. Load in every terminal of the demo:   . .\local.env.ps1',
            "`$env:DATABASH_MODEL_ID = '$mId'      # model '$ModelName' in workspace '$mWs'",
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
        $wsId = fab-value get "$TargetWorkspace.Workspace" -q id
        if (-not $wsId) {
            if (-not $Capacity) {
                & fab ls .capacities 2>$null
                $Capacity = Read-Host 'Capacity name (without .Capacity)'
            }
            if (-not (confirm-step "This creates the workspace '$TargetWorkspace' on capacity '$Capacity' in Fabric.")) { say 'Stopped, nothing created.' 'Yellow'; break }
            & fab mkdir "$TargetWorkspace.Workspace" -P "capacityname=$Capacity"
            $wsId = fab-value get "$TargetWorkspace.Workspace" -q id
        } else { say "'$TargetWorkspace' exists already." }
        if ($wsId -and -not (folder-id $wsId)) {
            if (-not (confirm-step "This creates the folder '$Folder' in '$TargetWorkspace'.")) { say 'Stopped, no folder created.' 'Yellow'; break }
            & fab mkdir "$TargetWorkspace.Workspace/$Folder.Folder"
        } elseif ($wsId) { say "Folder '$Folder' exists already." }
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
        if (-not $stopped) {
            say 'Now by hand: open the hosted URL, sign in, change Region, click a bar, dark mode, open the P&L. Note the seconds until the first page shows data.'
            say "When the app works: .\generalprobe.ps1 -Phase tidy   (moves the rehearsal items into the folder '$Folder')"
        }
    }

    # -------------------------------------------------------------------------------------------------
    #  tidy - after the app has been checked by hand: everything of the rehearsal into the folder.
    #  Not rehearsed yet: whether a Fabric App keeps working after the move. Open the app again afterwards.
    # -------------------------------------------------------------------------------------------------
    'tidy' {
        $wsId = fab-value get "$TargetWorkspace.Workspace" -q id
        if (-not $wsId) { say "Workspace '$TargetWorkspace' not found." 'Red'; break }
        $fid = folder-id $wsId
        if (-not $fid) { say "Folder '$Folder' not found. Run phase workspace." 'Red'; break }
        $items = @(probe-items $wsId | Where-Object { $_.folderId -ne $fid })
        if (-not $items.Count) { say "Nothing to move: no item named like '$Item' outside the folder '$Folder'."; break }
        $items | ForEach-Object { Write-Host ('  {0}.{1}' -f $_.displayName, $_.type) }
        if (-not (confirm-step "This moves these $($items.Count) item(s) into the folder '$Folder' of '$TargetWorkspace'.")) { say 'Stopped, nothing moved.' 'Yellow'; break }
        New-Item -ItemType Directory -Force $OutDir | Out-Null
        $body = Join-Path $OutDir 'move-body.json'      # PowerShell 5.1 breaks JSON with quotes on the command line: pass a file
        [System.IO.File]::WriteAllText($body, ('{"targetFolderId":"' + $fid + '"}'), (New-Object System.Text.UTF8Encoding $false))
        foreach ($it in $items) {
            $r = fab-json -X post "workspaces/$wsId/items/$($it.id)/move" -i $body
            if ($r.status_code -ge 200 -and $r.status_code -lt 300) { say ('moved  {0}.{1}' -f $it.displayName, $it.type) } else { say ('FAILED {0}.{1}  status {2}' -f $it.displayName, $it.type, $r.status_code) 'Red' }
        }
        Remove-Item $body -Force
        say 'Open the app once more: it must still load its data after the move.'
    }

    # -------------------------------------------------------------------------------------------------
    'cleanup' {
        say "Nothing runs here. The workspace '$TargetWorkspace' stays, it is the workspace of the talk." 'Yellow'
        Write-Host "  The rehearsal items sit in the folder '$Folder'. To remove them: Fabric portal, folder '$Folder', delete the items,"
        Write-Host "  or per item:  fab rm `"$TargetWorkspace.Workspace/<name>.<type>`" -f"
        Write-Host "  Remove-Item '$Work' -Recurse -Force                        # local project of the rehearsal"
        Write-Host '  Keep: Desktop\fabric-apps\databash-rueckfall (fallback scaffold for the talk)'
    }
}
