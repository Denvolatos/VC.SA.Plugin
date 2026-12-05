#include "FontPatch.h"
#include <plugin.h>
#include <cstdio>
#include <cstring>

// 在插件旁写一行状态日志（wm_vcchs.log），方便玩家和我们排查
static void WriteStatus(const char *msg)
{
    char path[MAX_PATH];
    GetModuleFileNameA(GetModuleHandleA("wm_vcchs.asi"), path, MAX_PATH);
    std::strcpy(std::strrchr(path, '.'), ".log");
    if (FILE *f = std::fopen(path, "w"))
    {
        std::fputs(msg, f);
        std::fclose(f);
    }
}

class PluginVC
{
  public:
    PluginVC()
    {
        // 版本保护：只支持 1.0 和 Steam 版（Steam 版地址已在运行内存中核实）；1.1 等其他版本一律不改任何内存
        auto version = plugin::GetGameVersion();
        if (version != GAME_10EN && version != GAME_STEAM)
        {
            WriteStatus("wm_vcchs: unsupported game version, Chinese patch NOT applied.\n"
                        "Supported: GTA Vice City Steam (and 1.0).\n");
            return;
        }

        WriteStatus(version == GAME_STEAM ? "wm_vcchs: OK, Chinese patch applied (GTA VC Steam).\n"
                                          : "wm_vcchs: OK, Chinese patch applied (GTA VC 1.0).\n");

        plugin::Events::initRwEvent += []() { FontPatch::Init(); };
        plugin::Events::shutdownRwEvent += []() { FontPatch::Shutdown(); };
    }

} plugin_vc;
