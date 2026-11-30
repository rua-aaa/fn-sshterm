# 打包飞牛 fnOS 应用（fpk）— v1.2.0 起改用 tar 直构
# 前置：web 已构建（web/dist）；server 依赖已安装到 fpk 工程的 app/server
#
# 为什么不用 fnpack：
# 1) fnpack 1.3.3 在部分 Windows 环境落盘 fsync 被 Defender 拦截（Access is denied）；
# 2) fnpack 1.3.3 默认要求开发者证书签名，手动安装场景仅需 --nosign 调试包；
# 3) fpk 本质是双层 tar.gz（外层：app.tgz + cmd/ + config/ + ICON + manifest + wizard/；
#    内层 app.tgz：docker/ server/ ui/ config/），用系统 tar 可完全复刻 v1.1.0 结构。
# 注意：v1.1.0 实测把 node_modules 打进包（install_callback 优先用包内依赖，
# npm install 仅兜底），因此本脚本会先在 app/server 安装依赖再打包。

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$proj = Join-Path $root "fpk-project\sshterm"
$appDir = Join-Path $proj "app"
$appServer = Join-Path $appDir "server"
$webDist = Join-Path $root "web\dist"
$release = Join-Path $root "release"

if (-not (Test-Path (Join-Path $webDist "index.html"))) {
  Write-Host "Building web..."
  Set-Location (Join-Path $root "web")
  & $env:MIMO_NODE ".\node_modules\vite\bin\vite.js" build
}

# 1) 同步 server 源码与前端产物
Copy-Item -Force (Join-Path $root "server\index.js") (Join-Path $appServer "index.js")
New-Item -ItemType Directory -Force -Path (Join-Path $appServer "web\dist") | Out-Null
Copy-Item -Recurse -Force (Join-Path $webDist "*") (Join-Path $appServer "web\dist\")

# 2) 安装运行时依赖（打进包内；--ignore-scripts 纯 JS 安装）
if (-not (Test-Path (Join-Path $appServer "node_modules\express"))) {
  Write-Host "Installing server deps into app/server..."
  Push-Location $appServer
  & npm install --omit=dev --ignore-scripts --no-audit --no-fund
  Pop-Location
}

# 3) 读取版本号
$ver = "0.0.0"
Get-Content (Join-Path $proj "manifest") | ForEach-Object {
  if ($_ -match '^\s*version\s*=\s*(.+)$') { $ver = $Matches[1].Trim() }
}

# 4) app/config 为打包期暂存副本（与顶层 config 同内容，v1.1.0 结构如此）
$stagingConfig = Join-Path $appDir "config"
if (Test-Path $stagingConfig) { Remove-Item -Recurse -Force $stagingConfig }
Copy-Item -Recurse (Join-Path $proj "config") $stagingConfig

# 5) 内层 app.tgz：docker/ server/ ui/ config/
Set-Location $proj
Remove-Item -Force (Join-Path $proj "app.tgz") -ErrorAction SilentlyContinue
tar -czf app.tgz -C app docker server ui config
if ($LASTEXITCODE -ne 0) { throw "tar app.tgz failed" }

# 6) 外层 fpk：app.tgz + cmd/ config/ ICON manifest wizard/
function Build-Fpk($platform) {
  $m = Join-Path $proj "manifest"
  $content = [System.IO.File]::ReadAllText($m, [System.Text.Encoding]::UTF8) -replace 'platform=\S+', "platform=$platform"
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($m, $content, $utf8NoBom)
  $out = "sshterm-$ver-$platform.fpk"
  Remove-Item -Force (Join-Path $proj $out) -ErrorAction SilentlyContinue
  tar -czf $out app.tgz cmd config ICON.PNG ICON_256.PNG manifest wizard
  if ($LASTEXITCODE -ne 0) { throw "tar fpk failed ($platform)" }
  return $out
}

New-Item -ItemType Directory -Force -Path $release | Out-Null
foreach ($platform in @("all", "x86", "arm")) {
  $out = Build-Fpk $platform
  Copy-Item -Force (Join-Path $proj $out) (Join-Path $release $out)
  Write-Host "OK $(Join-Path $release $out)"
}

# 7) 还原 manifest 为 all，清理暂存
$m = Join-Path $proj "manifest"
$content = [System.IO.File]::ReadAllText($m, [System.Text.Encoding]::UTF8) -replace 'platform=\S+', 'platform=all'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($m, $content, $utf8NoBom)
Remove-Item -Recurse -Force $stagingConfig
Get-ChildItem (Join-Path $release "sshterm-$ver-*.fpk") | Format-Table FullName, Length
