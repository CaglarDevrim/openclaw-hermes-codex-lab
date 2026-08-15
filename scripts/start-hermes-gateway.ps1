[CmdletBinding()]
param(
    [string]$HermesExe = "$env:LOCALAPPDATA\hermes\hermes-agent\bin\hermes.exe",
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = "Stop"
$healthUrl = "http://127.0.0.1:8642/health"

try {
    $health = Invoke-RestMethod -Uri $healthUrl -TimeoutSec 2
    if ($health.status -eq "ok") {
        Write-Host "Hermes gateway is already healthy at $healthUrl"
        exit 0
    }
} catch {
    # Expected when the gateway is not running yet.
}

if (-not (Test-Path -LiteralPath $HermesExe -PathType Leaf)) {
    throw "Hermes executable was not found at $HermesExe"
}

$logsDir = Join-Path $ProjectRoot "logs"
$dataDir = Join-Path $ProjectRoot "data"
New-Item -ItemType Directory -Path $logsDir -Force | Out-Null
New-Item -ItemType Directory -Path $dataDir -Force | Out-Null

$process = Start-Process `
    -FilePath $HermesExe `
    -ArgumentList "gateway" `
    -WorkingDirectory $ProjectRoot `
    -WindowStyle Hidden `
    -RedirectStandardOutput (Join-Path $logsDir "hermes-gateway.log") `
    -RedirectStandardError (Join-Path $logsDir "hermes-gateway-error.log") `
    -PassThru

[System.IO.File]::WriteAllText((Join-Path $dataDir "hermes-gateway.pid"), "$($process.Id)")

for ($attempt = 1; $attempt -le 30; $attempt++) {
    Start-Sleep -Seconds 1
    if ($process.HasExited) {
        $errorLog = Join-Path $logsDir "hermes-gateway-error.log"
        $detail = if (Test-Path -LiteralPath $errorLog) {
            (Get-Content -LiteralPath $errorLog -Tail 20) -join [Environment]::NewLine
        } else {
            "No error log was produced."
        }
        throw "Hermes gateway exited early.`n$detail"
    }

    try {
        $health = Invoke-RestMethod -Uri $healthUrl -TimeoutSec 2
        if ($health.status -eq "ok") {
            Write-Host "Hermes gateway is healthy at $healthUrl (PID $($process.Id))"
            exit 0
        }
    } catch {
        # Keep waiting until the bounded startup window ends.
    }
}

throw "Hermes gateway did not become healthy within 30 seconds."
