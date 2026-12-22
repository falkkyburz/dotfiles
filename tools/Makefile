.PHONY: release install clean

PREFIX ?= $(HOME)/.local
BUILD_DIR := build/release

release:
	cmake -S . -B $(BUILD_DIR) -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$(PREFIX)"
	cmake --build $(BUILD_DIR) -j

install: release
	cmake --install $(BUILD_DIR)

clean:
	rm -rf build
