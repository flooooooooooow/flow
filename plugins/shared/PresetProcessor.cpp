#include "PresetProcessor.h"

namespace schurUi
{
PresetProcessor::PresetProcessor (juce::AudioProcessorValueTreeState::ParameterLayout layout,
                                  const std::vector<Preset>& factoryPrograms)
    : AudioProcessor (BusesProperties()
                        .withInput  ("Input",  juce::AudioChannelSet::stereo(), true)
                        .withOutput ("Output", juce::AudioChannelSet::stereo(), true)),
      apvts (*this, &history, "PARAMS", std::move (layout)),
      programs (factoryPrograms)
{
    for (auto* parameter : getParameters())
        if (auto* ranged = dynamic_cast<juce::RangedAudioParameter*> (parameter))
            parameters.push_back (ranged);
}

void PresetProcessor::switchBank()
{
    auto current = snapshot();
    if (alternate.isObject()) applySnapshot (alternate);
    alternate = current;
    usingB = ! usingB;
}

int PresetProcessor::getNumPrograms() { return (int) programs.size(); }

const juce::String PresetProcessor::getProgramName (int index)
{
    return juce::isPositiveAndBelow (index, (int) programs.size())
             ? juce::String::fromUTF8 (programs[(size_t) index].name) : juce::String();
}

void PresetProcessor::setCurrentProgram (int index)
{
    if (! juce::isPositiveAndBelow (index, (int) programs.size())) return;
    currentProgram = index;
    for (const auto& pv : programs[(size_t) index].vals)
        if (auto* p = apvts.getParameter (pv.id))
            p->setValueNotifyingHost (p->convertTo0to1 (pv.value));
}

int PresetProcessor::matchingProgram() const
{
    for (size_t i = 0; i < programs.size(); ++i)
    {
        const auto& values = programs[i].vals;
        if (std::all_of (values.begin(), values.end(), [this] (const PresetVal& v)
            { return std::abs (apvts.getRawParameterValue (v.id)->load() - v.value) < 0.0001f; }))
            return (int) i;
    }
    return -1;
}

juce::var PresetProcessor::snapshot() const
{
    juce::var result (new juce::DynamicObject());
    for (auto* parameter : parameters)
        result.getDynamicObject()->setProperty (parameter->paramID, parameter->getValue());
    return result;
}

bool PresetProcessor::applySnapshot (const juce::var& values)
{
    if (! values.isObject()) return false;
    // Validate the entire preset before changing any parameter.
    for (auto* parameter : parameters)
    {
        const auto value = values[juce::Identifier (parameter->paramID)];
        if (! (value.isDouble() || value.isInt()) || ! ((double) value >= 0 && (double) value <= 1))
            return false;
    }
    for (auto* parameter : parameters)
    {
        parameter->beginChangeGesture();
        parameter->setValueNotifyingHost ((float) values[juce::Identifier (parameter->paramID)]);
        parameter->endChangeGesture();
    }
    const int program = matchingProgram();
    if (program >= 0) currentProgram = program;
    return true;
}
}
