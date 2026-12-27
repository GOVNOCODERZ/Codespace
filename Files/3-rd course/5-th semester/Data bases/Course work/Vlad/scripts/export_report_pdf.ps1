<#
.SYNOPSIS
    Обновляет автосодержание/поля в report/Курсовая_Гордов_БПИ24-02.docx через Word COM
    и экспортирует актуальный report/Курсовая_Гордов_БПИ24-02.pdf.
#>
param(
    [string]$DocxPath = "",
    [string]$PdfPath = ""
)

$ErrorActionPreference = 'Stop'

$RootDir = Split-Path -Parent $PSScriptRoot
if (-not $DocxPath) {
    $DocxPath = Join-Path $RootDir 'report\Курсовая_Гордов_БПИ24-02.docx'
}
if (-not $PdfPath) {
    $PdfPath = Join-Path $RootDir 'report\Курсовая_Гордов_БПИ24-02.pdf'
}

if (-not (Test-Path $DocxPath)) {
    throw "Не найден файл: $DocxPath"
}

$PythonExe = "E:\Python 3.14.10\python.exe"
if (-not (Test-Path $PythonExe)) {
    $PythonExe = "python"
}

Write-Host "[1/3] Удаление w:updateFields из settings.xml (защита от модального диалога Word)..."
& $PythonExe -c @"
import sys, docx
from docx.oxml.ns import qn
p = sys.argv[1]
d = docx.Document(p)
uf = d.settings.element.find(qn('w:updateFields'))
if uf is not None:
    d.settings.element.remove(uf)
    d.save(p)
    print('  w:updateFields removed.')
else:
    print('  w:updateFields not present.')
"@ $DocxPath
if ($LASTEXITCODE -ne 0) {
    throw "Не удалось подготовить settings.xml в $DocxPath"
}

Write-Host "[2/3] Обновление полей/содержания и экспорт в PDF через Word COM..."
$word = $null
$doc = $null
try {
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $word.DisplayAlerts = 0
    $doc = $word.Documents.Open($DocxPath, $false, $false)
    $doc.Repaginate()
    foreach ($toc in $doc.TablesOfContents) {
        $toc.Update()
    }
    foreach ($fld in $doc.Fields) {
        try { $fld.Update() | Out-Null } catch {}
    }
    $doc.Repaginate()
    $pageCount = $doc.ComputeStatistics(2)
    $doc.Save()
    $doc.ExportAsFixedFormat($PdfPath, 17)
    Write-Host "[3/3] Готово! Страниц: $pageCount, PDF: $PdfPath"
} finally {
    if ($doc -ne $null) {
        try { $doc.Close(0) } catch {}
        [System.Runtime.Interopservices.Marshal]::ReleaseComObject($doc) | Out-Null
    }
    if ($word -ne $null) {
        try { $word.Quit() } catch {}
        [System.Runtime.Interopservices.Marshal]::ReleaseComObject($word) | Out-Null
    }
    [GC]::Collect()
    [GC]::WaitForPendingFinalizers()
}
