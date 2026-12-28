#pragma once
#include <JuceHeader.h>

namespace schurUi
{
struct PresetVal { const char* id; float value; };
struct Preset { const char* name; std::vector<PresetVal> vals; };

class PresetProcessor : public juce::AudioProcessor
{
public:
    PresetProcessor (juce::AudioProcessorValueTreeState::ParameterLayout,
                     const std::vector<Preset>& factoryPrograms);

    int getNumPrograms() override;
    int getCurrentProgram() override { return currentProgram; }
    void setCurrentProgram (int) override;
    const juce::String getProgramName (int) override;
    void changeProgramName (int, const juce::String&) override {}
    int matchingProgram() const;
    juce::var snapshot() const;
    bool applySnapshot (const juce::var&);
    void switchBank();
    bool isUsingB() const { return usingB; }

    juce::UndoManager history;
    juce::AudioProcessorValueTreeState apvts;
    std::atomic<bool> bypassed { false };

private:
    const std::vector<Preset>& programs;
    std::vector<juce::RangedAudioParameter*> parameters;
    std::atomic<int> currentProgram { 0 };
    juce::var alternate;
    bool usingB = false;
};
}
