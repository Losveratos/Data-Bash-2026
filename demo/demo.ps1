# =====================================================================================================
#  Data Bash 2026 (5 December 2026) - live demo
#  "From sketch to deployed Fabric App in 30 minutes": MockupKitchen -> export -> dwg cli -> Rayfin -> Fabric
#
#  One block per demo step, called with -Step. Windows PowerShell 5.1, file is UTF-8 with BOM, ASCII only.
#
#    .\demo.ps1 -Step scaffold            0:00  second terminal: new Rayfin project, packages (about 9 min, background)
#    .\demo.ps1 -Step spec               12:00  import the MockupKitchen export, finish, lint, check
#    .\demo.ps1 -Step pages -Live        15:00  connector to the model, dwg app page, App.tsx
#    .\demo.ps1 -Step preview -Open      17:00  the pages locally with Mini-DAX (no Fabric)
#    .\demo.ps1 -Step deploy -Live       20:00  rayfin up, connector apply, rayfin up
#    .\demo.ps1 -Step scan               26:00  fabscan over the fresh app
#
#  WITHOUT -Live NOTHING TALKS TO FABRIC: "pages" skips the connector, "deploy" only builds and prints the commands.
#  -Rehearsed  takes the rehearsed files from demo\spec instead of the fresh export (fallback on stage)
#  -Pause      waits for Enter after the step
#
#  IDs are not in this repository. Set them before the talk (see DEMO.md):
#    $env:DATABASH_WS_ID     workspace id of the target workspace
#    $env:DATABASH_MODEL_ID  item id of the semantic model "Budapest BI Forum"
# =====================================================================================================
param(
    [ValidateSet('scaffold', 'spec', 'pages', 'preview', 'build', 'deploy', 'scan', 'check')] [string]$Step = 'check',
    [switch]$Live, [switch]$Rehearsed, [switch]$Open, [switch]$Pause
)

# ----- paths and names (override with environment variables) ------------------------------------------
$Demo      = if ($PSScriptRoot) { $PSScriptRoot } else { Join-Path $env:USERPROFILE 'Desktop\Data Bash 2026\demo' }
$Dwg       = if ($env:DWG_CLI) { $env:DWG_CLI } else { Join-Path $env:USERPROFILE 'Desktop\PnL Demo\dwg-cli-databash-1205' }
$Model     = if ($env:DATABASH_TMDL) { $env:DATABASH_TMDL } else { Join-Path $env:USERPROFILE 'Desktop\PnL Demo\PnL ChartkitchenDemoKit.SemanticModel' }
$Work      = if ($env:DATABASH_WORK) { $env:DATABASH_WORK } else { Join-Path $env:USERPROFILE 'Desktop\fabric-apps\databash-live' }
$Mock      = if ($env:DATABASH_MOCKUP) { $env:DATABASH_MOCKUP } else { Join-Path $env:USERPROFILE 'Downloads\mockup-spec.json' }
$AppName   = 'databash-demo'
$App       = Join-Path $Work $AppName
$Spec      = Join-Path $Work 'app-spec.json'
$Connector = 'budapest'
$Item      = if ($env:DATABASH_ITEM) { $env:DATABASH_ITEM } else { 'Data Bash 2026 demo' }
$WsId      = $env:DATABASH_WS_ID
$ModelId   = $env:DATABASH_MODEL_ID
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
$env:PYTHONIOENCODING = 'utf-8'
if (-not $env:SWC_NATIVE_BINDING_CACHE) { $env:SWC_NATIVE_BINDING_CACHE = Join-Path $env:USERPROFILE 'Desktop\fabric-apps\swc-cache' }
$sw = [Diagnostics.Stopwatch]::StartNew()

# run <exe> <args...>: shows the command, runs it, stops the step on an error (no param block: PowerShell would eat -h, -w)
function run {
    $exe, $rest = $args
    $shown = (@($exe) + @($rest | ForEach-Object { if ("$_" -match '\s') { '"' + $_ + '"' } else { "$_" } })) -join ' '
    Write-Host ''
    Write-Host "PS> $shown" -ForegroundColor Cyan
    & $exe @rest
    if ($LASTEXITCODE -ne 0) { Write-Host "    exit code $LASTEXITCODE" -ForegroundColor Yellow; $script:Failed = $true }
}
function say($Text, $Color = 'Green') { Write-Host $Text -ForegroundColor $Color }
function done-step {
    say ('--- step {0} done in {1} s' -f $Step, [int]$sw.Elapsed.TotalSeconds)
    if ($Pause) { Read-Host 'Enter to continue' | Out-Null }
}
function has-connector { (Test-Path (Join-Path $App 'rayfin\rayfin.yml')) -and ((Get-Content (Join-Path $App 'rayfin\rayfin.yml') -Raw) -match "name:\s*$Connector\b") }

switch ($Step) {

    # -------------------------------------------------------------------------------------------------
    #  check - before the talk: is everything where the demo expects it? Changes nothing.
    # -------------------------------------------------------------------------------------------------
    'check' {
        $rows = @(
            @('dwg cli',                (Test-Path (Join-Path $Dwg 'dwg.mjs')),                      $Dwg),
            @('dwg packages (npm ci)',  (Test-Path (Join-Path $Dwg 'node_modules\playwright')),      'node install.mjs in the dwg folder'),
            @('model as TMDL',          (Test-Path (Join-Path $Model 'definition\tables')),          $Model),
            @('app folder is empty',    (-not (Test-Path $App)),                                     "$App (must not exist before step scaffold)"),
            @('rehearsed files',        (Test-Path (Join-Path $Demo 'spec\app-spec.json')),          'demo\spec'),
            @('workspace id',           [bool]$WsId,                                                 '$env:DATABASH_WS_ID'),
            @('model id',               [bool]$ModelId,                                              '$env:DATABASH_MODEL_ID'),
            @('python',                 [bool](Get-Command python -ErrorAction SilentlyContinue),    'needed by dwg mockup import'),
            @('fabscan',                [bool](Get-Command fabscan -ErrorAction SilentlyContinue),   'pip install, see DEMO.md'),
            @('port 8765 free',         (-not (Get-NetTCPConnection -LocalPort 8765 -State Listen -ErrorAction SilentlyContinue)), 'local preview')
        )
        foreach ($r in $rows) { if ($r[1]) { say ('ok    {0}' -f $r[0]) } else { say ('MISS  {0}  ->  {1}' -f $r[0], $r[2]) 'Yellow' } }
        say 'Sign-ins are not checked here: npx rayfin login (shortly before the slot), Fabric in the browser.' 'Gray'
    }

    # -------------------------------------------------------------------------------------------------
    #  scaffold (0:00, second terminal) - a new Rayfin project from nothing
    #  Measured 1.12.2026: create 3:56 min, npm 11 install 4:25 min, analytics pack 0:26 min = 8:47 min.
    #  The npm install inside create fails with npm 10 ("code 1"). That is expected, npm 11 does it afterwards.
    # -------------------------------------------------------------------------------------------------
    'scaffold' {
        if (Test-Path $App) { say "The folder $App exists already. Remove it first, the demo starts from nothing." 'Red'; break }
        New-Item -ItemType Directory -Force $Work | Out-Null
        Set-Location $Work
        run npx -y '@microsoft/create-rayfin@latest' --project-name $AppName --template blankapp
        $script:Failed = $false          # the inner npm install may fail, see above
        Set-Location $App
        run npx -y npm@11 install
        run node scripts\scaffold.mjs analytics      # = npm run pack:add -- analytics (connector type and query hook)
        run node scripts\scaffold.mjs connectors     # connector client; without it rayfin connector add wires nothing (run of 1.12.2026)
        say 'Scaffold ready: empty Rayfin project with the packs analytics and connectors. No connector, no page yet.'
        done-step
    }

    # -------------------------------------------------------------------------------------------------
    #  spec (12:00) - MockupKitchen export -> app spec
    #  Measured: import 2.4 to 3.2 s, finish 0.2 s, lint 0.5 s, check 0.5 to 0.8 s.
    #  Expected: "2 Seiten, 3 Kacheln, 2 Slicer", two notes (slicer labels are column names; Revenue FC as second reference), lint 0/0/0,
    #  check "0 Fehler, 2 Warnungen" (TIME_FILTER: the fixed filter Period Status = Actual, shown as a chip).
    # -------------------------------------------------------------------------------------------------
    'spec' {
        New-Item -ItemType Directory -Force $Work | Out-Null
        if ($Rehearsed -or -not (Test-Path $Mock)) {
            if (-not $Rehearsed) { say "No export at $Mock, taking the rehearsed one." 'Yellow' }
            $Mock = Join-Path $Demo 'spec\mockup-spec.json'
        }
        Set-Location $Dwg
        run node dwg.mjs mockup import --in $Mock --out $Spec --model $Model
        run node (Join-Path $Demo 'tools\finish.mjs') $Spec
        run node dwg.mjs lint --spec $Spec
        run node dwg.mjs check --spec $Spec --model $Model
        if ($Failed) { say "Fallback: Copy-Item '$Demo\spec\app-spec.json' '$Spec' -Force" 'Red' }
        done-step
        # show the spec:   code $Spec
    }

    # -------------------------------------------------------------------------------------------------
    #  pages (15:00) - connector to the model, generate the pages, hand App.tsx to the shell
    #  Measured: dwg app page 0.5 to 1.5 s. NOT measured: rayfin connector add (needs the Fabric sign-in).
    # -------------------------------------------------------------------------------------------------
    'pages' {
        if (-not (Test-Path (Join-Path $App 'rayfin\rayfin.yml'))) { say "No Rayfin project at $App. Is step scaffold finished?" 'Red'; break }
        Set-Location $App
        if (-not (has-connector)) {
            if (-not $Live) { say "Connector '$Connector' is missing and -Live is not set: skipping (this step needs Fabric)." 'Yellow'; break }
            if (-not ($WsId -and $ModelId)) { say 'Set $env:DATABASH_WS_ID and $env:DATABASH_MODEL_ID first.' 'Red'; break }
            run npx rayfin connector add --type fabric-semanticmodel --name $Connector --workspace-id $WsId --item-id $ModelId --yes
        }
        Set-Location $Dwg
        run node dwg.mjs app page --app $App --spec $Spec --connector $Connector --model $Model
        Copy-Item (Join-Path $Demo 'tools\App.tsx') (Join-Path $App 'packages\frontend\src\App.tsx') -Force
        say 'App.tsx: three lines that matter (import app, import DwgShell, <DwgShell app={app} connection="budapest" />).'
        done-step
        # show what dwg wrote:   code (Join-Path $App 'packages\frontend\src\dwg\pages\revenue.dax')
    }

    # -------------------------------------------------------------------------------------------------
    #  preview (17:00) - the same pages locally, Mini-DAX instead of the semantic model, no Fabric
    #  Measured: 30 to 45 s (bundle, two pages, screenshots). -Open keeps the server and opens the browser.
    # -------------------------------------------------------------------------------------------------
    'preview' {
        if (-not (Test-Path $Spec)) { Copy-Item (Join-Path $Demo 'spec\app-spec.json') $Spec -Force; say 'No spec yet, taking the rehearsed one.' 'Yellow' }
        $a = @((Join-Path $Demo 'tools\preview.mjs'), '--spec', $Spec, '--dwg', $Dwg, '--model', $Model, '--out', (Join-Path $Work 'preview'))
        if ($Open) { $a += '--open' }
        run node @a
        done-step
    }

    # -------------------------------------------------------------------------------------------------
    #  build - optional safety net before the deploy (rayfin up builds on its own)
    #  Measured in a fresh project: first build 1:38 min, second 1:16 min.
    # -------------------------------------------------------------------------------------------------
    'build' {
        Set-Location $App
        run npm run build:fabric
        done-step
    }

    # -------------------------------------------------------------------------------------------------
    #  deploy (20:00) - ONLY WITH -Live, and only by a person with a Fabric sign-in
    #  Measured 17.11.2026 (same model, three pages): rayfin up 1:01, connector apply 0:21, rayfin up 0:46.
    #  "0 applied, 1 skipped" after connector apply is normal for a semantic model connector.
    # -------------------------------------------------------------------------------------------------
    'deploy' {
        Set-Location $App
        if (-not $Live) {
            say 'Without -Live nothing is deployed. These are the commands:' 'Yellow'
            Write-Host "  npx rayfin up --workspace-id <workspace> --item-name `"$Item`" --yes --json"
            Write-Host "  npx rayfin up connector apply --name $Connector"
            Write-Host "  npx rayfin up --workspace-id <workspace> --item-name `"$Item`" --yes --json"
            break
        }
        if (-not $WsId) { say 'Set $env:DATABASH_WS_ID first.' 'Red'; break }
        run npx rayfin up --workspace-id $WsId --item-name $Item --yes --json
        if (-not $Failed) { run npx rayfin up connector apply --name $Connector }
        if (-not $Failed) { run npx rayfin up --workspace-id $WsId --item-name $Item --yes --json }
        say 'The hosted URL is in the JSON above (and in rayfin\rayfin.yml under allowedRedirectUris).'
        done-step
    }

    # -------------------------------------------------------------------------------------------------
    #  scan (26:00) - the reviewer over the fresh code
    #  Measured 1.12.2026: 36 to 42 s, no calculation in the app, no lineage break, six notes.
    # -------------------------------------------------------------------------------------------------
    'scan' {
        Set-Location $App
        if (Get-Command fabscan -ErrorAction SilentlyContinue) { run fabscan . ; say 'Report: fabscan-bericht\bericht.html' }
        else { say 'fabscan is not installed (pip install, see DEMO.md). Fallback: slide F5.' 'Yellow' }
        done-step
    }
}
