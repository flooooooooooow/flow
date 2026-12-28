#pragma once

#include <JuceHeader.h>
#include "PluginProcessor.h"
#include "ResponseScope.h"

namespace schurUi
{

//==============================================================================
/** The main visualiser: a live, log-frequency analysis of the Schur all-pass
    cascade. Shows the audible notch comb (filled), plus a switchable primary
    curve — the all-pass phase or its group delay — animated from a lock-free
    snapshot the audio thread publishes each block. */
class PhaseScope : public ResponseScope,
                   private juce::Timer
{
public:
    explicit PhaseScope (SchurPhaserAudioProcessor& proc);
    ~PhaseScope() override;

    void paint (juce::Graphics& g) override;

private:
    void timerCallback() override;

    SchurPhaserAudioProcessor& processor;
    std::array<float, kNumPoints> notchTgt {}, notchCur {};

    float idlePhase    = 0.0f;     // fallback LFO when transport is stopped

    JUCE_DECLARE_NON_COPYABLE_WITH_LEAK_DETECTOR (PhaseScope)
};

//==============================================================================
/** A compact meter of the Schur reflection coefficients k_i. Each section is a
    vertical bar from the centre line to ±k_i; the faint marker is the design
    value, the bright bar the live modulated value. This is the lattice's
    signature — the numbers that actually define the all-pass. */
class ReflectionLattice : public juce::Component,
                          private juce::Timer
{
public:
    explicit ReflectionLattice (SchurPhaserAudioProcessor& proc);
    ~ReflectionLattice() override;

    void paint (juce::Graphics& g) override;

private:
    void timerCallback() override;

    SchurPhaserAudioProcessor& processor;
    std::array<float, schur::kMaxOrder> liveCur {}, baseCur {};
    int order = 4;
    float idlePhase = 0.0f;

    JUCE_DECLARE_NON_COPYABLE_WITH_LEAK_DETECTOR (ReflectionLattice)
};

} // namespace schurUi
