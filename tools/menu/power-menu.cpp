#include "terminal_menu.h"

#include <cstdio>
#include <string>
#include <vector>

namespace {

std::string readCurrentProfile()
{
    const std::string output = ui::readCommandOutput("powerprofilesctl get");
    if (output == "performance" || output == "balanced" || output == "power-saver") {
        return output;
    }
    std::fputs("power-menu: failed to read current power profile\n", stderr);
    return {};
}

void setProfile(const char *profile)
{
    const std::string command = "powerprofilesctl set " + ui::shellQuote(profile);
    if (!ui::commandSucceeded(command)) {
        std::fprintf(stderr, "power-menu: failed to set power profile %s\n", profile);
    }
}

} // namespace

int main()
{
    const std::string currentProfile = readCurrentProfile();
    return ui::runMenu(
        "Power profile",
        {
            {"Performance", [] { setProfile("performance"); }, currentProfile == "performance"},
            {"Balanced", [] { setProfile("balanced"); }, currentProfile == "balanced"},
            {"Power Saver", [] { setProfile("power-saver"); }, currentProfile == "power-saver"},
        },
        1);
}
