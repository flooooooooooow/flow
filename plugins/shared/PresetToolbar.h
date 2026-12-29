#pragma once
#include "PresetProcessor.h"

namespace schurUi
{
class PresetToolbar : public juce::Component, private juce::Timer
{
public:
    PresetToolbar (PresetProcessor&, const juce::String& extension);
    void resized() override;
    void beginEdit();

private:
    void choosePreset (bool saving);
    void timerCallback() override;

    PresetProcessor& audioProcessor;
    const juce::String suffix;
    juce::ComboBox presets;
    juce::TextButton compare, bypass, undo, redo, load, save;
    std::unique_ptr<juce::FileChooser> chooser;
};
}
