#include "sentinel/core.h"

#include <string.h>

static const char *const titles[SENTINEL_PAGE_COUNT] = {
    "SENTINEL",
    "PLAYER",
    "POLICE",
    "VEHICLES",
    "NPC",
    "WORLD",
    "MISSIONS",
    "SETTINGS"
};

static const size_t item_counts[SENTINEL_PAGE_COUNT] = {
    7, 4, 5, 4, 4, 4, 4, 4
};

void sentinel_state_init(sentinel_state *state) {
    if (state == NULL) {
        return;
    }
    memset(state, 0, sizeof(*state));
    state->page = SENTINEL_PAGE_MAIN;
    state->notifications_enabled = 1;
    state->violet_theme = 1;
    state->offline_only = 1;
}

int sentinel_page_push(sentinel_state *state, sentinel_page_id page) {
    if (state == NULL || page <= SENTINEL_PAGE_MAIN || page >= SENTINEL_PAGE_COUNT) {
        return 0;
    }
    if (state->stack_count >= 8) {
        return 0;
    }
    state->stack[state->stack_count++] = state->page;
    state->page = page;
    return 1;
}

int sentinel_page_pop(sentinel_state *state) {
    if (state == NULL || state->stack_count == 0) {
        return 0;
    }
    state->page = state->stack[--state->stack_count];
    return 1;
}

int sentinel_page_item_count(sentinel_page_id page) {
    if (page < SENTINEL_PAGE_MAIN || page >= SENTINEL_PAGE_COUNT) {
        return 0;
    }
    return (int)item_counts[page];
}

const char *sentinel_page_title(sentinel_page_id page) {
    if (page < SENTINEL_PAGE_MAIN || page >= SENTINEL_PAGE_COUNT) {
        return "UNKNOWN";
    }
    return titles[page];
}

void sentinel_move(sentinel_state *state, int delta) {
    if (state == NULL) {
        return;
    }
    int count = sentinel_page_item_count(state->page);
    if (count <= 0) {
        return;
    }
    int next = (int)state->selected[state->page] + delta;
    if (next < 0) {
        next = count - 1;
    } else if (next >= count) {
        next = 0;
    }
    state->selected[state->page] = (size_t)next;
}

void sentinel_activate(sentinel_state *state) {
    if (state == NULL || state->page != SENTINEL_PAGE_MAIN) {
        return;
    }
    sentinel_page_id target = (sentinel_page_id)(SENTINEL_PAGE_PLAYER +
                                                  state->selected[SENTINEL_PAGE_MAIN]);
    if (target >= SENTINEL_PAGE_PLAYER && target < SENTINEL_PAGE_COUNT) {
        sentinel_page_push(state, target);
    }
}

void sentinel_toggle_setting(sentinel_state *state, size_t item) {
    if (state == NULL || state->page != SENTINEL_PAGE_SETTINGS) {
        return;
    }
    if (item == 0) {
        state->notifications_enabled = !state->notifications_enabled;
    } else if (item == 1) {
        state->violet_theme = !state->violet_theme;
    } else if (item == 2) {
        state->offline_only = !state->offline_only;
    }
}
