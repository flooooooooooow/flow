cmake_minimum_required(VERSION 3.22)
project(PhaseAlign VERSION 1.0.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

include(FetchContent)
FetchContent_Declare(
    JUCE
    GIT_REPOSITORY https://github.com/juce-framework/JUCE.git
    GIT_TAG        8.0.6
    GIT_SHALLOW    TRUE
)
FetchContent_MakeAvailable(JUCE)

option(PHASE_ALIGN_COPY_PLUGIN "Install plugin bundles after building" ON)
option(PHASE_ALIGN_TESTS "Build the offline processor and editor test" OFF)

juce_add_plugin(PhaseAlign
    COMPANY_NAME "Flow"
    BUNDLE_ID com.flow.phasealign
    PLUGIN_MANUFACTURER_CODE Flwr
    PLUGIN_CODE PhAl
    FORMATS VST3 AU Standalone
    PRODUCT_NAME "Phase Align"
    IS_SYNTH FALSE
    NEEDS_MIDI_INPUT FALSE
    NEEDS_MIDI_OUTPUT FALSE
    IS_MIDI_EFFECT FALSE
    EDITOR_WANTS_KEYBOARD_FOCUS FALSE
    COPY_PLUGIN_AFTER_BUILD ${PHASE_ALIGN_COPY_PLUGIN}
    VST3_CATEGORIES Fx Tools
)

juce_generate_juce_header(PhaseAlign)

# Reuse the Schur all-pass engine + shared look-and-feel from the sibling plugin.
set(SCHUR_SHARED "${CMAKE_CURRENT_SOURCE_DIR}/../SchurPhaser/Source")

target_sources(PhaseAlign
    PRIVATE
        Source/PluginProcessor.cpp
        Source/PluginEditor.cpp
        Source/ScopeView.cpp
        ${SCHUR_SHARED}/SchurLatticeDSP.cpp
)

target_include_directories(PhaseAlign PRIVATE ${SCHUR_SHARED})

target_compile_definitions(PhaseAlign
    PUBLIC
        JUCE_WEB_BROWSER=0
        JUCE_USE_CURL=0
        JUCE_VST3_CAN_REPLACE_VST2=0
        JUCE_DISPLAY_SPLASH_SCREEN=0
)

target_link_libraries(PhaseAlign
    PRIVATE
        juce::juce_audio_utils
        juce::juce_dsp
    PUBLIC
        juce::juce_recommended_config_flags
        juce::juce_recommended_lto_flags
        juce::juce_recommended_warning_flags
)

if(PHASE_ALIGN_TESTS)
    enable_testing()
    target_compile_definitions(PhaseAlign PRIVATE JUCE_MODAL_LOOPS_PERMITTED=1)
    add_executable(PhaseAlignTest tests/PhaseAlignTest.cpp)
    target_include_directories(PhaseAlignTest PRIVATE Source ${SCHUR_SHARED}
        "$<TARGET_PROPERTY:PhaseAlign,INCLUDE_DIRECTORIES>")
    target_compile_definitions(PhaseAlignTest PRIVATE "$<TARGET_PROPERTY:PhaseAlign,COMPILE_DEFINITIONS>")
    target_link_libraries(PhaseAlignTest PRIVATE PhaseAlign)
    add_test(NAME PhaseAlignTest COMMAND PhaseAlignTest)
endif()
