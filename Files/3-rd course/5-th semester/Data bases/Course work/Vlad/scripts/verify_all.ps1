param(
    [string]$MysqlExe = "E:\MySQL_5_7\mysql-5.7\bin\mysql.exe",
    [string]$User = "root",
    [string]$Password = "",
    [string]$HostName = "localhost",
    [int]$Port = 3306
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$RootDir = Split-Path -Parent $PSScriptRoot
$VerifyDbScript = Join-Path $PSScriptRoot "verify_db.ps1"
$SlnPath = Join-Path $RootDir "src\SupplyDepartment.sln"

Write-Host "=== [1/3] Database Verification ===" -ForegroundColor Cyan
& $VerifyDbScript -MysqlExe $MysqlExe -User $User -Password $Password -HostName $HostName -Port $Port
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Database verification failed (exit code $LASTEXITCODE)." -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host "`n=== [2/3] .NET Solution Build ===" -ForegroundColor Cyan
dotnet build $SlnPath --nologo
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] dotnet build failed (exit code $LASTEXITCODE)." -ForegroundColor Red
    exit $LASTEXITCODE
}
Write-Host "[OK] dotnet build succeeded." -ForegroundColor Green

Write-Host "`n=== [3/3] xUnit Integration & Unit Tests ===" -ForegroundColor Cyan
dotnet test $SlnPath --no-build --nologo --verbosity normal
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] dotnet test failed (exit code $LASTEXITCODE)." -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host "`n[OK] Database, build, and all tests passed." -ForegroundColor Green
exit 0
