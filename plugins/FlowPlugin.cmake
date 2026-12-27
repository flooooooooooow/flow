include_guard(GLOBAL)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

include("${CMAKE_CURRENT_LIST_DIR}/SchurDSP.cmake")
include(FetchContent)
FetchContent_Declare(JUCE
    GIT_REPOSITORY https://github.com/juce-framework/JUCE.git
    GIT_TAG 8.0.6 GIT_SHALLOW TRUE)
FetchContent_MakeAvailable(JUCE)

option(FLOW_PLUGIN_TESTS "Run offline processor and editor tests with CTest" OFF)
option(FLOW_COPY_PLUGINS "Copy built plugin bundles into the host's plugin directories" ON)
option(FLOW_PLUGINVAL "Validate AU bundles and run pluginval on VST3 bundles" OFF)
if(FLOW_PLUGIN_TESTS OR FLOW_PLUGINVAL)
    enable_testing()
    add_custom_target(check_plugins
        COMMAND "${CMAKE_CTEST_COMMAND}" -C "$<CONFIG>" --output-on-failure --no-tests=error
        WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
        USES_TERMINAL)
endif()
if(FLOW_PLUGINVAL)
    find_program(PLUGINVAL_EXECUTABLE pluginval HINTS /Applications/pluginval.app/Contents/MacOS REQUIRED)
endif()

if(FLOW_PLUGIN_TESTS)
    add_executable(SchurDSPTest "${CMAKE_CURRENT_LIST_DIR}/SchurPhaser/tests/dsp_test.cpp")
    target_link_libraries(SchurDSPTest PRIVATE flow_dsp::schur)
    add_test(NAME SchurDSPTest COMMAND SchurDSPTest)
    add_dependencies(check_plugins SchurDSPTest)
endif()

if(FLOW_PLUGINVAL AND APPLE)
    add_executable(FlowAudioUnitTest "${CMAKE_CURRENT_LIST_DIR}/shared/AudioUnitTest.mm")
    target_link_libraries(FlowAudioUnitTest PRIVATE "-framework Cocoa" "-framework AudioToolbox")
endif()

function(flow_plugin target product code category view parameter_count)
    set(root "${CMAKE_CURRENT_FUNCTION_LIST_DIR}")
    string(TOLOWER "${target}" bundle)
    juce_add_plugin(${target}
        COMPANY_NAME Flow
        BUNDLE_ID "com.flow.${bundle}"
        PLUGIN_MANUFACTURER_CODE Flwr
        PLUGIN_CODE ${code}
        FORMATS VST3 AU Standalone
        PRODUCT_NAME "${product}"
        IS_SYNTH FALSE
        NEEDS_MIDI_INPUT FALSE
        NEEDS_MIDI_OUTPUT FALSE
        IS_MIDI_EFFECT FALSE
        EDITOR_WANTS_KEYBOARD_FOCUS FALSE
        COPY_PLUGIN_AFTER_BUILD ${FLOW_COPY_PLUGINS}
        VST3_CATEGORIES Fx ${category})
    juce_generate_juce_header(${target})
    target_sources(${target} PRIVATE
        "${root}/shared/PresetProcessor.cpp" "${root}/shared/PresetToolbar.cpp"
        Source/PluginProcessor.cpp Source/PluginEditor.cpp "Source/${view}.cpp")
    target_include_directories(${target} PRIVATE "${root}/shared" "${root}/SchurPhaser/Source")
    target_compile_definitions(${target} PUBLIC
        JUCE_WEB_BROWSER=0 JUCE_USE_CURL=0 JUCE_VST3_CAN_REPLACE_VST2=0)
    target_link_libraries(${target}
        PRIVATE juce::juce_audio_utils juce::juce_dsp "$<LINK_ONLY:flow_dsp::schur>"
        PUBLIC juce::juce_recommended_config_flags juce::juce_recommended_warning_flags)

    if(FLOW_PLUGIN_TESTS)
        target_compile_definitions(${target} PUBLIC JUCE_MODAL_LOOPS_PERMITTED=1)
        add_executable(${target}Test "tests/${target}Test.cpp")
        target_include_directories(${target}Test PRIVATE Source "$<TARGET_PROPERTY:${target},INCLUDE_DIRECTORIES>")
        target_compile_definitions(${target}Test PRIVATE "$<TARGET_PROPERTY:${target},COMPILE_DEFINITIONS>")
        target_link_libraries(${target}Test PRIVATE ${target})
        add_test(NAME ${target}Test COMMAND ${target}Test)
        add_dependencies(check_plugins ${target}Test)
    else()
        target_link_libraries(${target} PUBLIC juce::juce_recommended_lto_flags)
    endif()
    if(FLOW_PLUGINVAL)
        if(TARGET ${target}_AU)
            add_dependencies(check_plugins FlowAudioUnitTest ${target}_AU)
            add_test(NAME ${target}AU COMMAND FlowAudioUnitTest
                "$<TARGET_BUNDLE_DIR:${target}_AU>" ${code} ${parameter_count})
        endif()
        add_dependencies(check_plugins ${target}_VST3)
        # JUCE stores the plugin root separately from the Linux shared object.
        get_target_property(vst3_path ${target}_VST3 JUCE_PLUGIN_ARTEFACT_FILE)
        add_test(NAME ${target}VST3 COMMAND "${PLUGINVAL_EXECUTABLE}"
            --strictness-level 5 --skip-gui-tests --validate "${vst3_path}")
    endif()
endfunction()
