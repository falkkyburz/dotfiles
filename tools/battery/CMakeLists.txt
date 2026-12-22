cmake_minimum_required(VERSION 3.25)
project(battery LANGUAGES CXX)

add_executable(battery-daemon battery.cpp)
target_compile_features(battery-daemon PRIVATE cxx_std_20)
target_compile_options(battery-daemon PRIVATE -Wall -Wextra -Wpedantic)
install(TARGETS battery-daemon RUNTIME DESTINATION bin)
