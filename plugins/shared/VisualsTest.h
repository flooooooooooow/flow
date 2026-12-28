#pragma once

#include "EditorTest.h"
#include "ResponseScope.h"
#include "CorrelationMeter.h"

namespace visualTests
{
using namespace schurUi;

inline void testTap()
{
    AudioTap tap;
    tap.prepare (8);
    float l[8] {}, r[8] {};
    const float samples[] { 0, 1, 2, 3, 4, 5, 6, 7 };
    tap.push (samples, nullptr, 6);
    check (tap.pop (l, r, 5) == 5 && juce::exactlyEqual (l[4], 4.0f)
           && juce::exactlyEqual (r[4], 4.0f), "Tap duplicates mono");
    tap.push (samples, samples + 1, 7);
    check (tap.pop (l, r, 8) == 7 && juce::exactlyEqual (l[0], 5.0f)
           && juce::exactlyEqual (l[6], 5.0f) && juce::exactlyEqual (r[6], 6.0f),
           "Full tap preserves unread frames across wraparound");
    check (tap.numReady() == 0, "Tap drained");
}

struct TestScope : ResponseScope
{
    TestScope() : ResponseScope (4.0f) {}

    void run (double rate)
    {
        sampleRate = rate;
        setSize (508, 224);
        const float top = (float) (0.49 * rate);
        check (std::abs (freqToX (std::sqrt (20.0f * top)) - 254.0f) < 0.001f, "Log scale");
        check (juce::exactlyEqual (freqToX (0.0f), 14.0f)
               && juce::exactlyEqual (freqToX (top * 2), 494.0f), "Axis clamps");

        AudioTap tap;
        tap.prepare();
        constexpr int n = SpectrumEngine::fftSize;
        std::array<float, n> tone, opposite;
        const float hz = (float) (rate * 32 / n);
        for (int i = 0; i < n; ++i)
        {
            tone[(size_t) i] = (float) std::sin (juce::MathConstants<double>::twoPi * i * 32 / n);
            opposite[(size_t) i] = -tone[(size_t) i];
        }
        auto read = [&] { return spectrum.dbAtFreq (hz, sampleRate); };
        auto tick = [&] { updateResponse (tap, 0.4f, 1.15f); };
        tap.push (tone.data(), nullptr, n);
        tick();
        check (tap.numReady() == 0 && juce::exactlyEqual (read(), -120.0f), "Hidden scope drains without analysis");

        setMode (Mode::Spectrum);
        tap.push (tone.data(), opposite.data(), n);
        tick();
        check (juce::exactlyEqual (read(), -120.0f), "Opposite polarities cancel");
        tap.push (tone.data(), nullptr, 127);
        tap.push (tone.data() + 127, nullptr, n - 127);
        tick();
        check (std::abs (read() + 60.0f) < 0.02f, "First FFT attack");
        tick();
        check (std::abs (read() + 30.0f) < 0.02f, "Spectrum smooths between blocks");
        tap.push (tone.data(), opposite.data(), n);
        tick();
        check (std::abs (read() + 55.2f) < 0.02f, "FFT release");
    }
};

inline void testMeter()
{
    std::atomic<float> input { -1.0f };
    CorrelationMeter meter (input);
    meter.setSize (300, 60);
    auto pixel = [&] (int x)
    {
        return meter.createComponentSnapshot (meter.getLocalBounds()).getPixelAt (x, 31);
    };
    check (pixel (286) == Palette::accent, "Positive correlation");
    for (int i = 0; i < 20; ++i) meter.refresh();
    check (pixel (15) == juce::Colour (0xffe8705a), "Negative correlation");
    input.store (0.0f);
    for (int i = 0; i < 20; ++i) meter.refresh();
    check (pixel (149) == juce::Colour (0xffe8705a), "Zero correlation");
}

inline void testEditor (juce::AudioProcessorEditor& editor, AudioTap& tap)
{
    ResponseScope* scope = nullptr;
    for (auto* child : editor.getChildren())
        if (auto* view = dynamic_cast<ResponseScope*> (child)) scope = view;
    check (scope != nullptr, "Editor scope");
    for (auto mode : { ResponseScope::Mode::Spectrum, ResponseScope::Mode::GroupDelay,
                       ResponseScope::Mode::Phase })
    {
        scope->setMode (mode);
        float block[128] {};
        tap.push (block, nullptr, 128);
        for (int i = 0; i < 20 && tap.numReady() > 0; ++i) dispatch (25);
        check (scope->getMode() == mode && tap.numReady() == 0, "Editor timer consumes the tap");
        check (scope->createComponentSnapshot (scope->getLocalBounds()).isValid(), "Scope paint");
    }
    testTap();
    for (double rate : { 44100.0, 48000.0, 96000.0 }) TestScope().run (rate);
    testMeter();
}
} // namespace visualTests
