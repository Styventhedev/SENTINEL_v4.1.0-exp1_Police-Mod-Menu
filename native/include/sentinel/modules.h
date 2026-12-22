#pragma once

#include <stddef.h>

typedef enum sentinel_module_id {
    SENTINEL_MODULE_PLAYER = 0,
    SENTINEL_MODULE_POLICE,
    SENTINEL_MODULE_VEHICLES,
    SENTINEL_MODULE_NPC,
    SENTINEL_MODULE_WORLD,
    SENTINEL_MODULE_MISSIONS,
    SENTINEL_MODULE_SETTINGS,
    SENTINEL_MODULE_COUNT
} sentinel_module_id;

typedef struct sentinel_module {
    sentinel_module_id id;
    const char *name;
} sentinel_module;

size_t sentinel_module_count(void);
const sentinel_module *sentinel_module_get(size_t index);
