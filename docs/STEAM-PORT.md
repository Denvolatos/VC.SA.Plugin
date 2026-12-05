# Steam 版移植说明

本文记录 `steam-support` 分支为什么这样改、每个地址从哪里来，方便核对和后续维护。所有地址均写成"相对 0x400000 的虚拟地址"。

## 一、原版插件在 Steam 版上崩溃的原因

现象：把无名汉化组 2024-06 发布的 `wm_vcchs.asi` / `wm_sachs.asi` 放进 Steam 版游戏目录，ASI 加载器报 `error 1114`（DLL 初始化失败），随后游戏在 `gta-vc.exe+0x25655D` 崩溃。

原因有三层：

1. **发布包按 1.0 版编译**。提交 `7abff93a` 给 plugin-sdk 加了 `PLUGIN_SGV_10EN` / `PLUGIN_SGV_10US` 编译定义，发布包是用这一版代码编译的。之后的提交 `275e1af` 去掉了这个定义，但只改这一点仍然不够。
2. **plugin-sdk 中游戏函数的地址只有 1.0 版**。例如 `CSprite2d::CSprite2d()` 写死为 `0x578A60`。插件的全局对象 `CSprite2d ChsSprite` 在 DLL 加载时就调用构造函数，在 Steam 版上跳到了错误位置，导致 DLL 初始化失败；崩溃前已经打上的部分补丁随后让游戏在 `0x65655D` 崩溃。
3. **最新源码强制依赖 GInput**。`FontPatch::Init()` 第一步检查 `GInputVC.asi` / `GInputSA.asi`，找不到就直接返回，不打任何补丁（菜单仍是英文）。而 GInput（2016 年版本）在 Steam 版上会在菜单流程中调用 `NtTerminateProcess`，让游戏无声退出。

## 二、罪恶都市（Steam 版）

Steam 版 exe 带有 Steam DRM 外壳（`.bind` 节），代码在运行时才解开，基址固定为 0x400000。核实方法：不加载插件启动游戏，转储 0x400000–0xA30000 的内存，再逐个反汇编确认函数开头和行为。plugin-sdk 中已有 520 对"1.0 ↔ Steam"地址，用来推算各区段的偏移，再到内存中核实。

| 符号 | 1.0 | Steam | 核实依据 |
|---|---|---|---|
| CSprite2d::DrawRect | 0x577B00 | 0x5779F0 | 函数开头 |
| CSprite2d::RenderVertexBuffer | 0x5787E0 | 0x5786D0 | 调用 RwRenderStateSet(9, 2) 后提交顶点 |
| CSprite2d::AddToBuffer | 0x578830 | 0x578720 | 函数开头 |
| CSprite2d::SetTexture | 0x5789B0 | 0x5788A0 | 函数开头 |
| CSprite2d::Delete | 0x578A20 | 0x578910 | 检查贴图后调用 RwTextureDestroy |
| CSprite2d::~CSprite2d | 0x578A40 | 0x578930 | 同上，返回 this |
| CSprite2d::CSprite2d | 0x578A60 | 0x578950 | `mov eax, ecx` 起始 |
| CTxdStore::AddRef | 0x580A60 | 0x580890 | 偏移 -0x1D0 区段，函数开头 |
| CTxdStore::PopCurrentTxd | 0x580AA0 | 0x5808D0 | 同上 |
| CTxdStore::PushCurrentTxd | 0x580AC0 | 0x5808F0 | 同上 |
| CTxdStore::SetCurrentTxd | 0x580AD0 | 0x580900 | 同上 |
| CTxdStore::LoadTxd | 0x580CD0 | 0x580B00 | 同上 |
| CTxdStore::FindTxdSlot | 0x580D70 | 0x580BA0 | 同上 |
| CTxdStore::RemoveTxdSlot | 0x580E90 | 0x580CC0 | 同上 |
| CTxdStore::AddTxdSlot | 0x580F00 | 0x580D30 | 同上 |
| RwRenderStateSet | 0x649BA0 | 0x648B50 | 被 RenderVertexBuffer 以参数 (9, 2) 调用 |
| RsGlobal | 0x9B48D8 | 0x9B38E0 | 内存中 appName 指向 "GTA: Vice City"，宽高为当前分辨率 |
| CFont::ParseToken(4 参数) | 0x550510 | 0x550400 | 按 `~x~` 字母分支设置颜色（不使用 GInput 时用） |
| CSprite2d::SetRenderState | 0x577B90 | 0x577A80 | 调用 RwRenderStateSet(1, raster)（不使用 GInput 时用） |

插件自身（`FontPatch.cpp`）原有的 `GLOBAL_ADDRESS_BY_VERSION(1.0, 1.1, Steam)` 三元地址保持不变。

另外两个与汉化无关、但会影响游玩的问题由安装程序处理：

- 首次运行（文档中没有 `gta_vc.set`）时报 "Cannot find 640x480 video mode"：安装 SilentPatch DDraw 组件。
- 不设置 640×480 兼容标记时游戏启动后无声退出：安装程序写入 `HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers`。
- 帧率过高时退出游戏卡在退出画面：安装 SilentPatchVC。

## 三、圣安地列斯（Steam 2014-12-01 版，newsteam r2）

识别：PE 时间戳 0x547CD2E9，映像大小 0x985000，`0x858D51` 处为 `33 F6 39 35`（与 SilentPatch 的判断相同）。该 exe 没有 DRM 外壳，但启用了 ASLR（DllCharacteristics 0x8140），因此所有地址都在运行时按 `GetModuleHandle(NULL) - 0x400000 + 地址` 换算。注意：plugin-sdk 的版本识别会把它误判为 1.0（`0x401000` 处的字节恰好相同），所以插件不依赖该识别。

r2 是重新编译的版本，函数位置与 1.0 差别很大，没有统一偏移。核实方法：对磁盘上的 exe 做静态反汇编，从字符串引用（如 "font1"、"MODELS\\FONTS.TXD"、"AMERICAN.GXT"、"skins\\%s.bmp"）和调用关系出发逐个定位；CFont 的函数在 1.0 与 r2 中排列顺序一致，可按顺序和函数大小对齐后再逐个核实。

### 全局变量

| 符号 | 1.0 | r2 | 核实依据 |
|---|---|---|---|
| CFont 变量块（m_Color、m_Scale、对齐、换行宽度、字体样式等） | 0xC71A60… | +0x605D8 | SetScale/SetColor/SetWrapx 等 15 个设置函数写入的地址逐个对应 |
| CFont::Sprite | 0xC71AD0 | 0xCD20A8 | 字体初始化中对 "font2"/"font1" 调用 SetTexture |
| CFont::m_nExtraFontSymbolId | 0xC71A54 | 0xCD1C54 | ParseToken 写入 1–13 |
| CFont::m_bNewLine | 0xC71A55 | 0xCD1C55 | ParseToken 的 `~n~` 分支写入 1 |
| CFont::m_FontBuffer / 迭代指针 | 0xC716B0 / 0xC716A8 | 0xCD1C58 / 0xCD1C50 | RenderFontBuffer 开头的比较与遍历 |
| CFont 渲染状态 | 0xC71AA0 | 0xCD2078 | RenderFontBuffer 中的结构复制 |
| gFontData | 0xC718B0 | 0xCD1E58 | 字符宽度函数，结构大小 0xD2 |
| 按键图标数组基址 | — | 0xCD1FFC | PrintChar 中按 `0xCD1FFC + id*4` 取精灵 |
| CTheScripts::IntroTextLines | 0xA913E8 | 0xB08D40 | 脚本字符宽度函数，每条 0x44 字节 |
| CTheScripts::NumberOfIntroTextLinesThisFrame | 0xA44B68 | 0xABC4D8 | 同上 |
| RwEngineInstance | 0xC97B24 | 0xD23664 | 多处 `mov eax,[RwEngineInstance]; call [eax+0x20]` |
| RsGlobal | 0xC17040 | 0xCA3DAC | 字体初始化与 PrintChar 读取屏幕宽高（+4/+8） |

### 函数

| 符号 | 1.0 | r2 | 核实依据 |
|---|---|---|---|
| CFont::ParseToken | 0x718F00 | 0x736690 | `~x~` 字母跳转表，参数 (text, color&, isBlip, tag) |
| FindSubFontCharacter | 0x7192C0 | 0x736B30 | 字符宽度函数中按字体样式调用 |
| CFont::SetColor | 0x719430 | 0x736CA0 | 写入 m_Color 四个分量 |
| CFont::RenderFontBuffer | 0x719840 | 0x737150 | DrawFonts（0x737B80）唯一跳转目标 |
| RenderString | 0x719B40 | 0x737440 | 参数 (x, y, start, end, justify)，缓冲区满时调用 RenderFontBuffer |
| CFont::GetStringWidth | 0x71A0E0 | 0x737A70 | 复制字符串、调用 InsertPlayerControlKeysInString 后累计宽度 |
| CFont::ProcessCurrentString | 0x71A220 | 0x737B90 | 5 个调用者（GetNumberLines、ProcessStringToDisplay、GetTextRect、PrintString、PrintStringFromBottom），参数 (print, x, y, text) |
| 字体初始化 | 0x5BA690 | 0x5D7AD0 | 引用 "fonts"、"MODELS\\FONTS.TXD"；唯一调用点 0x5DADE1 |
| CMessages::InsertPlayerControlKeysInString | 0x69E160 | 0x6CBC50 | 查找 `~k~` |
| CSprite2d::SetRenderState | 0x727B30 | 0x757660 | RenderFontBuffer 开头调用 |
| CSprite2d::RenderVertexBuffer | 0x7273D0 | 0x756B20 | RenderFontBuffer 末尾调用；内部 RwRenderStateSet(9, 2) |
| CSprite2d::AddToBuffer | 0x728200 | 0x757D90 | PrintChar 调用，参数 rect、color 与 8 个浮点数 |
| CSprite2d::Draw(rect, color) | 0x728350 | 0x757EE0 | PrintChar 绘制按键图标 |
| CSprite::FlushSpriteBuffer | 0x70CF20 | 0x753AE0 | RenderFontBuffer 末尾调用 |
| CFileMgr::OpenFile | — | 0x5488A0 | 打开 "<语言>.GXT"，模式 "rb" |
| RtPNGImageRead | 0x7CF9B0 | 0x8041C0 | 以读取模式打开流并创建 libpng 读取结构（r2 中无人调用但代码仍在） |
| RwImageFindRasterFormat | 0x8042C0 | 0x838B10 | 读取皮肤贴图的函数（引用 "skins\\%s.bmp"）中依次调用 |
| RwRasterCreate | 0x7FB230 | 0x82FA80 | 同上 |
| RwRasterSetFromImage | 0x804290 | 0x838AE0 | 同上 |
| RwTextureCreate | 0x7F37C0 | 0x828000 | 同上 |
| RwImageDestroy | 0x802740 | 0x836F90 | 同上 |

### 补丁位置

| 用途 | r2 | 说明 |
|---|---|---|
| 读取主文本 | 0x6CDC21 | `call CFileMgr::OpenFile` 改为调用插件，文件名换成 wm_sachs.gxt |
| 读取任务文本 | 0x6CD6F9 | 同上 |
| 加载中文字库 | 0x5DADE1 | 包住字体初始化，之后读取 wm_sachs.png |
| GetStringWidth / ProcessCurrentString / RenderFontBuffer | 0x737A70 / 0x737B90 / 0x737150 | 函数入口 JMP 到插件实现（代替 1.0 版对各调用点的修改） |
| 选项菜单"语言"项 | 0x94278A | 0x12 字节清零 |

原插件依赖 GInputSA 提供的几项，改为使用游戏自带实现：ParseToken（0x736690）、按键图标数组（0xCD1FFC）、图标宽度 17.0（r2 0x8B1B28 处的常量）、遇到图标时回退 3 个字符（r2 0x737D47 处的指令）。

plugin-sdk 中 `CRect::CRect()`、`CVector2D::operator=` 原本也会调用游戏内的 1.0 地址，已改为直接实现；`CFont::m_dwFontAlpha` 原本在加载时读取 1.0 地址，已改为 0。

## 四、测试

在一台 Windows 11（26300）电脑上：

- 两款游戏的 exe 均为上表中的版本；
- 移除文档中的设置文件以模拟首次运行，确认原版罪恶都市会报 "Cannot find 640x480 video mode"；
- 运行安装程序后，两款游戏均能启动、菜单与字幕为简体中文、能正常退出，系统事件日志中无崩溃记录；
- 圣安地列斯切出再切回窗口后键盘正常（SilentPatchSA）；
- 卸载后游戏目录的文件与原版逐一核对 SHA256 一致，兼容标记与卸载项均已移除。
