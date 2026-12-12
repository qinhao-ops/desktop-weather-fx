# 远程一键安装入口：irm <URL> | iex
param(
    [string]$Repo = "你的用户名/desktop-weather-fx",
    [string]$Ref = "main",
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Rest
)

$ErrorActionPreference = "Stop"

$zipUrl = "https://github.com/$Repo/archive/refs/heads/$Ref.zip"
if ($Ref -like "v*") {
    $zipUrl = "https://github.com/$Repo/archive/refs/tags/$Ref.zip"
}

$tmp = Join-Path $env:TEMP ("weatherfx-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

try {
    Write-Host "==> 下载 $Repo@$Ref"
    $zip = Join-Path $tmp "src.zip"
    Invoke-WebRequest -Uri $zipUrl -OutFile $zip -UseBasicParsing

    Write-Host "==> 解压"
    Expand-Archive -Path $zip -DestinationPath $tmp -Force

    $srcDir = Get-ChildItem $tmp -Directory | Select-Object -First 1
    if (-not (Test-Path (Join-Path $srcDir.FullName "run.py"))) {
        throw "解压后的目录结构不对，缺少 run.py"
    }

    Write-Host "==> 调用仓库内安装脚本"
    $installPs1 = Join-Path $srcDir.FullName "scripts\install.ps1"
    & powershell -ExecutionPolicy Bypass -File $installPs1 @Rest
}
finally {
    if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
}