#include "PluginEditor.h"

namespace
{
constexpr int kWidth   = 660;
constexpr int kHeight  = 558;
constexpr int kMargin  = 18;
constexpr int kToolbarH = 44;
constexpr int kViewH   = 34;
constexpr int kChrome  = kToolbarH + kViewH;
constexpr int kScopeH  = 232;
constexpr int kMeterH  = 52;
constexpr int kGap     = 12;
constexpr int kLabelH  = 15;
} // namespace

PhaseAlignAudioProcessorEditor::PhaseAlignAudioProcessorEditor (PhaseAlignAudioProcessor& p)
    : AudioProcessorEditor (&p), audioProcessor (p), scope (p), meter (p.snapCorrelation)
{
    setLookAndFeel (&laf);
    setSize (kWidth, kHeight);
    setResizable (false, false);

    addAndMakeVisible (scope);
    addAndMakeVisible (meter);

    presets.setComponentID ("presets");
    presets.setTextWhenNothingSelected ("Custom");
    for (int i = 0; i < p.getNumPrograms(); ++i)
        presets.addItem (p.getProgramName (i), i + 1);
    presets.onChange = [this]
    {
        beginEdit();
        audioProcessor.setCurrentProgram (presets.getSelectedId() - 1);
        timerCallback();
    };
    addAndMakeVisible (presets);

    auto addButton = [this] (juce::TextButton& b, const char* id, const char* text, auto action)
    {
        b.setComponentID (id);
        b.setButtonText (text);
        b.setColour (juce::TextButton::buttonColourId, schurUi::Palette::track);
        b.setColour (juce::TextButton::buttonOnColourId, schurUi::Palette::accentDim);
        b.onClick = [this, action] { action(); timerCallback(); };
        addAndMakeVisible (b);
    };
    addButton (compare, "compare", "", [this]
    {
        auto& proc = audioProcessor;
        auto current = proc.snapshot();
        beginEdit();
        if (proc.alternate.isObject()) proc.applySnapshot (proc.alternate);
        proc.alternate = current;
        proc.usingB = ! proc.usingB;
    });
    addButton (bypass, "bypass", "Bypass", [this]
    {
        audioProcessor.bypassed.store (! audioProcessor.bypassed.load());
    });
    addButton (undo, "undo", "Undo", [this] { beginEdit(); audioProcessor.history.undo(); });
    addButton (redo, "redo", "Redo", [this] { beginEdit(); audioProcessor.history.redo(); });
    addButton (load, "load", "Load", [this] { choosePreset (false); });
    addButton (save, "save", "Save", [this] { choosePreset (true); });
    timerCallback();
    startTimerHz (10);

    // ---- transparent strip below: plugin name + view tabs + invert ----
    addAndMakeVisible (topBar);
    topBar.setDrawBackground (false);
    topBar.setTitle ("PHASE ALIGN");
    topBar.setSubtitle ("All-Pass Phase Rotator");

    using M = ScopeView::Mode;
    topBar.addTab ("PHASE",    [this] { return scope.getMode() == M::Phase; },      [this] { scope.setMode (M::Phase); topBar.repaint(); });
    topBar.addTab ("SPECTRUM", [this] { return scope.getMode() == M::Spectrum; },   [this] { scope.setMode (M::Spectrum); topBar.repaint(); });
    topBar.addTab ("DELAY",    [this] { return scope.getMode() == M::GroupDelay; }, [this] { scope.setMode (M::GroupDelay); topBar.repaint(); });
    topBar.addTab (juce::String::fromUTF8 ("\xc3\xb8 INV"),
                   [this] { return *audioProcessor.apvts.getRawParameterValue ("invert") > 0.5f; },
                   [this] { toggleInvert(); });

    auto addKnob = [&] (juce::Slider& s, juce::Label& l, const juce::String& name,
                        juce::Colour accent, const juce::String& suffix = {})
    {
        addAndMakeVisible (s);
        addAndMakeVisible (l);
        schurUi::styleKnob (s, accent, suffix);
        schurUi::styleLabel (l, name);
    };

    addKnob (delaySlider,  delayLabel,  "DELAY",  schurUi::Palette::accent, " ms");
    addKnob (freqSlider,   freqLabel,   "FREQ",   schurUi::Palette::accent, " Hz");
    addKnob (stagesSlider, stagesLabel, "STAGES", schurUi::Palette::accent2);
    addKnob (spreadSlider, spreadLabel, "SPREAD", schurUi::Palette::accent2);
    addKnob (mixSlider,    mixLabel,    "MIX",    schurUi::Palette::accent);

    delayAtt  = std::make_unique<SAtt> (audioProcessor.apvts, "delay", delaySlider);
    freqAtt   = std::make_unique<SAtt> (audioProcessor.apvts, "freq", freqSlider);
    stagesAtt = std::make_unique<SAtt> (audioProcessor.apvts, "stages", stagesSlider);
    spreadAtt = std::make_unique<SAtt> (audioProcessor.apvts, "spread", spreadSlider);
    mixAtt    = std::make_unique<SAtt> (audioProcessor.apvts, "mix", mixSlider);
}

void PhaseAlignAudioProcessorEditor::beginEdit()
{
    audioProcessor.apvts.copyState(); // Flush pending parameter changes into the previous transaction.
    audioProcessor.history.beginNewTransaction();
}

void PhaseAlignAudioProcessorEditor::timerCallback()
{
    presets.setSelectedId (audioProcessor.matchingProgram() + 1, juce::dontSendNotification);
    compare.setButtonText (audioProcessor.usingB ? "A / [B]" : "[A] / B");
    bypass.setToggleState (audioProcessor.bypassed.load(), juce::dontSendNotification);
    undo.setEnabled (audioProcessor.history.canUndo());
    redo.setEnabled (audioProcessor.history.canRedo());
    topBar.repaint();
}

void PhaseAlignAudioProcessorEditor::choosePreset (bool saving)
{
    using Browser = juce::FileBrowserComponent;
    chooser = std::make_unique<juce::FileChooser> (saving ? "Save Phase Align preset" : "Load Phase Align preset",
                                                   juce::File(), "*.phasealign");
    const auto mode = saving ? Browser::saveMode | Browser::warnAboutOverwriting : Browser::openMode;
    chooser->launchAsync (mode | Browser::canSelectFiles,
        [self = juce::Component::SafePointer<PhaseAlignAudioProcessorEditor> (this), saving]
        (const juce::FileChooser& dialog)
        {
            auto file = dialog.getResult();
            if (! self || file == juce::File()) return;
            auto& processorRef = self->audioProcessor;
            if (saving)
            {
                if (! file.getFileExtension().isEmpty() || ! file.withFileExtension ("phasealign").exists())
                {
                    if (file.getFileExtension().isEmpty()) file = file.withFileExtension ("phasealign");
                    if (file.replaceWithText (juce::JSON::toString (processorRef.snapshot()))) return;
                }
            }
            else if (file.getSize() < 65536)
            {
                self->beginEdit();
                if (processorRef.applySnapshot (juce::JSON::parse (file))) return;
            }
            juce::AlertWindow::showMessageBoxAsync (juce::MessageBoxIconType::WarningIcon,
                "Phase Align", saving ? "Could not save preset." : "Could not load preset.");
        });
}

void PhaseAlignAudioProcessorEditor::toggleInvert()
{
    if (auto* p = audioProcessor.apvts.getParameter ("invert"))
    {
        beginEdit();
        const bool now = *audioProcessor.apvts.getRawParameterValue ("invert") > 0.5f;
        p->setValueNotifyingHost (now ? 0.0f : 1.0f);
    }
    topBar.repaint();
}

void PhaseAlignAudioProcessorEditor::paint (juce::Graphics& g)
{
    auto bounds = getLocalBounds().toFloat();
    juce::ColourGradient bg (schurUi::Palette::bgTop, bounds.getCentreX(), (float) kToolbarH,
                             schurUi::Palette::bgBottom, bounds.getCentreX(), bounds.getBottom(), false);
    g.setGradientFill (bg);
    g.fillAll();
}

void PhaseAlignAudioProcessorEditor::resized()
{
    auto row = getLocalBounds().removeFromTop (kToolbarH).reduced (kMargin, 7);
    for (auto* b : { &compare, &bypass, &undo, &redo })
        b->setBounds (row.removeFromLeft (72).reduced (2, 0));
    for (auto* b : { &save, &load })
        b->setBounds (row.removeFromRight (62).reduced (2, 0));
    presets.setBounds (row.reduced (4, 0));
    topBar.setBounds (0, kToolbarH, getWidth(), kViewH);

    auto area = getLocalBounds();
    area.removeFromTop (kChrome);
    area = area.reduced (kMargin);

    scope.setBounds (area.removeFromTop (kScopeH));
    area.removeFromTop (kGap);
    meter.setBounds (area.removeFromTop (kMeterH));
    area.removeFromTop (kGap + 4);

    juce::Slider* sliders[] = { &delaySlider, &freqSlider, &stagesSlider, &spreadSlider, &mixSlider };
    juce::Label*  labels[]  = { &delayLabel, &freqLabel, &stagesLabel, &spreadLabel, &mixLabel };
    const int count = 5;
    const int cellW = area.getWidth() / count;
    for (int i = 0; i < count; ++i)
    {
        auto cell = area.withWidth (cellW).withX (area.getX() + i * cellW);
        labels[i]->setBounds (cell.removeFromTop (kLabelH));
        sliders[i]->setBounds (cell.reduced (8, 2));
    }
}
