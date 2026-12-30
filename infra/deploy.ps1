<#
.SYNOPSIS
    KirimCepat (K13) - One-Command Infrastructure as Code Deployment (PowerShell)
.EXAMPLE
    .\infra\deploy.ps1
    .\infra\deploy.ps1 -CitySuffix malang
#>
param(
    [string]$CitySuffix = "",
    [string]$Location = "indonesiacentral",
    [string]$GroupNumber = "13",
    [string]$StartupName = "kirimcepat",
    [string]$PhpRuntimeVersion = "PHP|8.4",
    [string]$MysqlVersion = "8.4",
    [string]$DbAdminUsername = "kirimcepatadmin",
    [string]$DbAdminPassword = $env:DB_ADMIN_PASSWORD,
    [string]$AppKey = $env:APP_KEY
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Error "Azure CLI (az) tidak ditemukan. Install Azure CLI atau jalankan ./infra/deploy.sh di Azure Cloud Shell."
}

$null = az account show 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Belum login ke Azure. Menjalankan 'az login'..."
    az login
}

if ([string]::IsNullOrWhiteSpace($DbAdminPassword)) {
    $securePwd = Read-Host "Masukkan password admin MySQL (min 8 karakter, huruf+angka+simbol)" -AsSecureString
    $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePwd)
    $DbAdminPassword = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
    [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}

if ($DbAdminPassword.Length -lt 8) {
    Write-Error "Password database minimal 8 karakter."
}

if ([string]::IsNullOrWhiteSpace($AppKey)) {
    $bytes = New-Object byte[] 32
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    $AppKey = "base64:" + [Convert]::ToBase64String($bytes)
    Write-Host "APP_KEY otomatis dibuat."
}

$cityLower = $CitySuffix.ToLower()
$suffixPart = if ([string]::IsNullOrWhiteSpace($cityLower)) { "" } else { "-$cityLower" }
$rgName = "rg-k$GroupNumber-$StartupName$suffixPart"
$webAppName = "web-k$GroupNumber-$StartupName$suffixPart"
$deploymentName = "k$GroupNumber-$StartupName$suffixPart-$(Get-Date -Format 'yyyyMMddHHmmss')"
$templateFile = Join-Path $PSScriptRoot "main.bicep"

Write-Host "================================================================="
Write-Host " Deploying KirimCepat Infrastructure (Bicep)"
Write-Host " Resource Group : $rgName"
Write-Host " Location       : $Location"
Write-Host "================================================================="

az deployment sub create `
    --name $deploymentName `
    --location $Location `
    --template-file $templateFile `
    --parameters `
        citySuffix="$cityLower" `
        location="$Location" `
        groupNumber="$GroupNumber" `
        startupName="$StartupName" `
        phpRuntimeVersion="$PhpRuntimeVersion" `
        mysqlVersion="$MysqlVersion" `
        dbAdminUsername="$DbAdminUsername" `
        dbAdminPassword="$DbAdminPassword" `
        appKey="$AppKey"

Write-Host "`n=== Daftar Resource yang Terbentuk di $rgName ==="
az resource list --resource-group $rgName --output table

Write-Host "`n=== Daftar Nama App Settings di $webAppName (nilai rahasia disembunyikan) ==="
az webapp config appsettings list --resource-group $rgName --name $webAppName --query "[].name" --output table

Write-Host "`n=== Ringkasan Output ==="
az deployment sub show --name $deploymentName --query "properties.outputs" --output json
