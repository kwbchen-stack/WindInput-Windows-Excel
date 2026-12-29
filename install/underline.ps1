# v46: 所有软件的组合区占位字符改为零宽空格（只改用户层 compat.toml）
# 某个软件出问题时，另写一条它的进程规则设 composition_placeholder = "blank" 或 "space"（写在本段之外）
# 段落标记沿用 underline-v44，重复运行能替换掉旧版写入的内容
# 用法：underline.ps1 应用；underline.ps1 -Undo 还原
# 「替换核心程序 / 还原原版」会自动调用（v48，传 -ConfigDir）；单独运行时自己判断配置目录。
param([switch]$Undo, [string]$ConfigDir, [switch]$Quiet)
$ErrorActionPreference = 'Stop'
$dir = $ConfigDir
if (-not $dir) {
    # 判定规则与 install.ps1 一致：便携版 → 安装目录\userdata；datadir.conf；%APPDATA%\WindInput
    $exe = Get-Process -Name wind_input -ErrorAction SilentlyContinue |
           Where-Object { $_.Path } | Select-Object -First 1
    if ($exe) {
        $root = Split-Path -Parent $exe.Path
        if ((Test-Path (Join-Path $root 'portable_mode')) -or (Test-Path (Join-Path $root 'wind_portable_mode'))) {
            $dir = Join-Path $root 'userdata'
        }
    }
}
if (-not $dir) {
    $conf = Join-Path $env:LOCALAPPDATA 'WindInput\datadir.conf'
    if (Test-Path $conf) {
        $p = ([IO.File]::ReadAllText($conf)).Trim([char]0xFEFF, ' ', "`t", "`r", "`n")
        if ($p -and [IO.Path]::IsPathRooted($p)) { $dir = $p }
    }
}
if (-not $dir) { $dir = Join-Path $env:APPDATA 'WindInput' }
$file = Join-Path $dir 'compat.toml'
$begin = '# >>> underline-v44'
$end = '# <<< underline-v44'
$utf8 = New-Object System.Text.UTF8Encoding $false

if ($Undo -and -not (Test-Path $file)) {
    Write-Host "没有下划线设置需要还原。"
    return
}
New-Item -ItemType Directory $dir -Force | Out-Null
$text = ''
if (Test-Path $file) {
    $text = [IO.File]::ReadAllText($file, $utf8)
    Copy-Item $file "$file.bak-v46" -Force
}
# 先去掉上次写入的段落（重复运行不叠加）
$pattern = '(?s)\r?\n?' + [regex]::Escape($begin) + '.*?' + [regex]::Escape($end) + '\r?\n?'
$text = [regex]::Replace($text, $pattern, "`r`n")

if (-not $Undo) {
    $block = @(
        $begin
        # 通配规则：覆盖所有软件
        '[[apps]]'
        'process = "*"'
        'composition_placeholder = "zwsp"'
        ''
        # 浏览器类窗口另有官方类名规则（优先于通配），需单独覆盖
        '[[apps]]'
        'class = "Chrome_WidgetWin_*"'
        'composition_placeholder = "zwsp"'
        ''
        '[[apps]]'
        'class = "MozillaWindowClass"'
        'composition_placeholder = "zwsp"'
        $end
    ) -join "`r`n"
    $text = $text.TrimEnd() + "`r`n`r`n" + $block + "`r`n"
}
[IO.File]::WriteAllText($file, $text.TrimStart(), $utf8)
if ($Undo) { Write-Host "已还原下划线设置：$file" } else { Write-Host "已写入下划线设置：$file" }
if (-not $Quiet) { Write-Host '请在任务管理器结束 wind_input.exe，让输入法重新启动后生效。' }
