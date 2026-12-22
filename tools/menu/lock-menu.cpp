#include "terminal_menu.h"

int main()
{
    return ui::runMenu(
        "Session",
        {
            {"Lock", [] { ui::runDetachedShell("$HOME/.local/bin/lock-session.sh"); }},
            {"Suspend", [] { ui::runDetachedShell("systemctl suspend"); }},
            {"Reboot", [] { ui::runDetachedShell("hyprshutdown --top-label 'Rebooting...' --post-cmd 'systemctl reboot'"); }},
            {"Shutdown", [] { ui::runDetachedShell("hyprshutdown --top-label 'Shutting down...' --post-cmd 'systemctl poweroff'"); }},
        });
}
