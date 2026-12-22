#include "terminal_menu.h"

namespace {
void startRecording(const std::string &options, const std::string &extension)
{
    ui::runDetachedShell(
        "sleep 0.4; geometry=$(slurp) || exit 1; "
        "dir=${XDG_VIDEOS_DIR:-$HOME/Videos}; mkdir -p \"$dir\" || exit 1; "
        "systemd-run --user --unit=screen-record --collect --setenv=WAYLAND_DISPLAY "
        "-p KillSignal=SIGINT wf-recorder -g \"$geometry\" " + options +
        " -f \"$dir/screenrecord-$(date +%Y%m%d-%H%M%S)." + extension + "\"");
}
} // namespace

int main()
{
    if (ui::commandSucceeded("systemctl --user is-active --quiet screen-record.service")) {
        return ui::runMenu("Record", {
            {"Stop Recording", [] { ui::commandSucceeded("systemctl --user stop screen-record.service"); }},
        });
    }
    return ui::runMenu("Record", {
        {"GIF", [] { startRecording("-c gif", "gif"); }},
        {"MP4", [] { startRecording("", "mp4"); }},
        {"MP4+Audio", [] { startRecording("-a", "mp4"); }},
    });
}
