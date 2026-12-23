//
//  RBTransition.mm
//  RenderBox

#include <RenderBox/RBTransition.h>

#if RB_OBJC_FOUNDATION

#include "Transition.hpp"
#include <Util/refcounted_ptr.hpp>
#include <Util/assert.hpp>
#include "RBAnimation_Private.h"
#include <cstring>

@interface RBTransitionEffect () {
@package
    ORB::Transition::Effect _effect;
    uint32_t _args[2];
}
@end

@implementation RBTransitionEffect

- (RBTransitionEffectType)type { return static_cast<RBTransitionEffectType>(_effect.type()); }
- (void)setType:(RBTransitionEffectType)value { _effect.set_type(value); }
- (RBTransitionEffectFlags)flags { return _effect.flags(); }
- (void)setFlags:(RBTransitionEffectFlags)value { _effect.set_flags(value); }
- (RBTransitionEvents)events { return _effect.events(); }
- (void)setEvents:(RBTransitionEvents)value { _effect.set_events(value); }

- (float)beginTime { return _effect.begin_time(); }
- (void)setBeginTime:(float)value { _effect.set_begin_time(value); }
- (float)duration { return _effect.duration_value(); }
- (void)setDuration:(float)value { _effect.set_duration(value); }

- (NSUInteger)animationIndex { return _effect.animation_index(); }
- (void)setAnimationIndex:(NSUInteger)value { _effect.set_animation_index(value); }
- (NSUInteger)insertAnimationIndex { return _effect.insert_animation(); }
- (void)setInsertAnimationIndex:(NSUInteger)value { _effect.set_insert_animation(value); }
- (NSUInteger)removeAnimationIndex { return _effect.remove_animation(); }
- (void)setRemoveAnimationIndex:(NSUInteger)value { _effect.set_remove_animation(value); }

- (float)argumentValueAtIndex:(NSUInteger)index {
    float value = 0;
    if (index < 2) std::memcpy(&value, &_args[index], sizeof(value));
    return value;
}
- (void)setArgumentValue:(float)value atIndex:(NSUInteger)index {
    if (index < 2) std::memcpy(&_args[index], &value, sizeof(value));
}
- (uint32_t)integerArgumentValueAtIndex:(NSUInteger)index { return index < 2 ? _args[index] : 0; }
- (void)setIntegerArgumentValue:(uint32_t)value atIndex:(NSUInteger)index {
    if (index < 2) _args[index] = value;
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[RBTransitionEffect class]]) return NO;
    RBTransitionEffect *other = object;
    return _effect.bits == other->_effect.bits && _effect.begin == other->_effect.begin
        && _effect.duration == other->_effect.duration && _args[0] == other->_args[0] && _args[1] == other->_args[1];
}

- (NSUInteger)hash {
    NSUInteger hash = _effect.hash() * 16777619 ^ _args[0];
    return hash * 16777619 ^ _args[1];
}

@end

static ORB::Transition::Method RBTransitionMethodValue(RBTransitionMethod method) {
    using Method = ORB::Transition::Method;
    switch (method) {
        case RBTransitionMethodDiff: return Method::Diff;
        case RBTransitionMethodForwards: return Method::Forwards;
        case RBTransitionMethodBackwards: return Method::Backwards;
        case RBTransitionMethodPrefixAndSuffix: return Method::PrefixSuffix;
        case RBTransitionMethodPrefix: return Method::Prefix;
        case RBTransitionMethodSuffix: return Method::Suffix;
        case RBTransitionMethodBinary: return Method::Binary;
        case RBTransitionMethodNone: return Method::None;
        default: return Method::Default;
    }
}

static RBTransitionMethod RBTransitionMethodFromValue(ORB::Transition::Method method) {
    using Method = ORB::Transition::Method;
    switch (method) {
        case Method::Diff: return RBTransitionMethodDiff;
        case Method::Forwards: return RBTransitionMethodForwards;
        case Method::Backwards: return RBTransitionMethodBackwards;
        case Method::PrefixSuffix: return RBTransitionMethodPrefixAndSuffix;
        case Method::Prefix: return RBTransitionMethodPrefix;
        case Method::Suffix: return RBTransitionMethodSuffix;
        case Method::Binary: return RBTransitionMethodBinary;
        case Method::None: return RBTransitionMethodNone;
        default: return RBTransitionMethodEmpty;
    }
}

@interface RBTransition () {
    ORB::refcounted_ptr<ORB::Transition> _transition;
    BOOL _is_default;
}
- (void)_copyOnWrite __attribute__((objc_direct));
- (ORB::Transition *)orb_transition __attribute__((objc_direct));
- (void)setTransition:(ORB::Transition *)transition __attribute__((objc_direct));
@end

@implementation RBTransition

+ (RBTransition *)defaultTransition {
    static RBTransition *default_transition = [] {
        RBTransition *transition = [RBTransition new];
        transition->_is_default = YES;
        return transition;
    }();
    return default_transition;
}

- (instancetype)init {
    if ((self = [super init])) {
        _transition = ORB::refcounted_ptr<ORB::Transition>(new ORB::Transition);
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    RBTransition *copy = [RBTransition new];
    copy->_transition = _transition;
    return copy;
}

- (void)_copyOnWrite {
    if (self && !_transition->is_unique()) {
        _transition = ORB::refcounted_ptr<ORB::Transition>(new ORB::Transition(*_transition));
    }
}

- (RBTransitionMethod)method { return RBTransitionMethodFromValue(_transition->method()); }
- (void)setMethod:(RBTransitionMethod)value {
    ORB::Transition::Method method = RBTransitionMethodValue(value);
    if (_transition->method() != method) {
        if (_is_default) ORB::precondition_failure("modifying default transition");
        [self _copyOnWrite];
        _transition->set_method(method);
    }
}

- (RBAnimation *)animation {
    if (_transition->animation().empty()) return nil;
    RBAnimation *animation = [RBAnimation new];
    [animation setORBAnimation:_transition->animation()];
    return animation;
}
- (void)setAnimation:(RBAnimation *)value {
    if (_is_default) ORB::precondition_failure("modifying default transition");
    [self _copyOnWrite];
    if (value) _transition->set_animation([value orb_animation]);
    else _transition->clear_animation();
}

- (uint32_t)maxChanges { return _transition->max_changes(); }
- (void)setMaxChanges:(uint32_t)value {
    if (_transition->max_changes() != value) {
        [self _copyOnWrite];
        _transition->set_max_changes(value);
    }
}
- (BOOL)isReplaceable { return _transition->replaceable(); }
- (void)setReplaceable:(BOOL)value {
    if (_transition->replaceable() != value) {
        [self _copyOnWrite];
        _transition->set_replaceable(value);
    }
}
- (float)addRemoveDuration { return _transition->add_remove_duration(); }
- (void)setAddRemoveDuration:(float)value {
    [self _copyOnWrite];
    _transition->set_add_remove_duration(value);
}

- (NSArray<RBTransitionEffect *> *)effects {
    const auto &values = _transition->effects();
    if (values.empty()) return @[];
    NSMutableArray<RBTransitionEffect *> *effects = [NSMutableArray array];
    for (uint32_t index = 0; index < values.size();) {
        RBTransitionEffect *effect = [RBTransitionEffect new];
        effect->_effect = values[index++].effect;
        uint8_t count = effect->_effect.argument_count();
        for (uint8_t i = 0; i < count; ++i) effect->_args[i] = values[index++].argument;
        [effects addObject:effect];
    }
    return effects;
}
- (void)addEffect:(RBTransitionEffect *)effect {
    if (_is_default) ORB::precondition_failure("modifying default transition");
    if (effect) {
        [self _copyOnWrite];
        _transition->add_effect(effect->_effect, effect->_args);
    }
}

- (ORB::Transition *)orb_transition { return _transition.get(); }
- (void)setTransition:(ORB::Transition *)transition {
    if (!self) return;
    if (_is_default) ORB::precondition_failure("modifying default transition");
    if (_transition.get() != transition) {
        transition->retain();
        _transition = ORB::refcounted_ptr<ORB::Transition>(transition);
    }
}

- (BOOL)isEqual:(id)object {
    return [object isKindOfClass:[RBTransition class]]
        && *_transition == *((RBTransition *)object)->_transition;
}
- (NSUInteger)hash { return _transition->hash(); }

@end

#endif /* RB_OBJC_FOUNDATION */
