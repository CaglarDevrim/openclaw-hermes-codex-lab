[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Message,
    [ValidateSet("ask", "ask-json")]
    [string]$Mode = "ask",
    [string]$Conversation = "openclaw-hermes-codex-lab",
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = "Stop"
$env:HERMES_API_KEY = [Environment]::GetEnvironmentVariable("HERMES_API_KEY", "User")

if (-not $env:HERMES_API_KEY) {
    throw "HERMES_API_KEY is not configured in the Windows user environment."
}
$env:HERMES_CONVERSATION = $Conversation

& node (Join-Path $ProjectRoot "src\hermes-client.mjs") $Mode $Message
exit $LASTEXITCODE
