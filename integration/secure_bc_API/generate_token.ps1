$tenantId = 'df4d4a9d-2911-4a9d-86be-786bcf9e0fc9'
$clientId = '78203de8-2e62-4824-b44d-642685ea6c6e'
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