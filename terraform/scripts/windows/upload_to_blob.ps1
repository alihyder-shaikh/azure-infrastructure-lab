param(
    [Parameter(Mandatory)] [string]$StorageAccount,
    [string]$Container = "application-data",
    [Parameter(Mandatory)] [string]$Path,
    [string]$BlobName
)
$ErrorActionPreference = "Stop"

if (-not (Test-Path $Path)) { Write-Error "Cannot read $Path"; exit 1 }
if (-not $BlobName) {
    $BlobName = "$env:COMPUTERNAME/$((Get-Date).ToUniversalTime().ToString('yyyy/MM/dd'))/$(Split-Path $Path -Leaf)"
}

$tokenUri = "http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fstorage.azure.com%2F"
$token = (Invoke-RestMethod -Uri $tokenUri -Headers @{ Metadata = "true" } -Method Get).access_token

$encoded = (($BlobName -split '/') | ForEach-Object { [uri]::EscapeDataString($_) }) -join '/'
$uri = "https://$StorageAccount.blob.core.windows.net/$Container/$encoded"
$headers = @{
    Authorization    = "Bearer $token"
    "x-ms-version"   = "2022-11-02"
    "x-ms-blob-type" = "BlockBlob"
}

try {
    Invoke-RestMethod -Uri $uri -Method Put -Headers $headers -InFile $Path -ContentType "application/octet-stream" | Out-Null
    Write-Output "$(Get-Date -Format o) OK uploaded $Path -> $uri"
} catch {
    Write-Error "$(Get-Date -Format o) FAILED: $($_.Exception.Message)"
    exit 1
}