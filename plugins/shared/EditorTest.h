#pragma once
#include <JuceHeader.h>
#include <stdexcept>

inline void check (bool ok, const char* message)
{
    if (! ok) throw std::runtime_error (message);
}

inline void dispatch (int milliseconds = 60)
{
    juce::MessageManager::getInstance()->runDispatchLoopUntil (milliseconds);
}

struct ToolbarTest
{
    explicit ToolbarTest (juce::AudioProcessorEditor& editor, int count)
        : toolbar (editor.findChildWithID ("toolbar"))
    {
        // Enable JUCE hit testing offscreen. No desktop peer is created.
        editor.setVisible (true);
        check (toolbar != nullptr, "Missing toolbar");
        menu = dynamic_cast<juce::ComboBox*> (toolbar->findChildWithID ("presets"));
        check (menu != nullptr && menu->getNumItems() == count, "Factory presets");
        for (auto* control : toolbar->getChildren())
        {
            auto bounds = control->getBounds();
            check (! bounds.isEmpty() && toolbar->getLocalBounds().contains (bounds), "Toolbar bounds");
            auto* hit = editor.getComponentAt (editor.getLocalPoint (toolbar, bounds.getCentre()));
            check (hit == control || control->isParentOf (hit), "Toolbar hit test");
            for (auto* other : toolbar->getChildren())
                check (other == control || ! bounds.intersects (other->getBounds()), "Toolbar overlap");
        }
    }

    void click (const char* id)
    {
        auto* button = dynamic_cast<juce::Button*> (toolbar->findChildWithID (id));
        check (button != nullptr && button->isEnabled(), id);
        check (toolbar->getComponentAt (button->getBounds().getCentre()) == button, "Button hit test");
        button->triggerClick();
        dispatch();
    }

    juce::Component* toolbar;
    juce::ComboBox* menu {};
};

inline void renderEditor (juce::AudioProcessorEditor& editor, const char* path)
{
    auto image = editor.createComponentSnapshot (editor.getLocalBounds());
    check (image.isValid(), "Offscreen editor");
    if (path != nullptr)
    {
        juce::FileOutputStream stream { juce::File (path) };
        check (stream.openedOk() && juce::PNGImageFormat().writeImageToStream (image, stream), "PNG output");
    }
}
