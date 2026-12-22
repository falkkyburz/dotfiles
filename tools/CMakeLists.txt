cmake_minimum_required(VERSION 3.25)

project(dotfiles-utils VERSION 0.1.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
    set(CMAKE_INSTALL_PREFIX "$ENV{HOME}/.local" CACHE PATH "Install prefix" FORCE)
endif()

if(NOT CMAKE_CONFIGURATION_TYPES AND NOT CMAKE_BUILD_TYPE)
    get_filename_component(BUILD_DIR_NAME "${CMAKE_BINARY_DIR}" NAME)
    string(TOLOWER "${BUILD_DIR_NAME}" BUILD_DIR_NAME_LOWER)
    if(BUILD_DIR_NAME_LOWER MATCHES "release")
        set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
    else()
        set(CMAKE_BUILD_TYPE Debug CACHE STRING "Build type" FORCE)
    endif()
endif()

string(TOLOWER "${CMAKE_BUILD_TYPE}" BUILD_TYPE_LOWER)
if(BUILD_TYPE_LOWER STREQUAL "debug")
    set(CMAKE_EXPORT_COMPILE_COMMANDS ON CACHE BOOL "Export compile commands for clangd" FORCE)
else()
    set(CMAKE_EXPORT_COMPILE_COMMANDS OFF CACHE BOOL "Export compile commands for clangd" FORCE)
    file(REMOVE "${CMAKE_BINARY_DIR}/compile_commands.json")
endif()

if(CMAKE_EXPORT_COMPILE_COMMANDS)
    add_custom_target(
        clangd_symlink ALL
        COMMAND ${CMAKE_COMMAND} -E create_symlink
                ${CMAKE_BINARY_DIR}/compile_commands.json
                ${CMAKE_SOURCE_DIR}/compile_commands.json
        COMMENT "Creating debug compile_commands.json symlink for clangd"
    )
endif()

# Keep executables at the build root, including the separately installed GPU helper.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}")
add_subdirectory(menu components/menu)
add_subdirectory(minibar components/minibar)
add_subdirectory(battery components/battery)
