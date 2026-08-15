[CmdletBinding()]
param()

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

& openclaw --profile lab channels add `
    --channel telegram `
    --name "Hermes Codex Lab" `
    --use-env
if ($LASTEXITCODE -ne 0) {
    throw "OpenClaw could not add the Telegram channel."
}

& openclaw --profile lab config set channels.telegram.dmPolicy '"pairing"' --strict-json
if ($LASTEXITCODE -ne 0) {
    throw "OpenClaw could not set Telegram pairing policy."
}

& openclaw --profile lab config set channels.telegram.groupPolicy '"disabled"' --strict-json
if ($LASTEXITCODE -ne 0) {
    throw "OpenClaw could not disable Telegram group access."
}

& openclaw --profile lab config validate
if ($LASTEXITCODE -ne 0) {
    throw "OpenClaw Telegram configuration is invalid."
}

Write-Host "Telegram configured with DM pairing and group access disabled."
