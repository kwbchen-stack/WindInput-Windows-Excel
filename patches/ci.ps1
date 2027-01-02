# 云端构建的「测试」与「打包」两步，由 .github/workflows/build.yml 调用。
#
# 放在 patches/ 而不是写死在 build.yml 里：GitHub 网页上传会跳过 .github 文件夹，
# 以后补丁增删测试、增删安装文件，只需重新上传 patches/ 和 install/，不必再手改 build.yml。
#
#   ci.ps1 test                      在 WindInput\wind_input 下运行补丁相关的测试
#   ci.ps1 pack -Exe <exe> -Dll <dll> -Out <目录> 把 exe、wind_tsf.dll 与安装脚本收集到输出目录
param(
    [Parameter(Mandatory)][ValidateSet('test', 'pack')][string]$Step,
    [string]$Exe,
    [string]$Dll,
    [string]$Out
)
$ErrorActionPreference = 'Stop'

function Run ([string]$cmd) {
    Write-Host "> $cmd"
    Invoke-Expression $cmd
    if ($LASTEXITCODE -ne 0) { throw "失败（退出码 $LASTEXITCODE）：$cmd" }
}

if ($Step -eq 'test') {
    # Excel 读取：单元测试 + 端到端（现场生成 xlsx，走真实加载路径）
    Run 'cargo test -p wind-dict'
    # 自动重载：判定逻辑单元测试 + 引擎原位替换 / 失败保留旧词库 / 绝对路径
    Run 'cargo test -p wind-engine --lib sheet_watch'
    Run 'cargo test -p wind-engine --test sheet_reload'
    # 经典状态条（王码界面）：主题开关解析 + 状态条排布 / 画法（含原有工具栏测试）
    Run 'cargo test -p wind-theme --lib toolbar'
    Run 'cargo test -p wind-ui --lib toolbar'
    # 词频排行：存储 / 窗口命中检测 / 菜单 id 往返 / 协调器逻辑
    Run 'cargo test -p wind-store word_freq'
    Run 'cargo test -p wind-ui --lib word_freq'
    Run 'cargo test -p wind-ui --lib menu_id_tests'
    Run 'cargo test -p wind-coordinator --lib word_freq'
    # 快捷加词：热键编译 / 协调器纯逻辑（全部 wind-config 测试顺带跑，防新增配置键破坏默认值检查）
    Run 'cargo test -p wind-config'
    Run 'cargo test -p wind-coordinator --lib sheet_word'
    # 调序写回 Excel / 词频自动调序（写回本身在 wind-dict 里已随首项测过）
    Run 'cargo test -p wind-coordinator --lib sheet_order'
    # 临时调序
    Run 'cargo test -p wind-coordinator --lib sheet_temp'
    Run 'cargo test -p wind-coordinator --lib sheet_long'
    # 英文标点后切回中文
    Run 'cargo test -p wind-punct'
    Run 'cargo test -p wind-coordinator --lib auto_chinese'
    # 引号按前文判断左右 / 两台电脑各写各的调序数据
    Run 'cargo test -p wind-ipc'
    Run 'cargo test -p wind-bridge'
    Run 'cargo test -p wind-coordinator --lib quote_context'
    Run 'cargo test -p wind-coordinator --lib two_pcs'
    # 「码表工具」面板：版面命中 / 协调器状态
    Run 'cargo test -p wind-ui --lib sheet_panel'
    Run 'cargo test -p wind-coordinator --lib sheet_panel'
    # v48: 小说人名模式
    Run 'cargo test -p wind-coordinator --lib novel'
    exit 0
}

# pack：只收集明确列出的文件（仓库里残留的旧文件不会混进下载包）
New-Item -ItemType Directory $Out -Force | Out-Null
# 解压后外层只有两个入口批处理，其余放进「程序文件」（v56）
$files = Join-Path $Out '程序文件'
New-Item -ItemType Directory $files -Force | Out-Null
Copy-Item $Exe $files
if (-not $Dll -or -not (Test-Path $Dll)) { throw '缺少 wind_tsf.dll（-Dll）' }
Copy-Item $Dll $files
$installDir = Join-Path $PSScriptRoot '..\install'
foreach ($f in '双击-替换核心程序.bat', '双击-还原原版.bat') {
    Copy-Item (Join-Path $installDir $f) $Out
}
foreach ($f in 'install.ps1', 'wubi86.schema.toml', 'underline.ps1') {
    Copy-Item (Join-Path $installDir $f) $files
}
$v = [Diagnostics.FileVersionInfo]::GetVersionInfo((Resolve-Path (Join-Path $files 'wind_input.exe')).Path)
Write-Host "产物版本：$($v.FileMajorPart).$($v.FileMinorPart).$($v.FileBuildPart)"
Get-ChildItem $Out -Recurse | Format-Table FullName, Length
