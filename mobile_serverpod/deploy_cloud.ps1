param(
  [switch]$SkipFlutterBuild,
  [switch]$WetRun
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$crimevisionRoot = Join-Path $PSScriptRoot "crimevision"
$serverDir = Join-Path $crimevisionRoot "crimevision_server"
$flutterDir = Join-Path $crimevisionRoot "crimevision_flutter"
$webAppDir = Join-Path $serverDir "web\app"

Push-Location $serverDir
try {
  Write-Host "==> Running serverpod generate ..." -ForegroundColor Cyan
  serverpod generate
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
finally {
  Pop-Location
}

if (-not $SkipFlutterBuild) {
  Push-Location $flutterDir
  try {
    Write-Host "==> Building Flutter Web app (base-href /) ..." -ForegroundColor Cyan
    flutter build web --base-href /
    if ($LASTEXITCODE -ne 0) {
      Write-Host "Retrying after flutter clean ..." -ForegroundColor Yellow
      flutter clean
      if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
      flutter build web --base-href /
      if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
  }
  finally {
    Pop-Location
  }

  if (Test-Path $webAppDir) {
    Remove-Item -Recurse -Force $webAppDir
  }
  Copy-Item -Recurse -Force (Join-Path $flutterDir "build\web") $webAppDir
}
elseif (-not (Test-Path (Join-Path $webAppDir "index.html"))) {
  throw "Flutter web build not found at $webAppDir. Run without -SkipFlutterBuild."
}

# Stage crimevision_server outside OneDrive so Dart Directory.listSync does not
# emit OneDrive ReparsePoint parent '..' links during `scloud` project zipping.
$stageRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("crimevision_scloud_" + [guid]::NewGuid().ToString("N"))
$stageServer = Join-Path $stageRoot "crimevision_server"
New-Item -ItemType Directory -Path $stageServer -Force | Out-Null

try {
  Write-Host "==> Staging server + web/app outside OneDrive ..." -ForegroundColor Cyan
  $robocopyArgs = @(
    $serverDir,
    $stageServer,
    "/E",
    "/XD", ".dart_tool", ".serverpod", "build", ".git",
    "/NFL", "/NDL", "/NJH", "/NJS", "/NP"
  )
  & robocopy @robocopyArgs | Out-Null
  if ($LASTEXITCODE -ge 8) {
    throw "robocopy failed with exit code $LASTEXITCODE"
  }

  # Enable web/app inclusion in the staging copy's .scloudignore.
  $stageIgnore = Join-Path $stageServer ".scloudignore"
  $ignoreText = Get-Content -Raw $stageIgnore
  $ignoreText = $ignoreText -replace '(?m)^web/app/\r?\n?', "!web/**`r`n"
  Set-Content -Path $stageIgnore -Value $ignoreText -NoNewline

  # Pre-deploy steps already ran above against the full repo; skip in isolated stage.
  $stageScloudYaml = Join-Path $stageServer "scloud.yaml"
  $scloudText = Get-Content -Raw $stageScloudYaml
  $scloudText = $scloudText -replace '(?s)pre_deploy:.*?post_deploy:', "pre_deploy: []`r`n    post_deploy:"
  Set-Content -Path $stageScloudYaml -Value $scloudText -NoNewline

  Push-Location $stageServer
  try {
    $deployArgs = @("deploy")
    if ($WetRun) {
      $deployArgs += @("--wet-run", "--show-files")
    }
    Write-Host "==> Running scloud $($deployArgs -join ' ') ..." -ForegroundColor Cyan
    & scloud @deployArgs
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  }
  finally {
    Pop-Location
  }
}
finally {
  if (Test-Path $stageRoot) {
    Remove-Item -Recurse -Force $stageRoot -ErrorAction SilentlyContinue
  }
}
