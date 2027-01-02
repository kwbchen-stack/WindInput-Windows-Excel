# 清风输入法 · Excel 码表版核心程序 —— 替换 / 还原脚本（v29；v26 起新增替换 wind_tsf.dll，修复我爱打字网极速战场成绩异常）
#
# 用法（一般直接双击上一层目录的 .bat 即可；v56 起下载包里本脚本在「程序文件」子文件夹）：
#   install.ps1                    替换为本目录的 wind_input.exe（自动备份原版）
#   install.ps1 -Restore           还原为备份的原版 wind_input.exe
#   install.ps1 -InstallDir <目录>  手动指定安装目录
#   install.ps1 -Force             版本号不一致时也强行替换（不建议）
#
# 动两个文件：<安装目录>\wind_input.exe，和 %SystemRoot%\System32\IME\WindInput\wind_tsf.dll（64 位 TSF 组件，
# v26 起：按键被输入法吃掉时，松开也一并吃掉）。32 位组件、设置程序、词库数据都不碰。
# 换 DLL 后：Chrome 等已打开的程序需要重启（其他程序重启或注销重登）才会加载新 DLL。
# 标准安装、便携版、自定义数据目录三种情况都支持。

param(
    [string]$InstallDir,
    [switch]$Restore,
    [switch]$Force,
    # 下面三个由脚本在提权前自动传递，用来定位「原用户」的目录（提权后环境变量可能变成管理员的）
    [string]$UserAppData,
    [string]$UserLocalAppData,
    [string]$UserProfileDir
)

$ErrorActionPreference = 'Stop'
if (-not $UserAppData)      { $UserAppData      = $env:APPDATA }
if (-not $UserLocalAppData) { $UserLocalAppData = $env:LOCALAPPDATA }
if (-not $UserProfileDir)   { $UserProfileDir   = $env:USERPROFILE }

# ---------- 自动提权（安装目录在 Program Files 下需要管理员权限） ----------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
           ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"",
           '-UserAppData', "`"$UserAppData`"",
           '-UserLocalAppData', "`"$UserLocalAppData`"",
           '-UserProfileDir', "`"$UserProfileDir`"")
    if ($InstallDir) { $a += @('-InstallDir', "`"$InstallDir`"") }
    if ($Restore) { $a += '-Restore' }
    if ($Force)   { $a += '-Force' }
    Start-Process powershell.exe -Verb RunAs -ArgumentList $a
    exit
}

Add-Type -AssemblyName System.Windows.Forms

function Say ($m)  { Write-Host $m -ForegroundColor Green }
function Warn ($m) { Write-Host $m -ForegroundColor Yellow }
function Fail ($m) { Write-Host $m -ForegroundColor Red; Read-Host "`n按回车键退出"; exit 1 }

function Get-Ver ([string]$path) {
    $v = [Diagnostics.FileVersionInfo]::GetVersionInfo($path)
    return "$($v.FileMajorPart).$($v.FileMinorPart).$($v.FileBuildPart)"
}

# 下划线占位设置（underline.ps1）：跟着替换 / 还原一起做；失败只提示，不影响主流程。
function Set-Underline ([switch]$Undo) {
    $script = Join-Path (Split-Path -Parent $PSCommandPath) 'underline.ps1'
    if (-not (Test-Path $script)) { Warn "本目录没有 underline.ps1，跳过下划线设置。"; return }
    try {
        & $script -ConfigDir $userDir -Undo:$Undo -Quiet
    } catch {
        Warn "下划线设置没能处理：$_"
    }
}

function Test-InstallDir ([string]$d) {
    return ($d -and (Test-Path (Join-Path $d 'wind_input.exe')))
}

$here = Split-Path -Parent $PSCommandPath

# ---------- 1. 定位安装目录 ----------
$candidates = @()
if ($InstallDir) { $candidates += $InstallDir }
# ② 正在运行的服务进程所在目录（最准）
$candidates += @(Get-Process -Name wind_input -ErrorAction SilentlyContinue |
                 Where-Object { $_.Path } | ForEach-Object { Split-Path -Parent $_.Path })
# ③ 卸载信息里登记的安装位置
$keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
$candidates += @(Get-ItemProperty $keys -ErrorAction SilentlyContinue |
                 Where-Object { $_.DisplayName -like '*清风*' -or $_.DisplayName -like '*WindInput*' -or $_.PSChildName -like '*WindInput*' } |
                 ForEach-Object { $_.InstallLocation })
# ④ 官方安装器的默认位置：标准安装 / 便携版，以及几个常见的自选位置
$candidates += (Join-Path $env:ProgramFiles 'WindInput')
$candidates += (Join-Path $UserProfileDir 'WindInput')
$candidates += (Join-Path $UserLocalAppData 'Programs\WindInput')
foreach ($drv in 'D', 'E', 'F') { $candidates += "${drv}:\WindInput"; $candidates += "${drv}:\Program Files\WindInput" }

$InstallDir = $candidates | Where-Object { Test-InstallDir $_ } | Select-Object -First 1

# ⑤ 都找不到 → 弹窗让用户自己选
while (-not $InstallDir) {
    Warn "没有自动找到清风输入法的安装位置。请在弹出的窗口里，选择清风输入法所在的文件夹"
    Warn "（就是里面有 wind_input.exe 的那个文件夹）。"
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = '请选择清风输入法所在的文件夹（里面有 wind_input.exe）'
    $dlg.ShowNewFolderButton = $false
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
        Fail "已取消，未做任何修改。"
    }
    if (Test-InstallDir $dlg.SelectedPath) {
        $InstallDir = $dlg.SelectedPath
    } else {
        Warn "这个文件夹里没有 wind_input.exe，请重新选择。`n"
    }
}
$InstallDir = $InstallDir.TrimEnd('\')
$target = Join-Path $InstallDir 'wind_input.exe'
Say "安装目录：$InstallDir"

# ---------- 2. 定位用户配置目录（与程序自身的判定规则一致） ----------
# 便携版：安装目录\userdata；装时自定义过数据目录：%LOCALAPPDATA%\WindInput\datadir.conf 里写的；
# 否则：%APPDATA%\WindInput
$isPortable = (Test-Path (Join-Path $InstallDir 'portable_mode')) -or
              (Test-Path (Join-Path $InstallDir 'wind_portable_mode'))
$userDir = $null
if ($isPortable) {
    $userDir = Join-Path $InstallDir 'userdata'
    Say "安装方式：便携版"
} else {
    $conf = Join-Path $UserLocalAppData 'WindInput\datadir.conf'
    if (Test-Path $conf) {
        $p = ((Get-Content $conf -Raw -Encoding UTF8) -replace "^﻿", '').Trim()
        if ($p -and [IO.Path]::IsPathRooted($p)) { $userDir = $p }
    }
    if (-not $userDir) { $userDir = Join-Path $UserAppData 'WindInput' }
    Say "安装方式：标准安装"
}
Say "配置目录：$userDir"
$userSchemas = Join-Path $userDir 'schemas'

# ---------- 3. 准备来源文件 ----------
$curVer = Get-Ver $target
if ($Restore) {
    $baks = @(Get-ChildItem $InstallDir -Filter 'wind_input.exe.原版-*.bak' -ErrorAction SilentlyContinue |
              Sort-Object LastWriteTime -Descending)
    if ($baks.Count -eq 0) { Fail "没有找到备份的原版（wind_input.exe.原版-*.bak），无法还原。" }
    $src = $baks[0].FullName
    Say "将还原为：$($baks[0].Name)"
} else {
    $src = Join-Path $here 'wind_input.exe'
    if (-not (Test-Path $src)) { Fail "本目录下没有 wind_input.exe（应与本脚本放在一起）。" }
    $newVer = Get-Ver $src
    Say "已安装版本：$curVer    新程序版本：$newVer"
    if ($newVer -ne $curVer -and -not $Force) {
        Warn "`n版本号不一致！核心程序与已安装的输入法组件、设置程序版本不同，可能无法正常通讯。"
        Warn "建议：用 v$curVer 重新运行一次 GitHub 构建，或先把输入法升级到 $newVer。"
        $ans = Read-Host "仍要继续替换吗？输入 y 继续，其他键取消"
        if ($ans -ne 'y') { Fail "已取消，未做任何修改。" }
    }
    # 备份原版（每个版本只备份一次，保证留住的是官方原版）
    $bak = Join-Path $InstallDir "wind_input.exe.原版-$curVer.bak"
    if (-not (Test-Path $bak)) {
        Copy-Item $target $bak -Force
        Say "已备份原版：$(Split-Path -Leaf $bak)"
    }
}

# ---------- TSF DLL（v26） ----------
$tsfDir = Join-Path $env:SystemRoot 'System32\IME\WindInput'
$tsfDst = Join-Path $tsfDir 'wind_tsf.dll'

# 把 $srcDll 换进系统目录。DLL 被宿主进程常驻加载时不能覆盖，但可以改名让路（后缀唯一）。
function Replace-TsfDll ([string]$srcDll) {
    if (-not (Test-Path $tsfDst)) {
        Warn "没有找到 $tsfDst ，跳过 DLL 替换（输入法 TSF 组件未装在默认位置）。"
        return $false
    }
    try {
        Copy-Item $srcDll $tsfDst -Force -ErrorAction Stop
    } catch {
        $oldDll = "$tsfDst.old_$(Get-Random -Maximum 99999999)"
        try {
            Move-Item $tsfDst $oldDll -Force -ErrorAction Stop
            Copy-Item $srcDll $tsfDst -Force -ErrorAction Stop
            Warn "  旧 DLL 仍被程序占用，已改名为 $(Split-Path -Leaf $oldDll)；新 DLL 在程序重启后生效。"
        } catch {
            if ((Test-Path $oldDll) -and -not (Test-Path $tsfDst)) { Move-Item $oldDll $tsfDst -Force -ErrorAction SilentlyContinue }
            Warn "替换 wind_tsf.dll 失败：$_"
            return $false
        }
    }
    # 与官方部署一致：允许 UWP / 受限进程（开始菜单、搜索等）读取
    & icacls $tsfDst /grant '*S-1-15-2-1:(RX)' '*S-1-15-2-2:(RX)' /c 2>&1 | Out-Null
    Get-ChildItem $tsfDir -Filter 'wind_tsf.dll.old_*' -ErrorAction SilentlyContinue |
        ForEach-Object { Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue }
    return $true
}

# ---------- 4. 替换（运行中的 exe 可以改名，但不能覆盖） ----------
function Restart-Service-Process {
    Get-Process -Name wind_input -ErrorAction SilentlyContinue |
        Where-Object { $_.Path -and ((Split-Path -Parent $_.Path) -eq $InstallDir) } |
        Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    # 经资源管理器以普通权限启动，避免服务以管理员身份运行
    if (-not (Get-Process -Name wind_input -ErrorAction SilentlyContinue)) {
        Start-Process explorer.exe -ArgumentList "`"$target`""
    }
}

$old = "$target.old_$(Get-Random -Maximum 99999999)"
Move-Item $target $old -Force
try {
    Copy-Item $src $target -Force
} catch {
    Move-Item $old $target -Force
    Fail "复制新文件失败，已恢复原状：$_"
}
Restart-Service-Process
Get-ChildItem $InstallDir -Filter 'wind_input.exe.old_*' -ErrorAction SilentlyContinue |
    ForEach-Object { Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue }

# DLL：还原时用备份，替换时用本目录的 wind_tsf.dll
$dllDone = $false
if ($Restore) {
    $dllBaks = @(Get-ChildItem $tsfDir -Filter 'wind_tsf.dll.原版-*.bak' -ErrorAction SilentlyContinue |
                 Sort-Object LastWriteTime -Descending)
    if ($dllBaks.Count -gt 0) {
        if (Replace-TsfDll $dllBaks[0].FullName) { Say "已还原原版 wind_tsf.dll：$($dllBaks[0].Name)"; $dllDone = $true }
    } else {
        Warn "没有找到备份的原版 wind_tsf.dll（本次之前装的若是 v25 及更早版本则本来就没换过 DLL）。"
    }
} else {
    $dllSrc = Join-Path $here 'wind_tsf.dll'
    if (Test-Path $dllSrc) {
        # 备份原版 DLL（每个版本只备份一次）
        if (Test-Path $tsfDst) {
            $dv = [Diagnostics.FileVersionInfo]::GetVersionInfo($tsfDst)
            $dllBak = Join-Path $tsfDir "wind_tsf.dll.原版-$($dv.FileMajorPart).$($dv.FileMinorPart).$($dv.FileBuildPart).bak"
            if (-not (Test-Path $dllBak)) {
                Copy-Item $tsfDst $dllBak -Force
                Say "已备份原版 DLL：$(Split-Path -Leaf $dllBak)"
            }
        }
        if (Replace-TsfDll $dllSrc) { Say "已替换 wind_tsf.dll"; $dllDone = $true }
    } else {
        Warn "本目录没有 wind_tsf.dll，只替换了 wind_input.exe。"
    }
}
if ($dllDone) {
    Warn "`n重要：请关闭并重新打开 Chrome（以及其他正在用输入法的程序），或注销重登，新 DLL 才会生效。"
}

if ($Restore) {
    $s = Join-Path $userSchemas 'wubi86.schema.toml'
    if (Test-Path $s) {
        Remove-Item $s -Force
        Say "已删除 Excel 版五笔方案（原版程序读不了 .xlsx）。"
    }
    Set-Underline -Undo
    Restart-Service-Process
    Say "`n已还原为原版核心程序。"
    Read-Host "`n按回车键退出"
    exit 0
}

# ---------- 5. 放置用户版五笔方案 ----------
$schemaSrc = Join-Path $here 'wubi86.schema.toml'
New-Item -ItemType Directory -Path $userSchemas -Force | Out-Null
if (Test-Path $schemaSrc) {
    $dst = Join-Path $userSchemas 'wubi86.schema.toml'
    if (Test-Path $dst) {
        $same = (Get-FileHash $dst).Hash -eq (Get-FileHash $schemaSrc).Hash
        if (-not $same) {
            $keep = "$dst.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
            Copy-Item $dst $keep -Force
            Warn "你原来已有用户版 wubi86.schema.toml，已备份为 $(Split-Path -Leaf $keep)"
        }
    }
    Copy-Item $schemaSrc $dst -Force
    Say "已放置五笔方案：$dst"
}

# ---------- 6. 检查码表 Excel 是否在方案指定的位置 ----------
# 路径写在 wubi86.schema.toml 的 path = '...' 里（单引号字面量），从那里读出来，
# 以后用户改了位置，本脚本也跟着检查新位置。
$want = $null
if (Test-Path $schemaSrc) {
    $m = Select-String -Path $schemaSrc -Pattern "^\s*path\s*=\s*'([^']+\.xls[xm])'" -Encoding UTF8 |
         Select-Object -First 1
    if ($m) { $want = $m.Matches[0].Groups[1].Value }
}
# 待加词文件（Ctrl+Alt+I 快捷加词用）：放在码表 Excel 同一文件夹，不存在就建一个空的。
if ($want) {
    $pend = Join-Path (Split-Path -Parent $want) '待加词.txt'
    if ((Test-Path (Split-Path -Parent $want)) -and -not (Test-Path $pend)) {
        New-Item -ItemType File -Path $pend -Force | Out-Null
        Say "已建立待加词文件：$pend"
    }
}
Set-Underline
Restart-Service-Process
Say "`n核心程序替换完成！"
if ($want -and (Test-Path $want)) {
    Say "输入法读取的表格：$want"
    Say "`n全部完成！切到五笔方案打几个字试试。"
    Say "以后直接在 Excel 里修改这个表格、保存，一两秒后输入法就会自动用上新内容。"
} elseif ($want) {
    Warn "注意：没有找到表格文件："
    Warn "  $want"
    Warn "请把码表 Excel 放到这个位置、并确认文件名完全一致（包括中文括号「（）」），"
    Warn "放好后重启电脑（或重启输入法）即可读取。"
}
Read-Host "`n按回车键退出"
