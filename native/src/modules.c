#include "sentinel/modules.h"

static const sentinel_module modules[SENTINEL_MODULE_COUNT] = {
    { SENTINEL_MODULE_PLAYER, "PLAYER" },
    { SENTINEL_MODULE_POLICE, "POLICE" },
    { SENTINEL_MODULE_VEHICLES, "VEHICLES" },
    { SENTINEL_MODULE_NPC, "NPC" },
    { SENTINEL_MODULE_WORLD, "WORLD" },
    { SENTINEL_MODULE_MISSIONS, "MISSIONS" },
    { SENTINEL_MODULE_SETTINGS, "SETTINGS" }
};

size_t sentinel_module_count(void) {
    return SENTINEL_MODULE_COUNT;
}

const sentinel_module *sentinel_module_get(size_t index) {
    if (index >= SENTINEL_MODULE_COUNT) {
        return NULL;
    }
    return &modules[index];
}
