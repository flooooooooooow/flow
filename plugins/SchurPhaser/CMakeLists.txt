cmake_minimum_required(VERSION 3.22)
project(SchurPhaser VERSION 1.0.0 LANGUAGES C CXX)
include(../FlowPlugin.cmake)
flow_plugin(SchurPhaser "Schur Phase" SchP Modulation PhaseScope 10)
