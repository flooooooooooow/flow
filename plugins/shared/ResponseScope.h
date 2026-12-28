#pragma once

#include "AudioTap.h"
#include "SchurLookAndFeel.h"
#include "SpectrumEngine.h"

namespace schurUi
{

/** Common log-frequency display. The editor supplies the response and draws
    its own annotations. Only the editor timer reads from the audio tap. */
class ResponseScope : public juce::Component
{
public:
    enum class Mode { Phase, Spectrum, GroupDelay };

    void setMode (Mode m) { if (mode != m) { mode = m; repaint(); } }
    Mode getMode() const noexcept { return mode; }

    void resized() override { plot = getLocalBounds().toFloat().reduced (14.0f, 12.0f); }
    void mouseMove (const juce::MouseEvent& e) override { hoverX = e.position.x; repaint(); }
    void mouseExit (const juce::MouseEvent&) override { hoverX = -1.0f; repaint(); }

protected:
    explicit ResponseScope (float initialDelayScaleMs) : delayScaleMs (initialDelayScaleMs) {}

    static constexpr int kNumPoints = 480;
    static constexpr float kFreqMin = 20.0f;

    Mode mode = Mode::Phase;
    double sampleRate = 48000.0;
    float delayScaleMs;
    float hoverX = -1.0f;
    juce::Rectangle<float> plot;
    std::array<float, kNumPoints> freqHz {};
    std::array<float, kNumPoints> phaseTgt {}, phaseCur {};
    std::array<float, kNumPoints> delayTgt {}, delayCur {};
    SpectrumEngine spectrum;

    void updateResponse (AudioTap& tap, float smoothing, float headroom)
    {
        float peak = 1.0f;
        for (size_t i = 0; i < freqHz.size(); ++i)
        {
            peak = juce::jmax (peak, delayTgt[i]);
            phaseCur[i] += (phaseTgt[i] - phaseCur[i]) * smoothing;
            delayCur[i] += (delayTgt[i] - delayCur[i]) * smoothing;
        }
        delayScaleMs += (peak * headroom - delayScaleMs) * 0.08f;

        // Keep draining while the spectrum is hidden so the tap cannot back up.
        const int got = tap.pop (drainL.data(), drainR.data(), (int) drainL.size());
        if (mode == Mode::Spectrum)
        {
            if (got > 0)
            {
                for (int i = 0; i < got; ++i)
                    drainL[(size_t) i] = 0.5f * (drainL[(size_t) i] + drainR[(size_t) i]);
                spectrum.pushSamples (drainL.data(), got);
            }
            spectrum.render();
        }
        repaint();
    }

    float freqToX (float hz) const noexcept
    {
        const float fMax = (float) (sampleRate * 0.49);
        const float lo = std::log10 (kFreqMin), hi = std::log10 (fMax);
        const float t = (std::log10 (juce::jlimit (kFreqMin, fMax, hz)) - lo) / (hi - lo);
        return plot.getX() + t * plot.getWidth();
    }

    float specY (float db) const noexcept
    {
        const float n = juce::jlimit (0.0f, 1.0f, (db + 96.0f) / 102.0f);
        return plot.getBottom() - n * (plot.getHeight() * 0.96f);
    }

    float valueY (int i) const noexcept
    {
        if (mode == Mode::Phase)
        {
            const float p = juce::jlimit (-180.0f, 180.0f, phaseCur[(size_t) i]);
            return plot.getCentreY() - (p / 180.0f) * (plot.getHeight() * 0.46f);
        }
        if (mode == Mode::Spectrum)
            return specY (spectrum.dbAtFreq (freqHz[(size_t) i], sampleRate));

        const float n = juce::jlimit (0.0f, 1.0f, delayCur[(size_t) i] / juce::jmax (0.001f, delayScaleMs));
        return plot.getBottom() - n * (plot.getHeight() * 0.92f);
    }

    void drawSpectrum (juce::Graphics& g) const
    {
        juce::Path sp, edge;
        sp.startNewSubPath (plot.getX(), plot.getBottom());
        for (int i = 0; i < kNumPoints; ++i)
        {
            const float x = freqToX (freqHz[(size_t) i]), y = valueY (i);
            sp.lineTo (x, y);
            if (i == 0) edge.startNewSubPath (x, y); else edge.lineTo (x, y);
        }
        sp.lineTo (plot.getRight(), plot.getBottom());
        sp.closeSubPath();
        juce::ColourGradient fill (Palette::accent.withAlpha (0.30f), 0.0f, plot.getY(),
                                   Palette::accent.withAlpha (0.02f), 0.0f, plot.getBottom(), false);
        g.setGradientFill (fill);
        g.fillPath (sp);
        g.setColour (Palette::accent.withAlpha (0.20f));
        g.strokePath (edge, juce::PathStrokeType (3.0f, juce::PathStrokeType::curved));
        g.setColour (Palette::accent);
        g.strokePath (edge, juce::PathStrokeType (1.3f, juce::PathStrokeType::curved));
    }

private:
    std::array<float, 4096> drainL {}, drainR {};
    JUCE_DECLARE_NON_COPYABLE_WITH_LEAK_DETECTOR (ResponseScope)
};

} // namespace schurUi
