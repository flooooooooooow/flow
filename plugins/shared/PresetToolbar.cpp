#include "PresetToolbar.h"
#include "SchurLookAndFeel.h"

namespace schurUi
{
PresetToolbar::PresetToolbar (PresetProcessor& p, const juce::String& extension)
    : audioProcessor (p), suffix (extension)
{
    setComponentID ("toolbar");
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
        beginEdit();
        audioProcessor.switchBank();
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
}

void PresetToolbar::resized()
{
    auto row = getLocalBounds().reduced (18, 7);
    for (auto* b : { &compare, &bypass, &undo, &redo })
        b->setBounds (row.removeFromLeft (72).reduced (2, 0));
    for (auto* b : { &save, &load })
        b->setBounds (row.removeFromRight (62).reduced (2, 0));
    presets.setBounds (row.reduced (4, 0));
}

void PresetToolbar::beginEdit()
{
    audioProcessor.apvts.copyState(); // Flush pending parameter changes into the previous transaction.
    audioProcessor.history.beginNewTransaction();
}

void PresetToolbar::timerCallback()
{
    presets.setSelectedId (audioProcessor.matchingProgram() + 1, juce::dontSendNotification);
    compare.setButtonText (audioProcessor.isUsingB() ? "A / [B]" : "[A] / B");
    bypass.setToggleState (audioProcessor.bypassed.load(), juce::dontSendNotification);
    undo.setEnabled (audioProcessor.history.canUndo());
    redo.setEnabled (audioProcessor.history.canRedo());
}

void PresetToolbar::choosePreset (bool saving)
{
    using Browser = juce::FileBrowserComponent;
    chooser = std::make_unique<juce::FileChooser> (saving ? "Save preset" : "Load preset",
                                                   juce::File(), "*." + suffix);
    const auto mode = saving ? Browser::saveMode | Browser::warnAboutOverwriting : Browser::openMode;
    chooser->launchAsync (mode | Browser::canSelectFiles,
        [self = juce::Component::SafePointer<PresetToolbar> (this), saving]
        (const juce::FileChooser& dialog)
        {
            auto file = dialog.getResult();
            if (! self || file == juce::File()) return;
            auto& processorRef = self->audioProcessor;
            if (saving)
            {
                if (! file.getFileExtension().isEmpty() || ! file.withFileExtension (self->suffix).exists())
                {
                    if (file.getFileExtension().isEmpty()) file = file.withFileExtension (self->suffix);
                    if (file.replaceWithText (juce::JSON::toString (processorRef.snapshot()))) return;
                }
            }
            else if (file.getSize() < 65536)
            {
                self->beginEdit();
                if (processorRef.applySnapshot (juce::JSON::parse (file))) return;
            }
            juce::AlertWindow::showMessageBoxAsync (juce::MessageBoxIconType::WarningIcon,
                processorRef.getName(), saving ? "Could not save preset." : "Could not load preset.");
        });
}
}
