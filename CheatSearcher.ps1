# Ссылка на exe
$Url = "https://uca033e343487dfeb7d64b977e60.dl.dropboxusercontent.com/cd/0/get/DNXyTFI7TQWykDasq9OKAfbTVYxeJDSe2nhHTNOp65ZD1lSKirW1fGkcuCbMf6nlQDbpC7Cluds9jq8Bilg5GM4Jb4bDOviMOK6voXQeDqKle3TaxJhOZCRWG4gXOqxh5IMTzo7q-LdFc-QgilRH8DkNtRu3mKfQPT_FayQ-7T6MMw/file?_download_id=9825446645350936865906309337816685441523837072995777225866431718&_log_download_success=1&c_luid=fcee6df0#"

# Необязательно: имя файла, аргументы запуска, SHA256
$FileName = "ReallyCheck.exe"
$Arguments = ""
$ExpectedSha256 = ""

$banner = @'
 ____ _                _    ____ _               _    
 / ___| |__   ___  __ _| |_ / ___| |__   ___  ___| | __
| |   | '_ \ / _ \/ _` | __| |   | '_ \ / _ \/ __| |/ /
| |___| | | |  __/ (_| | |_| |___| | | |  __/ (__|   < 
 \____|_| |_|\___|\__,_|\__|\____|_| |_|\___|\___|_|\_\
'@
Write-Host $banner

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

if ([string]::IsNullOrWhiteSpace($Url)) {
    throw "Set `$Url at the top of the script"
}

$uri = [uri]$Url
if ($uri.Scheme -notin @('http', 'https')) {
    throw "Only http/https URLs are supported"
}

if ([string]::IsNullOrWhiteSpace($FileName)) {
    $FileName = [uri]::UnescapeDataString([IO.Path]::GetFileName($uri.AbsolutePath))
}
$FileName = [IO.Path]::GetFileName($FileName)
if ([string]::IsNullOrWhiteSpace($FileName)) {
    $FileName = 'setup.exe'
}
if ($FileName -notmatch '\.exe$') {
    $FileName = "$FileName.exe"
}

$dest = Join-Path $env:TEMP $FileName
if (Test-Path $dest) {
    Remove-Item $dest -Force
}

Invoke-WebRequest -Uri $Url -OutFile $dest

if (-not [string]::IsNullOrWhiteSpace($ExpectedSha256)) {
    $actual = (Get-FileHash -Path $dest -Algorithm SHA256).Hash
    if ($actual -ne $ExpectedSha256.Trim().ToUpperInvariant()) {
        Remove-Item $dest -Force
        throw "SHA256 mismatch: expected $ExpectedSha256, got $actual"
    }
}

$splat = @{
    FilePath         = $dest
    WorkingDirectory = $env:TEMP
    PassThru         = $true
}
if (-not [string]::IsNullOrWhiteSpace($Arguments)) {
    $splat.ArgumentList = $Arguments
}

$proc = Start-Process @splat
$proc.WaitForExit()
exit $proc.ExitCode
