#pragma once

#include "commands.h"

#include <functional>
#include <vector>

namespace ui {
struct MenuItem {
    std::string label;
    std::function<void()> activate;
    bool current = false;
};

int runMenu(const char *title, const std::vector<MenuItem> &items, int fallback = 0);
} // namespace ui
