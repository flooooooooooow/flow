#pragma once

#include <JuceHeader.h>
#include "PluginProcessor.h"
#include "SchurLookAndFeel.h"   // shared look-and-feel (../SchurPhaser/Source)
#include "CorrelationMeter.h"   // shared correlation meter
#include "PluginTopBar.h"       // shared house-style top bar
#include "ScopeView.h"

class PhaseAlignAudioProcessorEditor : public juce::AudioProcessorEditor, private juce::Timer
{
public:
    explicit PhaseAlignAudioProcessorEditor (PhaseAlignAudioProcessor&);
    ~PhaseAlignAudioProcessorEditor() override { setLookAndFeel (nullptr); }

    void paint (juce::Graphics& g) override;
    void resized() override;

private:
    PhaseAlignAudioProcessor& audioProcessor;
    schurUi::SchurLookAndFeel laf;

    ScopeView scope;
    schurUi::CorrelationMeter meter;
    juce::ComboBox presets;
    juce::TextButton compare, bypass, undo, redo, load, save;
    std::unique_ptr<juce::FileChooser> chooser;
    void choosePreset (bool saving);
    void timerCallback() override;
    void beginEdit();
    schurUi::PluginTopBar     topBar;      // transparent strip: title + view tabs

    void toggleInvert();

    juce::Slider delaySlider, freqSlider, stagesSlider, spreadSlider, mixSlider;
    juce::Label  delayLabel, freqLabel, stagesLabel, spreadLabel, mixLabel;

    using SAtt = juce::AudioProcessorValueTreeState::SliderAttachment;
    std::unique_ptr<SAtt> delayAtt, freqAtt, stagesAtt, spreadAtt, mixAtt;

    JUCE_DECLARE_NON_COPYABLE_WITH_LEAK_DETECTOR (PhaseAlignAudioProcessorEditor)
};
