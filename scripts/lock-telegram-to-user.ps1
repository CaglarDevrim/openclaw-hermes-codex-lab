[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^\d+$')]
    [string]$TelegramUserId
)

$ErrorActionPreference = "Stop"
$env:TELEGRAM_BOT_TOKEN = [Environment]::GetEnvironmentVariable(
    "OPENCLAW_LAB_TELEGRAM_BOT_TOKEN",
    "User"
)
$env:HERMES_API_KEY = [Environment]::GetEnvironmentVariable("HERMES_API_KEY", "User")
$env:OPENCLAW_LAB_GATEWAY_TOKEN = [Environment]::GetEnvironmentVariable(
    "OPENCLAW_LAB_GATEWAY_TOKEN",
    "User"
)

if (-not $env:TELEGRAM_BOT_TOKEN) {
    throw "The Telegram lab token is missing."
}

$allowFrom = ConvertTo-Json @($TelegramUserId) -Compress

& openclaw --profile lab config set channels.telegram.allowFrom $allowFrom --strict-json
if ($LASTEXITCODE -ne 0) {
    throw "OpenClaw could not set the Telegram allowlist."
}

& openclaw --profile lab config set channels.telegram.dmPolicy '"allowlist"' --strict-json
if ($LASTEXITCODE -ne 0) {
    throw "OpenClaw could not enable the Telegram allowlist policy."
}

& openclaw --profile lab config validate
if ($LASTEXITCODE -ne 0) {
    throw "OpenClaw Telegram configuration is invalid."
}

Write-Host "Telegram access is limited to the supplied user ID. Restart the lab gateway."
