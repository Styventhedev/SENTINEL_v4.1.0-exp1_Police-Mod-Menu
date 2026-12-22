TARGET := build/SENTINEL.prx
TARGET_ELF := build/SENTINEL.elf
TARGET_OELF := build/SENTINEL.oelf
BUILD_DIR := build

TOOLCHAIN ?= $(OO_PS4_TOOLCHAIN)
GH_SDK ?= $(GOLDHEN_SDK)
CC := clang
CCX := clang++
LD := ld.lld

LIBS := -lSceLibcInternal -lGoldHEN_Hook -lkernel -lSceSysmodule
CFLAGS := --target=x86_64-pc-freebsd12-elf -fPIC -funwind-tables -ffreestanding \
	-fcolor-diagnostics -Wall -D__FINAL__=1 -D__USE_KLOG__ -D__PRX_BUILD__ \
	-isysroot $(TOOLCHAIN) -isystem $(TOOLCHAIN)/include -I$(GH_SDK)/include \
	-I$(GH_SDK)/common -Iinclude
LDFLAGS := -m elf_x86_64 -pie --script $(TOOLCHAIN)/link.x -e _init --eh-frame-hdr \
	-L$(TOOLCHAIN)/lib -L$(GH_SDK) $(LIBS)

CRT := $(GH_SDK)/build/crtprx.o
CORE_OBJ := $(BUILD_DIR)/core.o
MODULES_OBJ := $(BUILD_DIR)/modules.o
CONFIG_OBJ := $(BUILD_DIR)/config.o
MAIN_OBJ := $(BUILD_DIR)/main.o
PLUGIN_COMMON_OBJ := $(BUILD_DIR)/plugin_common.o

.PHONY: all clean verify
.DEFAULT_GOAL := all

all: $(TARGET)

$(TARGET): $(CORE_OBJ) $(MODULES_OBJ) $(CONFIG_OBJ) $(MAIN_OBJ) $(PLUGIN_COMMON_OBJ) $(CRT)
	@mkdir -p $(BUILD_DIR)
	$(LD) $(CRT) $(CORE_OBJ) $(MODULES_OBJ) $(CONFIG_OBJ) $(MAIN_OBJ) $(PLUGIN_COMMON_OBJ) -o $(TARGET_ELF) $(LDFLAGS)
	$(TOOLCHAIN)/bin/linux/create-fself -in=$(TARGET_ELF) -out=$(TARGET_OELF) --lib=$(TARGET) --paid 0x3800000000000011

$(CORE_OBJ): src/core.c include/sentinel/core.h
	@mkdir -p $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(MODULES_OBJ): src/modules.c include/sentinel/modules.h
	@mkdir -p $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(CONFIG_OBJ): src/config.c include/sentinel/config.h
	@mkdir -p $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(MAIN_OBJ): src/main.c
	@mkdir -p $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(PLUGIN_COMMON_OBJ): $(GH_SDK)/common/plugin_common.c
	@mkdir -p $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

verify:
	@test -s $(TARGET)
	@printf 'Verified PRX: '
	@file $(TARGET)

clean:
	rm -rf $(BUILD_DIR)
