[CmdletBinding()]
param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [int]$GatewayPort = 19789
)

$ErrorActionPreference = "Stop"

function New-RandomSecret {
    $bytes = [byte[]]::new(32)
    [System.Security.Cryptography.RandomNumberGenerator]::Fill($bytes)
    return [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_')
}

function Invoke-OpenClawConfig {
    param([string[]]$Arguments)

    & openclaw --profile lab config set @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "OpenClaw config command failed: $($Arguments -join ' ')"
    }
}

function Set-JsonValue {
    param([string]$Path, $Value)

    $json = $Value | ConvertTo-Json -Depth 20 -Compress
    Invoke-OpenClawConfig -Arguments @($Path, $json, "--strict-json")
}

$hermesApiKey = [Environment]::GetEnvironmentVariable("HERMES_API_KEY", "User")
if (-not $hermesApiKey) {
    throw "HERMES_API_KEY is missing. Run configure-hermes-api.ps1 first."
}
$env:HERMES_API_KEY = $hermesApiKey

$gatewayToken = [Environment]::GetEnvironmentVariable("OPENCLAW_LAB_GATEWAY_TOKEN", "User")
if (-not $gatewayToken) {
    $gatewayToken = New-RandomSecret
    [Environment]::SetEnvironmentVariable("OPENCLAW_LAB_GATEWAY_TOKEN", $gatewayToken, "User")
}
$env:OPENCLAW_LAB_GATEWAY_TOKEN = $gatewayToken

$provider = @{
    baseUrl = "http://127.0.0.1:8642/v1"
    api = "openai-responses"
    timeoutSeconds = 300
    models = @(
        @{
            id = "hermes-agent"
            name = "Hermes Orchestrator"
            reasoning = $false
            input = @("text")
            cost = @{
                input = 0
                output = 0
                cacheRead = 0
                cacheWrite = 0
            }
            contextWindow = 128000
            maxTokens = 16384
            compat = @{
                supportsTools = $false
            }
        }
    )
}

Set-JsonValue -Path "gateway.mode" -Value "local"
Set-JsonValue -Path "gateway.port" -Value $GatewayPort
Set-JsonValue -Path "gateway.bind" -Value "loopback"
Set-JsonValue -Path "gateway.auth.mode" -Value "token"
Invoke-OpenClawConfig -Arguments @(
    "gateway.auth.token",
    "--ref-provider", "default",
    "--ref-source", "env",
    "--ref-id", "OPENCLAW_LAB_GATEWAY_TOKEN"
)

Set-JsonValue -Path "agents.defaults.workspace" -Value (Join-Path $ProjectRoot "openclaw-workspace")
Set-JsonValue -Path "agents.defaults.model.primary" -Value "hermes/hermes-agent"
Set-JsonValue -Path "agents.defaults.timeoutSeconds" -Value 360
Set-JsonValue -Path "agents.defaults.experimental.localModelLean" -Value $true
Set-JsonValue -Path "models.mode" -Value "replace"
Set-JsonValue -Path "models.providers.hermes" -Value $provider
Invoke-OpenClawConfig -Arguments @(
    "models.providers.hermes.apiKey",
    "--ref-provider", "default",
    "--ref-source", "env",
    "--ref-id", "HERMES_API_KEY"
)
Set-JsonValue -Path "browser.enabled" -Value $false

& openclaw --profile lab config validate
if ($LASTEXITCODE -ne 0) {
    throw "OpenClaw lab configuration is invalid."
}

Write-Host "OpenClaw lab profile configured on loopback port $GatewayPort."
Write-Host "Secrets were stored outside the Git repository."
