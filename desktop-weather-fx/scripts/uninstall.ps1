param(
    [string]$Prefix = "$env:LOCALAPPDATA\DesktopWeather",
    [switch]$Purge,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

$AppDir = $Prefix
$ShortcutPath = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Desktop Weather FX.lnk"
$RunKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
$RunName = "DesktopWeatherFX"
$ConfigDir = Join-Path $env:USERPROFILE ".config\desktop-weather"

function Remove-Target {
    param([string]$Path)
    if (Test-Path $Path) {
        if ($DryRun) {
            Write-Host "[dry-run] 删除 $Path"
        } else {
            Remove-Item $Path -Recurse -Force
            Write-Host "已删除 $Path"
        }
    }
}

if ([string]::IsNullOrWhiteSpace($AppDir) -or $AppDir -eq "\") {
    Write-Error "拒绝删除：安装路径异常"
}
if ($AppDir -notmatch "DesktopWeather") {
    Write-Error "拒绝删除：路径不包含 DesktopWeather，可能是 -Prefix 写错了"
}

Remove-Target $ShortcutPath
Remove-Target $AppDir

if (Test-Path $RunKey) {
    if ($DryRun) {
        Write-Host "[dry-run] 删除注册表启动项 $RunName"
    } else {
        Remove-ItemProperty -Path $RunKey -Name $RunName -ErrorAction SilentlyContinue
        Write-Host "已删除注册表启动项 $RunName"
    }
}

if ($Purge) {
    Remove-Target $ConfigDir
    Write-Host "已删除配置目录：$ConfigDir"
} else {
    Write-Host "已保留配置目录：$ConfigDir（如需删除请加 -Purge）"
}

Write-Host "卸载完成。"