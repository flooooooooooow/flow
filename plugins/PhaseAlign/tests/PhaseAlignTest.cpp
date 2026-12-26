#include "PluginEditor.h"
#include <iostream>
#include <stdexcept>

static void check (bool ok, const char* message)
{
    if (! ok) throw std::runtime_error (message);
}

int main()
{
    juce::ScopedJuceInitialiser_GUI gui;
    PhaseAlignAudioProcessor processor;
    processor.prepareToPlay (48000, 128);
    std::unique_ptr<juce::AudioProcessorEditor> editor (processor.createEditor());
    auto click = [&] (const char* id)
    {
        auto* button = dynamic_cast<juce::Button*> (editor->findChildWithID (id));
        check (button != nullptr && button->isEnabled(), id);
        button->triggerClick();
        juce::MessageManager::getInstance()->runDispatchLoopUntil (50);
    };

    auto* menu = dynamic_cast<juce::ComboBox*> (editor->findChildWithID ("presets"));
    check (menu != nullptr && menu->getNumItems() == 6, "Factory presets");
    auto delay = [&] { return processor.apvts.getRawParameterValue ("delay")->load(); };
    menu->setSelectedId (2, juce::sendNotificationSync);
    check (std::abs (delay() - 3.0f) < 0.001f, "Kick preset");
    juce::TemporaryFile saved (".phasealign");
    check (saved.getFile().replaceWithText (juce::JSON::toString (processor.snapshot())), "Save preset");
    juce::MemoryBlock state;
    processor.getStateInformation (state);
    check (! processor.applySnapshot (juce::JSON::parse ("{\"delay\":0}")), "Reject incomplete preset");
    check (std::abs (delay() - 3.0f) < 0.001f, "Rejected preset leaves controls alone");
    juce::MessageManager::getInstance()->runDispatchLoopUntil (180);
    click ("undo");
    check (delay() == 0.0f, "Undo preset");
    click ("redo");
    check (std::abs (delay() - 3.0f) < 0.001f, "Redo preset");
    click ("compare");
    menu->setSelectedId (4, juce::sendNotificationSync);
    click ("compare");
    check (std::abs (delay() - 3.0f) < 0.001f, "Restore A");
    click ("compare");
    check (std::abs (delay() - 1.5f) < 0.001f, "Restore B");

    check (processor.applySnapshot (juce::JSON::parse (saved.getFile())), "Load saved preset");
    check (std::abs (delay() - 3.0f) < 0.001f, "Saved delay");
    processor.prepareToPlay (48000, 128);
    juce::AudioBuffer<float> audio (2, 128);
    juce::MidiBuffer midi;
    audio.clear();
    audio.setSample (0, 0, 1.0f);
    click ("bypass");
    processor.processBlock (audio, midi);
    check (audio.getSample (0, 0) == 1.0f, "Dry bypass");
    click ("bypass");
    processor.processBlock (audio, midi);
    check (audio.getSample (0, 0) == 0.0f, "Delay engaged");
    processor.setCurrentProgram (0);
    processor.setStateInformation (state.getData(), (int) state.getSize());
    check (std::abs (delay() - 3.0f) < 0.001f, "Host state restore");
    juce::MessageManager::getInstance()->runDispatchLoopUntil (150);
    check (menu->getSelectedId() == 2, "Preset label after restore");
    auto image = editor->createComponentSnapshot (editor->getLocalBounds());
    check (image.isValid(), "Offscreen editor");
    editor.reset();
    juce::MessageManager::getInstance()->runDispatchLoopUntil (60);
    std::cout << "Phase Align processor and editor checks passed\n";
}
