# Dotfiles tools

Native helper utilities for my Hyprland dotfiles.

## Build And Install

Run `mise run install:utils` from the dotfiles root to install all tools,
including the GPU helper. The commands below run from `tools/`.

Run `make` to build or `make install` for a user install without the GPU helper. Each
directory also has its own Makefile and CMake project:

```sh
make -C menu       # ncurses menus and Kitty launcher
make -C minibar    # Wayland bar and GPU helper
make -C battery    # battery daemon
```

Append `install` to install just that directory's tools, or `clean` to
remove its build directory. Each build writes to `build/release/` relative
to the directory where Make runs. The default installation prefix is
`~/.local`; override it with `PREFIX=/path/to/prefix`.

Release install to `~/.local`:

```sh
cmake -S . -B build/release -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$HOME/.local"
cmake --build build/release --parallel
cmake --install build/release
```

Debug build:

```sh
cmake -S . -B build/debug -DCMAKE_BUILD_TYPE=Debug
cmake --build build/debug --parallel
```

The CMake project also defaults the install prefix to `$HOME/.local`. If no build type is provided, a build directory named `release` defaults to `Release`; other build directory names default to `Debug`.

## Terminal menus

The C++ menus use ncursesw. Run them directly in a terminal, or launch a
dedicated Kitty window from a Hyprland binding (example below).

```sh
power-menu
kitty-menu power
```

`kitty-menu` accepts `power`, `lock`, `idle`, `layout`, `screenshot`, or
`screenrecord`. It sizes Kitty to 24 columns and 3–6 rows. Use ↑/↓ or
`j`/`k` to move. The highlight follows the cursor; `*` marks the current
setting. Esc or `q` cancels. Enter runs the action and closes the menu
without confirmation, including reboot and shutdown.

`kitty-menu screenshot` remembers the focused window before Kitty opens
using `hyprctl` and `jq`. Region opens `hyprscreenshot` for annotation;
Focused Window and Full Screen copy and save the window or focused monitor
to `~/Pictures`. `screenshot-menu --region [--cursor]` bypasses the menu.

## Installed Tools

- `kitty-menu`
- `lock-menu`
- `power-menu`
- `layout-menu`
- `screenshot-menu`
- `screenrecord-menu`
- `idle-menu`
- `minibar`
- `battery-daemon`

## Hyprland Lua Example

```lua
hl.bind(
    mainMod .. ' + SHIFT + L',
    hl.dsp.exec_cmd('~/.local/bin/kitty-menu lock', {
        float = true,
        center = true,
        stay_focused = true,
    }),
    { description = 'Open lock menu' }
)
```

## Minibar GPU Load

`minibar/minibar-gpu-load.c` builds the `minibar-gpu-load` target. It streams the i915
render-engine busy percentage once per second and exits when its stdin pipe closes.
It uses one perf counter, without per-process scanning or video/copy-engine metrics.

This target is deliberately excluded from the normal user-prefix install. The
dotfiles' `install-minibar-gpu` script builds it incrementally from `tools/`,
installs it in `~/.local/bin`, and ensures `CAP_PERFMON` is set.

To build just the helper:

```sh
cmake -S . -B build/release -DCMAKE_BUILD_TYPE=Release
cmake --build build/release --target minibar-gpu-load
```
