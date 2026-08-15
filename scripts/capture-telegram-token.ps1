[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$secureToken = Read-Host "Paste the BotFather token for the LAB bot" -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureToken)

try {
    $token = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    if ($token -notmatch '^\d+:[A-Za-z0-9_-]{30,}$') {
        throw "The value does not look like a Telegram BotFather token."
    }

    [Environment]::SetEnvironmentVariable(
        "OPENCLAW_LAB_TELEGRAM_BOT_TOKEN",
        $token,
        "User"
    )

    Write-Host "Telegram lab token stored in the Windows user environment."
    Write-Host "You can close this window."
} finally {
    if ($bstr -ne [IntPtr]::Zero) {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
    $token = $null
}
