//
//  Animation.hpp
//  RenderBox

#pragma once

#include "../Vector/vector.hpp"
#include <initializer_list>

namespace ORB {

class Animation {
public:
    union TermOrArg {
        uint32_t type;
        float argument;

        TermOrArg() {}
        explicit TermOrArg(uint32_t value) : type(value) {}
        explicit TermOrArg(float value) : argument(value) {}
    };

    Animation() = default;
    Animation(const Animation &other);
    Animation &operator=(const Animation &other);

    bool empty() const { return _terms.empty(); }
    void clear() { _terms.clear(); }
    float active_duration() const;
    void add_spring(double duration, double mass, double stiffness, double damping, double velocity);
    void add_preset(uint32_t preset, double duration);
    void add_bezier(double duration, double x1, double y1, double x2, double y2);
    void add_samples(double duration, size_t count, const float *values);
    void add_delay(double delay);
    void add_speed(double speed);
    void add_repeat(double count, bool autoreverses);
    bool operator==(const Animation &other) const;
    size_t hash() const;

private:
    // A term is its type, then its arguments. Those that change the timing
    // (delay, speed, repeat) apply to what follows them, as far as the first
    // that has a duration of its own, which is the last in effect.
    enum Type : uint32_t {
        spring = 9,
        spring_velocity = 10,
        preset = 32, // and the preset's number
        bezier = 64,
        samples,
        delay,
        speed,
        repeat,
    };
    static constexpr uint32_t preset_count = 11;

    void add(uint32_t type, std::initializer_list<double> arguments);

    vector<TermOrArg, 6, uint32_t> _terms;
};

static_assert(sizeof(Animation::TermOrArg) == 4);
#if RB_TARGET_RT_64_BIT
static_assert(sizeof(Animation) == 0x28);
#endif

} /* ORB */
