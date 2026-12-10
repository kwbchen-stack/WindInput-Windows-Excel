# 清风输入法 · 王码经典界面（v13）—— 安装 / 卸载脚本
#
# 用法（一般直接双击同目录的 .bat 即可）：
#   wangma-setup.ps1              安装：放主题 + 在状态条加「王」「清」两个按钮
#   wangma-setup.ps1 -Uninstall   卸载：切回出厂界面 + 去掉两个按钮 + 删除主题
#
# 只写用户配置目录（主题文件夹、用户 config.toml），不碰安装目录，不需要管理员权限。
# 设置的写入全部通过清风自带的 `wind_input.exe config import`：服务在运行就立刻生效，
# 导入文件里任一项不合法则整体不改。

param(
    [switch]$Uninstall,
    [string]$InstallDir
)

$ErrorActionPreference = 'Stop'

function Say ($m)  { Write-Host $m -ForegroundColor Green }
function Warn ($m) { Write-Host $m -ForegroundColor Yellow }
function Fail ($m) { Write-Host $m -ForegroundColor Red; Read-Host "`n按回车键退出"; exit 1 }

function Test-InstallDir ([string]$d) {
    return ($d -and (Test-Path (Join-Path $d 'wind_input.exe')))
}

$here = Split-Path -Parent $PSCommandPath
$srcTheme = Join-Path $here 'wangma'

# ---------- 1. 定位安装目录（只用来找 wind_input.exe 执行导入，不往里写） ----------
$candidates = @()
if ($InstallDir) { $candidates += $InstallDir }
$candidates += @(Get-Process -Name wind_input -ErrorAction SilentlyContinue |
                 Where-Object { $_.Path } | ForEach-Object { Split-Path -Parent $_.Path })
$keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
$candidates += @(Get-ItemProperty $keys -ErrorAction SilentlyContinue |
                 Where-Object { $_.DisplayName -like '*清风*' -or $_.DisplayName -like '*WindInput*' -or $_.PSChildName -like '*WindInput*' } |
                 ForEach-Object { $_.InstallLocation })
$candidates += (Join-Path $env:ProgramFiles 'WindInput')
$candidates += (Join-Path $env:USERPROFILE 'WindInput')
$candidates += (Join-Path $env:LOCALAPPDATA 'Programs\WindInput')
foreach ($drv in 'D', 'E', 'F') { $candidates += "${drv}:\WindInput"; $candidates += "${drv}:\Program Files\WindInput" }

$InstallDir = $candidates | Where-Object { Test-InstallDir $_ } | Select-Object -First 1
if (-not $InstallDir) {
    Add-Type -AssemblyName System.Windows.Forms
    while (-not $InstallDir) {
        Warn "没有自动找到清风输入法的安装位置，请在弹出的窗口里选择它所在的文件夹（里面有 wind_input.exe）。"
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = '请选择清风输入法所在的文件夹（里面有 wind_input.exe）'
        $dlg.ShowNewFolderButton = $false
        if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { Fail "已取消，未做任何修改。" }
        if (Test-InstallDir $dlg.SelectedPath) { $InstallDir = $dlg.SelectedPath }
        else { Warn "这个文件夹里没有 wind_input.exe，请重新选择。`n" }
    }
}
$InstallDir = $InstallDir.TrimEnd('\')
$exe = Join-Path $InstallDir 'wind_input.exe'
Say "安装目录：$InstallDir"

# ---------- 2. 定位用户配置目录（与程序自身的判定规则一致） ----------
$isPortable = (Test-Path (Join-Path $InstallDir 'portable_mode')) -or
              (Test-Path (Join-Path $InstallDir 'wind_portable_mode'))
$userDir = $null
if ($isPortable) {
    $userDir = Join-Path $InstallDir 'userdata'
} else {
    $conf = Join-Path $env:LOCALAPPDATA 'WindInput\datadir.conf'
    if (Test-Path $conf) {
        $p = ((Get-Content $conf -Raw -Encoding UTF8) -replace "^﻿", '').Trim()
        if ($p -and [IO.Path]::IsPathRooted($p)) { $userDir = $p }
    }
    if (-not $userDir) { $userDir = Join-Path $env:APPDATA 'WindInput' }
}
Say "配置目录：$userDir"
$dstTheme = Join-Path (Join-Path $userDir 'themes') 'wangma'

# ---------- 工具函数 ----------
# 快捷键表（keys.key_actions）是「整体一份」的 Map，config import 会把表拆成逐键导入而被拒，
# 只能用 config set 整份写入，值是 JSON。命令里的双引号写成 JSON 的 \u0022，
# 命令行只需转义 JSON 自身的定界引号一层。
$hotkeysJson = '{"ctrl+alt+q":"command:wind.cli(\u0022config\u0022, \u0022import\u0022, \u0022${USER_DATA}/themes/wangma/wangma-off.toml\u0022, toast=\u0022error\u0022)","ctrl+alt+w":"command:wind.cli(\u0022config\u0022, \u0022import\u0022, \u0022${USER_DATA}/themes/wangma/wangma-on.toml\u0022, toast=\u0022error\u0022)"}'

function Set-ConfigJson ([string]$key, [string]$json, [string]$what) {
    $arg = '"' + ($json -replace '"', '\"') + '"'
    $p = Start-Process -FilePath $exe -ArgumentList @('config', 'set', $key, $arg) -Wait -PassThru -NoNewWindow
    if ($p.ExitCode -ne 0) {
        Warn "$what 失败（退出码 $($p.ExitCode)）。不影响其它功能；可在设置页「按键」里手动添加。"
        return
    }
    Say "$what：完成"
}

function Import-Config ([string]$file, [string]$what) {
    $p = Start-Process -FilePath $exe -ArgumentList @('config', 'import', "`"$file`"") `
                       -Wait -PassThru -NoNewWindow
    if ($p.ExitCode -ne 0) { Fail "$what 失败（退出码 $($p.ExitCode)）。上面如有报错信息，请截图发给我。" }
    Say "$what：完成"
}


if ($Uninstall) {
    # ---------- 卸载 ----------
    $off = Join-Path $dstTheme 'wangma-off.toml'
    if (-not (Test-Path $off)) { $off = Join-Path $srcTheme 'wangma-off.toml' }
    Import-Config $off '切回清风出厂界面'
    Import-Config (Join-Path $srcTheme 'toolbar-remove.toml') '去掉「王」「清」按钮'
    Set-ConfigJson 'keys.key_actions' '{}' '去掉 Ctrl+Alt+Q / Ctrl+Alt+W 快捷键'
    if (Test-Path $dstTheme) { Remove-Item $dstTheme -Recurse -Force; Say "已删除主题：$dstTheme" }
    Say "`n全部完成！界面已恢复为清风出厂样式。"
    Read-Host "按回车键退出"
    exit 0
}

# ---------- 安装 ----------
if (-not (Test-Path (Join-Path $srcTheme 'theme.toml'))) { Fail "本目录下没有 wangma\theme.toml（应与本脚本放在一起）。" }
New-Item -ItemType Directory -Force -Path $dstTheme | Out-Null
Copy-Item (Join-Path $srcTheme '*') $dstTheme -Recurse -Force
Say "已放置主题：$dstTheme"

# 按钮动作里用的是清风自带变量 ${USER_DATA}（= 上面的配置目录），不写死路径
Import-Config (Join-Path $dstTheme 'toolbar-add.toml') '在状态条加「王」「清」按钮'
Set-ConfigJson 'keys.key_actions' $hotkeysJson '设置快捷键 Ctrl+Alt+Q（切回清风）/ Ctrl+Alt+W（切到王码）'

Say "`n全部完成！"
Say "清风样式下：点状态条上的「王」= 王码经典界面。"
Say "王码样式下：按 Ctrl+Alt+Q = 切回清风；任何时候按 Ctrl+Alt+W = 切到王码。"
Read-Host "按回车键退出"
