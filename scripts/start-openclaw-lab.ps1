[CmdletBinding()]
param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [int]$GatewayPort = 19789
)

$ErrorActionPreference = "Stop"

$env:HERMES_API_KEY = [Environment]::GetEnvironmentVariable("HERMES_API_KEY", "User")
$env:OPENCLAW_LAB_GATEWAY_TOKEN = [Environment]::GetEnvironmentVariable(
    "OPENCLAW_LAB_GATEWAY_TOKEN",
    "User"
)
$telegramLabToken = [Environment]::GetEnvironmentVariable(
    "OPENCLAW_LAB_TELEGRAM_BOT_TOKEN",
    "User"
)
if ($telegramLabToken) {
    $env:TELEGRAM_BOT_TOKEN = $telegramLabToken
}

if (-not $env:HERMES_API_KEY -or -not $env:OPENCLAW_LAB_GATEWAY_TOKEN) {
    throw "Lab secrets are missing. Run the Hermes and OpenClaw configuration scripts first."
}

$openClawCmd = Join-Path $env:APPDATA "npm\openclaw.cmd"
if (-not (Test-Path -LiteralPath $openClawCmd -PathType Leaf)) {
    throw "OpenClaw command was not found at $openClawCmd"
}

$logsDir = Join-Path $ProjectRoot "logs"
$dataDir = Join-Path $ProjectRoot "data"
New-Item -ItemType Directory -Path $logsDir -Force | Out-Null
New-Item -ItemType Directory -Path $dataDir -Force | Out-Null

$process = Start-Process `
    -FilePath $openClawCmd `
    -ArgumentList @("--profile", "lab", "gateway", "run", "--port", "$GatewayPort") `
    -WorkingDirectory $ProjectRoot `
    -WindowStyle Hidden `
    -RedirectStandardOutput (Join-Path $logsDir "openclaw-lab.log") `
    -RedirectStandardError (Join-Path $logsDir "openclaw-lab-error.log") `
    -PassThru

[System.IO.File]::WriteAllText((Join-Path $dataDir "openclaw-lab.pid"), "$($process.Id)")

for ($attempt = 1; $attempt -le 45; $attempt++) {
    Start-Sleep -Seconds 1
    if ($process.HasExited) {
        $errorLog = Join-Path $logsDir "openclaw-lab-error.log"
        $detail = if (Test-Path -LiteralPath $errorLog) {
            (Get-Content -LiteralPath $errorLog -Tail 30) -join [Environment]::NewLine
        } else {
            "No error log was produced."
        }
        throw "OpenClaw lab gateway exited early.`n$detail"
    }

    & openclaw --profile lab gateway health --json *> $null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "OpenClaw lab gateway is healthy on loopback port $GatewayPort (PID $($process.Id))"
        exit 0
    }
}

throw "OpenClaw lab gateway did not become healthy within 45 seconds."
