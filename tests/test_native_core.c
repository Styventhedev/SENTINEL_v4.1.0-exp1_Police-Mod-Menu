#include <assert.h>
#include <string.h>
#include "sentinel/core.h"
#include "sentinel/modules.h"

int main(void) {
    sentinel_state state;
    sentinel_state_init(&state);

    assert(state.page == SENTINEL_PAGE_MAIN);
    assert(state.offline_only == 1);
    assert(sentinel_page_item_count(SENTINEL_PAGE_MAIN) == 7);
    assert(sentinel_module_count() == 7);
    assert(sentinel_module_get(0) != 0);
    assert(strcmp(sentinel_module_get(6)->name, "SETTINGS") == 0);
    assert(sentinel_page_push(&state, SENTINEL_PAGE_POLICE));
    assert(state.page == SENTINEL_PAGE_POLICE);
    assert(sentinel_page_pop(&state));
    assert(state.page == SENTINEL_PAGE_MAIN);

    sentinel_activate(&state);
    assert(state.page == SENTINEL_PAGE_PLAYER);
    assert(sentinel_page_pop(&state));
    sentinel_move(&state, 1);
    assert(state.selected[SENTINEL_PAGE_MAIN] == 1);

    return 0;
}
