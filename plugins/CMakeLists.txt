cmake_minimum_required(VERSION 3.22)
project(FlowPlugins VERSION 1.0.0 LANGUAGES C CXX)

include(FlowPlugin.cmake)
add_subdirectory(SchurPhaser)
add_subdirectory(PhaseAlign)
