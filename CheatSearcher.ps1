# Ссылка на exe
$Url = "https://ecph1.pcloud.com/D4ZwI0UcF7ZUFyis4kZZZzzg6JkZ2ZZ1ERZkZyjIZLzZY9Z1RZsk107ZMPjiUslROo7ELJftfFY0KJ1WfdV0/ReallyCheck.exe"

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
