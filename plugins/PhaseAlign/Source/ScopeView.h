#pragma once

#include <JuceHeader.h>
#include "PluginProcessor.h"
#include "ResponseScope.h"

//==============================================================================
/** The alignment visualiser: the all-pass network's phase (the thing you are
    dialling) against a 0-degree reference, or its group delay, on a log-freq
    axis. A vertical marker tracks the pivot frequency and a readout reports the
    total corrective latency (delay line + all-pass group delay at the pivot). */
class ScopeView : public schurUi::ResponseScope,
                  private juce::Timer
{
public:
    explicit ScopeView (PhaseAlignAudioProcessor& proc);
    ~ScopeView() override;

    void paint (juce::Graphics& g) override;

private:
    void timerCallback() override;

    PhaseAlignAudioProcessor& processor;
    float pivotHz = 200.0f;
    float extraDelayMs = 0.0f;
    bool  inverted = false;

    JUCE_DECLARE_NON_COPYABLE_WITH_LEAK_DETECTOR (ScopeView)
};
