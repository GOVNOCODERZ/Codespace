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

if (-not (Test-Path -LiteralPath $MysqlExe)) {
    Write-Host "[ERROR] MySQL client not found: $MysqlExe" -ForegroundColor Red
    exit 1
}

function Invoke-MysqlFile {
    param(
        [string]$SqlPath,
        [switch]$TableFormat
    )

    if (-not (Test-Path -LiteralPath $SqlPath)) {
        Write-Host "[ERROR] SQL file not found: $SqlPath" -ForegroundColor Red
        return 1
    }

    $argsList = @(
        "--default-character-set=utf8mb4",
        "--host=$HostName",
        "--port=$Port",
        "-u", $User
    )
    if (-not [string]::IsNullOrEmpty($Password)) {
        $argsList += "-p$Password"
    }
    if ($TableFormat) {
        $argsList += "--table"
    }

    $tmpOut = [System.IO.Path]::GetTempFileName()
    $tmpErr = [System.IO.Path]::GetTempFileName()

    try {
        $proc = Start-Process -FilePath $MysqlExe `
            -ArgumentList $argsList `
            -RedirectStandardInput $SqlPath `
            -RedirectStandardOutput $tmpOut `
            -RedirectStandardError $tmpErr `
            -NoNewWindow `
            -Wait `
            -PassThru

        $stdout = [System.IO.File]::ReadAllText($tmpOut, [System.Text.Encoding]::UTF8)
        $stderr = [System.IO.File]::ReadAllText($tmpErr, [System.Text.Encoding]::UTF8)
        $fileName = Split-Path -Leaf $SqlPath

        if ($proc.ExitCode -ne 0) {
            Write-Host "[ERROR] $fileName (exit code $($proc.ExitCode))" -ForegroundColor Red
            if (-not [string]::IsNullOrWhiteSpace($stderr)) {
                Write-Host $stderr.Trim() -ForegroundColor Red
            }
            if (-not [string]::IsNullOrWhiteSpace($stdout)) {
                Write-Host $stdout.Trim()
            }
            return $proc.ExitCode
        }

        Write-Host "[OK] $fileName" -ForegroundColor Green
        if ($TableFormat -and -not [string]::IsNullOrWhiteSpace($stdout)) {
            Write-Host $stdout.Trim()
        }
        return 0
    }
    finally {
        Remove-Item -LiteralPath $tmpOut -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $tmpErr -Force -ErrorAction SilentlyContinue
    }
}

# Check MySQL connection
$pingArgs = @(
    "--default-character-set=utf8mb4",
    "--host=$HostName",
    "--port=$Port",
    "-u", $User,
    "-e", "SELECT 1;"
)
if (-not [string]::IsNullOrEmpty($Password)) {
    $pingArgs += "-p$Password"
}

& $MysqlExe @pingArgs 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Cannot connect to MySQL at ${HostName}:${Port} as '$User'" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] MySQL connection (${HostName}:${Port})" -ForegroundColor Green

$scripts = @(
    @{ Path = (Join-Path $RootDir "db\01_schema.sql"); Table = $false },
    @{ Path = (Join-Path $RootDir "db\02_routines_triggers.sql"); Table = $false },
    @{ Path = (Join-Path $RootDir "db\03_seed.sql"); Table = $false },
    @{ Path = (Join-Path $RootDir "db\04_verify.sql"); Table = $true }
)

foreach ($item in $scripts) {
    $code = Invoke-MysqlFile -SqlPath $item.Path -TableFormat:($item.Table)
    if ($code -ne 0) {
        exit $code
    }
}

Write-Host "[OK] All database scripts and verification checks passed." -ForegroundColor Green
exit 0
