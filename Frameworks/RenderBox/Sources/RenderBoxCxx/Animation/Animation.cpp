//
//  Animation.cpp
//  RenderBox

#include "Animation.hpp"
#include <cstring>

namespace ORB {

Animation::Animation(const Animation &other) {
    *this = other;
}

Animation &Animation::operator=(const Animation &other) {
    if (this != &other) {
        _terms.reserve(other._terms.size());
        _terms.clear();
        for (uint32_t i = 0; i < other._terms.size(); ++i) {
            _terms.push_back(other._terms[i]);
        }
    }
    return *this;
}

float Animation::active_duration() const {
    float before = 0, scale = 1;
    for (uint32_t i = 0; i < _terms.size();) {
        uint32_t type = _terms[i].type;
        float argument = _terms[i + 1].argument;
        switch (type) {
        case delay:
            before += argument * scale;
            i += 2;
            break;
        case speed:
            scale /= argument;
            i += 2;
            break;
        case repeat:
            scale *= argument;
            i += 3;
            break;
        // The presets that are springs take longer to settle than they are asked to last.
        case preset + 5: return before + argument * 1.5f * scale;
        case preset + 6: return before + argument * 1.65f * scale;
        case preset + 7: return before + argument * 2.075f * scale;
        default: return before + argument * scale;
        }
    }
    return before;
}

void Animation::add(uint32_t type, std::initializer_list<double> arguments) {
    _terms.reserve(_terms.size() + uint32_t(arguments.size()) + 1);
    _terms.push_back(TermOrArg(type));
    for (double argument : arguments) _terms.push_back(TermOrArg(float(argument)));
}

void Animation::add_spring(double duration, double mass, double stiffness, double damping, double velocity) {
    if (velocity != 0) add(spring_velocity, {duration, mass, stiffness, damping, velocity});
    else add(spring, {duration, mass, stiffness, damping});
}

void Animation::add_preset(uint32_t number, double duration) {
    if (number < preset_count) add(preset + number, {duration});
}

void Animation::add_bezier(double duration, double x1, double y1, double x2, double y2) {
    add(bezier, {duration, x1, y1, x2, y2});
}

void Animation::add_samples(double duration, size_t count, const float *values) {
    add(samples, {duration});
    _terms.reserve(_terms.size() + uint32_t(count) + 1);
    _terms.push_back(TermOrArg(uint32_t(count)));
    for (size_t i = 0; i < count; ++i) _terms.push_back(TermOrArg(values[i]));
}

void Animation::add_delay(double seconds) { add(delay, {seconds}); }
void Animation::add_speed(double factor) { add(speed, {factor}); }
void Animation::add_repeat(double count, bool autoreverses) { add(repeat, {count, double(autoreverses)}); }

bool Animation::operator==(const Animation &other) const {
    return _terms.size() == other._terms.size()
        && (_terms.empty() || std::memcmp(_terms.data(), other._terms.data(), _terms.size() * sizeof(TermOrArg)) == 0);
}

size_t Animation::hash() const {
    size_t hash = 2166136261;
    for (uint32_t i = 0; i < _terms.size(); ++i) {
        uint32_t word;
        std::memcpy(&word, &_terms[i], sizeof(word));
        hash = hash * 16777619 ^ word;
    }
    return hash;
}

} /* ORB */
