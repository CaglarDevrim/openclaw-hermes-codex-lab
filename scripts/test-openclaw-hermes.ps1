[CmdletBinding()]
param(
    [string]$Prompt = "Reply with exactly: pong"
)

$ErrorActionPreference = "Stop"
$env:HERMES_API_KEY = [Environment]::GetEnvironmentVariable("HERMES_API_KEY", "User")
$env:OPENCLAW_LAB_GATEWAY_TOKEN = [Environment]::GetEnvironmentVariable(
    "OPENCLAW_LAB_GATEWAY_TOKEN",
    "User"
)

if (-not $env:HERMES_API_KEY -or -not $env:OPENCLAW_LAB_GATEWAY_TOKEN) {
    throw "Lab secrets are missing."
}

& openclaw --profile lab infer model run `
    --gateway `
    --model "hermes/hermes-agent" `
    --prompt $Prompt `
    --json

exit $LASTEXITCODE
