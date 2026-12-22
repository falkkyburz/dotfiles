#include "terminal_menu.h"

#include <cstdio>
#include <string>

int main()
{
    const std::string state = ui::readCommandOutput("systemctl --user is-active keep-awake.service");
    if (state != "active" && state != "inactive") {
        std::fputs("idle-menu: failed to read idle status\n", stderr);
    }
    return ui::runMenu(
        "Idle",
        {
            {"Keep Awake", [] {
                ui::commandSucceeded("systemd-run --user --unit=keep-awake --collect systemd-inhibit --what=idle sleep infinity");
            }, state == "active"},
            {"Allow Idle", [] { ui::commandSucceeded("systemctl --user stop keep-awake.service"); }, state == "inactive"},
        },
        1);
}
