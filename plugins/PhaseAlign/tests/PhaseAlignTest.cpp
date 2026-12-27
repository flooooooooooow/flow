#include "PluginEditor.h"
#include <iostream>
#include "VisualsTest.h"

int main (int argc, char** argv)
{
    juce::ScopedJuceInitialiser_GUI gui;
    PhaseAlignAudioProcessor processor;
    processor.prepareToPlay (48000, 128);
    std::unique_ptr<juce::AudioProcessorEditor> editor (processor.createEditor());
    ToolbarTest controls (*editor, 6);
    auto* menu = controls.menu;
    renderEditor (*editor, argc > 1 ? argv[1] : nullptr);
    auto delay = [&] { return processor.apvts.getRawParameterValue ("delay")->load(); };
    menu->setSelectedId (2, juce::sendNotificationSync);
    check (std::abs (delay() - 3.0f) < 0.001f, "Kick preset");
    juce::TemporaryFile saved (".phasealign");
    check (saved.getFile().replaceWithText (juce::JSON::toString (processor.snapshot())), "Save preset");
    juce::MemoryBlock state;
    processor.getStateInformation (state);
    check (! processor.applySnapshot (juce::JSON::parse ("{\"delay\":0}")), "Reject incomplete preset");
    check (std::abs (delay() - 3.0f) < 0.001f, "Rejected preset leaves controls alone");
    dispatch (180);
    controls.click ("undo");
    check (delay() == 0.0f, "Undo preset");
    controls.click ("redo");
    check (std::abs (delay() - 3.0f) < 0.001f, "Redo preset");
    controls.click ("compare");
    menu->setSelectedId (4, juce::sendNotificationSync);
    controls.click ("compare");
    check (std::abs (delay() - 3.0f) < 0.001f, "Restore A");
    controls.click ("compare");
    check (std::abs (delay() - 1.5f) < 0.001f, "Restore B");

    check (processor.applySnapshot (juce::JSON::parse (saved.getFile())), "Load saved preset");
    check (std::abs (delay() - 3.0f) < 0.001f, "Saved delay");
    processor.prepareToPlay (48000, 128);
    juce::AudioBuffer<float> audio (2, 128);
    juce::MidiBuffer midi;
    audio.clear();
    audio.setSample (0, 0, 1.0f);
    controls.click ("bypass");
    processor.processBlock (audio, midi);
    check (audio.getSample (0, 0) == 1.0f, "Dry bypass");
    controls.click ("bypass");
    processor.processBlock (audio, midi);
    check (audio.getSample (0, 0) == 0.0f, "Delay engaged");
    processor.setCurrentProgram (0);
    processor.setStateInformation (state.getData(), (int) state.getSize());
    check (std::abs (delay() - 3.0f) < 0.001f, "Host state restore");
    dispatch (150);
    check (menu->getSelectedId() == 2, "Preset label after restore");
    auto image = editor->createComponentSnapshot (editor->getLocalBounds());
    check (image.isValid(), "Offscreen editor");
    visualTests::testEditor (*editor, processor.tap);
    editor.reset();
    dispatch (60);
    std::cout << "Phase Align processor and editor checks passed\n";
}
