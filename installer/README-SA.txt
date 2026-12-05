圣安地列斯 Steam 原版汉化 0.1.0（测试版）
==========================================

本程序为 Steam 平台的《侠盗猎车手：圣安地列斯》原版（非 Definitive Edition 重制版）安装简体中文汉化，并修复这款游戏在新版 Windows 上的常见问题。罪恶都市有单独的安装程序。


一、支持的版本
--------------
Steam 原版 2014 年 12 月版本，即社区所称的 newsteam r2（appid 12120，gta-sa.exe 大小 5,971,456 字节）。

安装程序会核对 gta-sa.exe 的 SHA256，不受支持的版本不会安装、不改动任何文件。插件本身也带有版本检查：遇到不认识的版本时不做任何修改，并在游戏目录的 wm_sachs.log 里写明原因。


二、安装了哪些内容
------------------
游戏目录：
- dinput8.dll：Ultimate ASI Loader（ThirteenAG），用于加载插件。
- SilentPatchSA.asi / .ini：SilentPatch（CookiePLMonster），修复切出窗口后键盘失灵、高帧率卡死等问题，并改用桌面分辨率。
- wm_sachs.asi：移植到 Steam 2014 版的汉化插件（基于无名汉化组源码修改）。
- wm_sachs\：汉化文本与字库，安装时从无名汉化组官方发布页下载并校验。

游戏目录里原有的同名文件会在安装前备份，卸载时还原。如果检测到无名汉化组旧版附带的 GInput 手柄插件（GInputSA.asi），会将其停用（改名为 GInputSA.asi.disabled-by-chs）。卸载时恢复原名。


三、使用提示
------------
- 字幕默认开启。
- 汉化后选项菜单里的“语言”一项会被隐藏：所有语言都会显示中文。
- 手柄：手柄按键图标不会显示。如需用手柄游玩，可使用 Steam 自带的“Steam 输入”功能，把手柄按键映射为键盘按键。


四、卸载
--------
在 Windows“设置 → 应用 → 已安装的应用”中找到“圣安地列斯 Steam 原版汉化”并卸载。卸载会删除本程序安装的文件并恢复备份的原文件，游戏回到安装前的状态。游戏存档不受影响。


五、已知限制
------------
- 目前只在一台 Windows 11 电脑上完整测试过。遇到问题时，请附上游戏目录里的 wm_sachs.log 反馈。
- 其他 Steam 版本（2014 年 11 月版、低暴力版）、1.0/1.01 零售版和重制版不受支持。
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
