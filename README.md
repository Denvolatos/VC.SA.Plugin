# GTA 罪恶都市 / 圣安地列斯 Steam 原版简体中文汉化

本分支（`steam-support`）让[无名汉化组](https://github.com/WMHHZ/VC.SA.Plugin)的汉化插件可以在 **Steam 平台的原版**《侠盗猎车手：罪恶都市》和《侠盗猎车手：圣安地列斯》上使用，并提供一键安装程序。

无名汉化组 2024 年发布的插件只支持 1.0 版，在 Steam 版上加载时会报错（error 1114）并导致游戏崩溃。本分支补上了 Steam 版的地址，把圣安地列斯插件移植到 Steam 2014 年的新版 exe，并把两款游戏在新版 Windows 上常见的启动、退出问题一起修好。

> 汉化文本与字库的全部功劳属于无名汉化组。本仓库不包含、也不转发这些数据：安装程序会在安装时从无名汉化组的官方发布页下载并校验。

## 下载与安装

到 [Releases](../../releases) 下载对应的安装程序，双击运行即可：

| 游戏 | 安装程序 |
|---|---|
| 罪恶都市 | `GTA-VC-Steam-Chinese-Setup-<版本>.exe` |
| 圣安地列斯 | `GTA-SA-Steam-Chinese-Setup-<版本>.exe` |

安装程序会：

1. 在 Steam 库中找到游戏，核对 exe 是否为受支持的 Steam 原版；不是则停止，不改动任何文件；
2. 从无名汉化组官方发布页下载汉化数据并核对 SHA256；
3. 安装插件加载器（Ultimate ASI Loader）、SilentPatch 和适配 Steam 版的汉化插件；
4. 罪恶都市额外安装 SilentPatch DDraw 组件，并为 gta-vc.exe 设置 640×480 兼容标记；
5. 若检测到无名汉化组旧版附带的 GInput 手柄插件，将其停用（它在 Steam 版上会导致游戏无声退出）；
6. 覆盖前备份原有文件；卸载时删除新增文件、还原备份。

安装和卸载需要管理员权限（会弹出 UAC 窗口）。安装程序没有数字签名，首次运行时 Windows 可能提示"Windows 已保护你的电脑"，点击"更多信息 → 仍要运行"即可。

## 支持的版本

| 游戏 | 版本 | 识别方式 |
|---|---|---|
| 罪恶都市 | Steam 原版（appid 12110） | gta-vc.exe，3,615,744 字节 |
| 圣安地列斯 | Steam 2014-12-01 版，社区称 newsteam r2（appid 12120） | gta-sa.exe，5,971,456 字节 |

不支持：Definitive Edition 重制版、圣安地列斯其他 Steam 版本（2014 年 11 月版、低暴力版）、罪恶都市 1.1 版。插件带有版本检查，遇到不支持的版本不会做任何修改，并在游戏目录的 `wm_vcchs.log` / `wm_sachs.log` 中写明原因。

## 已知限制

- 不显示手柄按键图标。GInput 在 Steam 版上无法使用；如需手柄游玩，可用 Steam 自带的"Steam 输入"把手柄映射为键盘。
- 罪恶都市的字幕默认关闭，请在"游戏设定 → 显示设定 → 字幕"中打开。
- 目前只在一台 Windows 11 电脑上完整测试过安装、游玩和卸载流程。遇到问题请在 Issues 中反馈，并附上游戏目录中的 `.log` 文件。

## 与原项目的区别

| 位置 | 修改 |
|---|---|
| `wm_vcchs/` | 支持 Steam 版；不再强制依赖 GInput；版本保护 |
| `wm_sachs/` | 移植到 newsteam r2（含 ASLR 处理）；改为在 CFont 函数入口跳转；不再依赖 GInput；版本保护 |
| `thirdparty/plugin-sdk` | 改用 [Denvolatos/plugin-sdk](https://github.com/Denvolatos/plugin-sdk/tree/gta-steam-support) 的 `gta-steam-support` 分支（补充 Steam 版地址） |
| `installer/` | 新增：一键安装程序与构建脚本 |
| `docs/STEAM-PORT.md` | 新增：移植说明与地址对照表 |

## 从源码构建

需要：Visual Studio 2022 生成工具（"使用 C++ 的桌面开发"）、Inno Setup 6.5 或更新版本、git。

```powershell
git clone -b steam-support --recursive https://github.com/Denvolatos/VC.SA.Plugin
cd VC.SA.Plugin
powershell -ExecutionPolicy Bypass -File installer\build.ps1
```

脚本会从官方发布页下载 Ultimate ASI Loader 与 SilentPatch 并核对 SHA256，编译两个插件（x86 Release），再生成两个安装程序，输出在 `installer\output\`。

## 致谢与许可证

- 汉化文本、字库与插件原始源码：[无名汉化组](https://github.com/WMHHZ/VC.SA.Plugin)，MIT 许可证（见 `LICENSE`）。
- [plugin-sdk](https://github.com/DK22Pac/plugin-sdk)，zlib 许可证；本项目使用的是修改过的版本。
- [utfcpp](https://github.com/nemtrif/utfcpp)，Boost Software License 1.0。
- [Ultimate ASI Loader](https://github.com/ThirteenAG/Ultimate-ASI-Loader)、[SilentPatch](https://github.com/CookiePLMonster/SilentPatch)，MIT 许可证；仅在安装程序中附带，不在本仓库中。

本项目不包含、也不修改任何游戏本体文件。

---

## 原项目说明

</br>https://github.com/DK22Pac/plugin-sdk
</br>http://utfcpp.sourceforge.net/
