<#
.SYNOPSIS
    Собирает релизную версию приложения и формирует итоговый пакет сдачи БПИ24-02_Гордов_ВТ/.
#>

$ErrorActionPreference = 'Stop'

$RootDir = Split-Path -Parent $PSScriptRoot
$OutRoot = Join-Path $RootDir 'БПИ24-02_Гордов_ВТ'

$DirProgram = Join-Path $OutRoot 'Программа'
$DirDb      = Join-Path $DirProgram 'База данных'
$DirSrc     = Join-Path $OutRoot 'Исходные коды'
$DirSrcLibs = Join-Path $DirSrc 'Библиотеки'
$DirSrcComp = Join-Path $DirSrc 'Компоненты'
$DirReport  = Join-Path $OutRoot 'Пояснительная записка'
$DirExtra   = Join-Path $OutRoot 'Дополнительные материалы'
$DirDrivers = Join-Path $DirExtra 'Драйверы'
$DirExtLibs = Join-Path $DirExtra 'Библиотеки'
$DirOther   = Join-Path $DirExtra 'Другое'

Write-Host '[1/5] Подготовка структуры каталогов...'
if (Test-Path $OutRoot) {
    Remove-Item -Path $OutRoot -Recurse -Force
}

foreach ($d in @($DirProgram, $DirDb, $DirSrc, $DirSrcLibs, $DirSrcComp, $DirReport, $DirExtra, $DirDrivers, $DirExtLibs, $DirOther)) {
    New-Item -ItemType Directory -Path $d -Force | Out-Null
}

Write-Host '[2/5] Публикация Release-сборки (.NET 10 WinForms)...'
$AppProj = Join-Path $RootDir 'src\SupplyDepartment.App\SupplyDepartment.App.csproj'
& dotnet publish $AppProj -c Release -o $DirProgram --nologo
if ($LASTEXITCODE -ne 0) {
    throw "Ошибка сборки/публикации Release (код $LASTEXITCODE)."
}

Write-Host '[3/5] Копирование базы данных и пояснительной записки...'
$DbSourceDir = Join-Path $RootDir 'db'
foreach ($sqlFile in @('supply_department_dump.sql', '01_schema.sql', '02_routines_triggers.sql', '03_seed.sql', '04_verify.sql')) {
    $srcPath = Join-Path $DbSourceDir $sqlFile
    if (Test-Path $srcPath) {
        Copy-Item -Path $srcPath -Destination $DirDb -Force
    }
}

$DocxPath = Join-Path $RootDir 'report\Курсовая_Гордов_БПИ24-02.docx'
if (-not (Test-Path $DocxPath)) {
    throw "Не найден файл пояснительной записки: $DocxPath"
}
Copy-Item -Path $DocxPath -Destination $DirReport -Force

$PdfPath = Join-Path $RootDir 'report\Курсовая_Гордов_БПИ24-02.pdf'
if (Test-Path $PdfPath) {
    Copy-Item -Path $PdfPath -Destination $DirReport -Force
}

Write-Host '[4/5] Копирование исходных кодов (без bin/ и obj/)...'
$SrcRoot = Join-Path $RootDir 'src'
$ExcludeDirs = @('bin', 'obj', '.vs', 'TestResults')

Get-ChildItem -Path $SrcRoot -Recurse -File | ForEach-Object {
    $rel = $_.FullName.Substring($SrcRoot.Length).TrimStart('\', '/')
    $parts = $rel -split '[\\/]'
    $skip = $false
    foreach ($part in $parts) {
        if ($ExcludeDirs -contains $part) {
            $skip = $true
            break
        }
    }
    if (-not $skip) {
        $destFile = Join-Path $DirSrc $rel
        $destDir = Split-Path -Parent $destFile
        if (-not (Test-Path $destDir)) {
            New-Item -ItemType Directory -Path $destDir -Force | Out-Null
        }
        Copy-Item -Path $_.FullName -Destination $destFile -Force
    }
}

# Копия SQL-скриптов в Исходные коды\Компоненты\db для полноты исходников
$DestSrcDb = Join-Path $DirSrcComp 'db'
New-Item -ItemType Directory -Path $DestSrcDb -Force | Out-Null
Copy-Item -Path (Join-Path $DbSourceDir '*.sql') -Destination $DestSrcDb -Force

Write-Host '[5/5] Создание README_ЗАПУСК.txt...'
$ReadmeText = @"
ИНСТРУКЦИЯ ПО РАЗВЁРТЫВАНИЮ БАЗЫ ДАННЫХ И ЗАПУСКУ ПРИЛОЖЕНИЯ «ОТДЕЛ СНАБЖЕНИЯ»
Курсовая работа по дисциплине «Базы данных»
Выполнил: студент группы БПИ24-02 Гордов В.Т.

1. СИСТЕМНЫЕ ТРЕБОВАНИЯ
- ОС: Windows 10 / 11 (x64).
- СУБД: MySQL 5.7 (или совместимая MySQL 5.7+ с поддержкой InnoDB и utf8mb4).
- Для запуска готового приложения: .NET 10 Desktop Runtime (x64).
- Для компиляции из исходных кодов: .NET 10 SDK (пакеты NuGet: MySqlConnector 3.0.0, ScottPlot.WinForms 5.1.59).

2. РАЗВЁРТЫВАНИЕ БАЗЫ ДАННЫХ
Вариант А (из итогового дампа):
  1) Запустите сервер MySQL 5.7.
  2) Создайте базу данных и импортируйте дамп из папки «Программа\База данных\»:
     mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS supply_department CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
     mysql -u root -p supply_department < "Программа\База данных\supply_department_dump.sql"

Вариант Б (пошагово из модульных скриптов в «Программа\База данных\»):
  1) mysql -u root -p < "Программа\База данных\01_schema.sql"
  2) mysql -u root -p supply_department < "Программа\База данных\02_routines_triggers.sql"
  3) mysql -u root -p supply_department < "Программа\База данных\03_seed.sql"

3. ЗАПУСК ГОТОВОГО ПРИЛОЖЕНИЯ
1) Откройте папку «Программа\» и запустите файл SupplyDepartment.App.exe.
2) На форме авторизации при необходимости нажмите кнопку «Настройка подключения» и укажите параметры MySQL (хост, порт 3306, база данных supply_department, логин и пароль СУБД).
3) Учётные записи пользователей системы (таблица users):
   - admin        (роль «Администратор» — полный доступ ко всем разделам, пользователям и резервному копированию);
   - manager      (роль «Менеджер по снабжению» — справочники, заявки, заказы поставщикам, отчёты);
   - storekeeper  (роль «Кладовщик» — просмотр ТМЦ, приёмка по заказам, выдача по заявкам, журнал движений).

4. КОМПИЛЯЦИЯ ИЗ ИСХОДНЫХ КОДОВ
1) Перейдите в папку «Исходные коды\».
2) Выполните сборку в конфигурации Release:
   dotnet restore SupplyDepartment.sln
   dotnet build SupplyDepartment.sln -c Release
   dotnet test SupplyDepartment.Tests\SupplyDepartment.Tests.csproj -c Release
"@

$ReadmePath = Join-Path $DirExtra 'README_ЗАПУСК.txt'
[System.IO.File]::WriteAllText($ReadmePath, $ReadmeText, (New-Object System.Text.UTF8Encoding($true)))

Write-Host ''
Write-Host "Готово! Пакет сдачи сформирован в: $OutRoot"
Get-ChildItem -Path $OutRoot -Recurse -Directory | Select-Object FullName
