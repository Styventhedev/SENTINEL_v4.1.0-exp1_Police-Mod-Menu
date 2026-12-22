#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

#include "plugin_common.h"
#include "sentinel/config.h"
#include "sentinel/core.h"

attr_public const char *g_pluginName = "SENTINEL";
attr_public const char *g_pluginDesc = "SENTINEL native offline menu scaffold";
attr_public const char *g_pluginAuth = "SENTINEL";
attr_public uint32_t g_pluginVersion = 0x00040100;

static sentinel_state g_state;

int32_t attr_public plugin_load(int32_t argc, const char *argv[]) {
    struct proc_info process_info = {0};
    if (sys_sdk_proc_info(&process_info) != 0) {
        final_printf("[SENTINEL] Unable to identify the target process.\n");
        return -1;
    }

    sentinel_config_load(&g_state);
    final_printf("[SENTINEL] %s Plugin Started.\n", g_pluginName);
    final_printf("[SENTINEL] Target Title ID: %s\n", process_info.titleid);
    final_printf("[SENTINEL] Offline-only mode: %d\n", g_state.offline_only);
    char message[128] = {0};
    snprintf(message, sizeof(message), "SENTINEL lance (%s)", process_info.titleid);
    NotifyStatic(TEX_ICON_SYSTEM, message);
    return 0;
}

int32_t attr_public plugin_unload(int32_t argc, const char *argv[]) {
    sentinel_config_save(&g_state);
    final_printf("[SENTINEL] Plugin unloaded.\n");
    return 0;
}

s32 attr_module_hidden module_start(s64 argc, const void *args) {
    return 0;
}

s32 attr_module_hidden module_stop(s64 argc, const void *args) {
    return 0;
}
