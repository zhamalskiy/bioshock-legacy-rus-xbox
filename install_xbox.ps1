#Requires -Version 5.1
<#
.SYNOPSIS
    Установка / откат русской локализации BioShock: Legacy Edition (Microsoft Store / Xbox App).

.DESCRIPTION
    Штатный установщик русификатора (bs1_rus_installer.exe) рассчитан на Steam-раскладку
    ContentBaked\pc. В версии из Microsoft Store / Xbox App контент лежит в ContentBaked\x64,
    поэтому скрипт создаёт junction ContentBaked\pc -> ContentBaked\x64 и запускает установщик
    с правильным путём.

.PARAMETER GameDir
    Папка контента игры (та, что содержит ContentBaked; обычно ...\XboxGames\BioShock- Legacy Edition\Content).
    Можно указать и корень игры. Если не указана — скрипт ищет игру сам.

.PARAMETER Voice
    Дополнительно установить русскую озвучку и русские дорожки видеороликов.

.PARAMETER Uninstall
    Откатить установку: восстановить оригинальные файлы из Content\Install_Rus_Legacy\Backup.

.PARAMETER NoBackup
    Не создавать резервную копию оригинальных файлов (откат будет невозможен).

.EXAMPLE
    .\install_xbox.ps1
    .\install_xbox.ps1 -Voice
    .\install_xbox.ps1 -Uninstall
    .\install_xbox.ps1 -GameDir "D:\XboxGames\BioShock- Legacy Edition\Content"
#>
[CmdletBinding()]
param(
    [string]$GameDir,
    [switch]$Voice,
    [switch]$Uninstall,
    [switch]$NoBackup
)

$ErrorActionPreference = 'Stop'

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$installer = Join-Path $scriptDir 'bs1_rus_installer.exe'
if (-not (Test-Path -LiteralPath $installer)) {
    Write-Host "Не найден bs1_rus_installer.exe рядом со скриптом: $scriptDir" -ForegroundColor Red
    Write-Host 'Скачайте оригинальный архив локализации (BioShock_Remastered_Legacy_Rus_v1.2.zip) из релиза автора:'
    Write-Host '  https://github.com/otirick/BioShock_Remastered_Legacy_Rus/releases/latest'
    Write-Host 'Распакуйте его и положите install_xbox.cmd и install_xbox.ps1 рядом с bs1_rus_installer.exe.'
    exit 1
}

function Test-ContentBaked([string]$dir) {
    if ([string]::IsNullOrWhiteSpace($dir)) { return $false }
    return (Test-Path -LiteralPath (Join-Path $dir 'ContentBaked'))
}

function Resolve-GameContentDir([string]$path) {
    if ([string]::IsNullOrWhiteSpace($path)) { return $null }
    $p = $path.Trim().Trim('"').TrimEnd('\')
    if (Test-Path -LiteralPath (Join-Path $p 'ContentBaked\x64\Localizedint.lbf')) { return $p }
    if (Test-Path -LiteralPath (Join-Path $p 'ContentBaked\pc\Localizedint.lbf')) { return $p }
    $sub = Join-Path $p 'Content'
    if (Test-ContentBaked $sub) { return $sub }
    return $null
}

function Find-GameContentDir {
    $candidates = New-Object System.Collections.Generic.List[string]

    # 1. Стандартные папки XboxGames на всех дисках
    Get-PSDrive -PSProvider FileSystem -ErrorAction SilentlyContinue | ForEach-Object {
        $root = $_.Root
        if ($root -match '^[A-Za-z]:\\$') {
            $candidates.Add((Join-Path $root 'XboxGames\BioShock- Legacy Edition\Content'))
            $candidates.Add((Join-Path $root 'XboxGames\BioShock- Legacy Edition'))
        }
    }

    # 2. Установленный пакет Microsoft Store / Xbox App (запасной вариант)
    try {
        Get-AppxPackage -ErrorAction SilentlyContinue | ForEach-Object {
            if ($_.InstallLocation) {
                $candidates.Add($_.InstallLocation)
                $candidates.Add((Join-Path $_.InstallLocation 'Content'))
            }
        }
    } catch { }

    foreach ($c in $candidates) {
        $res = Resolve-GameContentDir $c
        if ($res) { return $res }
    }
    return $null
}

if ($GameDir) {
    $contentDir = Resolve-GameContentDir $GameDir
    if (-not $contentDir) {
        Write-Host "В папке не найден контент BioShock: Legacy Edition (ContentBaked): $GameDir" -ForegroundColor Red
        exit 1
    }
} else {
    $contentDir = Find-GameContentDir
    if (-not $contentDir) {
        Write-Host 'Не удалось найти BioShock: Legacy Edition. Укажите папку вручную:' -ForegroundColor Yellow
        Write-Host '  .\install_xbox.cmd -GameDir "D:\XboxGames\BioShock- Legacy Edition\Content"'
        exit 1
    }
}

Write-Host "Папка контента игры: $contentDir"

$cb  = Join-Path $contentDir 'ContentBaked'
$x64 = Join-Path $cb 'x64'
$pc  = Join-Path $cb 'pc'

if ((Test-Path -LiteralPath $x64) -and -not (Test-Path -LiteralPath $pc)) {
    Write-Host 'Создаю junction ContentBaked\pc -> x64 ...'
    try {
        New-Item -ItemType Junction -Path $pc -Target $x64 -ErrorAction Stop | Out-Null
    } catch {
        $null = & cmd.exe /c mklink /J "$pc" "$x64" 2>&1
        if (-not (Test-Path -LiteralPath $pc)) {
            Write-Host "Не удалось создать junction: $($_.Exception.Message)" -ForegroundColor Red
            exit 1
        }
    }
} elseif (-not (Test-Path -LiteralPath $pc)) {
    Write-Host "Не найдены ни ContentBaked\x64, ни ContentBaked\pc в $cb" -ForegroundColor Red
    exit 1
}

$log = Join-Path $env:TEMP 'bs1_rus_install.log'
$err = Join-Path $env:TEMP 'bs1_rus_install.err'
Remove-Item -LiteralPath $log, $err -Force -ErrorAction SilentlyContinue

if ($Uninstall) {
    Write-Host 'Откат: восстановление оригинальных файлов...'
    $argLine = '--uninstall "' + $contentDir + '"'
} else {
    $argLine = '--install "' + $contentDir + '"'
    if (-not $Voice) { $argLine += ' --no-voice' }
    if ($NoBackup)   { $argLine += ' --no-backup' }
}

$proc = Start-Process -FilePath $installer -ArgumentList $argLine -Wait -PassThru -WindowStyle Hidden `
    -RedirectStandardOutput $log -RedirectStandardError $err

if (Test-Path -LiteralPath $log) {
    Get-Content -LiteralPath $log -Encoding UTF8 | ForEach-Object { Write-Host $_ }
}
if (Test-Path -LiteralPath $err) {
    $e = Get-Content -LiteralPath $err -Encoding UTF8
    if ($e) { $e | ForEach-Object { Write-Host $_ -ForegroundColor Red } }
}

if ($proc.ExitCode -ne 0) {
    Write-Host "Установщик завершился с ошибкой (код $($proc.ExitCode))." -ForegroundColor Red
    exit $proc.ExitCode
}

if ($Uninstall) {
    Write-Host 'Готово: оригинальные файлы восстановлены.' -ForegroundColor Green
} else {
    Write-Host 'Готово! Русская локализация установлена.' -ForegroundColor Green
    Write-Host "Резервная копия оригиналов: $(Join-Path $contentDir 'Install_Rus_Legacy\Backup')"
    Write-Host 'В настройках игры включите субтитры (если выключены); язык оставьте English.'
    Write-Host 'Откат: install_xbox.cmd -Uninstall'
}
exit 0
