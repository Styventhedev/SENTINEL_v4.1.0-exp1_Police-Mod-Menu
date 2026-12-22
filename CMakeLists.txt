cmake_minimum_required(VERSION 3.20)
project(SENTINEL_NATIVE LANGUAGES C)

enable_testing()

add_library(sentinel_core STATIC native/src/core.c)
target_include_directories(sentinel_core PUBLIC native/include)

add_library(sentinel_modules STATIC native/src/modules.c)
target_include_directories(sentinel_modules PUBLIC native/include)

add_executable(sentinel_native_core_test tests/test_native_core.c)
target_link_libraries(sentinel_native_core_test PRIVATE sentinel_core sentinel_modules)
add_test(NAME sentinel_native_core COMMAND sentinel_native_core_test)
