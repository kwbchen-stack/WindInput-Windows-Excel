# 清风输入法（WindInput）· Excel 码表读取功能 —— 修改说明 v56

> **给 AI 的阅读提示**：本文档用于在清风输入法的**新版本源码**上重新实现同一功能。
> 请先通读「1 需求」「3 设计」「6 移植步骤」，再动手。完整代码在同目录的
> `patches/excel-codetable.patch`（v26 起另有 `patches/tsf-keyup-mirror.patch`，两个都要套）（标准 `git diff` 格式），能直接套用时优先套用；
> 套不上时按第 6 节的步骤手工移植，**设计约束（第 3 节）不得改变**。

---

## v56 变更（2027-01-01：下载包整理）

- **解压结构**：外层只有 `双击-替换核心程序.bat`、`双击-还原原版.bat`；`wind_input.exe`、`wind_tsf.dll`、`wubi86.schema.toml`、`install.ps1`、`underline.ps1` 在 `程序文件\`。
- **下划线**：下载包不再带两个下划线批处理（替换 / 还原时本来就自动处理）；仓库 `install/` 里仍保留。
- **批处理**：按 `install.ps1` 查找子文件夹，文件内容为纯英文，不受系统代码页影响。
- **范围**：只改打包与批处理，程序功能与 v55 相同，补丁未变。

---

## v55 变更（2027-01-01：修小说词临时调序排不到第一）

- **状态**：已推送；云端构建 53249876268 成功（含 Windows 测试与编译）；实机效果待确认。
- **问题**：临时调序下，小说词和码表词各记一本账，出候选时码表账后叠加，把小说词盖回后面。
- **修复**：两者合并按最后使用时间排，最近用的在最前（常用单字、一简二简首选照旧不动）。
- **存盘**：按天清零时，小说词记录存在 `小说模式\调序数据\书名\sheet_temp-<电脑名>.tsv`，重启不丢，多台电脑读时合并；分钟 / 当天档仍只在内存。
- **行为变化**：取消勾选某本书不再清记录，勾回后接着用；「清空临时调序」连书里的记录一起清；换清零档位时人名并回它那本书。
- **接入点**：`sheet_temp.rs`（`long_hot` / `next_long_time` / `sheet_temp_note_name`）、`novel.rs`（`novel_long*`）、`sheet_long.rs`（`hot_at` / `newest`）、`sheet_order.rs`（`Msg::SaveTemp`）。只改 exe。
- **验证**：wind-coordinator 1635 项、wind-dict、wind-config、wind-ui 全过；补丁在干净 v0.136.0 上能套用。

---

## v54 变更（2026-12-30：小说 TXT 带编码）

- **云端构建**：52908306064 成功（含 Windows 测试与编译）；**未实机**。
- **格式**：`书名.txt` 每行 `编码<Tab>名字`（与待加词一致，空格分隔也认）；加词时自动写编码。
- **手写编码优先**：文件里写的编码与自动算的不同时按写的打，可手工改码。
- **只写名字也认**：勾选该书且模式打开、读取时自动补码写回；不合格或取不到码的行原样保留。未勾选的书到勾选时再补。
- **并发**：书文件读改写串行化（`BOOK_FILES`），重读补码不会盖掉刚加的名字。
- **注意**：编辑器开着文件时程序补码，需在编辑器里重新载入后再保存。两台电脑要一起升级（旧版认不出带编码的行）。
- **词库列表不变**：小说人名不登记为词库（只在模式打开且勾选时叠加）。
- **接入点**：`novel.rs` 的 `split_line` / `name_of` / `load_names` / `add_name`。
- **验证**：相关包测试通过（`mode_comment_e2e_tests` 有 1 项偶发失败，单独重跑 16 项全过）；Windows 目标编译检查通过。

---

## v53 变更（2026-12-30：加词前查重）

- **云端构建**：52865900934 成功（含 Windows 测试与编译）；**未实机**。
- **需求**：按 Ctrl+Alt+I 时，已有的词不弹加词框、不重复添加。
- **「已有」**：码表含待加词里有同一个词（**任意编码**），或启用中的小说里有。
- **行为**：已有 → 只提示「已存在：词 编码 / 《书》」；一次多个词时弹窗只带没有的词，全有就不弹。「快捷加词...」窗口同一规则。
- **接入点**：`sheet_word.rs` 的 `known_word` / `split_known`，`novel.rs` 的 `book_holding`、`add_novel_names`。
- **验证**：相关包测试全部通过（端到端测试加了查重断言）；Windows 目标编译检查通过。

---

## v52 变更（2026-12-30：一本书一个 TXT、加词弹窗重画、面板底部新建小说）

- **云端构建**：52751452107 成功（含 Windows 测试与编译）；**未实机**。（v51 只出过效果图，没有代码。）
- **一本书一个文件**：`小说模式\书名.txt`（UTF-8，一行一个名字）；调序记录在 `小说模式\调序数据\书名\`。文件名含「冲突」/ conflict 的不当书。
- **旧数据自动转换**：`书名\人名.txt` 合并（去重）进 `书名.txt`，调序文件搬走，文件夹只有空了才删。
- **编码保护**：非空但不是 UTF-8 / UTF-16 的文件不改写。
- **两台电脑要一起升级**：旧版不认 TXT 书。
- **加词弹窗**：自绘圆角列表，书名为主，末行「通用词」；上下键 + 回车或点击，Esc / 点窗外取消。去掉标题、×、说明行和「新建小说」。
- **新建小说**：只在「码表工具」→「人名」页，底部「书名框、新建、打开文件夹」，回车即建，面板不关。
- **删除**：独立书名输入框（v50 实机弹不出，原因未查明）、「快捷加词...」里的新建。
- **接入点**：`novel_popup.rs` + `novel_popup_window.rs`、`novel_name_box.rs` + `novel_name_box_window.rs`（面板是分层窗口装不了控件，书名框是盖在上面的独立小窗）；面板报框位置 `UiEvent::SheetNameBox`。
- **验证**：本机 `wind-coordinator`、`wind-ui`、`wind-ui-types` 测试全部通过；`x86_64-pc-windows-gnu` 编译检查通过。两个新窗口没有画面测试（云端 Wine 启动即崩溃）。
- **待实机**：书名框是否出现、能否打中文（打不进可粘贴）、面板拖动 / 收起时书名框是否跟随、弹窗能否用键盘。书名框不出现时，在文件夹里新建 `书名.txt` 即可。

---

## v50 变更（2026-12-29：后台重读不再盖掉刚改的勾选）

- **云端构建**：52679866422 成功（含 Windows 测试与编译）；**未实机**。
- **问题**：v49 云端构建（52674856484）打字端到端测试失败。后台重读读到旧设置、在改动之后才写回内存，勾选会短暂退回旧值。
- **修法**：`Novel.revision`，改设置时（持 `data` 锁）加一；`novel_reload` 读盘期间版本变了就重读。
- **验证**：本机注入延时复现出同样的失败，修后通过；`--lib novel` 连跑 30 次通过；相关包测试仅已知偶发的 `mode_comment_e2e_tests` 1 项失败；Windows 目标编译检查通过。

---

## v49 变更（2026-12-29：面板新建小说、模式开着加词先选去处）

### 需求
实机反馈 v48：面板没有新建书的入口；没有书可勾时，加词悄悄进了「待加词」，违背小说人名不进码表的初衷。

### 做法
- **面板「新建小说」**：弹书名输入框 → 建文件夹和 人名.txt → 只勾这本。重名（不分大小写）提示已存在并勾选；书名为空或含 `\ / : * ? " < > |` 等时提示、不创建。模式没开时照建，提示打开模式后生效。
- **弹窗**：模式开着就弹（原来还要求勾了书）。有勾选时列勾选的书，没勾时列全部（最多 8 本），都带「新建小说…」「通用词」。默认项：最后勾的书；没勾则最近改过的书；一本都没有则「新建小说…」。
- **自动勾选**：加到没勾的书或新建的书，加词后自动勾上（保留原勾选）。
- **「快捷加词...」窗口**：「加到」下拉框与弹窗一致，也能新建。
- 删书、改名不做进面板，在文件夹里操作。模式关着时不变，直接进待加词。
- 接入点：`novel.rs`（`clean_book_name` / `create_book` / `Chooser` / `novel_new_book` / `novel_select_book`）、`sheet_word_window.rs`（书名框 `WindInputBookName`）、面板动作 `NewNovelBook`。

### 验证
- 本机 `wind-coordinator`、`wind-ui`、`wind-ui-types` 测试全部通过；`x86_64-pc-windows-gnu` 编译检查通过。
- 云端构建 52674856484 失败（见 v50）；**未实机。** 重点实机确认：书名框能否抢到焦点、能否用本输入法打中文（打不进可粘贴）。

---

## v48 变更（2026-12-29：小说人名模式、下划线设置随替换 / 还原联动）

### 需求
1. 不同小说的人名是临时的：只在写那本书时能打出来、能调序，**永远不进码表**。
2. 模式可开关、可勾选当前是哪本；`Ctrl+Alt+I` 弹窗选「当前小说」或「通用词」；相关文件单独放一个文件夹。
3. 下划线设置不用单独双击，随「替换核心程序 / 还原原版」一起处理。

### 文件夹（在码表 Excel 旁边）
```
小说模式\
├─ A小说\  人名.txt（一行一个名字）、调序-<电脑名>.tsv
├─ B小说\  人名.txt、调序-<电脑名>.tsv
└─ 设置-<电脑名>.toml（模式开关、勾选了哪几本）
```

### 做法
- **叠加不入库**：`coordinator/novel.rs`。勾选书里的名字按方案编码规则取码，存内存；打满编码时在 `build_candidates` 里加到候选（出简让全之后、临时调序之前）。码表和待加词里同码已有的跳过；同名只出一次。外文名的「·」保留显示、不参与取码；汉字 2–10 个。
- **面板「人名」页**：模式开关、最多 8 本（按 人名.txt 最近改动排）、「打开小说模式文件夹」。新建书文件夹即新增一本，人名.txt 自动生成。
- **加词**：模式开且勾了书时，`Ctrl+Alt+I` 弹窗（默认最后勾选的书，回车确认、Esc 取消、Tab 切换）；右键「快捷加词...」窗口多一个「加到」下拉框。没开或没勾：直接进待加词，不弹窗。
- **调序**：只记「人名排第几位」，写进那本书自己的调序文件；码表词之间的次序仍由码表决定。关掉模式后码表次序不受影响。右键人名有 置顶 / 前移 / 后移 / 从本书人名删除 / 恢复默认；要让常用词排到人名前面，右键人名后移。
- **自动调序**：永久调序——次数记在书里，人名比前一名多用满设定次数就换位；临时调序——人名的记录只在内存（重启清零，按天的清零档也一样）。
- **不外泄**：人名不记词频、不进词频排行、不自动造词、不进下一词联想、不写 Excel。
- **自动上屏**：同码有两个以上候选且含人名时不自动上屏；打满 4 码只有这一个人名时按原自动上屏设置。
- **同步**：文件夹随坚果云同步；设置和调序文件按电脑名分开，调序读取时合并（同一条取时间新的）。文件变化靠系统通知（含子文件夹），不轮询。
- **下划线联动**：`install.ps1` 替换时调用 `underline.ps1`，还原时调用 `-Undo`，配置目录用 `install.ps1` 判定的同一个（便携版 / 自定义数据目录也对）；失败只提示。两个单独的 .bat 保留。去下划线规则沿用 v46 的通配规则，即替换后默认对所有软件生效。

### 验证
- 本机（Linux）`wind-coordinator`、`wind-ui`、`wind-ui-types`、`wind-config`、`wind-dict` 测试 5075 项，1 项 `mode_comment_e2e_tests` 偶发失败、单独重跑通过；含新增的实际打字端到端测试。
- Windows 代码在本机以 `x86_64-pc-windows-gnu` 目标做了编译检查（只检查，不是 MSVC 构建）。
- `underline.ps1` 用 PowerShell 7 实跑过写入、重复运行、还原。
- 已推送；云端构建 52663660826 成功（含 Windows 测试与编译）。
- **未实机。**

---

## v47 变更（2026-12-28：占位字符标记无下划线）

### 需求
v46 后 WPS 表格、微信里编码未上屏时，光标脚下仍有一个小黑点。

### 做法
- 推断原因（按代码与截图）：DLL 对占位字符不设任何显示属性，软件套自己的默认下划线，零宽占位下只剩一个点。
- 改 DLL（并入 `tsf-keyup-mirror.patch`）：新增显示属性 `c_guidDisplayAttributePlaceholder`（`TF_LS_NONE`），写占位时 `_SetPlaceholderAttribute` 打在占位上；嵌入编码的下划线不变。涉及 `Globals.h/.cpp`、`DisplayAttributeInfo.h/.cpp`、`TextService.h/.cpp`。
- 显示属性提供者类别按 CLSID 登记，新 GUID 不需要重新注册，换 DLL 即可。
- 要同时换 `wind_input.exe` 与 `wind_tsf.dll`，并重启微信、WPS 等软件（或注销重登）。去下划线脚本不变（v46）。

### 验证
- 两个补丁在干净 v0.136.0 上能套用；DLL 本地无法编译，云端构建 52462323269 成功（含 DLL 编译与测试）。
- **未实机**：小点是否消失（软件是否理会该属性）、嵌入编码下划线是否照旧。

---

## v46 变更（2026-12-28：所有软件统一去下划线）

### 需求
不想每遇到一个软件就单独加规则。

### 做法
- `install/underline.ps1` 增加通配规则 `process = "*"`，`composition_placeholder = "zwsp"`；保留 `Chrome_WidgetWin_*`、`MozillaWindowClass` 两条类名规则（官方类名规则优先于通配）；删掉 v45 的两条进程规则。备份名 `compat.toml.bak-v46`。
- 例外：某软件候选框错位或打不进字时，在脚本段落之外写一条它的进程规则，设 `blank` 或 `space`。
- 只改脚本，补丁（仍为 v44）、exe、DLL 不变。
- 风险：官方默认只给浏览器开 `zwsp`，原生软件的光标度量未经实测；Excel / WPS / 网页表格选中单元格直接打字可能异常。

### 验证
- PowerShell 7（Linux）实跑应用、从 v45 升级、还原；用官方 v0.136.0 解析器核对多个进程在普通窗口与浏览器类窗口下都命中 `zwsp`，单独的进程例外规则生效。
- **未实机**：记事本、Word、Excel / WPS 表格、微信、QQ。

---

## v45 变更（2026-12-28：QQ跟打器去下划线）

### 需求
QQ跟打器（`QQTypeFlow.exe`，内核 `msedgewebview2.exe`，原生 `<textarea>`）里编码未上屏时，光标处仍有短黑下划线；要去掉，候选框跟随与上屏不变。Chrome / Edge 已确认没有下划线。

### 做法
- 原因：v44 的两条规则按**顶层窗口类名**匹配；WebView2 嵌在宿主自己的窗口里，类名对不上，仍用默认空格占位。
- `install/underline.ps1` 增加两条**按进程名**的规则：`QQTypeFlow.exe`、`msedgewebview2.exe`，`composition_placeholder = "zwsp"`。段落标记沿用 `underline-v44`，重跑即替换旧内容；备份名改为 `compat.toml.bak-v45`。
- 没用 `TF_LS_NONE`：占位字符本来就没加下划线属性（`TextService.cpp`）。
- 只改配置脚本，补丁（仍为 v44）、exe、DLL 不变，不需要重新构建。
- 影响：所有 WebView2 软件都会用零宽空格，个别网页表格选中单元格后可能无法直接打字。

### 验证
- 用 PowerShell 7（Linux）实跑应用、重复应用、还原；用户层原有的同进程规则保留。
- 用官方 v0.136.0 的解析器核对：两个进程名在任意窗口类名下都命中 `zwsp`。
- 实机（2026-12-28 用户确认）：下划线消失，候选框跟随、上屏正常，其余测试正常。

---

## v44 变更（2026-12-27：面板按钮配色、标题栏「-」「×」、下划线占位字符）

### 需求
1. 按钮颜色：蓝边蓝字改为深灰黑字、浅灰边。
2. 标题栏「-」「×」仿资源管理器。
3. 打字时只要光标闪烁，不要下划线「_」。

### 做法
- 按钮（「调序」「码表」两页）：文字深灰黑、边框浅灰；悬停浅蓝灰底，按下下沉；确认态仍为红色。
- 「-」「×」：各 46 宽，贴右上角；悬停渐变，「-」浅灰底、「×」红底白叉。「-」收起到只剩标题栏，再点展开。收起状态不记忆；从右键菜单重新打开、换页或出现确认态时展开。「×」仍是按下即关。只换 `wind_input.exe`。
- 下划线：只改配置。`install/underline.ps1` 在用户层 `%APPDATA%\WindInput\compat.toml` 末尾写两条规则（`Chrome_WidgetWin_*`、`MozillaWindowClass` 的 `composition_placeholder = "zwsp"`），原文件备份为 `compat.toml.bak-v44`，可重复运行；`双击-还原下划线设置.bat` 删掉这段。同身份规则后写的生效。
- 代价：这类软件里的网页表格（如钉钉在线表格）选中单元格后可能无法直接打字。
- 原因是按代码和配置推断的（官方默认给这两类窗口用盲文空白 U+2800，宿主给它画了下划线），**未实机验证**。

### 验证
- 本机（Linux）`wind-coordinator`、`wind-ui`、`wind-ui-types`、`wind-config`、`wind-dict` 测试通过（`mode_comment_e2e_tests` 偶发失败，单独重跑通过）；两个补丁在干净 v0.136.0 上能套用。
- 云端构建 52246725812 成功（含 Windows 测试、编译、脚本语法检查）。**尚未实机**。

---

## v43 变更（2026-12-27：面板按钮顺序与动画、先勾选再输入、清零单位「年」、换档带记录）

### 需求
1. 「保存到码表 / 查看 / 放弃 / 恢复开启前顺序」调整顺序，并要有悬停、点击反馈。
2. 清零时间编辑框：要能先勾选前面的圆圈，再输入数字。
3. 单位除分、天外增加「年」（按一年保存）。
4. 换清零档位时记录互相带过去。

### 做法
- 顺序改为 `查看 → 保存到码表 → 放弃`，「恢复开启前顺序」单独一行。
- 这四个按钮和「清空临时调序」改用带动画的按钮（与「码表」页相同）；确认态为红底；灰掉时无动画。改为**松手且动画走完（约 0.15 秒）后执行**。
- 框空时圆圈可点：显示为勾选、光标进框；没填数就离开，退回原来的选项。框空时去选单位不会退出输入。
- 单位下拉 `分 / 天 / 年`，新键 `keys.sheet_temp_custom_years`；1 年 = 365 天，范围 1～9（超过按 9，例如填着 30 时切到「年」会变成 9 年）。和按天一样，每个词从最后一次使用起单独计时。
- 换档：
  - 当天 / 分钟档 → 天 / 年档：内存里的记录并入长期记录并存盘。
  - 天 / 年档 → 当天 / 分钟档：**今天用过的**长期记录带进内存，按短期档规则清零；长期记录不删。
  - 带过来的次数做了标记，来回切换不重复累计。短期档里右键手调了带过来的编码，长期记录同时作废。
- 只换 `wind_input.exe`。

### 验证
- 本机（Linux）`CI=1 cargo test -p wind-coordinator -p wind-ui -p wind-ui-types -p wind-config -p wind-dict` 共 5066 项全过；两个补丁在干净 v0.136.0 上能套用。
- 云端构建 52237364333 成功（含 Windows 测试与编译）。**尚未实机**：按钮动画、圆圈与输入框操作、下拉需实机确认。

---

## v42 变更（2026-12-25：永久次数可设、按天长期保留、单字开关、清零时间编辑框、按钮动画）

### 需求
1. 永久调序次数可设（原固定 3）。
2. 临时调序长期保留：写小说时相关词跨半个月到一年反复使用，要跨天累计。
3. 开关：词组能否排到单字前面。
4. 清零时间文字错位。用户定稿：固定项只留 停打15分 / 30分 / 当天 / 15天，另给一个**空白编辑框 + 分/天下拉**，不写「自定义」、不预填、不用 −/+。
5. 「词频排行」「打开主码表」「打开待加词」「黄行调序工具」四个按钮带动画。

### 做法
- `keys.sheet_lead`（默认 3，面板选 1/2/3/5），下次打到该词时生效。
- `keys.sheet_single_first`（默认开，面板「词组不超过单字」）。关掉后单字与词组完全按次数排，永久、临时都生效；一简、二简首选仍不动。**重新打开后，已经排到单字前面的词不会自动还原**（排在词组后的单字按生僻字处理，不再自动前移，需要时右键置顶）。
- 清零时间：新键 `keys.sheet_temp_days`、`sheet_temp_custom`、`sheet_temp_custom_days`、`sheet_temp_custom_on`。范围 1～999，空或 0 保留原值；回车、点别处（改过内容时）或换单位即确认并选中。旧版选的 60 / 120 分钟显示在编辑框里，继续生效。
- **按天记录**（`coordinator/sheet_long.rs`，新增）：`<码表文件夹>\调序数据\sheet_temp-<电脑名>.tsv`，每台电脑只写自己的，读时合并（次数相加、时间取最新）。每个词从最后一次使用起按日历日单独计时；到期只是不生效，改长天数后仍在；到期后又打到，重新计。找到码表前暂存在配置目录 `data\sheet_temp.tsv`。写盘在调序后台线程，内容没变不写（避免两台电脑经同步盘互相触发）。
- 分钟档、当天：仍只在内存，重启清零。两套记录互不影响，切换模式或档位不删长期记录。
- 「结束本次临时调序」改为「清空临时调序」：长短期、所有方案、所有电脑一起清，点两次确认；右键菜单里的同名项会打开面板停在确认态。
- 右键手动调序：该编码有词被提前时，删掉该编码记录（其他电脑一并作废）。
- 面板 560×450；四个按钮移到「码表」页，蓝边，悬停渐变、按下下沉，约 0.15 秒；点击后动画走完再执行，面板自动关闭。帧定时器只在动画期间运行。
- 只换 `wind_input.exe`。

### 验证
- 本机（Linux）`wind-coordinator` 1623 项、`wind-ui` 542 项、`wind-config`、`wind-dict`、`wind-ui-types` 测试通过；补丁在干净 v0.136.0 上 `git apply --check` 通过。`ci.ps1` 增加 `sheet_long` 测试。
- **Windows 专属代码（定时器、鼠标移出、键盘输入、窗口绘制）本机无法编译**，已由云端构建 52109575956 编译通过（含 Windows 测试）；面板外观、输入框、下拉、动画**需实机确认**。

### 部署
- 只替换 `wind_input.exe`，重启输入法。

---

## v41 变更（2026-12-16：打开文件 / 工具后自动关闭码表工具面板）

- 需求：面板置顶，点「打开主码表」「打开待加词」「黄行调序工具」后会挡住刚打开的窗口。
- 做法：`coordinator/sheet_panel.rs` 在这三个动作执行后关闭面板（打开失败时同样关闭，失败提示照常弹出）。其他动作不变。只换 `wind_input.exe`。
- 验证：`sheet_panel_tests.rs` 增加 1 项；本机测试通过（`mode_comment_e2e_tests` 偶发失败 1 项，单独重跑通过），补丁在干净 v0.136.0 上能套用。云端构建 49763318289 成功（含 Windows 测试与编译）。Windows 上需实机确认。

---

## v40 变更（2026-12-16：「码表工具」子菜单改为独立面板）

### 需求
- 右键菜单「码表工具」子菜单项目太多，改成点一下弹出的独立面板。只换 `wind_input.exe`，不动 DLL。

### 做法（菜单「码表工具...」，`MenuCmd::OpenSheetPanel`，id 168）
- 原子菜单删除（`build_sheet_tools_menu`）；旧菜单 id 145～167 及分发保留。「快捷加词...」「自动调序」「保存调序到码表」「撤销上次删除」仍在主菜单。
- 面板 560×420（按系统 DPI 缩放，方式同词频窗口），左侧分类：**调序**（自动调序、临时调序次数、清零时间、结束本次临时调序、累计永久次数、未保存调序的保存/查看/放弃、恢复开启前顺序）、**码表**（打开主码表、打开待加词、黄行调序工具）、**其他**（快捷加词热键、英文标点后切回中文、引号按前文判断左右、Shift 上屏编码后保持中文、词频排行）。
- 勾选立即生效、立即写配置，没有「应用」按钮。未保存个数为 0 时保存/查看/放弃灰掉。「放弃」「恢复开启前顺序」要点两次；点别处、面板失去焦点或关闭即取消。
- 每次居中打开（鼠标所在屏幕），可拖标题栏，不记位置；×或 Esc 关闭；点面板外不关闭；窗口置顶。
- **与词频窗口的区别**：打开时拿焦点（否则收不到 Esc），`window.rs` 为此加 `set_activatable` / `focus`；其他浮层仍不抢焦点。焦点不在面板上时按 Esc 不关闭。
- 刷新是事件驱动：配置变化（`refresh_config_in_memory`、热重载）、调序后台线程处理完一条消息、临时调序记录变化时调 `push_sheet_panel`，内容没变不推。无定时器。
- 新增文件：`wind-ui-types/src/sheet_panel.rs`、`wind-ui/src/sheet_panel_window.rs`（版面是纯函数 `layout`，画图和点击共用）、`coordinator/sheet_panel.rs` 及两个测试文件。开关和动作全部调用原有函数。

### 验证
- 新增测试：版面命中 4 项、协调器状态 5 项；本机（Linux）`wind-coordinator` / `wind-ui` / `wind-ui-types` / `wind-config` 测试全过；补丁在干净 v0.136.0 上 `git apply --check` 通过。`ci.ps1` 增加两条面板测试。
- **Windows 专属代码（拿焦点、Esc、窗口显示）本机无法编译**，须经云端构建；外观与点击**需实机确认**。深色主题、高分屏专门适配本版不做。

### 部署
- 只替换 `wind_input.exe`，重启输入法。

---

## v39 变更（2026-12-15：Shift 上屏编码后保持中文）

### 需求
- 中文状态下输入「what」后想要英文：按 Shift 会把编码上屏，但输入法同时切成英文，接着打汉字还得再按一次 Shift。希望**有编码时单按 Shift 只上屏、不切英文**。

### 做法（菜单「码表工具 → 其他 → Shift 上屏编码后保持中文」，`keys.shift_keep_chinese`，默认关，菜单 id 167）
- 只改 `wind_input.exe`，**不动 DLL**，不用换 `wind_tsf.dll`。
- 判断放在中英切换内核 `handle_switch_mode_cased`（`message_handler.rs`），在 `cancel_caps_on_switch` 之后、`terminate_auto_phrase` 之前：开关开着、是**翻转式**切换（`target == None`，Shift 等切换键）、没有取消 CapsLock、当前是中文、普通组合（`state.active` 为空）里有编码或已转换前缀 → 走新函数 `commit_code_keep_chinese`：`terminate_auto_phrase` → `take_input_commit_keep_chinese`（上屏编码、清组合）→ `record_last_state` / `push_state_update` / `notify_ui_hide`，**不翻转 `chinese_mode`、不显示中/英提示、不刷新状态条**。其余情况原样走官方切换。
- `coordinator.rs`：`take_input_on_mode_switch_raw` 的本体拆成 `take_input_on_mode_switch_inner(.., force_commit)`，`force_commit` 让普通组合在「切英文」口径下**无条件上屏**（所以即使 `keys.commit_on_switch` 关着，开了本开关也照样上屏编码）；新增 `take_input_commit_keep_chinese`（`force_commit = true`，并做换行改写）。`upper`（CapsLock 作切换键且开了大写上屏）照旧生效。
- 不受影响：没有编码时 Shift 照常切中英（所以「真想切英文打一大段」要在没编码时按 Shift）；直接指定中/英的入口（`ime.set("cn-en", …)`、托盘/状态条点击指定）；独占模式（临时拼音、临时英文、网址等）；CapsLock 开着时的切换。
- 取舍：开了以后，「先打了编码、再按 Shift 切到英文」这个用法没有了；其他翻转式切换键（如 Ctrl+空格走的 `toggle_mode`）有编码时也同样只上屏、不切英文。
- 配置：`wind-config` 的 `KeysConfig.shift_keep_chinese`（`#[serde(default)]`，默认 false）、`config_schema.rs` 登记 `keys.shift_keep_chinese`、`data/config.toml` 加说明；菜单 `MenuCmd::ToggleShiftKeepChinese`（`menu.rs` 两处 id 映射 + `manager_menu_id_tests.rs`）、`handle_menu.rs`（菜单项与分发）、`sheet_temp.rs::toggle_shift_keep_chinese`（写用户配置 + `refresh_config_in_memory`，不涉及 DLL，无需推送）。

### 验证
- 新增 `coordinator/shift_keep_tests.rs` 6 项：默认关、开着时有编码只上屏并留在中文、`commit_on_switch` 关着也上屏、大写标志生效、无编码时正常切换且再按回中文、指定目标的切换不受影响。
- 本机（Linux）`cargo test -p wind-coordinator --lib` 1607 项全过，`wind-ui-types` / `wind-config` / `wind-ui` 菜单相关测试全过；`rustfmt --edition 2024` 已处理。补丁在干净 v0.136.0 上 `git apply --check` 通过，且与 v38 补丁相比只多出本次改动（新增 1 个测试文件，旧补丁只有 1 行被替换）。
- 云端构建 49720101098 成功（含 Windows 测试与编译）。

### 部署
- 只替换 `wind_input.exe`，重启输入法；菜单「码表工具 → 其他」里勾选后立即生效，不用重启。

---

## v38 变更（2026-12-15：中文引号按前文自动判断左右；两台电脑各写各的调序数据）

### ① 中文引号按前文判断左右（菜单「码表工具 → 其他 → 引号按前文判断左右」，`input.punct.quote_by_context`，默认关，id 166）
- 痛点：官方用内存里的左/右交替开关（`wind-transform` 的 `double_quote_left` / `single_quote_left`），删字、切窗口、打过英文引号后开关与实际文字不同步，左右会乱。
- 规则：读光标前的文字（只看最后一个换行之后），**有没配上对的左引号就出右引号，否则出左引号**；双引号、单引号各算各的；不处理「双套双」；左右形取 `wind_punct::quote_forms`（含自定义的 `"1`/`"2`、`'1`/`'2`，如 `「」`），不写死 `“”`；夹在两个英文字母之间的 `’` 当撇号（don’t）不算收引号。ASCII 直引号不处理。
- 不介入：开关关着；官方「引号自动配对」正在管这对引号；读不到前文（旧 DLL、32 位程序、宿主不给读）→ **退回官方的一左一右交替**；读到空串但输入法刚在这个程序里打过字（`seq_char` 有值）→ 当读不到（否则会把「读不出」当成「前面没东西」恒出左引号）。
- 做法（**这次改了 DLL**）：
  - `wind_tsf`：新配置键 `CONFIG_KEY_QUOTE_CONTEXT`（`quote_context`，enabled(u8)，默认关，握手必推）。开着时，按下引号键（`VK_OEM_7`，无 Ctrl/Alt/Win）前**同步只读**一次光标（选区起点）前最多 500 个 UTF-16 单元（`CTextService::ReadTextBeforeCaret`，只读 edit session），附在 `CMD_KEY_EVENT` 载荷 20 字节之后：`count(u16 LE)` + UTF-16LE。读不到就不附。密码框不读。文字是用户内容，不进日志。
  - `wind-ipc`：`decode_key_tail_text` / `encode_key_tail_text`，残缺尾巴当没有。`wind-bridge`：`MessageHandler::note_preceding_text`（默认空实现，`deferred.rs` 转发），每个键事件都调一次（没带 = None，覆盖上一次，陈旧文字不串键）。
  - `wind-coordinator`：`quote_context_text` 暂存；`handle_punct.rs::apply_quote_context` 在标点流水线前把交替态钉成该出的那一边（`PunctuationConverter::set_quote_left`），顶屏候选后接引号时把被顶出的文字接在前文后面；`wind_punct::quote_needs_right` 是纯函数判断。
  - 旧 DLL + 新 exe：不带尾巴，退回交替；新 DLL + 旧 exe：旧 exe 只读前 20 字节，多出的忽略；旧 exe 也不会推该配置键，DLL 保持关，不读前文。
- 已知限制：32 位程序用官方 32 位 `wind_tsf_x86.dll`（本补丁不改），读不到前文，退回交替；各宿主程序（Chrome、Word、WPS、记事本……）能否读到前文**需实机逐个确认**。

### ② 两台电脑各写各的调序数据（坚果云同步）
- 位置：`<主码表所在文件夹>\调序数据\sheet_order-<电脑名>.tsv`（电脑名取环境变量 `COMPUTERNAME`），取代 `%APPDATA%\WindInput\data\sheet_order.tsv`。每台电脑**只写自己的文件**，读时合并别的电脑的文件。
- 合并规则：
  - **次数**：各台相加（本机次数 + 别的电脑的次数）。
  - **暂存调序、手动锁定**：按编码比最近一次操作时间（毫秒），**新的为准**；采纳别的电脑更新的状态时，本机的调序记录（shadow）同步跟上（`replace_pins`）；表格暂时读不出就先不采纳，下次通知再来。
  - **放弃 / 恢复开启前顺序**：记一条「方案 + 时间」，别的电脑读到后清掉该方案里更早的暂存与锁定（放弃后才有的操作不受影响；恢复还连整个方案的次数一起清）。
- 触发：**事件驱动，无轮询**。`sheet_reload_windows.rs` 把「调序数据」文件夹也登记进系统文件通知，坚果云把对方的文件同步过来就触发 `Msg::Retry`，`Worker::sync` 比一下修改时间 + 大小，没变的不读；另外在表格重新读取后（`Msg::Reloaded`）再试一次没采纳的。自己写文件也会来一次通知，但读到的别人的文件没变就什么都不做，**不会互相写来写去**。
- 写文件先写临时文件再改名；对方文件不以换行结尾（同步到一半）不读；文件名带空格、括号、「冲突」「conflict」的（坚果云冲突副本）不读。
- 旧文件自动迁移：第一次运行时若本机文件不存在，把旧位置 `sheet_order.tsv` 的内容带过去（旧记录用旧文件修改时间当操作时间），**旧文件原样留着**。找不到任何码表时仍用旧位置、不同步。
- 文件格式（新增）：`k 方案 编码 时间 锁定(0/1) 手动词 词…`（暂存；没有词 = 无暂存，兼当墓碑）、`x 方案 时间 全清(0/1)`（放弃/恢复）；`c`（本机次数）、`d`、`w` 仍只本机用；旧的 `l` / `p` 行能读不再写。
- **使用前提 / 注意**（必须告诉用户）：①**不要在两台电脑上同时点「保存调序到码表」**（同时改 xlsx，坚果云会生成冲突副本）；②两台电脑的码表文件夹路径要一样、都用坚果云同步、装同一版本；③电脑名不能相同；④两台电脑时钟相差大时，「最新操作」按各自时钟比。
- 已知取舍：别的电脑「清掉暂存」先到、表格改动后到时，本机顺序可能短暂回到旧表格顺序，表格重新读取后恢复；墓碑条目不清理（文件只会很慢地变大）。

### 验证
- 新增测试：`wind-punct` 引号判断 5 组、`wind-ipc` 尾巴编解码 1 组、`wind-coordinator` `quote_context_tests` 6 项、`sheet_order_tests::two_pcs` 8 项（次数相加、冲突副本过滤、不回写不循环、最新操作为准、放弃传播、半截文件不读、旧文件迁移、暂存顺序经表格传到另一台）。
- `CI=1 cargo test` 覆盖 `wind-coordinator` / `wind-config` / `wind-punct` / `wind-ipc` / `wind-bridge` / `wind-ui-types` / `wind-ui` / `wind-dict` / `wind-transform`，全过（`mode_comment_e2e_tests` 偶发失败，单独重跑通过）。两个补丁在干净 v0.136.0 上能套用且结果与工作树一致。云端构建 49698701778 成功（含 Windows 测试，C++ 的 DLL 也编译通过）。
- **DLL 与 Windows 专属代码（文件通知）本机无法编译或运行**，只经云端构建和一次独立通读检查；实际能否读到前文、两台电脑同步，**需实机确认**。

### 部署
- **要同时换 `wind_input.exe` 和 `wind_tsf.dll`**，然后**重启 Chrome 等已经加载过旧 DLL 的程序**（或注销重登）。不开「引号按前文判断左右」时 DLL 行为与 v37 相同。

---

## v37 变更（2026-12-14：词频排行收进「码表工具」；临时调序可累计永久次数；英文标点后切回中文）

**菜单**（都在「码表工具」）
- 「词频排行」从主菜单移到「其他」。
- 调序组新增勾选项「临时调序时累计永久次数」（`keys.sheet_temp_count`，默认关，id 164）。
- 其他组新增勾选项「英文标点后切回中文」（`input.auto_chinese_after_punct.enabled`，默认关，id 165）。

**临时调序时累计永久次数**
- 临时调序期间的上屏，除了照常做临时次序，另外给永久调序记一次数；**只记数，不调序、不写表格**。
- 切到永久调序后，**下次再打到该词时**按累计次数调整（不做切换瞬间的批量重排）。
- 做法：`coordinator/sheet_order.rs` 新增 `Msg::Count`，`Worker::used(.., adjust=false)` 记完数即返回。
- 本时段临时提前的词，打字时仍按临时次序出；计数按「编码 + 词」，与屏幕位置无关。

**英文标点后切回中文**
- 英文模式（半角或全角）下打触发字符：标点照常输出，随后切回中文（状态栏、提示同 Shift 切换）。
- 触发字符默认 `.,?:;`，在配置文件 `[input.auto_chinese_after_punct] chars` 里改，改后重启输入法服务。
- **不含 `!`**：Shift+数字键的符号（`! @ # $ % ^ & * ( )`）现有 DLL 在英文半角下不转发，写进 `chars` 也无效（用户选定：不改 DLL）。
- 小键盘的 `.` 不触发。
- 做法：开关打开时触发字符并入 `custom_en_punct_chars`（官方「DLL 吃键转发」机制，DLL 不改）；
  `message_handler.rs` 英文分支的两个出字出口经 `chinese_after_punct` 走 `handle_switch_mode_cased`，并在回包上带「已切到中文」。事件驱动，无定时器。
- 已知限制：开启后这几个键在英文模式下由输入法出字（不再原样透传给程序），个别终端/老程序里表现可能不同；打网址、小数、代码里的 `.` 也会切回，所以默认关。

**验证**：新增 3 个切换测试 + 临时调序端到端里加计数用例；`CI=1 cargo test -p wind-coordinator` 全过（单元测试 1587 项），`wind-config` / `wind-punct` / `wind-ui-types` / `wind-ui` / `wind-dict` 全过；两个补丁在干净 v0.136.0 上能套用。云端构建 49439755932 成功（含 Windows 测试与编译）。菜单显示、各程序里打标点后的实际切换需实机确认。

**部署**：只换 `wind_input.exe`（`wind_tsf.dll` 与 v36 相同）。

---

## v36 变更（2026-12-14：临时调序次数可调，菜单收进「码表工具」）

**需求**：临时调序原来写死「用 2 次才提前」，改成次数可设；例如设 1：输入 X 候选「ABC」，选「C」，再输 X 就是「CAB」，选一次立即首位。

**规则**
- 新配置 `keys.sheet_temp_hits`，**默认 1**；菜单可选 1 / 2 / 3 / 5（配置文件里写别的值按 1～99 取用）。
- 同一编码下某词本时段用满该次数就提到前面，多个词都满时最近用的在最前；常用单字、一简二简首选仍不动；清零、不写 Excel、不计永久调序等规则同 v35。
- **改次数立即生效**：已记的使用次数不丢，下次出候选就按新次数重算（例：某词已用 2 次，次数改 3 → 退回原位；改回 1 → 立即提前）。
- 误选一次就会调前（次数为 1 时），可用菜单「自动调序 → 结束本次临时调序」一键还原。

**菜单**：主菜单只留常用项——快捷加词...、自动调序（子菜单）、保存调序到码表（N 个）、撤销上次删除、词频排行；其余收进新子菜单「**码表工具**」：
- 调序：`临时调序次数`（子菜单 1/2/3/5，打勾当前值）、查看未保存的调序、放弃未保存的调序、恢复开启前顺序。
- 码表：打开主码表、打开待加词、黄行调序工具。
- 其他：快捷加词热键开关。
- 菜单 id：160～163 = 临时调序次数 1/2/3/5（`MenuCmd::SheetTempHits(i)`）；其余项 id 不变。

**做法**：`sheet_temp.rs` 去掉常量 `HITS`，`promote` / `is_hot` / `forget` 改带 `hits` 参数；`set_sheet_temp_hits` 写 `keys.sheet_temp_hits` 并刷新内存配置（没有重建、没有定时器）；`handle_menu.rs` 新增 `build_sheet_tools_menu`。

**验证**：新增 2 个单元测试（次数 1 的行为、改次数后按已记录重算）+ 1 个端到端（默认 1 次、改 3 再改回 1 立即生效、不写表格、不发永久调序）；原端到端测试显式设 2 次保持原意；`wind-coordinator` 单元测试 1583 通过，仅 `mode_comment_e2e_tests` 偶发 1 项失败（与本功能无关，单独跑 16 项全过）；`wind-config` / `wind-ui-types` / `wind-ui` 全过。两个补丁在干净 v0.136.0 上能套用。Windows 上的菜单显示与实际使用需实机确认。

**未做（等确认）**：①独立弹出的「码表工具」Win32 面板（本机无 Windows 目标，无法编译检查，先用子菜单承载）；②两台电脑各写各的调序数据文件（`sheet_order-电脑名.tsv` 放坚果云）及合并规则。

**部署**：只换 `wind_input.exe`。

---

## v35 变更（2026-12-14：新增临时调序）

**需求**：写某篇文章或某个时段里反复用的词临时提前，过后恢复原来的次序。

**菜单**：原「词频自动调序」改为子菜单「**自动调序**」：
- `关闭` / `永久调序`（原功能）/ `临时调序`，三选一。
- `临时调序清零时间`：停打 15 / **30（默认）** / 60 / 120 分钟、当天（第二天第一次打字时清零）。
- `结束本次临时调序`。

**临时调序规则**
- 同一编码下同一个词用 2 次即提到前面，最近用的在最前。
- 常用单字（开头连续的单字）和一简、二简首选不动；补全词、命令不参与。
- 清零：停打超过所选时间、跨天（选「当天」时）、重启、手动结束、切换模式。间隔从最后一次上屏算起，下次打字时先清零再出候选。
- 只在内存里：不写调序记录、不写 Excel、不计入「保存调序到码表（N 个）」和永久调序次数。
- 右键手动调序永久保留：调之前先撤掉该编码的临时次序，按原次序计算；之后本时段仍可再临时提前。
- 临时提到首位的词，菜单「置顶」仍可点。

**已知限制**：临时提到首位的词，「固定到第 N 位」里的第 1 位仍是灰的（用「置顶」即可）；对临时提前的词点「前移 / 后移」，是按它原来的位置移。

**做法**：新增 `coordinator/sheet_temp.rs`（`TempOrder`：按 (方案, 编码) 记次数与最近序号）；`build_candidates` 在出简让全之后叠加；`candidate_op_in` 开头调 `sheet_temp_yield`；没有定时器。配置 `keys.sheet_temp_sort`、`keys.sheet_temp_minutes`（0 = 当天），与 `keys.sheet_auto_sort` 互斥（两个都开时按永久）。菜单 id：145 永久调序、151 关闭、152 临时调序、153 结束本次、154～158 清零时间。

**验证**：新增 3 个单元测试 + 1 个端到端（数字键上屏两次后提前、不写记录和表格、手调不混入临时次序、结束后回到手调次序）；`wind-coordinator` 单元测试 1581 项连跑 6 次全过；全量（`CI=1`）3325 通过、4 项失败——都在 `mode_comment_e2e_tests`（与本功能无关的偶发项）；`wind-config` / `wind-dict` / `wind-store` / `wind-ui-types` / `wind-ui` / `wind-engine` 全过。两个补丁在干净 v0.136.0 上能套用。云端构建 49284658081 成功（含 Windows 测试与编译）。Windows 上的菜单显示与实际使用需实机确认。

**部署**：只换 `wind_input.exe`。

---

## v34 变更（2026-12-13：删除改回立即写入，菜单改名）

v33 未单独构建；v34 包含 v33 的内容，以本节为准。

- **右键删除**：当场隐藏并**立即写入 Excel**（表格被占用时等关闭后写）。「撤销上次删除」立即改回表格。
- 只有**调序**（右键调序、自动调序）暂存，手动保存。
- 菜单改名：148「**保存调序到码表（N 个）**」、149「**查看未保存的调序**」、150「**放弃未保存的调序**」。N = 调序未保存的编码个数。
- 放弃调序不影响已删除的词；删除时不顺带写回暂存的调序。
- 清单文件改为 `调序备份\未保存的调序.txt`，放弃前的存底为 `已放弃的调序-时间.txt`。
- 删词之后某编码的目标顺序已与表格一致时，自动从未保存列表去掉。

**做法**：`Msg::Delete` 直接调 `flush`；`flush` 里删除总是执行，排序只在 `requested`（点过保存）时执行；启动时有待删项也会重试。新增 `drop_settled`。

**验证**：端到端测试覆盖删除立即写、不带走暂存调序、放弃不恢复删除、撤销、批量保存；`wind-dict` / `wind-config` / `wind-store` 全量（`CI=1`）通过；`wind-coordinator` 全量 3324 通过、1 项失败——`mode_comment_e2e_tests`（与本功能无关）偶发，改动前的代码单独跑 10 次也失败 2 次。两个补丁在干净 v0.136.0 上能套用。云端构建 49232717698 成功（含 Windows 测试与编译）。表格被占用时的等待只能在 Windows 实机确认。

**部署**：只换 `wind_input.exe`。

---

## v33 变更（2026-12-13：调整先暂存，手动写回 Excel）

**需求**：调序结果先暂存在 `sheet_order.tsv`，调整满意后统一写回 Excel；写回不能卡顿。

**用法**
- 右键调序、右键删除、词频自动调序：当场生效，**不写 Excel**。
- 右键 **写回 Excel（N 处）**（菜单 148）：一次写完。N = 待写回的编码个数。
- **导出待写回清单**（149）：`调序备份\待写回清单.txt`（类型、编码、现在顺序、写回后顺序、待删词）。
- **放弃未写回的调整**（150）：回到表格顺序；丢掉前自动存一份 `已放弃清单-时间.txt`。
- 同一编码你在 Excel 里改过：以清风里的顺序为准，新增的词保留。
- 取消实时写回。

**其他行为**
- 「撤销上次删除」：还没写回的直接撤掉；已写回的立即改回表格。
- 「恢复开启前顺序」：撤掉未写回的顺序调整（待删的词保留），并立即按快照改回表格。
- 放弃的编码同时清掉锁定与累计次数。
- 删掉还没写回的词，用快捷加词再加会提示已存在；用「撤销上次删除」放回。

**做法**
- `Worker::flush` 只在 `requested`（点过写回，存 `sheet_order.tsv` 的 `w` 行）时执行。
- 自动调序用 `replace_pins`（`wind-store/shadow.rs`）写官方调序记录来生效；`pending.moved` 为空表示是自动写的，可继续调。
- 删除用 `remove_words` 整批一次读写；排序仍是 `reorder_sheet` 一次。写完、词库重读后按方案批量清记录。
- 写不进去的（公式、候选列不够、表格格式错）留着并提示，不再丢弃。

**注意**
- 自动调序固定的位置按表格词算：同一编码若有短语排在表格词前面，写回前可能被顶到后面。
- 有固定记录的编码，官方「出简让全」会让路，写回后恢复。

**性能**（7 万行模拟表，Linux 发布版）：读 0.26 秒；写回 1 处与 500 处相同，排序约 0.6 秒、删除约 0.6 秒。Windows 上未测。

**验证**：新增端到端测试（暂存不改文件、导出、放弃、批量写回、撤销、隐藏词不被放出）与批量删除测试；`wind-coordinator` / `wind-dict` / `wind-config` / `wind-store` 全量（`CI=1`）通过；两个补丁在干净 v0.136.0 上能套用。全量中 `schema_layer_reaches_ui_and_mode_wins_over_it`（与本功能无关）偶发失败过一次，单跑 3 次与重跑均通过。⚠ 菜单显示、记事本打开清单、表格占用判断需实机确认。

**部署**：只换 `wind_input.exe`。

---

## v32 变更（2026-12-13：词频调序加单字规则 + 补齐顶屏计数）

**起因**：开启词频自动调序后，常打的首选仍会被次选超过。原因是用标点等方式顶屏的词没有计次。

**调序规则**
1. 前面没有词组的单字是常用字：词组排不到它前面。
2. 前面有词组的单字是生僻字：它自己不因次数前移，后面的高频词组可以超过它。
3. 编码下没有单字时，词组之间按次数排。
4. 累计次数比前一个词多 3 次才超过它；够超过几个就一次移到位（v31 是一次一位）。
5. 常用单字之间按次数排。一简、二简首选固定；手动调过的编码锁定；右键手动调序不受以上限制。

次数按“编码 + 词”累计，只在开关打开时计数，不衰减，存 `sheet_order.tsv`，不写进 Excel。

**做法**
- `auto_step` 重写：先算词能走到的最靠前位置（开头连续单字之后），再逐个比较次数。
- 新增 `sheet_order_note_top`，接到标点顶屏（两处）、进模式顶屏、小键盘数字等字符顶屏。
- 出厂配置 `config.toml` 的 `sheet_auto_sort` 注释同步更新。

**注意**：v31 已累计的次数保留继续用；v31 已经排错的顺序不会自动改回，可右键调一次，或用「恢复开启前顺序」。

**验证**：新增单字规则单元测试与顶屏计数端到端测试（去掉计数调用后该测试失败）；`wind-coordinator` 全部、`wind-dict` / `wind-config` / `wind-store` 全部（`CI=1`）通过；两个补丁在干净 v0.136.0 上能套用。智能符号顶屏那一处没有单独的测试。云端构建 49194926031 成功（含 Windows 测试与编译）。⚠ 实际手感需实机确认。

**部署**：只换 `wind_input.exe`。

---

## v31 变更（2026-12-12：右键删除写回 Excel + 撤销）

**需求**：右键删除立即从码表删掉，后面的词左移；可撤销；菜单名改为“删除”。

**做法**
- 只有“编码就是当前输入”的码表词会写回（`is_table_word`）；补全词仍显示“在此编码下隐藏”，只隐藏不改表格。用户词、临时词、短语维持原样。
- `remove_word`：各工作表该编码行里的这个词都删掉，同一行后面的词（连同样式）左移；返回每个被删单元格的位置（表、行、格、样式）。`待加词.txt` 里同码同词的行一并删。
- 删除**不等 3 秒**，立即写；写完、词库重读后清掉官方隐藏记录。表格被占用时保留（`sheet_order.tsv` 的 `d` 行），关闭后重试。
- 删除记录：码表旁 `调序备份\已删除词.txt`。右键 **撤销上次删除**（菜单 id 147）按记录位置原样放回，可连续撤销。
- 删除热键（默认 `Ctrl+Shift+数字`）走同一条路，同样会改表格。

**注意**：v31 之前隐藏过的词不会自动从表格删除。撤销前如果手动改过那一行，词按原格号插回，位置以改后的行为准。

**验证**：写回 7 项、协调器 15 项（端到端含：删除 → 写回 → 重读 → 撤销回原位、补全词不改表格）；相关 crate 全量（`CI=1`）通过；两个补丁在干净 v0.136.0 上能套用。⚠ 菜单显示与“表格占用”判断只在 Windows 上生效，需实机确认。

**部署**：只换 `wind_input.exe`。

---

## v30 变更（2026-12-12：调序写回 Excel + 词频自动调序开关）

**需求**：右键调序结果写回主码表，清风后台直接写、打字不卡；打得多的词自动前移，做成开关，开启前先存快照，手动调整优先。

**做法**
- `wind-dict/src/sheet_order.rs`（新增）：只重写主表里涉及的行，单元格连样式（黄色底色）整个搬动；其他行、其他工作表、压缩包其他条目原样复制。其他表的词需要提前时复制进主表该编码行（原处保留，读取时去重）。先写 `.qf-reorder.tmp` 再改名；独占打开失败 = 被占用，什么都不改。
- `wind-coordinator/src/coordinator/sheet_order.rs`（新增）：按键线程只发一条通道消息；后台线程停手 3 秒后写回（一次性超时，无轮询）。右键 前移/后移/置顶/固定到第 N 位 → 写回 → 监视线程重读词库后清掉官方调序记录（shadow）。删除不写回。
- 词频自动调序（`keys.sheet_auto_sort`，默认关，菜单 id 145）：某词比前一个多用 3 次前移一位；手动调过的编码锁定（「恢复默认」解锁）；码长 ≤2 的首选不被挤掉；关着时不计数。计数、锁定、未写完内容存用户目录 `data/sheet_order.tsv`。
- 「恢复开启前顺序」（菜单 id 146）：按最近一次快照只还原词序，期间新加的词保留；同时关闭自动调序。
- 备份在表格旁 `调序备份\`：每天首次写入前一份（留 7），每次开启自动调序一份快照（留 5）。
- 表格被 Excel/WPS 占用：内容保留，表格所在文件夹有变动时（关闭表格）由监视线程触发重试。
- 接入点：`handle_candidate.rs`（`candidate_op_in` 末尾、`commit_selected_learn`、`commit_top_text`）、`sheet_reload_windows.rs`（Retry / Reloaded）、`handle_menu.rs`、`menu.rs`、`config`。

**注意**
- 只支持「编码 | 候选1 …」横排表；超过主表候选列数或单元格含公式的编码跳过并提示。
- 待加词、短语等不在表格里的词，调序只在清风内生效。
- v30 之前已做过的右键调序不会自动写回，对该编码再调一次即写回。
- 官方「码表调频」应保持关闭，否则会在表格顺序之上再排一次。

**验证**：`wind-dict` 写回 5 项；协调器单元 4 项 + 端到端 1 项（真实引擎加载 xlsx → 右键后移 → 写回 → 重读 → 清记录 → 自动调序）；`wind-dict` / `wind-config` / `wind-store` / `wind-coordinator` 全量（`CI=1`）通过；两个补丁在干净 v0.136.0 上能套用。7 万行表实测（Linux 发布版）读 0.27 秒、写回 0.93 秒。⚠ Windows 专有部分（监视线程、独占占用判断、菜单显示）本地无法编译/验证，需云端构建与实机确认。

**部署**：只换 `wind_input.exe`。
**回退**：`双击-还原原版.bat`，或回到 v29 提交；表格可用 `调序备份\` 里的文件覆盖回去。

---

## v29 变更（2026-12-09：横排序号用半角圆点）

**起因**：v28 横排去掉序号后面的「：」后，序号紧贴候选字、略显拥挤；改用小圆点作轻量分隔。
**做法**：`strip_index_colon` 改为 `colon_to_dot`（`coordinator.rs`）：横排且序号来自主题时，末尾的 `:` / `：` 换成半角 `.`（`1:` → `1.`），冒号之前有内容才换；竖排与用户自设 `index_labels` 不变。候选格子左右留白不动（3px）。只改 exe；王码界面包不变（仍 v13，主题里序号仍写 `1:`）。
**验证**：`colon_to_dot` 单测；`wind-coordinator` 全部（`CI=1`）通过；补丁在干净 v0.136.0 + DLL 补丁上能套用。⚠ 实际观感需实机看。
**回退**：`双击-还原原版.bat`；或回到 GitHub 上上一个提交（v28）。

---

## v28 变更（2026-12-09：候选横排改为全局开关 + 横排序号去冒号）

**起因**：v27 的「候选横排（王码）」是王码专用的独立开关（`ui.candidate.wangma_horizontal`），会覆盖设置页的排列与每页个数，两边不同步。实测还发现：方案自己单独设的排列（`schema_overrides\wubi86.toml` 里 `[candidate] layout = "vertical"`）优先于全局，开关因此不生效（改成跟随全局并「重启服务」后恢复）。
**做法**：①撤掉 `wangma_horizontal`、`apply_wangma_layout` 及相关配置键、预置项、测试。②右键菜单项改为「候选横排」（`MenuCmd::ToggleCandidateHorizontal`，id 仍为 144，所有主题可用），打勾 = 全局 `ui.candidate.layout == "horizontal"`；点击在 `horizontal` / `vertical` 间切换并写回用户配置、静默热重载。方案级排列优先于全局，所以切换后若 `schema_layout_intent() != Follow` 会弹提示，告诉用户改成「跟随全局」。③`resolve_index_label` 新增 `horizontal` 参数：横排且序号来自主题（用户自设的 `index_labels` 不动）时，`strip_index_colon` 去掉末尾 `:` / `：`（冒号前有内容才去）；`horizontal = !desired_orientation(state).vertical`，与实际下发给渲染端的方向同源。④「王」「清」的 `wangma-on/off.toml` 不再写 `layout` / `per_page`。
**取舍**：横竖排与每页个数不再随主题切换（王码、清风共用）；横排去冒号是全局规则，只影响序号带冒号的主题（目前只有王码），竖排不变。用户配置里残留的 `wangma_horizontal` 是未知键，被忽略，无害。
**验证**：新增 `strips_one_trailing_colon_only_when_something_precedes_it`；`wind-config` 800 项、`wind-coordinator` lib 1566 项与集成测试（`CI=1`，本机缺默认词库数据时会跳过，属环境原因）、菜单 id 往返测试通过；补丁在干净 v0.136.0 + 本补丁 + DLL 补丁上能套用。⚠ Windows 下菜单显示与横排实际效果需实机验。
**部署**：只换 `wind_input.exe`（DLL 同 v26）；王码界面包 v13（`wangma-on/off.toml` 变了：需重新运行安装脚本或把两份 toml 覆盖到配置目录里的 `wangma\`，才不会再被「王」「清」按钮改回排列）。
**回退**：`双击-还原原版.bat`；或回到 GitHub 上上一个提交（v27）。

---

## v27 变更（2026-12-09：右键菜单「候选横排（王码）」）

**需求**：王码主题能在横排、竖排之间由用户切换，并记住；开关放在状态条右键菜单、「主题」下面。
**做法**：新配置键 `ui.candidate.wangma_horizontal`（bool，默认 false）。`Config::apply_wangma_layout()` 由 `normalize()` 调用（所以「王」按钮 / Ctrl+Alt+W 的 `config import`、设置页保存、热重载都走它）：当 `ui.theme.name == "wangma"`（常量 `WANGMA_THEME_NAME`）时，把内存里的 `ui.candidate.layout` / `per_page` 覆盖为横排 7 / 竖排 10，不写回用户文件；其它主题不动。右键菜单新增 `MenuCmd::ToggleWangmaHorizontal`（id 144，打勾项，非王码主题置灰）→ `toggle_wangma_horizontal()`：写该键、`reload_user_config_quiet(true)`、弹提示。`data/config.toml` 补该键（预置文件须列全已登记键，有测试把关）。
**取舍**：不另做「王码横排」第二套主题；王码主题下设置页里的每页个数与手动 layout 会被覆盖（这是「记住」的代价，其它主题不受影响）。`ime.toggle` 的布局热键在王码主题下改的是文件值，重载后仍以开关为准。
**验证**：新增 `wangma_theme_layout_follows_the_remembered_switch`；`cargo test -p wind-config`（800 项）与菜单 id 往返测试通过；`wind-coordinator` Linux 下 `cargo check` 通过。⚠ Windows 下菜单实际显示与点击需实机验；横排下现有候选框图（按竖排画的）是否贴合需实机看。
**部署**：只需换 `wind_input.exe`（DLL 与 v26 相同，脚本会一并再换一次，无害）。王码界面包升到 v12（说明里补了用法）。
**回退**：`双击-还原原版.bat`，或 GitHub 上 v26 标签（推送后打）。

---

## v26 变更（2026-12-09：修复我爱打字网「极速战场」成绩为 0 / 时间异常）

**现象**：Chrome 里用清风打「极速战场」，榜单速度 0.00、用时 29946511:11.266；微软五笔、豆包正常。
**原因**（读站点 JS + 三个输入法的 keydown/keyup 日志推出）：站点对每个非组字状态的 `keyup` 都判一次「是否打完」，且没有防重入；`finish` 会执行 `time += Date.now() - start`，第二次执行时 `start` 已清零，于是把当前时间戳整个加进用时。清风的 TSF 组件（`wind_tsf.dll`）对「keydown 被它吃掉」的键，其 keyup 仍放行给网页，网页因此多收到一次真实 keyup → 判定两次。豆包、微软只有一次 keyup。官方设计如此（Rust 服务端看不到普通 keyup），不是 v25 前的补丁引入。
**做法**：新补丁 `patches/tsf-keyup-mirror.patch`（与 Excel 补丁无文件重叠，需两个都套）。新增纯逻辑头 `wind_tsf/include/KeyUpMirrorPolicy.h`：`KeyUpMirror` 按键记「keydown 最终是否被我们吃下」（最后一次写入为准；回放注入的 keydown 即 suppressed 会清标记），`OnTestKeyUp` / `OnKeyUp` 的末端：标记为真则 `*pfEaten = TRUE`。接线：`PassthroughNoter` 析构里记账；`KeyEventSink.h` 加成员与 `static_assert(kVkCapital == VK_CAPITAL)`。不镜像：纯修饰键、CapsLock（有自己的分支）、自注入 VK（`IsSelfInjectedVk`）、VK≥256。刻意**不**在 `ResetComposingState` 里清标记——空格/数字上屏会先收口、之后才到该键的 keyup，清了就白修。
**部署变化**：构建包除 `wind_input.exe` 还含 `wind_tsf.dll`（x64）。`install.ps1` 把它换进 `System32\IME\WindInput\wind_tsf.dll`（原版备份为 `wind_tsf.dll.原版-<版本>.bak`；被占用则改名让路）。**换完要重启 Chrome / 注销重登**才加载新 DLL。32 位 `wind_tsf_x86.dll` 不改。还原脚本同时还原 exe 与 DLL。
**验证**：新增 `wind_tsf/tests/key_up_mirror_test.cpp`（10 组，g++/MSVC 均通过，云端构建里用 MSVC 再跑一遍）；补丁在干净 v0.136.0 + Excel 补丁上 `git apply --check` 通过。⚠ **DLL 本身未在本地编译**（本地无 MSVC，MinGW 缺 TSF 头），以云端构建为准；`OnTestKeyUp` 对 Chrome 的实际效果需实机验。
**实机验证清单**：① 重新跑监听脚本，每个键应只有一次 keyup；② 极速战场成绩正常；③ 回归：Ctrl+Alt+I 加词、Shift 中英切换、数字键选词、空格上屏、Word / 记事本 / CAD。
**回退**：运行 `双击-还原原版.bat`；或用 GitHub 上的 v25 标签。

---

## v25 变更（2026-12-05：右键菜单打开主码表和黄行调序工具）

**需求**：用户自备的「黄行调序工具.exe」（排序并写回主码表）要能从清风右键菜单直接打开。
**做法**：「打开待加词」下面加 `打开主码表`（`MenuCmd::OpenMainSheet`，id 142，explorer 用默认程序打开）和 `黄行调序工具`（`OpenSheetSortTool`，id 143，运行目录设为工具所在文件夹）。默认路径 = 主码表文件夹下 `主码表-待加词\黄行调序工具.exe`；配置键 `keys.sheet_tool_path` 可改（留空用默认）。找不到文件时提示查找的路径。该工具是用户自己的文件，不在本仓库，也不随构建包提供。此前讨论的「整理表」方案不做。
**验证**：新增 `sort_tool_path_defaults_next_to_main_sheet_and_can_be_overridden`；其余见云端构建；实际启动需 Windows 实测。

---

## v24 变更（2026-12-05：右键菜单可开关快捷加词热键）

**需求**：能手动关闭快捷加词热键。
**做法**：新配置键 `keys.add_sheet_word_enabled`（默认 true，与组合键分开存，关掉再开不丢自定义组合）；`KeysConfig::active_add_sheet_word()` 供热键编译与系统全局热键注册共用；菜单「快捷加词...」上方加打勾项 `MenuCmd::ToggleSheetWordHotkey`（id 141），切换后写用户配置、重新注册全局热键、把热键表推给当前活跃客户端。组合键清空/none 时该项置灰显示「未设置」。关闭只停热键，菜单里的加词功能照常。
**验证**：新增 `add_sheet_word_switch_unbinds_without_losing_the_combo`；其余见云端构建；菜单打勾与开关效果需 Windows 实测。

---

## v23 变更（2026-12-05：热键改为系统全局，任何程序里选中即可加词）

**现象**：① 浏览器网页正文里按 `Ctrl+Alt+I` 无效（Word 正常）；② 连续用热键常提示「词库索引还在准备」。
**原因**：① 热键由输入法前端（TSF）接收，没有可输入焦点的地方按键到不了（按代码推断）；② 每次加词重建词库会清掉反查索引。

**做法**
- `build_global_hotkey_entries`（Windows）固定为 `keys.add_sheet_word` 注册系统全局热键（`RegisterHotKey`，事件驱动），不要求写进 `keys.global_hotkeys`；清空即不注册。原 TSF 路径保留（注册失败时在可输入处仍可用）。
- 取词：先合成 Ctrl+C 取选中文字；剪贴板序列号没变（没取到）则用剪贴板现有文字（用户先手动 Ctrl+C）。
- 热键与窗口共用 `add_sheet_words`：支持一次多个词；先等索引建好再加（会弹「正在准备词库」）；加了互斥锁串行处理。删除旧的单词版 `add_sheet_word` / `SheetWordOutcome`。
- 提示：单个词显示词与编码，多个词显示数量汇总。

**注意**：没选中任何内容时会把剪贴板里原有的汉字词加进去；在终端里没选中文字时，合成的 Ctrl+C 会中断正在运行的命令；热键被其他软件占用时全局注册失败（日志告警）。
**验证**：离线跑了分词、结果文字、提示文字三个单元测试和补丁套用检查；编译与其余测试见云端构建。各程序里的实际取词需在 Windows 上实测。

---

## v22 变更（2026-12-05：右键菜单「快捷加词」编辑框与「打开待加词」）

**需求**：右键菜单点「快捷加词」弹出编辑框，手动粘贴词后确认加入；一次可加多个词；菜单里能打开待加词文件删改。

**做法**
- 菜单（「词频排行」上方）：`快捷加词...`（`MenuCmd::QuickAddWord`，id 139）、`打开待加词`（`MenuCmd::OpenPendingWords`，id 140，记事本打开，没有就先建空文件）。
- 窗口 `coordinator/sheet_word_window.rs`：原生 Win32 控件（多行编辑框、确认、关闭、只读结果框），置顶、只开一个，独立线程跑消息循环；`Ctrl+Enter` = 确认，回车换行，Esc 关闭。Win32 接口在文件内直接声明，不新增依赖。
- 分词 `split_words`：换行、空白、中英文逗号与分号、顿号；同批重复只留一个。
- 批量 `add_sheet_words`：先确保反查索引已建好，逐词校验/取码/查重/追加，**整批只重建一次**词库，之后再把索引建回来。
- 结果：汇总数量并逐词列出；成功与已存在的词从编辑框清掉，失败的留下。
- `Ctrl+Alt+I` 的代码路径未改。

**验证**：离线完成分词与结果文字两个单元测试、窗口模块类型检查（桩依赖）、补丁可套到干净的 v0.136.0。完整编译与其余测试见本版云端构建；窗口外观与在窗口里用本输入法打字需在 Windows 上实测。

---

## v21 变更（2026-12-05：修复 Ctrl+Alt+I 按了没反应）

**现象**：v20 里按 `Ctrl+Alt+I` 没有任何提示。**原因**：热键命中后，协调器先用 `BoundAction::parse` 解析动作名，只认 `BoundAction::DISPATCH_ACTIONS` 白名单里的动词；`add_sheet_word` 当时只加进了 `dispatch_hotkey` 的 match，没登记白名单，被判成「未启用」，热键被静默忽略。
**修复**：把 `add_sheet_word` 加入 `DISPATCH_ACTIONS`（`config.rs`），并补测试：`config_bound_action_chinese_only_tests`（给新动词表态：两种中英态都生效）、`hotkey_tests`（动词表加一项；新增 `add_sheet_word_action_parses_as_an_enabled_bound_action` 回归测试）。
**移植要点**：新增一个热键动词必须同时登记三处：`DISPATCH_ACTIONS`、`dispatch_hotkey` 的 match 臂、`Compiler::compile` 里的固定字段（并给 `chinese_only` 测试表态）。

---

## v20 变更（2026-12-05：新增「快捷加词到 Excel 码表」）

选中一个词按 **Ctrl+Alt+I**，不用打开又大又慢的 Excel，就把词加进码表；之后在 Excel 里点一次宏并入。

**输入法端**（`keys.add_sheet_word`，默认 `ctrl+alt+i`，清空 / `none` 不绑；两种中英态都响应）：
1. 后台线程先等 Ctrl/Alt/Shift 松开，再合成 `Ctrl+C`，用剪贴板序列号是否变化判断复制成功（没选中文字时剪贴板原封不动），读出文字后还原原来的剪贴板文本（原来为空或非文本则不动）。
2. 校验：单个词、全汉字、2–10 字。按方案 `[[encoder.rules]]` 取码（`EngineManager::encode_word`，五笔 86 词组规则，单字码取自已加载的码表）。
3. 查重：`word_codes_in`（反查索引来自引擎当前加载的**全部**词库，即所有工作表与待加词本身），该编码下已有这个词就提示「已存在」并跳过；索引未就绪时提示稍后再试。
4. 追加一行 `编码<Tab>词` 到 Excel 同文件夹的 `待加词.txt`，随即 `reload_sheet_schema` 重建方案词库，词立即可打，排在同编码已有候选之后（待加词条权重 1，表格候选权重 10→1）；toast 回显「已加入：词 编码」。
5. 方案文件 `install/wubi86.schema.toml` 新增第二个词库 `wubi86_pending`（`待加词.txt`）；`install.ps1` 在 Excel 旁自动建空文件。待加词文件也纳入文件变更通知（`sheet_dict_sources` 同时返回表格与 `待加词.txt`），宏清空它时输入法自动重读，无轮询。

**Excel 端**：宏 `并入待加词`（`并入待加词-v23.bas`，导入到宏所在的工作簿 / 个人宏工作簿）：读 `待加词.txt`；对所有 A1 为「编码」的工作表再查一遍重复；该编码行已存在 → 写在这一行最后一个候选的后一格；行不存在 → 主码表最后一行新增；新写入单元格填充黄色；候选格已满的词保留在文件里；不自动保存，用户检查后自己 Ctrl+S。

**文件改动**：新增 `wind-coordinator/src/coordinator/sheet_word.rs`（+tests）；`wind-dict/src/sheet_source.rs`（`PENDING_WORDS_FILE`、`parse_pending_words`、`pending_to_rime_text`）与 `codetable.rs::read_source`（待加词转 rime 文本，文件不存在按空处理）；`wind-engine/src/manager.rs`（`sheet_dict_sources` 纳入待加词，`sheet_caches_fresh` 只核对表格）；`wind-config`（`keys.add_sheet_word`、schema、热键编译、测试）；`coordinator.rs`（`dispatch_hotkey` 加 `add_sheet_word` 臂）；`data/config.toml`。
**已知局限**：靠合成 Ctrl+C 取词，少数不支持复制的程序取不到；原剪贴板为空或非文本时，选中的词会留在剪贴板里；只支持码表方案、Windows。
**移植要点**：官方若调整 `dispatch_hotkey`、`word_codes_in` / `encode_word` 签名或 `sheet_dict_sources`，同步修改；热键走 `keys.add_sheet_word` 标量字段，不经 `key_actions`。
**测试与官方守门清单**：`ci.ps1 test` 新增整套 `cargo test -p wind-config`（首次跑出官方「资源层枚举点」守门测试 `resource_layer_gates` 的清单需 +1，`manager.rs` 的 `join("schemas")` 13 → 14，补丁已改并登记说明）、`wind-coordinator sheet_word`。
**验证**：见本版云端构建结果。VBA 宏无法在云端测试，以用户 Excel 实测为准。

---

## v19 变更（2026-12-04：移植到官方 v0.136.0）

**基线**：官方 v0.135.0 → **v0.136.0**。功能不变（含 v18 词频排行），补丁在新源码上只有 2 处需手工合并：

- `wind-engine/src/manager.rs`：官方把 `ensure_loaded` 里读配置的写法改成 `self.codetable_base()` / `self.mix_base()`（不再直接锁 `codetable` / `mix`）。`build_engine_now` 同步改用这两个函数；`ensure_loaded` 仍只调用 `build_engine_now`。
- `data/config.toml`：官方改写了 `[stats]` 里 `speed_factor` 的注释，`word_freq = false` 仍加在该节末尾（`speed_factor` 之后）。
- 其余文件自动套上；`wind-ui/src/lib.rs` 里 `pub mod word_freq_window;` 经 rustfmt 归位。菜单 id 138 在新版仍未被占用（官方用到 137）；`PARSE_SEMANTICS_VERSION` 官方仍为 6，我们仍为 7。

**验证**：见本版云端构建结果（`ci.ps1 test` 与 `wind_input.exe` 编译）。王码经典界面 v11 无需改动。

---

## v18 变更（2026-12-04：新增「词频排行」）

托盘/主菜单新增「词频排行」（位于「词库管理」之前），点开一个自绘小窗，按次数从高到低列出输入过的中文词，条形做行底色。

- **只统计中文词**：整段文字全是汉字、长度 2–20 字、且来自候选上屏（`CommitSource::Candidate`）；不记单字、不记编码、不分类、不分时间段、不设排除应用。
- **录制开关默认关闭**（配置 `stats.word_freq = false`，窗口标题栏上的开关可切换）；一键清空带确认；数据只存本机 `data/stats/word_freq.tsv`（`次数<TAB>词`，不参与同步）；导出 CSV 到桌面 `清风词频-YYYYMMDD-HHMMSS.csv`（BOM + 排名,词,次数）。
- **事件驱动**：内存计数，累计 50 次或退出时写盘，无定时器；窗口为快照，不实时刷新；仅 Windows。
- 窗口 380×545（行高 22，前 50 名，可滚轮滚动，标题栏含「共 N 词」、开关、导出、清空、×）。
- 新增文件：`wind-store/src/word_freq.rs`（+tests）、`wind-ui-types/src/word_freq.rs`、`wind-ui/src/word_freq_window.rs`（+tests）、`wind-coordinator/src/coordinator/word_freq_ui.rs`（+tests）。
- 改官方文件：`config.rs` / `config_schema.rs` / `data/config.toml`（`stats.word_freq`）、`command.rs`（`ShowWordFreq`/`HideWordFreq`）、`event.rs`（`WordFreqAction`）、`menu.rs`（`MenuCmd::OpenWordFreq`，菜单 id 138，`to_menu_id`/`from_menu_id` 两处）、`handle_menu.rs`、`coordinator.rs`（字段、`record_commit_ks` 里调用 `record_word_freq`、退出时 flush、事件分发）、`wind-ui/src/manager.rs`、`input_diag_hud.rs`（5 个辅助函数改 `pub(crate)`）、`manager_menu_id_tests.rs`、`wind-store/lib.rs` 与 AGENTS.md。
- 移植要点：官方若新增 `MenuCmd`，取新的未用 id；官方若改 `StatsConfig` 或 `UiCommand`/`UiEvent` 枚举，同步补我们的变体/字段。
- **验证**：本机无法编译，靠云端 `ci.ps1 test`；窗口为自绘，首版可能需要 2–3 轮视觉调整。

---

## v17 变更（2026-12-02：移植到官方 v0.135.0）

**基线**：官方 v0.133.0 → **v0.135.0**。功能不变（Excel 码表、多工作表合并、自动重载、经典状态条及其后续各项），
只是把补丁合到新源码上。补丁里 5 个文件有 7 处与官方改动相邻，手工合并：

- `wind-dict/src/cache_fp.rs`：官方解析语义版本仍为 6，我们的 7（多工作表合并）照旧加在其后。
- `wind-dict/src/codetable.rs`：`scan_weight_stats` 改用 `read_source`（表格词库走 xlsx 转文本）。
- `wind-engine/src/manager.rs`：新增 `sheet_dict_sources` / `reload_sheet_schema` / `rebuild_schema_live` /
  `sheet_caches_fresh`，并把 `ensure_loaded` 里建引擎的配置收集抽成 `build_engine_now`。
  官方此间把「词组分词」开关改为读 `english_settings_of(ENGLISH_SCHEMA)`，`build_engine_now` 同步跟进。
- `wind-theme`：官方把解析测试挪到 `resolve_tests.rs`，经典状态条的解析测试随之放进去。
- `wind-ui`：官方把 toolbar 的测试挪到 `toolbar_cell_anchor_tests.rs`，经典状态条的测试放到该文件末尾；
  `set_theme` 的改动照旧。

**验证**：云端 `ci.ps1 test` 全部通过（wind-dict / wind-engine sheet_watch、sheet_reload / wind-theme toolbar /
wind-ui toolbar），`wind_input.exe` 编译通过。王码经典界面 v11 无需改动（主题格式与配置项在新版未变）。

---

## v16 变更（2026-11-30：状态条字号可由主题设置）

**需求**：王码界面 v10 把状态条整体放大约 1.2 倍——格子 24→28，格里的字和图标也要跟着放大。
原先格内字号写死 15px（`Toolbar::FONT_PX`），主题只能放大格子。

**做法**：
- `wind-theme`：`[toolbar]` 新增 `font_size`（逻辑像素），解析到 `RvViews.toolbar_font_size`；未配 = None。单测补「未配 = None、18 = 18」。
- `wind-ui/src/toolbar.rs`：`ToolbarDims.font_size` + `font_px()`（未配 / 非正 / 非数 = 15，否则限 8～48）；
  `set_theme` 末尾按 `font_px() × scale` 重设字号，`ensure_scale`（换屏换 DPI）同样改用 `font_px()`。
  图标边长本来就按实测字高算（`font_h × 0.8`），随之放大；无方块中英格宽按实测字宽，也随之变宽。
  设置端预览仍用默认 15。新增单测 `toolbar_font_px_from_theme_value`。

---

## v15 变更（2026-11-30：经典状态条可去掉拖动竖杠）

**需求**：王码界面 v9 去掉状态条最前面的两道拖动竖杠（主题 `[toolbar] grip_width = 0`）。

**做法**：`wind-ui/src/toolbar.rs` 的 `paint_toolbar_classic` 画拖动柄竖条前判断拖动区宽、高都大于 0，
否则不画（原先无条件画，宽 0 时竖条会压到首格上）。拖动区为空时 `grip_region` 本来就返回 `None`，
即没有鼠标拖动区——状态条不能用鼠标拖动，这是主题选择的代价。新增单测 `classic_zero_grip_draws_no_bars`。

---

## v14 变更（2026-11-29：经典状态条可不画方块图标）

**需求**：王码界面 v5——状态条首格不画白底方块，中文态只写「中」，英文态写「英」（大写锁定写「A」），
黑字、工具栏常规字号；末尾「清」按钮去掉（改用快捷键切换，纯主题 / 配置侧）。

**做法**（只动界面，Excel 码表功能不变）：
- `wind-theme`：`[toolbar]` 新增 `classic_icon`（bool，None / true = 画方块，原行为）；
  `false` 解析到 `RvViews.toolbar_classic_no_icon`。单测补「未配 = 画、false = 不画」。
- `wind-ui/src/toolbar.rs`：`ToolbarDims.classic_no_icon`；`render` 无方块时用常规字号量
  「标题」与「状态字」取较宽者定格宽（中英切换格子不跳）；`toolbar_frame_classic` 无方块时中英格宽 =
  `2×内边距 + 字宽`，至少一个普通格；`paint_toolbar_classic` 加参数 `no_icon`，为真时整格居中写一段字：
  中文态写标题（标题空则写状态字），否则写状态字，颜色 `skin.fg`。**有方块的画法一行未改**。
  新增单测 `classic_no_icon_mode_cell_is_plain_width`。

主题侧（`王码经典界面-v5`，独立交付）：`classic_title = "中"`、`classic_icon = false`、
`[behavior] pager_align = "right"`；切王码时 `min_window_width_vertical = 180`、`per_page = 10`，
切回恢复 0 / 7；状态条去掉「清」；安装脚本用 `config set keys.key_actions '<JSON>'` 写入
Ctrl+Alt+Q（导入 wangma-off.toml）/ Ctrl+Alt+W（导入 wangma-on.toml），卸载写 `{}`。
注意：`config import` 会把表拆成逐键导入，`keys.key_actions.<键>` 不是登记键会使整份导入失败，
所以快捷键只能 `config set` 整份写。

---

## v13 变更（2026-11-29：经典状态条，配合「王码经典界面」主题）

**需求**：王码 / 念青五笔那样的状态条——Windows 经典立体凸起按钮，首格「图标 + 输入法名」
（用户定名「清风五笔」），后面月亮（全/半角）、「。，」（标点）、键盘（软键盘）。
只在王码主题下生效，点「清」切回清风主题即恢复原样。

**做法**（只动界面两处，Excel 码表功能不变）：
- `wind-theme`：`[toolbar]` 新增 `classic`（bool）与 `classic_title`（字符串），解析到
  `RvViews.toolbar_classic` / `toolbar_classic_title`；未配 = 关，行为不变。附单测。
- `wind-ui/src/toolbar.rs`：`ToolbarDims.classic`；`Toolbar.classic_title`；`render` 在
  `classic && 横条` 时改走新增的 `toolbar_frame_classic`（中英格按「内边距 + 方块 + 间隔 + 标题」
  拉宽，其余格不变，`bar_layout_lens` 变长排布）与 `paint_toolbar_classic`（每格立体边：凸起=左上
  高光 / 右下暗边 + 内层阴影，激活格凹下；中英格 = 白底凹边方块里一个字——中文态取标题首字（蓝，
  `toolbar_mode_chinese_bg`），否则取协调器的状态字如「英」（灰）——加 12px 标题；拖动柄 = 两道凸起
  竖条；不画悬停）。**原扁平画法一行未改**；纵条、设置端预览仍走扁平画法。附 4 个单测（变长排布、
  只拉宽中英格、宽格随 DPI 缩放、mock 后端整条绘制 + 立体边像素）。
- `patches/ci.ps1`：测试步骤加 `cargo test -p wind-theme --lib toolbar` 与 `-p wind-ui --lib toolbar`。

主题侧（`王码经典界面-v3`，独立交付）：`[toolbar] classic = true`、`classic_title = "清风五笔"`、
条高 / 格宽 24；「王」开关同时把状态条顺序设成 `mode, full_width, punct, soft_keyboard, custom:qingfeng`，
「清」恢复出厂顺序 + 「王」「清」两格。旧程序不认 `classic`，照旧画扁平状态条。

**移植要点**：上游若重写 `toolbar.rs` 的排布 / 绘制（`bar_layout`、`toolbar_frame`、`paint_toolbar`），
按上述两个新函数 + `render` 分叉重接即可；`Cell`、`ToolbarAction`、`draw_svg_icon` 与四个 SVG 常量是依赖点。

---

## v12 变更（2026-11-29：一个 Excel 里多个工作表合并）

**需求**：同一个码表 Excel 里可以再建第 2、3……张工作表，格式与「词库全表」一样
（A 列「编码」，B 列起「候选1、候选2…」）。**同一编码下，第 2 张表的候选接在第 1 张的候选后面**，
第 3 张再接在第 2 张后面，顺着往下排（第 1 张是 1～5，第 2 张就是 6、7…）。

**用户确认的规则**：
1. **哪些表参与合并**：主表（规则不变：第一个按表头认出「编码 + 候选」的可见工作表）**之后**的可见工作表里，
   表头编码列文字与主表相同（都叫「编码」，前后空格不计）、且权重列有无与主表一致的，按标签页从左到右依次合并。
   候选列个数、表头里的序号（写「候选1…」还是「候选11…」）都不要求一致——顺序只看列的位置和工作表的位置。
   「修改记录」的编码列叫「原编码」，自然排除。主表是按内容推断出来的（无表头）时不合并其他表。
2. **排序**：名次跨表接着数，权重仍是 `11 − 名次`、最低 1（只有一张表时与原来逐字节一致）。连起来超过 10 个时，
   第 10 个起权重都是 1，先后靠「同权按出现顺序」：渲染时主表在前、各表依次在后，解析器
   （`sort_by(weight 降, order 升)`）、wdat 缓存与候选排序（`better`：weight → base_order → natural_order）
   都按出现顺序排同权条目。已有端到端测试覆盖（12 个候选，走内存与 wdat+mmap 两条路径）。
   （曾考虑的另一做法是把权重放大成 `31 − 名次`，打字效果相同，但单表时权重会变、与宏导出不再一致，未采用。）
3. **重复词**：第 2 张起，与前面已有的「同码同词」完全相同的跳过，不占名次。主表内部不去重（保证单表结果不变）。
4. **只在后面工作表出现的编码**：照常收录（名次从 1 起，即权重 10）。
5. **隐藏工作表**：跳过（规则不变）。工作表张数不限。

**代码改动**（只在 wind-dict，自动重载不用改——改哪张表都是保存同一个文件）：
- `sheet_source.rs`：新增 `pick_tables()`（主表 + 要合并的表）、`extract_all()`（跨表名次 + 去重 + 每表统计 `SheetCount`）；
  `pick_table()` / `extract_entries()` 保留为单表的薄封装；`to_rime_text()` 改用多表接口，日志逐表记表名、列号、
  收录条数、跳过的重复条数（不记词条内容）；3 个新单元测试。
- `tests/sheet_dict.rs`：新增多工作表端到端测试 `xlsx_later_sheets_append_after_main_sheet`。
- `cache_fp.rs`：`PARSE_SEMANTICS_VERSION` 6 → 7（防止「先在旧版下加了第 2 张表、再升级」时复用只含第 1 张的旧缓存）。
  代价：升级后首次启动所有词库缓存重建一次。

**验证状态**：选表、合并、权重、渲染这部分逻辑已在本机单独编译，11 个单元测试全过；用用户真实表格
（39.6 万行、11.66 万条）回归：单表输出与旧规则**逐条一致**；模拟加第 2 张表，合并结果符合上述规则。
补丁可干净套用到原版 0.133.0，`rustfmt --check` 通过。完整编译与 `ci.ps1 test` 以云端构建为准。

**用法**：在「词库全表」后面新建工作表（名字随意），第一行复制「词库全表」的表头，往下填编码和候选即可。
不想让某张表生效时，把它隐藏，或把它的 A1 改成别的字。

---

## v11 变更（2026-11-29：移植到官方 0.133.0）

功能与设计约束（第 3 节）不变，只按 0.133.0 的代码结构做了适配：

| 项 | v10（0.124.x） | v11（0.133.0） |
|---|---|---|
| 词条转义函数 | `wind_store::wdict::escape_text_field` | `wind_wdict::escape_text_field`（上游拆出 `wind-wdict` crate，wind-dict 直接依赖它；仍与解析侧 `unescape_text_field` 互逆） |
| 方案里写绝对路径 | 本补丁在 `resolve_dict_file_in` 开头加判断 | **上游已自带**（为「用户分库」加的），本补丁不再改这个函数 |
| 已加载方案列表 | 新增 `loaded_schema_ids()` | 改用上游已有的 `loaded_schemas()`，不再新增 |
| 重载后「再建一遍」的判据 | `cache_is_fresh(槽位)` | 上游缓存改为**内容寻址**（文件名带指纹，重建写新文件、不覆盖旧引擎正映射的那份），槽位文件本身恒不存在。改为判「当前指纹对应的缓存文件是否已落盘」（`resolve_slot_fp` + `slot_content_path`）；正常情况第一遍就落盘，不再白建两遍 |
| 原位替换 | 直接放入新引擎 | 上游新增引擎代次 `engines_gen`、闲置淘汰（`LoadedEngine.last_used`）、用户分库指纹（`user_dicts_seen`）。替换照 `ensure_loaded` 的规矩：构建前记代次，构建期间或替换前别处失效过就丢弃结果、改由下次取用时懒加载；放入时包成 `LoadedEngine` 并登记用户分库指纹；活跃方案替换后调 `warm_disabled_dicts_async` |
| `build_engine_now` | 从 `ensure_loaded` 抽出 | 同样抽出；新版 `build_engine` 多了 `pinyin_hint / correction / misread` 三个参数，一并搬入 |
| 线程挂载点 | 紧接后台预热线程之后 | 同；在新增的「闲置清扫」`spawn_idle_sweeper()` 之前 |
| 集成测试 `sheet_dict.rs` | 断言槽位 `wdat` 文件存在 | 按内容寻址改为断言指纹文件存在，并断言走 mmap |
| 用户版 `wubi86.schema.toml` | 删 3 个附加词库 | 0.133 内置方案多了「白霜高频补充」，**4 个附加词库全删**；文件开头加 `dictionary_dirs = []`，关掉 0.133 新增的「目录自动发现词库」 |

**新版已知但不处理**：设置程序新增的「系统词库查看」（`manager/dict_view.rs`）只读文本词库，
Excel 码表在那里显示为空，不影响打字（用户确认暂不做）。

**验证状态**：补丁可干净套用到原版 0.133.0；`rustfmt --check` 通过；新代码引用的全部符号已逐个
核对存在且签名一致；`sheet_watch` 5 个单元测试已单独编译通过。**完整编译与 `ci.ps1 test` 须以云端
构建为准**（编写环境离线，取不到依赖）。

---

## 0. 基线信息

| 项 | 值 |
|---|---|
| 上游仓库 | https://github.com/huanfeng/WindInput |
| 开发基线 | **v11：官方 `0.133.0` 源码包**（`docs/VERSION` = `0.133.0`）；v10 及以前：`main` 分支 `df6f966`（`0.124.1-beta`） |
| 已验证可直接套用补丁的版本 | v11 补丁：`0.133.0`。（v10 补丁：`v0.124.0`、`df6f966`，不能用于 0.133） |
| 涉及模块 | 仅 Rust 核心服务 `wind_input.exe`（包名 `wind_service`；crate `wind-dict`、`wind-engine`、`wind-coordinator`）；TSF 组件、设置程序、安装器均不涉及 |
| 平台 | 只需要 Windows x64 版本 |
| 修改日期 | 2026-10-04（Excel 读取）；2026-10-05（绝对路径 + 保存后自动重载；v6 改为系统通知，不轮询）；2026-11-29（v11 移植到 0.133.0） |

---

## 1. 需求

用户自己维护一份五笔 86 码表 Excel 文件（「小兵五笔86（完整）vN.xlsx」），以前要用 Excel 宏
「导出码表TXT」先导出成 `wubi86_jidian.dict.yaml`，再让输入法读取。
**目标：输入法直接读取 Excel 文件**，省掉中间的导出步骤。

**v5 追加的两项需求**：
- 表格固定放在用户自己的文件夹：`C:\协同文件\09 码表\清风输入法\小兵五笔86（完整）.xlsx`
  （该文件夹由同步盘管理），方案里直接写这个**完整路径**；
- 在 Excel 里**保存后自动生效**，不需要重启服务、切方案或运行任何脚本；
  且不能明显占用内存/CPU（用户明确关心这一点）。
- **用户明确要求事件驱动、不接受定时轮询**：v5 曾用「每 2 秒查一次修改时间」，用户不接受；
  比选手动触发 / 定时轮询 / 打字时检查 / 系统通知 / Excel 宏推送 / 通知+兜底六种方案后，
  用户选定**系统文件变动通知**，并确认以「每次启动时的内容指纹校验」作为漏通知的兜底。
  **移植时不得改回轮询。**

### 1.1 用户的 Excel 格式（真实样本，务必兼容）

工作簿有两个工作表：

**工作表 1「词库全表」**（97,790 行数据 + 1 行表头）——**一码多词横排**格式：

| 编码 | 候选1 | 候选2 | 候选3 | 候选4 | 候选5 | 候选6 | … | 候选10 |
|---|---|---|---|---|---|---|---|---|
| a | 工 | 七 | 戈 | 弋 | 廿 | | | |
| aa | 式 | 戒 | | | | | | |
| aaaa | 工 | 恭恭敬敬 | 花花草草 | 劳斯莱斯 | | | | |
| aaad | 工期 | | | | | | | |

- 每个编码只占一行，没有重复编码；候选从左到右连续填写，没有中间留空。
- 所有单元格都是文本，没有权重列。

**工作表 2「修改记录」**（1,896 行）——修订日志，表头是
`原编码 | 原词条 | 原位置 | 改为 | 正确词编码 | 正确词位置／删除后该编码候选 | 处理方式 | 批次`。
**这张表绝不能读进词库**（它的表头也能被识别成「编码 + 词条」，这是一个陷阱）。

### 1.2 期望输出（与旧的宏导出结果逐字节一致）

宏导出的 `wubi86_jidian.dict.yaml` 格式如下（每行 `编码⇥词条⇥权重`）：

```
---
name: wubi86_jidian
version: "2026-10-05"
columns:
  - code
  - text
  - weight
...
a	工	10
a	七	9
a	戈	8
a	弋	7
a	廿	6
aa	式	10
aa	戒	9
```

**权重规则**：同一编码下，第 k 个候选（从 1 数起）的权重为 `11 − k`，即 10、9、8…，最低 1。
共 116,322 条。

---

## 2. 项目里词库的加载链路（改动前）

1. 方案文件 `data/schemas/wubi86.schema.toml` 的 `[[dictionaries]]` 声明词库，
   `path = "wubi86/wubi86_jidian.dict.yaml"`，`type = "rime_codetable"`。
2. `wind-engine/src/manager.rs` 用 `resolve_dict_file()` 把相对路径解析成绝对路径
   （用户目录 `%APPDATA%\WindInput\schemas\` 优先于安装目录 `data\schemas\`），**对文件名不做任何假设**。
3. 加载入口 `wind-dict/src/cached.rs` 的 `CachedDict::load_at_with()`：
   - 用 `cache_fp.rs` 对**源文件字节**算内容指纹，判断 `.wdat` 缓存是否新鲜；
   - 不新鲜就调 `CodetableDict::load()` 解析源文件，写出 `.wdat`，再 mmap 打开。
4. 真正的文本解析在 `wind-dict/src/codetable.rs`，**有 4 个入口各自 `fs::read_to_string(path)` 读源文件**：
   - `CodetableDict::load_impl()` —— 主加载
   - `scan_weight_values()` —— 方案级权重归一化取数
   - `scan_weight_stats()` —— 权重体检
   - `parse_rime_entries_parallel()` —— 大词库并行解析

---

## 3. 设计（移植时不得改变的约束）

### 3.1 核心思路：把表格转成 rime 文本，交回原解析器

**不另写一套词库解析。** 新模块 `sheet_source.rs` 只负责把 Excel 读出来，渲染成与
`.dict.yaml` 逐字等价的文本：

```
# Rime dictionary（由表格词库自动转换，仅存在于内存）
# 来源：<文件名> / <工作表名>
---
name: "<文件名去扩展名>"
version: "sheet"
columns:
  - code
  - text
  - weight
...
# no comment
a	工	10
a	七	9
…
```

然后 `codetable.rs` 的 4 个入口都改成经由一个 `read_source(path)` 读源文件：表格走转换，其余照旧读文本。
这样列判定、权重诊断、反转义、wdat 缓存、权重归一化**全部原样复用**。

- `columns:` 显式声明列序，避免原解析器去猜列。
- 正文首行 `# no comment` 是 librime 的指令：其后以 `#` 开头的行按**数据**读（表格里没有「注释行」，
  每一行都是数据；否则以 `#` 开头的词条会被吞掉）。
- 词条文本用 `wind_wdict::escape_text_field` 转义（它与解析侧的 `wind_wdict::unescape_text_field` 互逆；
  0.124 时代写作 `wind_store::wdict::…`，是同一个函数的别名）。以函数参数注入，`sheet_source.rs` 本身不依赖它。

### 3.2 缓存失效：无需任何额外机制

`cache_fp.rs` 按源文件**字节**算指纹，Excel 一保存字节就变，下次加载自动重建 `.wdat`。
缓存命中时完全不读 Excel，所以转换耗时（约 1 秒，11.6 万条）只在表格改动后的首次加载发生。

### 3.3 不引入新的第三方依赖

xlsx = zip 包 + XML。用到的两个库**都已经在工作区 `Cargo.lock` 里**：

- `zip = "2"`（wind-transfer、wind-webdata 在用）—— 开启 `default-features = false, features = ["deflate"]`
- `roxmltree = "0.20"`（SVG 渲染链在用）

没有用 `calamine` 等完整表格库：会带来新依赖树；而 xlsx 的结构很规整，200 行代码就能读。
**代价**：不支持老式 `.xls`（BIFF 二进制）、WPS `.et`、`.ods`——这些格式会给出明确报错，提示「另存为 .xlsx」。

### 3.4 工作表与列的选取规则

1. **工作表**：按标签页顺序，取**第一个**能识别出「编码列 + 至少一个词条列」的**可见**工作表为主表。
   先按表头找（所有工作表都找一遍），都没有表头再按内容推断。隐藏工作表跳过。
   → 用户表格里「词库全表」在前，「修改记录」被忽略。
   **v12**：主表之后、表头编码列与主表同名且权重列有无相同的工作表，按标签页顺序接在主表后面合并
   （`pick_tables`，详见最上面 v12 变更）。
2. **表头识别**（前 20 行内，首个同时有编码和词条角色的行）。单元格去空格/括号后小写，按顺序判定：
   - 含 `权重/词频/字频/频率/频度/排序/优先/weight/freq/rank` → 权重列（**先判**，因为「词频」含「词」）
   - 含 `编码/代码/码/code/key` → 编码列（取第一个）
   - 含 `词条/词组/词语/字词/文字/汉字/文本/候选/text/word/phrase/字/词` → 词条列（**全部收下**，按列号排序）
3. **无表头时按内容推断**（采样前 2000 个非空行）：
   - 编码列：≥90% 的值是「纯 ASCII、无空白、含字母、≤32 字节」，且过半行有值；
   - 词条列：以非 ASCII 字符为主（≥50%），至少有一列过半行有值；横排表靠后的候选列大多是空的，不要求过半；
   - 权重列：≥90% 是整数、过半行有值。
4. **两种排法**：「一行一词」（`编码 | 词条 | 权重`）和「一码多词横排」（`编码 | 候选1 | … | 候选N`）都支持。
   横排时每行按词条列**从左到右**展开成多条。

### 3.5 权重规则

- 有权重列：原样使用（非整数也照传，由原解析器计入「异常权重」诊断）。
- 无权重列：**同一编码按展开顺序**依次给 10、9、8…，最低 1。
  - 空单元格不占名次（删掉中间一个候选，后面的自动顶上，不会断档）。
  - 同一编码分散在多行时，名次接着数。
  - **v12**：多工作表合并时名次**跨表**接着数；第 2 张起与前面「同码同词」重复的跳过、不占名次；
    排到 1 以后同为 1，靠出现顺序（主表在前）保持先后。

### 3.6 单元格读取细节

- 共享字符串（`t="s"`）、内联字符串（`inlineStr`）、公式字符串结果（`str`）、数值、布尔都支持；错误值（`#N/A`）当空。
- 富文本按段拼接；拼音注音 `<rPh>` 排除。
- OOXML 转义 `_xHHHH_`（如 `_x000D_`）解码。
- 整数值的数值单元格去掉小数部分（`10.0` → `10`）。
- 行号/列号以 `r` 属性为准（Excel 会省略空单元格）。
- 关系目标支持相对路径（`worksheets/sheet1.xml`，基于 `xl/`）和包内绝对路径（`/xl/...`）。
- 编码去首尾空白；词条只去 `\r` 和首尾换行，内部空格保留。编码含制表符/换行的行跳过并告警。

### 3.7 日志

只在 `info!` 里记录文件路径、工作表名、列号、条目数，**不得记录词条内容**（项目日志规范的硬约束）。

### 3.8 方案里用完整路径引用表格

`EngineManager::resolve_dict_file_in()` 对**绝对路径原样返回**，不参与「用户目录 / 定制层 / 安装目录」的分层覆盖。
0.124 时由本补丁加这个判断；**0.133 起上游已自带**（为「用户分库」加的），本补丁不再改动该函数。
移植到更新版本时只需确认这个判断仍在。

缓存命名空间（`cache_ns::schema_namespace`）对不在 `schemas` 下的路径取父目录名，
`C:\协同文件\09 码表\清风输入法\x.xlsx` 的缓存落在 `<缓存根>\清风输入法\x.wdat`，无需改动。

### 3.9 保存后自动重新加载（系统通知，不轮询）

**机制**：

1. 协调器生产构造器 `Coordinator::new`（`construct.rs`，仅桌面版）在 Windows 上调用
   `sheet_reload_windows::spawn()`，启动后台线程 `sheet-dict-watch`：
   - 启动时算一次要盯的表格：`EngineManager::sheet_dict_sources()`（可切换方案 + 已加载方案，
     含混输成员；只含 `.xlsx/.xlsm`，文本词库不受影响）。**清单为空则线程立即退出**；
   - 对各表格的父文件夹调用 `FindFirstChangeNotificationW`（不含子文件夹，
     过滤 `LAST_WRITE | FILE_NAME | SIZE`），然后阻塞在 `WaitForMultipleObjects(INFINITE)`——**平时零 CPU、零检查**；
   - 收到通知后 `FindNextChangeNotification` 重新登记，并以 1 秒超时继续等待，直到**静默 1 秒**
     （`sheet_watch::QUIET_MS`），把 Excel/WPS「写临时文件再改名」、同步盘回写的一串通知合并为一次；
   - 用 `sheet_watch::ChangeTracker` 比对表格的修改时间 + 大小（一次文件属性查询，不打开文件）。
     同文件夹里其他文件（如 Excel 的 `~$` 锁文件）引起的通知到此为止；首次见到只记基线；文件暂时缺失跳过。
2. 表格真变了，且引用它的方案**已加载** → `EngineManager::reload_sheet_schema(id)`；未加载的方案不动
   （下次加载时缓存指纹校验会读到新内容）：
   - **先在后台建好新引擎，再原位替换**（`rebuild_schema_live`）：构建期间旧引擎照常服务；
     持有与 `ensure_loaded` 同一把 single-flight 构建锁，替换空档里的按键线程会等锁后命中新引擎；
   - 新引擎建不出来（主词库读取失败 → `build_engine` 返回 `None`）时**保留旧引擎**并告警；
   - 替换前调用 `invalidate_schema()` 清派生缓存并摘掉捧着旧成员的混输方案；
   - 与 `ensure_loaded` 同一套代次规矩：构建前记 `engines_gen`，构建期间或替换前别处失效过
     （改了设置、方案文件等）就丢弃这次结果，改由下次取用时懒加载，避免放入按旧配置建的引擎；
   - 0.133 起缓存是内容寻址的（文件名带指纹），重建写**新文件**，不覆盖旧引擎正映射的那份，第一遍
     通常就能落盘并 mmap。万一没落盘（缓存目录写失败、解析期间表格又被保存 → 本次退化为常驻内存），
     替换后检查「当前指纹对应的缓存文件是否存在」，**不存在就再建一遍**，让内存回到 mmap 水平。
3. 重建完调用 `Coordinator::prewarm_indexes()`，把反查索引等派生数据在后台建好。
4. **兜底**：漏通知（个别同步软件的特殊替换方式、网络盘）时，服务下次启动按源文件内容指纹
   （`cache_fp`）校验缓存，内容一变必定重读。
5. 「盯哪些文件」只在启动时算一次；改了方案文件里的路径需重启服务。表格所在文件夹启动时必须存在。

**开销**：平时为零（线程阻塞在系统等待上）；保存后后台解析一次表格（11.6 万条约 1 秒，偶尔两次），
内存在替换完成后回到原水平。

---

## 4. 修改清单

| 文件 | 改动 |
|---|---|
| `wind_input/crates/wind-dict/src/sheet_source.rs` | **新增**（约 1100 行，含 12 个单元测试）。表格读取 + 列判定 + 多工作表合并（v12）+ 渲染 rime 文本 |
| `wind_input/crates/wind-dict/src/cache_fp.rs` | v12：`PARSE_SEMANTICS_VERSION` 6 → 7 |
| `wind_input/crates/wind-dict/src/codetable.rs` | 新增 `read_source()`；4 处 `fs::read_to_string(path)?` 改成 `read_source(path)?` |
| `wind_input/crates/wind-dict/src/lib.rs` | 加一行 `pub mod sheet_source;` |
| `wind_input/crates/wind-dict/Cargo.toml` | 加 `zip`、`roxmltree` 两个依赖 |
| `wind_input/Cargo.lock` | `wind-dict` 的依赖列表加 `"roxmltree"`、`"zip"` 两行（两个包本身已在锁文件里） |
| `wind_input/crates/wind-dict/tests/sheet_dict.rs` | **新增**集成测试：现场写出一个横排 xlsx，走 `CodetableDict::load` / `CachedDict::load_at` / `scan_weight_stats` 三条真实路径；另测 `.xls` 报错（v11：缓存断言按内容寻址改写） |
| `wind_input/crates/wind-engine/src/manager.rs` | 从 `ensure_loaded` 抽出 `build_engine_now`；新增 `sheet_dict_sources`、`reload_sheet_schema`、`rebuild_schema_live`、`sheet_caches_fresh`（v11：绝对路径上游已自带；已加载列表用上游 `loaded_schemas`） |
| `wind_input/crates/wind-engine/src/sheet_watch.rs` | **新增** `ChangeTracker`（收到通知后比对修改时间 + 大小）、`watch_dirs`、`QUIET_MS`，5 个单元测试 |
| `wind_input/crates/wind-engine/src/lib.rs` | 加 `pub mod sheet_watch;` |
| `wind_input/crates/wind-engine/Cargo.toml` | dev-dependencies 加 `zip`（测试里写 xlsx）；`Cargo.lock` 的 wind-engine 依赖列表加 `"zip"` |
| `wind_input/crates/wind-engine/tests/sheet_reload.rs` | **新增**集成测试：绝对路径方案 → 改表格重载生效 → 坏文件保留旧词库 → 修好再生效 |
| `wind_input/crates/wind-coordinator/src/sheet_reload_windows.rs` | **新增**（仅 Windows）系统文件变动通知线程 |
| `wind_input/crates/wind-coordinator/src/lib.rs` | `#[cfg(all(windows, feature = "desktop-ui"))] mod sheet_reload_windows;` |
| `wind_input/crates/wind-coordinator/src/construct.rs` | `Coordinator::new` 里 `#[cfg(windows)] crate::sheet_reload_windows::spawn(&coordinator);`（紧接后台预热线程之后、闲置清扫之前） |
| `docs/architecture/rime-dict-loading.md` | 补「表格词库」一段说明 |
| `docs/architecture/user-override.md` | 资源矩阵的词库一行加 `*.xlsx` |

### 4.1 `codetable.rs` 的接入代码（全部改动就这些）

```rust
/// 读取词库源文件的全文（rime 文本）。
///
/// 表格词库（`.xlsx` / `.xlsm`）先经 [`crate::sheet_source`] 转换成等价的 rime 文本，
/// 其余一律按 UTF-8 文本读取。**本文件内所有解析入口都必须经由这里读源文件**——
/// 漏掉一处，那条路径（如权重归一化扫描）对表格词库就会读出乱码或报错。
fn read_source(path: &Path) -> anyhow::Result<String> {
    if crate::sheet_source::is_sheet_path(path) {
        return Ok(crate::sheet_source::to_rime_text(
            path,
            wind_wdict::escape_text_field, // 0.124 时代为 wind_store::wdict::escape_text_field
        )?);
    }
    Ok(fs::read_to_string(path)?)
}
```

然后把文件里 4 处 `let content = fs::read_to_string(path)?;` 改成 `let content = read_source(path)?;`。

### 4.2 `Cargo.toml`（wind-dict）

```toml
# 表格词库（.xlsx）：xlsx = zip 包 + XML。两者均已在工作区锁文件中（zip 供 wind-transfer、
# roxmltree 供 SVG 渲染链），这里不引入任何新的第三方 crate。
zip = { version = "2", default-features = false, features = ["deflate"] }
roxmltree = "0.20"
```

### 4.3 `sheet_source.rs` 的对外接口

```rust
pub fn is_sheet_path(path: &Path) -> bool;            // 按扩展名：xlsx/xlsm（可读），xls/xlsb/et/ods（认得但报错）
pub fn to_rime_text(path: &Path, escape_text: fn(&str) -> String) -> io::Result<String>;
// 内部分层（均为 pub，便于测试）：
pub fn read_workbook(path) -> io::Result<Vec<Sheet>>;  // zip + XML → 各可见工作表的二维字符串表
pub fn pick_table(&[Sheet]) -> Option<Table>;          // 选工作表 + 判定 Layout { code, texts: Vec<usize>, weight }
pub fn extract_entries(&Table) -> Vec<Entry>;          // 展开横排、生成权重
pub fn render_rime(name, source_file, sheet, &[Entry], escape) -> String;
```

---

## 5. 使用方法（用户侧配置）

主词库换成 Excel 不改内置方案，而是用项目自带的「用户目录同名文件整体覆盖」机制：

1. 表格放在用户自己的文件夹：`C:\协同文件\09 码表\清风输入法\小兵五笔86（完整）.xlsx`。
2. 把 `install\wubi86.schema.toml` 放到用户配置目录的 `schemas\` 下
   （标准安装为 `%APPDATA%\WindInput\schemas\wubi86.schema.toml`；替换脚本会自动判断便携版与自定义数据目录）。
   它是内置方案的副本，只改了主词库一项：
   ```toml
   [[dictionaries]]
   id = "wubi86_main"
   label = "小兵五笔86（Excel）"
   path = 'C:\协同文件\09 码表\清风输入法\小兵五笔86（完整）.xlsx'   # 单引号：TOML 字面量，反斜杠原样
   type = "rime_codetable"
   default = true
   base_order = 0
   ```
   （`schema_overrides/` 里的词库项只接受 `enabled` 字段，改不了 `path`，所以必须整份覆盖方案文件。）
   **用户版方案只加载主码表这一个词库**（v10，用户明确决定）：不加载内置的扩展词库、Emoji、行政区域
   三个附加词库（v11：0.133 内置方案新增的「白霜高频补充」同样不加，共删 4 个）。用户的理由：附加词库的权重（扩展词库多在 950 左右）与主码表（10、9、8…）不在同一量级，
   混在一起会打乱候选顺序；需要其中的词时，用户自己加进主码表。**以后移植、升级时都不要再加回这三个词库。**
   做法是在用户版方案里直接删掉这三个 `[[dictionaries]]` 段（不是设 `default_enabled = false`），
   防止设置页的开关（`schema_overrides` 的 `enabled`）把它们重新打开。词库文件本身不删不改。
   v11 起文件**最前面**另写一行 `dictionary_dirs = []`：关掉 0.133 新增的「目录自动发现词库」
   （否则主词库目录下 `ext/` 里的 `.dict.yaml` 会被自动登记成扩展库，可在设置页打开）。
3. 之后直接在 Excel 里编辑、保存，一两秒内自动生效。改了方案文件本身（如换路径）需重启服务。

---

## 6. 在新版本上重新实现的步骤（给 AI 的操作指引）

### 6.0 教训：以**用户安装的正式版**为基线核对

v6 的补丁基于开发版 `df6f966` 编写，能干净套到 `v0.124.0` 上，却在云端编译时报错：新代码调用的
`warm_disabled_dicts_async` 只存在于开发版。**「补丁能套上」不等于「能编译」**——补丁里新增的代码引用的
函数、字段，必须在目标版本里逐一确认存在（v7 已去掉该调用）。移植到新版本时同理：先在目标标签上
`git apply`，再用 `grep` 核对新代码引用的每个 `self.xxx` / 类型 / 模块是否存在，最后以云端编译为准。

### 6.1 先试直接套补丁

```bash
cd WindInput                         # 新版本源码根目录
git apply --check path/to/excel-codetable.patch && git apply path/to/excel-codetable.patch
```

能套上就跳到 6.3 验证。

### 6.2 套不上时手工移植

1. **原样复制** `sheet_source.rs` 和 `tests/sheet_dict.rs`（从补丁里取出），它们是自包含的。
2. 在 `wind-dict/src/lib.rs` 加 `pub mod sheet_source;`。
3. 在 `wind-dict/Cargo.toml` 加两个依赖（见 4.2）。如果新版本的 `Cargo.lock` 里已经没有
   `zip` 2.x 或 `roxmltree` 0.20，就用锁文件里现有的版本号（API 基本稳定），或让 cargo 正常解析。
4. **找出新版本里所有读取词库源文件的位置**——这一步决定成败：
   ```bash
   grep -rn "read_to_string\|File::open" wind_input/crates/wind-dict/src/codetable.rs
   grep -rn "CodetableDict::load\|scan_weight\|parse_rime_entries" wind_input/crates --include=*.rs
   ```
   凡是读 `[[dictionaries]]` 词库源文件**正文**的地方，都要改成经由 `read_source()`。
   上游若把解析拆到了新文件、或新增了解析入口，也要一并接上。
   以下几处**不用改**（读表格时安全退化，不影响功能）：
   - `wind-engine/src/manager.rs` 的 `read_dict_head()`：只读 YAML 头取 `name:`，遇到二进制直接返回空；
   - `wind-engine/src/manager.rs` 的 `rime_source_paths()`：只对 `rime_pinyin` 类型展开 `import_tables`；
   - `wind-reverse/src/lib.rs` 的注释库读取：表格不声明 `comment` 列，判定为「无注释」。
5. 检查以下机制在新版本里没有变（变了就要相应调整）：
   - `cached.rs` 的缓存有效性仍是按**源文件内容指纹**（`cache_fp`）判断；
   - `resolve_dict_file()` 仍不限定扩展名；
   - `wdat_sibling()` 对非 `.yaml` 结尾的路径返回 `None`（表格词库不会误入 wdat-only 分支）；
   - 解析器仍认 `columns:` 声明和 `# no comment` 指令；
   - `wind_wdict::escape_text_field` 仍存在（若改名，换成新的「词条文本转义」函数，必须与解析侧的反转义互逆）；
   - `resolve_dict_file_in` 仍对绝对路径原样返回（0.133 起上游自带）；
   - 缓存仍是内容寻址（`cache_fp::resolve_slot_fp` / `slot_content_path`）——`sheet_caches_fresh` 依赖它；
   - `ensure_loaded` 的代次 / `LoadedEngine` / 用户分库指纹若有变，`rebuild_schema_live` 的放入步骤要同步。
6. **自动重载的移植要点**（必须保持「系统通知、不轮询」）：
   - `ensure_loaded` 里「收集全局配置 + 调 `build_engine`」那段若有变化，`build_engine_now` 要跟着同步——
     两处必须用同一套参数构建；
   - 上游若新增了「方案失效时要清的缓存」，`invalidate_schema` 里会有，`rebuild_schema_live` 调的就是它，自动覆盖；
   - 后台线程挂在 `Coordinator::new`（桌面版生产构造器）里，紧挨着「后台预热」那个线程之后；
   - 若上游升级了 `windows` crate 版本，核对 `FindFirstChangeNotificationW` / `WaitForMultipleObjects`
     的签名（0.58：返回 `Result<HANDLE>` / `WAIT_EVENT`，`BOOL` 参数传 `BOOL(0)`）；所需 feature
     `Win32_Storage_FileSystem`、`Win32_System_Threading`、`Win32_Foundation` 工作区已开启。
7. 若上游以后自己实现了表格词库支持或词库热重载，优先用上游的，本补丁相应部分作废。

### 6.3 验证（缺一不可）

```bash
cd wind_input
cargo test -p wind-dict                      # 含 sheet_source 单元测试 + sheet_dict 集成测试
cargo test -p wind-engine --lib sheet_watch  # 自动重载判定
cargo test -p wind-engine --test sheet_reload  # 原位替换 / 失败保留旧词库 / 绝对路径
cargo fmt                                    # 项目强制要求
```

**用真实表格做对照**：把用户的 xlsx 转换结果与宏导出的 `.dict.yaml` 正文比对，必须逐字节一致
（本次基线结果：116,322 条完全一致）。可在测试或临时程序里调用：

```rust
let text = wind_dict::sheet_source::to_rime_text(path, wind_wdict::escape_text_field)?;
// 取 "# no comment\n" 之后的正文，与 .dict.yaml 中 "..." 行之后的正文比较
```

### 6.4 改动输出语义时

如果修改了列选取、权重生成、转义等**影响输出内容**的逻辑，必须把 `wind-dict/src/cache_fp.rs`
里的 `PARSE_SEMANTICS_VERSION` 加 1，否则用户机器上的旧 `.wdat` 缓存会被静默复用。

---

## 7. 构建与部署（不重装、只换一个文件）

本功能只改动 `wind_input.exe`。作者的完整安装包里，设置程序 `wind_setting.exe` 来自作者的**私有仓库**，
自己构建的安装包会缺少设置程序，所以采用**只替换核心程序**的方式：

1. 构建：用本构建包的 `.github/workflows/build.yml`（测试与打包的具体命令在 `patches/ci.ps1`，
   以后增删测试/安装文件只改它，因为 GitHub 网页上传会跳过 `.github` 文件夹），在 GitHub 的 Windows 构建机上
   （`windows-2022`，原生 MSVC，与官方同一套工具链）检出官方指定标签 → 套补丁 → 写入版本号 →
   `patches/ci.ps1 test`（wind-dict 全部测试 + wind-engine 的 sheet_watch / sheet_reload）→ `cargo build --release -p wind_service`（`RUSTFLAGS=-C target-feature=+crt-static`）。
   - **不要用 Linux 交叉编译**：项目文档明确说明交叉编译的产物在部分宿主里有兼容问题。
   - 构建所用的标签**必须与已安装版本一致**：核心程序与 TSF 组件、设置程序之间有通讯协议。
2. 部署：`install\install.ps1`（双击 `双击-替换核心程序.bat`）
   - 自动定位安装目录（运行中的进程 → 卸载注册表 → `C:\Program Files\WindInput`）；
   - 核对版本号，不一致时警告；
   - 备份原版为 `wind_input.exe.原版-<版本>.bak`；
   - 运行中的 exe 先改名让路再复制（Windows 允许改名但不允许覆盖在用文件），然后结束旧进程，
     TSF 组件会在下次打字时自动拉起新程序；
   - 自动判断用户配置目录（便携版 `安装目录\userdata`；`%LOCALAPPDATA%\WindInput\datadir.conf` 指定的目录；
     否则 `%APPDATA%\WindInput`），放置用户版 `wubi86.schema.toml`；
   - 从方案文件里读出表格路径，检查文件是否存在。
   - 安装目录自动找不到时（非默认位置），弹出文件夹选择框让用户选。
3. 还原：`双击-还原原版.bat`（同时删除用户版方案文件，因为原版程序读不了 .xlsx）。
4. 官方发布新版本后：先装官方新版本 → 用新标签重新跑一次构建 → 再替换。
   如果补丁套不上，构建会在「套用 Excel 码表补丁」一步报错，这时让 AI 按第 6 节移植。

---

## 8. 已知局限

- 只支持 `.xlsx` / `.xlsm`；`.xls` / `.et` / `.ods` 需另存为 `.xlsx`。
- 设置程序的「系统词库查看」（0.133 新增）看不到 Excel 码表的内容（显示为空），不影响打字。
- 主表是第一个能识别的工作表。如果以后在「词库全表」前面插入了另一张带「编码/词条」表头的工作表，
  它会变成主表——保持「词库全表」在最前面即可。v12 起，排在主表后面、表头 A 列也叫「编码」的可见工作表都会合并进来；
  草稿表想不生效，就隐藏它或改掉它的 A1。
- 方案文件里的 Excel 路径和文件名是固定的；想保留版本，改之前另存一份备份，平时始终编辑同一个文件。
- 自动重载只针对表格词库；文本词库仍是重启服务 / 切方案生效。改了方案文件本身（如 path）也需要重启服务。
- 自动重载在保存后约 2 秒生效（静默 1 秒 + 解析约 1 秒）。依赖系统文件通知：网络盘或个别同步软件
  可能漏通知，此时下次启动（开机/重启服务）时由内容指纹校验兜底读到新内容。
- 用户版 `wubi86.schema.toml` 是内置方案的整份副本：官方以后若修改内置五笔方案（如编码规则），
  需要拿新版内置文件重新做一次「只改主词库 path」的副本。

---

## 9. 一句话提示词（升级时直接发给 AI）

> 这是清风输入法 vX.Y.Z 的源码和《Excel码表功能-修改说明》。请按说明在这个版本上重新实现
> Excel 码表读取（含多工作表合并）、完整路径引用、保存后自动重载三项功能：先尝试套用 `patches/excel-codetable.patch`，套不上就按第 6 节手工移植，
> 遵守第 3 节的设计约束；完成后跑 `patches/ci.ps1` 里列出的测试，并更新构建包里的补丁文件。
