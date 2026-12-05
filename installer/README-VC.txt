罪恶都市 Steam 原版汉化 0.1.0（测试版）
========================================

本程序为 Steam 平台的《侠盗猎车手：罪恶都市》原版（非 Definitive Edition 重制版）安装简体中文汉化，并修复这款游戏在新版 Windows 上的常见启动和运行问题。圣安地列斯有单独的安装程序。


一、支持的版本
--------------
Steam 原版（appid 12110，gta-vc.exe 大小 3,615,744 字节）。

安装程序会核对 gta-vc.exe 的 SHA256，不受支持的版本不会安装、不改动任何文件。插件本身也带有版本检查：遇到不认识的版本时不做任何修改，并在游戏目录的 wm_vcchs.log 里写明原因。


二、安装了哪些内容
------------------
游戏目录：
- dinput8.dll：Ultimate ASI Loader（ThirteenAG），用于加载插件。
- ddraw.dll：SilentPatch DDraw 组件（CookiePLMonster），修复首次启动时的“Cannot find 640x480 video mode”错误。
- SilentPatchVC.asi / .ini：SilentPatch（CookiePLMonster），修复高帧率下退出游戏时卡死等问题。
- wm_vcchs.asi：适配 Steam 版的汉化插件（基于无名汉化组源码修改）。
- wm_vcchs\：汉化文本与字库，安装时从无名汉化组官方发布页下载并校验。

注册表：为 gta-vc.exe 设置“640x480”兼容模式（当前用户的 AppCompatFlags\Layers）。缺少它时游戏会在启动阶段无声退出。

游戏目录里原有的同名文件会在安装前备份，卸载时还原。如果检测到无名汉化组旧版附带的 GInput 手柄插件（GInputVC.asi），会将其停用（改名为 GInputVC.asi.disabled-by-chs）：它在 Steam 版上会导致游戏无声退出。卸载时恢复原名。


三、使用提示
------------
- 字幕默认关闭。请在游戏内“游戏设定 → 显示设定 → 字幕”中打开，否则剧情对话不会显示中文。
- 手柄：GInput 在 Steam 版上无法使用，手柄按键图标也不会显示。如需用手柄游玩，可使用 Steam 自带的“Steam 输入”功能，把手柄按键映射为键盘按键。


四、卸载
--------
在 Windows“设置 → 应用 → 已安装的应用”中找到“罪恶都市 Steam 原版汉化”并卸载。卸载会删除本程序安装的文件、恢复备份的原文件、移除兼容标记，游戏回到安装前的状态。游戏存档不受影响。


五、已知限制
------------
- 目前只在一台 Windows 11 电脑上完整测试过。遇到问题时，请附上游戏目录里的 wm_vcchs.log 反馈。
- 1.1 版、零售光盘版和重制版不受支持。
- 安装程序没有数字签名，首次运行时 Windows 可能提示“Windows 已保护你的电脑”，点击“更多信息 → 仍要运行”即可。


六、致谢与许可证
----------------
- 汉化文本、字库与插件原始源码：无名汉化组（https://github.com/WMHHZ/VC.SA.Plugin），MIT 许可证。
- plugin-sdk（https://github.com/DK22Pac/plugin-sdk），zlib 许可证；本程序使用的是修改过的版本。
- utfcpp（https://github.com/nemtrif/utfcpp），Boost Software License 1.0。
- Ultimate ASI Loader（https://github.com/ThirteenAG/Ultimate-ASI-Loader），MIT 许可证。
- SilentPatch（https://github.com/CookiePLMonster/SilentPatch），MIT 许可证。

各项目的许可证全文见安装目录下的 licenses 文件夹。
本程序不包含、也不修改任何游戏本体文件（exe 与游戏资源）。
