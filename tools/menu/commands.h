#pragma once

#include <string>
#include <string_view>

namespace ui {
std::string trim(std::string text);
std::string shellQuote(std::string_view text);
bool runDetachedShell(std::string_view command);
bool commandSucceeded(std::string_view command);
std::string readCommandOutput(std::string_view command);
} // namespace ui
