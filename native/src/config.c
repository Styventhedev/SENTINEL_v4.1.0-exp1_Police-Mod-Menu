#include "sentinel/config.h"

#include <stdio.h>
#include <string.h>

void sentinel_config_init(sentinel_state *state) {
    sentinel_state_init(state);
}

int sentinel_config_load(sentinel_state *state) {
    if (state == NULL) {
        return 0;
    }

    FILE *file = fopen(SENTINEL_CONFIG_PATH, "r");
    if (file == NULL) {
        sentinel_config_init(state);
        return 0;
    }

    char key[64];
    char value[64];
    while (fscanf(file, "%63[^=]=%63[^\n]\n", key, value) == 2) {
        if (strcmp(key, "notifications") == 0) {
            state->notifications_enabled = strcmp(value, "1") == 0;
        } else if (strcmp(key, "violet_theme") == 0) {
            state->violet_theme = strcmp(value, "1") == 0;
        } else if (strcmp(key, "offline_only") == 0) {
            state->offline_only = strcmp(value, "1") == 0;
        }
    }
    fclose(file);

    state->offline_only = 1;
    return 1;
}

int sentinel_config_save(const sentinel_state *state) {
    if (state == NULL) {
        return 0;
    }

    FILE *file = fopen(SENTINEL_CONFIG_PATH, "w");
    if (file == NULL) {
        return 0;
    }

    fprintf(file, "notifications=%d\n", state->notifications_enabled ? 1 : 0);
    fprintf(file, "violet_theme=%d\n", state->violet_theme ? 1 : 0);
    fprintf(file, "offline_only=1\n");
    fclose(file);
    return 1;
}
