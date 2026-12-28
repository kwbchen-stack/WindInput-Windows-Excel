# v44: 浏览器 / Electron 类软件的组合区占位字符改为零宽空格（只改用户层 compat.toml）
# 用法：underline.ps1 应用；underline.ps1 -Undo 还原
param([switch]$Undo)
$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:APPDATA 'WindInput'
$file = Join-Path $dir 'compat.toml'
$begin = '# >>> underline-v44'
$end = '# <<< underline-v44'
$utf8 = New-Object System.Text.UTF8Encoding $false

New-Item -ItemType Directory $dir -Force | Out-Null
$text = ''
if (Test-Path $file) {
    $text = [IO.File]::ReadAllText($file, $utf8)
    Copy-Item $file "$file.bak-v44" -Force
}
# 先去掉上次写入的段落（重复运行不叠加）
$pattern = '(?s)\r?\n?' + [regex]::Escape($begin) + '.*?' + [regex]::Escape($end) + '\r?\n?'
$text = [regex]::Replace($text, $pattern, "`r`n")

if (-not $Undo) {
    $block = @(
        $begin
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
if ($Undo) { Write-Host "已还原：$file" } else { Write-Host "已写入：$file" }
Write-Host '请在任务管理器结束 wind_input.exe，让输入法重新启动后生效。'
