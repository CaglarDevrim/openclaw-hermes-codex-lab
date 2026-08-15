[CmdletBinding()]
param(
    [string]$HermesHome = $(if ($env:HERMES_HOME) { $env:HERMES_HOME } else { "$env:LOCALAPPDATA\hermes" })
)

$ErrorActionPreference = "Stop"
$envPath = Join-Path $HermesHome ".env"

if (-not (Test-Path -LiteralPath $envPath -PathType Leaf)) {
    throw "Hermes environment file was not found at $envPath"
}

$bytes = [byte[]]::new(32)
[System.Security.Cryptography.RandomNumberGenerator]::Fill($bytes)
$apiKey = [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_')

$retainedLines = Get-Content -LiteralPath $envPath | Where-Object {
    $_ -notmatch '^API_SERVER_ENABLED=' -and $_ -notmatch '^API_SERVER_KEY='
}

$newLines = @($retainedLines) + @(
    "API_SERVER_ENABLED=true",
    "API_SERVER_KEY=$apiKey"
)

$tempPath = "$envPath.tmp"
[System.IO.File]::WriteAllLines($tempPath, $newLines, [System.Text.UTF8Encoding]::new($false))
Move-Item -LiteralPath $tempPath -Destination $envPath -Force

# The lab clients read this alias. Hermes reads API_SERVER_KEY from its own .env.
[Environment]::SetEnvironmentVariable("HERMES_API_KEY", $apiKey, "User")

Write-Host "Hermes local API enabled. The secret was stored outside the Git repository."
