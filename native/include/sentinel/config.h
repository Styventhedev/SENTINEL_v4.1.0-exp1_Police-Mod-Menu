#pragma once

#include "sentinel/core.h"

#define SENTINEL_CONFIG_PATH "/data/GoldHEN/plugins/SENTINEL.ini"

void sentinel_config_init(sentinel_state *state);
int sentinel_config_load(sentinel_state *state);
int sentinel_config_save(const sentinel_state *state);
