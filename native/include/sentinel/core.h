#pragma once

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef enum sentinel_page_id {
    SENTINEL_PAGE_MAIN = 0,
    SENTINEL_PAGE_PLAYER,
    SENTINEL_PAGE_POLICE,
    SENTINEL_PAGE_VEHICLES,
    SENTINEL_PAGE_NPC,
    SENTINEL_PAGE_WORLD,
    SENTINEL_PAGE_MISSIONS,
    SENTINEL_PAGE_SETTINGS,
    SENTINEL_PAGE_COUNT
} sentinel_page_id;

typedef struct sentinel_state {
    sentinel_page_id page;
    sentinel_page_id stack[8];
    size_t stack_count;
    size_t selected[SENTINEL_PAGE_COUNT];
    int notifications_enabled;
    int violet_theme;
    int offline_only;
} sentinel_state;

void sentinel_state_init(sentinel_state *state);
int sentinel_page_push(sentinel_state *state, sentinel_page_id page);
int sentinel_page_pop(sentinel_state *state);
int sentinel_page_item_count(sentinel_page_id page);
const char *sentinel_page_title(sentinel_page_id page);
void sentinel_move(sentinel_state *state, int delta);
void sentinel_activate(sentinel_state *state);
void sentinel_toggle_setting(sentinel_state *state, size_t item);

#ifdef __cplusplus
}
#endif
