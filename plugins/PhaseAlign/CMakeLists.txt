cmake_minimum_required(VERSION 3.22)
project(PhaseAlign VERSION 1.0.0 LANGUAGES C CXX)

# Keep the original single-plugin build flags working.
if(DEFINED PHASE_ALIGN_COPY_PLUGIN)
    set(FLOW_COPY_PLUGINS "${PHASE_ALIGN_COPY_PLUGIN}")
endif()
if(DEFINED PHASE_ALIGN_TESTS)
    set(FLOW_PLUGIN_TESTS "${PHASE_ALIGN_TESTS}")
endif()
include(../FlowPlugin.cmake)
flow_plugin(PhaseAlign "Phase Align" PhAl Tools ScopeView 6)
