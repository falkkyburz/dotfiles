#include "terminal_menu.h"

#include <algorithm>
#include <clocale>
#include <cstdio>
#include <curses.h>
#include <unistd.h>

namespace ui {
int runMenu(const char *title, const std::vector<MenuItem> &items, int fallback)
{
    if (items.empty()) return 0;
    if (!isatty(STDIN_FILENO) || !isatty(STDOUT_FILENO)) {
        std::fprintf(stderr, "%s requires an interactive terminal\n", title);
        return 1;
    }

    const int count = static_cast<int>(items.size());
    const auto current = std::ranges::find(items, true, &MenuItem::current);
    int selected = current == items.end() ? std::clamp(fallback, 0, count - 1) : current - items.begin();
    constexpr int width = 24;
    const int height = count + 2;

    std::setlocale(LC_ALL, "");
    initscr();
    cbreak();
    noecho();
    keypad(stdscr, true);
    set_escdelay(30);
    curs_set(0);
    const bool color = has_colors() && start_color() == OK;
    if (color) {
        const short background = use_default_colors() == OK ? -1 : COLOR_BLACK;
        init_pair(1, COLOR_BLACK, COLORS >= 256 ? 153 : COLOR_CYAN);
        init_pair(2, COLOR_GREEN, background);
    }

    for (;;) {
        erase();
        const bool fits = LINES >= height && COLS >= width;
        if (fits) {
            WINDOW *list = derwin(stdscr, height, width, (LINES - height) / 2, (COLS - width) / 2);
            box(list, 0, 0);
            mvwprintw(list, 0, 2, " %s ", title);
            for (int i = 0; i < count; ++i) {
                const auto &item = items[i];
                const int style = i == selected ? (color ? COLOR_PAIR(1) : A_REVERSE)
                                                : (item.current && color ? COLOR_PAIR(2) : A_NORMAL);
                wattrset(list, style);
                mvwprintw(list, i + 1, 1, " %c %-*s", item.current ? '*' : ' ',
                          width - 5, item.label.c_str());
            }
            delwin(list);
            touchwin(stdscr);
        } else {
            mvprintw(0, 0, "Need %dx%d", width, height);
        }

        const int key = getch();
        if (key == 'q' || key == 27 || key == ERR) {
            endwin();
            return 0;
        }
        if (!fits) continue;
        if (key == 'j' || key == KEY_DOWN) selected = (selected + 1) % count;
        if (key == 'k' || key == KEY_UP) selected = (selected + count - 1) % count;
        if (key == '\n' || key == KEY_ENTER) {
            endwin();
            items[selected].activate();
            return 0;
        }
    }
}
} // namespace ui
