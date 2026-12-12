param(
    [string]$Prefix = "$env:LOCALAPPDATA\DesktopWeather",
    [switch]$NoAutostart,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SrcDir = Split-Path -Parent $ScriptDir
$AppDir = $Prefix
$StartMenuDir = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
$ShortcutPath = Join-Path $StartMenuDir "Desktop Weather FX.lnk"
$RunKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
$RunName = "DesktopWeatherFX"

function Invoke-Step {
    param([string]$Description, [scriptblock]$Action)
    if ($DryRun) {
        Write-Host "[dry-run] $Description"
    } else {
        & $Action
    }
}

Write-Host "==> 检查 Python"
$python = Get-Command python -ErrorAction SilentlyContinue
if (-not $python) {
    Write-Error "未找到 python，请先安装 Python 3.8+ 并加入 PATH。"
}

Write-Host "==> 安装到 $AppDir"
Invoke-Step "创建安装目录 $AppDir" { New-Item -ItemType Directory -Force -Path $AppDir | Out-Null }
Invoke-Step "复制 run.py" { Copy-Item (Join-Path $SrcDir "run.py") $AppDir -Force }
Invoke-Step "复制 weatherfx 包" {
    $destPkg = Join-Path $AppDir "weatherfx"
    if (Test-Path $destPkg) { Remove-Item $destPkg -Recurse -Force }
    Copy-Item (Join-Path $SrcDir "weatherfx") $AppDir -Recurse -Force
}
Invoke-Step "复制 requirements.txt" {
    Copy-Item (Join-Path $SrcDir "requirements.txt") $AppDir -Force
}

Write-Host "==> 创建虚拟环境并安装 PySide6"
$venv = Join-Path $AppDir ".venv"
Invoke-Step "python -m venv $venv" { python -m venv $venv }
$venvPython = Join-Path $venv "Scripts\python.exe"
$venvPythonw = Join-Path $venv "Scripts\pythonw.exe"
$venvPip = Join-Path $venv "Scripts\pip.exe"

Invoke-Step "升级 pip" { & $venvPython -m pip install --upgrade pip }
Invoke-Step "安装 PySide6" { & $venvPython -m pip install PySide6 }

Write-Host "==> 创建开始菜单快捷方式"
Invoke-Step "创建 $ShortcutPath" {
    New-Item -ItemType Directory -Force -Path $StartMenuDir | Out-Null
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($ShortcutPath)
    $shortcut.TargetPath = $venvPythonw
    $shortcut.Arguments = "`"$(Join-Path $AppDir 'run.py')`" --mode snow"
    $shortcut.WorkingDirectory = $AppDir
    $shortcut.Description = "桌面雨雪特效"
    $shortcut.Save()
}

if (-not $NoAutostart) {
    Write-Host "==> 写入开机自启项（HKCU）"
    Invoke-Step "设置注册表启动项 $RunName" {
        if (-not (Test-Path $RunKey)) { New-Item -Path $RunKey -Force | Out-Null }
        $value = "`"$venvPythonw`" `"$(Join-Path $AppDir 'run.py')`" --mode snow"
        Set-ItemProperty -Path $RunKey -Name $RunName -Value $value
    }
}

Write-Host ""
Write-Host "安装完成。"
Write-Host "启动：$venvPythonw `"$(Join-Path $AppDir 'run.py')`" --mode snow"
Write-Host "卸载：powershell -ExecutionPolicy Bypass -File scripts\uninstall.ps1 -DryRun"