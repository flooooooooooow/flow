#include "PluginEditor.h"
#include "VisualsTest.h"

int main (int argc, char** argv)
{
    juce::ScopedJuceInitialiser_GUI gui;
    SchurPhaserAudioProcessor processor;
    processor.prepareToPlay (48000, 128);
    std::unique_ptr<juce::AudioProcessorEditor> editor (processor.createEditor());
    ToolbarTest controls (*editor, 8);
    auto* division = dynamic_cast<juce::ComboBox*> (editor->findChildWithID ("division"));
    check (division && ! division->isVisible(), "Free running default");
    renderEditor (*editor, argc > 1 ? argv[1] : nullptr);

    auto select = [&] (int id)
    {
        controls.menu->setSelectedId (id, juce::sendNotificationSync);
        dispatch (180);
        check (processor.matchingProgram() == id - 1, "Preset recall");
    };
    select (6);
    auto* rate = editor->findChildWithID ("rate");
    check (rate && ! rate->isEnabled(), "Disable rate while synced");
    check (controls.menu->getText() == juce::String::fromUTF8 ("Sync · 1/8T"), "UTF-8 preset label");
    check (division->isVisible() && division->getSelectedId() == 10, "Triplet sync");
    auto saved = juce::JSON::toString (processor.snapshot());
    controls.click ("undo");
    check (! division->isVisible() && rate->isEnabled(), "Undo sync");
    controls.click ("redo");
    check (division->isVisible(), "Redo sync");
    controls.click ("compare");
    select (2);
    check (! division->isVisible(), "Free rate");
    controls.click ("compare");
    check (division->isVisible() && processor.matchingProgram() == 5, "Recall A");
    controls.click ("compare");
    check (! division->isVisible() && processor.matchingProgram() == 1, "Recall B");
    check (processor.applySnapshot (juce::JSON::parse (saved)), "Restore snapshot");
    dispatch();
    check (division->isVisible() && division->getSelectedId() == 10, "Restored division");
    renderEditor (*editor, argc > 2 ? argv[2] : nullptr);

    juce::AudioBuffer<float> audio (2, 128);
    juce::MidiBuffer midi;
    audio.clear();
    audio.setSample (0, 0, 1.0f);
    controls.click ("bypass");
    processor.processBlock (audio, midi);
    check (audio.getSample (0, 0) == 1.0f, "Dry bypass");
    controls.click ("bypass");
    processor.processBlock (audio, midi);
    check (std::abs (audio.getSample (0, 0) - 1.0f) > 0.001f, "Active phaser");
    visualTests::testEditor (*editor, processor.tap);
    editor.reset();
    dispatch();
}
