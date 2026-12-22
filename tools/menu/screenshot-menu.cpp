#include "terminal_menu.h"

#include <cstdio>
#include <cstdlib>

namespace {
const std::string capture =
    "exec hyprscreenshot --notify --output-dir \"$HOME/Pictures\" "
    "--filename 'screenshot-%Y-%m-%d_%H-%M-%S'";

void afterMenu(const std::string &options)
{
    // Let Kitty unmap and the compositor finish the closing animation.
    ui::runDetachedShell("sleep 0.4; " + capture + options);
}

void captureWindow()
{
    const char *original = std::getenv("MENU_FOCUSED_WINDOW");
    const std::string address = original ? original :
        ui::readCommandOutput("hyprctl activewindow -j | jq -r '.address // empty'");
    if (address.empty()) return;
    const std::string geometry = ui::readCommandOutput(
        "hyprctl clients -j | jq -r --arg addr " + ui::shellQuote(address) +
        " '.[] | select(.address == $addr) | \"\\(.at[0]),\\(.at[1]) \\(.size[0])x\\(.size[1])\"'");
    if (!geometry.empty()) afterMenu(" --region " + ui::shellQuote(geometry));
}

void captureMonitor()
{
    const auto monitor = ui::readCommandOutput(
        "hyprctl monitors -j | jq -r '.[] | select(.focused) | .name'");
    if (!monitor.empty()) afterMenu(" --monitor " + ui::shellQuote(monitor));
}
} // namespace

int main(int argc, char **argv)
{
    bool region = false;
    bool cursor = false;
    for (int i = 1; i < argc; ++i) {
        const std::string arg = argv[i];
        if (arg == "-h" || arg == "--help") {
            std::puts("Usage: screenshot-menu [--region [--cursor]]\n"
                      "  -r, --region  Open hyprscreenshot directly\n"
                      "  -c, --cursor  Include the cursor with --region");
            return 0;
        }
        if (arg == "-r" || arg == "--region") region = true;
        else if (arg == "-c" || arg == "--cursor") cursor = true;
        else {
            std::fprintf(stderr, "screenshot-menu: unknown option: %s\n", argv[i]);
            return 2;
        }
    }
    if (region) return ui::runDetachedShell(capture + (cursor ? " --cursor" : "")) ? 0 : 1;
    if (cursor) {
        std::fputs("screenshot-menu: --cursor requires --region\n", stderr);
        return 2;
    }
    return ui::runMenu("Screenshot", {
        {"Region", [] { afterMenu(""); }},
        {"Focused Window", captureWindow},
        {"Full Screen", captureMonitor},
    });
}
