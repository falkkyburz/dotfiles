#include "commands.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fcntl.h>
#include <iostream>
#include <memory>
#include <spawn.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

namespace ui {
namespace {
struct PipeCloser {
    void operator()(FILE *file) const
    {
        if (file != nullptr) {
            pclose(file);
        }
    }
};

} // namespace

std::string trim(std::string text)
{
    const auto first = text.find_first_not_of(" \t\r\n");
    if (first == std::string::npos) {
        return {};
    }
    const auto last = text.find_last_not_of(" \t\r\n");
    return text.substr(first, last - first + 1);
}

std::string shellQuote(std::string_view text)
{
    std::string quoted = "'";
    for (const char ch : text) {
        if (ch == '\'') {
            quoted += "'\\''";
        } else {
            quoted += ch;
        }
    }
    quoted += "'";
    return quoted;
}

bool runDetachedShell(std::string_view command)
{
    // Start a new session before Kitty can hang up the menu's terminal.
    std::string script(command);
    char shell[] = "sh", flag[] = "-c";
    char *args[] = {shell, flag, script.data(), nullptr};
    posix_spawnattr_t attr;
    posix_spawn_file_actions_t files;
    if (posix_spawnattr_init(&attr) != 0) return false;
    if (posix_spawn_file_actions_init(&files) != 0) {
        posix_spawnattr_destroy(&attr);
        return false;
    }
    int error = posix_spawnattr_setflags(&attr, POSIX_SPAWN_SETSID);
    for (int fd = 0; fd <= 2 && !error; ++fd)
        error = posix_spawn_file_actions_addopen(&files, fd, "/dev/null", O_RDWR, 0);
    pid_t pid;
    if (!error) error = posix_spawn(&pid, "/bin/sh", &files, &attr, args, environ);
    posix_spawn_file_actions_destroy(&files);
    posix_spawnattr_destroy(&attr);
    if (error) std::cerr << "spawn failed: " << std::strerror(error) << '\n';
    return !error;
}

bool commandSucceeded(std::string_view command)
{
    const int status = std::system(std::string(command).c_str());
    return status != -1 && WIFEXITED(status) && WEXITSTATUS(status) == 0;
}

std::string readCommandOutput(std::string_view command)
{
    const std::string commandString(command);
    std::unique_ptr<FILE, PipeCloser> pipe(popen(commandString.c_str(), "r"));
    if (!pipe) {
        return {};
    }

    std::string output;
    char buffer[512];
    while (std::fgets(buffer, sizeof(buffer), pipe.get()) != nullptr) {
        output += buffer;
    }
    return trim(output);
}

} // namespace ui
