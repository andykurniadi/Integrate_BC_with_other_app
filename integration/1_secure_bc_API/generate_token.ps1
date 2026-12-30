#hardcoded values for tenantId and clientId (not recommended for production use)
#$tenantId = '<tenant-id>'
#$clientId = '<client-id>'

#tennantId and clientId are retrieved from the .vscode/settings.json file
# Script is in <root>\integration\secure_bc_API
$scriptDir = if ($PSScriptRoot) {
    $PSScriptRoot
} else {
    # Pasted into a terminal opened at the project root
    Join-Path (Get-Location).Path 'integration\secure_bc_API'
}

$projectRoot  = Split-Path -Parent (Split-Path -Parent $scriptDir)
$settingsPath = Join-Path $projectRoot '.vscode\settings.json'


if (-not (Test-Path -LiteralPath $settingsPath)) {
    throw "settings.json not found at: $settingsPath"
}


$settings = Get-Content -Raw -LiteralPath $settingsPath | ConvertFrom-Json
$shared = $settings.'rest-client.environmentVariables'.'$shared'

$tenantId = $shared.aadV2TenantId
$clientId = $shared.aadV2ClientId

Write-Host "Tenant ID: $tenantId" -ForegroundColor Cyan
Write-Host "Client ID: $clientId" -ForegroundColor Cyan

Read-Host 'Copy the client secret VALUE (not Secret ID), then press Enter' | Out-Null
$clientSecret = Get-Clipboard -Raw -ErrorAction Stop
if ([string]::IsNullOrWhiteSpace($clientSecret) -or $clientSecret -match '[\r\n]') {
  throw 'The clipboard must contain only the client secret value, without line breaks.'
}

try {
  $response = Invoke-RestMethod `
    -Method Post `
    -Uri "https://login.microsoftonline.com/$tenantId/oauth2/v2.0/token" `
    -ContentType 'application/x-www-form-urlencoded' `
    -Body @{
      client_id     = $clientId
      client_secret = $clientSecret
      scope         = 'https://api.businesscentral.dynamics.com/.default'
      grant_type    = 'client_credentials'
    } -ErrorAction Stop

  if ([string]::IsNullOrWhiteSpace($response.access_token)) {
    throw 'The token response did not contain an access token.'
  }
  $response.access_token | Set-Clipboard -ErrorAction Stop
  "Token copied to clipboard; it expires in $($response.expires_in) seconds."
}
finally {
  $clientSecret = $null
}