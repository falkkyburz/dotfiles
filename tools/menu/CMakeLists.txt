cmake_minimum_required(VERSION 3.25)
project(menus LANGUAGES CXX)

find_package(PkgConfig REQUIRED)
pkg_check_modules(NCURSESW REQUIRED IMPORTED_TARGET ncursesw)

add_library(terminal_menu STATIC terminal_menu.cpp commands.cpp)
target_compile_features(terminal_menu PUBLIC cxx_std_20)
target_link_libraries(terminal_menu PRIVATE PkgConfig::NCURSESW)
target_compile_options(terminal_menu PRIVATE -Wall -Wextra -Wpedantic)

foreach(name lock power layout screenshot screenrecord idle)
    add_executable(${name}-menu ${name}-menu.cpp)
    target_link_libraries(${name}-menu PRIVATE terminal_menu)
    install(TARGETS ${name}-menu RUNTIME DESTINATION bin COMPONENT menus)
endforeach()
install(PROGRAMS kitty-menu DESTINATION bin COMPONENT menus)
configure_file(kitty-menu "${CMAKE_BINARY_DIR}/kitty-menu" COPYONLY)
