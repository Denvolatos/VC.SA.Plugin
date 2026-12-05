#include "FontPatch.h"

// newsteam r2 版：加载插件时直接打补丁（不用 plugin-sdk 的事件钩子，它们的地址只适用于 1.0）。
// 中文字库贴图在原版字体初始化之后加载（见 FontPatch.cpp 的 Hook_FontInit）。
class PluginSA
{
  public:
    PluginSA()
    {
        FontPatch::Init();
    }

} plugin_sa;
