// Animations, their players, and what they show at a moment.
#import "Internal.h"

@implementation SCNTimingFunction {
    NSInteger _mode;
    float _points[4];
    BOOL _isCurve;
}
+ (SCNTimingFunction *)functionWithTimingMode:(SCNActionTimingMode)timingMode {
    SCNTimingFunction *function = [self new];
    function->_mode = timingMode;
    return function;
}
+ (SCNTimingFunction *)functionWithCAMediaTimingFunction:(CAMediaTimingFunction *)timing {
    SCNTimingFunction *function = [self new];
    function->_isCurve = YES;
    [timing getControlPointAtIndex:1 values:&function->_points[0]];
    [timing getControlPointAtIndex:2 values:&function->_points[2]];
    return function;
}
- (double)scnx_valueAt:(double)time {
    return _isCurve ? SCNXBezier(_points[0], _points[1], _points[2], _points[3], time) : SCNXTimingMode(_mode, time);
}
- (CAMediaTimingFunction *)scnx_mediaFunction {
    if (_isCurve) return [CAMediaTimingFunction functionWithControlPoints:_points[0] :_points[1] :_points[2] :_points[3]];
    NSArray *names = @[kCAMediaTimingFunctionLinear, kCAMediaTimingFunctionEaseIn, kCAMediaTimingFunctionEaseOut, kCAMediaTimingFunctionEaseInEaseOut];
    return [CAMediaTimingFunction functionWithName:names[MIN(MAX(_mode, 0), 3)]];
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:_mode forKey:@"mode"];
    [coder encodeBool:_isCurve forKey:@"isCurve"];
    [coder encodeBytes:(const uint8_t *)_points length:sizeof(_points) forKey:@"points"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _mode = [coder decodeIntegerForKey:@"mode"];
        _isCurve = [coder decodeBoolForKey:@"isCurve"];
        NSUInteger length = 0;
        const uint8_t *bytes = [coder decodeBytesForKey:@"points" returnedLength:&length];
        if (bytes && length == sizeof(_points)) memcpy(_points, bytes, length);
    }
    return self;
}
@end

@implementation SCNAnimationEvent
+ (instancetype)animationEventWithKeyTime:(CGFloat)time block:(SCNAnimationEventBlock)eventBlock {
    SCNAnimationEvent *event = [self new];
    event->_scnx_time = time;
    event->_scnx_block = [eventBlock copy];
    return event;
}
@end

@implementation SCNAnimation

+ (SCNAnimation *)animationWithCAAnimation:(CAAnimation *)source {
    SCNAnimation *animation = [self new];
    animation.scnx_source = [source copy];
    animation.duration = source.duration > 0 ? source.duration / MAX(source.speed, 1e-6) : SCNTransaction.animationDuration ?: 0.25;
    animation.repeatCount = source.repeatDuration > 0 && source.duration > 0 ? source.repeatDuration / source.duration : source.repeatCount;
    animation.autoreverses = source.autoreverses;
    animation.startDelay = source.beginTime < 1e6 ? source.beginTime : 0;
    animation.timeOffset = source.timeOffset;
    animation.removedOnCompletion = source.removedOnCompletion;
    animation.fillsForward = [source.fillMode isEqualToString:kCAFillModeForwards] || [source.fillMode isEqualToString:kCAFillModeBoth];
    animation.fillsBackward = [source.fillMode isEqualToString:kCAFillModeBackwards] || [source.fillMode isEqualToString:kCAFillModeBoth];
    animation.usesSceneTimeBase = source.usesSceneTimeBase;
    animation.blendInDuration = source.fadeInDuration;
    animation.blendOutDuration = source.fadeOutDuration;
    animation.animationEvents = source.animationEvents;
    if (source.timingFunction) animation.timingFunction = [SCNTimingFunction functionWithCAMediaTimingFunction:source.timingFunction];
    if ([source isKindOfClass:[CAPropertyAnimation class]]) {
        CAPropertyAnimation *property = (id)source;
        animation.keyPath = property.keyPath;
        animation.additive = property.additive;
        animation.cumulative = property.cumulative;
    }
    return animation;
}

/// The first animation in a scene's file, or of its nodes.
+ (SCNAnimation *)animationWithContentsOfURL:(NSURL *)url {
    SCNAnimation *__block found = nil;
    NSData *data = [NSData dataWithContentsOfURL:url];
    if (!data) return (id _Nonnull)nil;
    id archived = [NSKeyedUnarchiver unarchivedObjectOfClass:self fromData:data error:NULL];
    if (archived) return archived;
    SCNScene *scene = [SCNScene sceneWithURL:url options:nil error:NULL];
    if (scene) SCNXWalk(scene.rootNode, ^BOOL(SCNNode *node) {
        if (!found && node.animationKeys.count) found = [node animationPlayerForKey:node.animationKeys[0]].animation;
        return !found;
    });
    return (id _Nonnull)found;
}

+ (SCNAnimation *)animationNamed:(NSString *)name {
    for (NSString *type in @[@"", @"scn", @"dae", @"usdz", @"caanim"]) {
        NSURL *url = [NSBundle.mainBundle URLForResource:name withExtension:type] ?: [NSBundle.mainBundle URLForResource:name withExtension:type subdirectory:@"art.scnassets"];
        SCNAnimation *animation = url ? [self animationWithContentsOfURL:url] : nil;
        if (animation) return animation;
    }
    return (id _Nonnull)nil;
}

- (id)copyWithZone:(NSZone *)zone {
    SCNAnimation *copy = [[self class] new];
    SCNXCopyState(self, copy);
    copy.scnx_source = _scnx_source;
    copy.animationDidStart = _animationDidStart;
    copy.animationDidStop = _animationDidStop;
    return copy;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    SCNXEncodeState(self, coder);
    [coder encodeObject:_scnx_source forKey:@"source"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        SCNXDecodeState(self, coder);
        _scnx_source = [coder decodeObjectOfClasses:[NSSet setWithObjects:[CABasicAnimation class], [CAKeyframeAnimation class], [CAAnimationGroup class],
                                                     [CAPropertyAnimation class], [CAAnimation class], nil] forKey:@"source"];
    }
    return self;
}
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p, keyPath=%@ duration=%f repeatCount=%f>", self.class, self, _keyPath, _duration, _repeatCount];
}
@end

@implementation SCNAnimationPlayer {
    SCNXAnimator *_animator;
    SCNAnimation *_animation;
}
@synthesize animation = _animation;
- (instancetype)init {
    if ((self = [super init])) {
        _speed = 1;
        _blendFactor = 1;
        _paused = YES;
    }
    return self;
}
+ (SCNAnimationPlayer *)animationPlayerWithAnimation:(SCNAnimation *)animation {
    SCNAnimationPlayer *player = [self new];
    player->_animation = animation;
    return player;
}
- (void)play {
    _paused = NO;
    _scnx_stopping = NO;
    _scnx_plays++;
}
- (void)stop { [self stopWithBlendOutDuration:0]; }
- (void)stopWithBlendOutDuration:(NSTimeInterval)duration {
    _scnx_stopping = YES;
    _scnx_fade = duration;
}
- (id)copyWithZone:(NSZone *)zone {
    SCNAnimationPlayer *copy = [[self class] animationPlayerWithAnimation:[_animation copy]];
    copy.speed = _speed;
    copy.blendFactor = _blendFactor;
    copy.paused = _paused;
    return copy;
}
SCNX_CODING
SCNX_ANIMATABLE
@end

// MARK: Core Animation's

@implementation CAAnimation (SceneKitAdditions)
+ (CAAnimation *)animationWithSCNAnimation:(SCNAnimation *)animation {
    CAAnimation *made = [animation.scnx_source copy] ?: [CABasicAnimation animationWithKeyPath:animation.keyPath];
    made.duration = animation.duration;
    made.speed = 1;
    made.repeatCount = animation.repeatCount;
    made.repeatDuration = 0;
    made.autoreverses = animation.autoreverses;
    made.beginTime = animation.startDelay;
    made.timeOffset = animation.timeOffset;
    made.removedOnCompletion = animation.removedOnCompletion;
    made.fillMode = animation.fillsForward ? (animation.fillsBackward ? kCAFillModeBoth : kCAFillModeForwards)
        : animation.fillsBackward ? kCAFillModeBackwards : kCAFillModeRemoved;
    made.timingFunction = [animation.timingFunction scnx_mediaFunction];
    made.usesSceneTimeBase = animation.usesSceneTimeBase;
    made.fadeInDuration = animation.blendInDuration;
    made.fadeOutDuration = animation.blendOutDuration;
    made.animationEvents = animation.animationEvents;
    return made;
}
// Core Animation keeps values under any key, and copies them with the animation.
- (BOOL)usesSceneTimeBase { return [[self valueForKey:@"scnx_sceneTime"] boolValue]; }
- (void)setUsesSceneTimeBase:(BOOL)uses { [self setValue:@(uses) forKey:@"scnx_sceneTime"]; }
- (CGFloat)fadeInDuration { return [[self valueForKey:@"scnx_fadeIn"] doubleValue]; }
- (void)setFadeInDuration:(CGFloat)duration { [self setValue:@(duration) forKey:@"scnx_fadeIn"]; }
- (CGFloat)fadeOutDuration { return [[self valueForKey:@"scnx_fadeOut"] doubleValue]; }
- (void)setFadeOutDuration:(CGFloat)duration { [self setValue:@(duration) forKey:@"scnx_fadeOut"]; }
- (NSArray<SCNAnimationEvent *> *)animationEvents { return [self valueForKey:@"scnx_events"]; }
- (void)setAnimationEvents:(NSArray<SCNAnimationEvent *> *)events { [self setValue:[events copy] forKey:@"scnx_events"]; }
@end

// MARK: Playing

/// One animation being played, or one change of a transaction.
HIDDEN @interface SCNXPlaying : NSObject {
@public
    NSString *key;
    SCNAnimationPlayer *player;
    double elapsed;
    double sceneStart;
    double fraction;
    NSInteger pass;
    BOOL started, over;
    double fadeTotal, fadeLeft;
    NSUInteger plays;
    // For a transaction's change.
    NSString *changed;
    id from;
    double duration;
    CAMediaTimingFunction *timing;
    SCNXTransaction *transaction;
}
@end
@implementation SCNXPlaying
@end

static double Curve(CAMediaTimingFunction *timing, double time) {
    if (!timing) return time;
    float a[2], b[2];
    [timing getControlPointAtIndex:1 values:a];
    [timing getControlPointAtIndex:2 values:b];
    return SCNXBezier(a[0], a[1], b[0], b[1], time);
}

/// What a property animation shows at a fraction of a pass, over a property's own value.
static id ShownValue(CAPropertyAnimation *source, NSString *keyPath, double fraction, id model) {
    if ([source isKindOfClass:[CAKeyframeAnimation class]]) {
        CAKeyframeAnimation *frames = (id)source;
        NSArray *values = frames.values;
        if (!values.count) return nil;
        double part = 0;
        BOOL discrete = [frames.calculationMode isEqualToString:kCAAnimationDiscrete];
        NSInteger index = SCNXKeyframe(fraction, values.count, frames.keyTimes, discrete, &part);
        if ((NSUInteger)index < frames.timingFunctions.count) part = Curve(frames.timingFunctions[index], part);
        if (part <= 0 || (NSUInteger)index + 1 >= values.count) return values[index];
        return SCNXInterpolate(values[index], values[index + 1], part, keyPath);
    }
    if (![source isKindOfClass:[CABasicAnimation class]]) return nil;
    CABasicAnimation *basic = (id)source;
    id from = basic.fromValue, to = basic.toValue, by = basic.byValue;
    if (!from) from = to && by ? to : model;
    if (!to) to = by ? SCNXAdd(from, by, keyPath) : model;
    return SCNXInterpolate(from, to, fraction, keyPath);
}

@implementation SCNXAnimator {
    __unsafe_unretained id _owner;
    NSMutableArray<SCNXPlaying *> *_playing;
    NSMutableDictionary<NSString *, id> *_shown;
}

- (instancetype)initWithOwner:(id)owner {
    if ((self = [super init])) {
        _owner = owner;
        _playing = [NSMutableArray new];
        _shown = [NSMutableDictionary new];
    }
    return self;
}

- (BOOL)isBusy { return _playing.count > 0 || _shown.count > 0; }
- (id)shownValueForKey:(NSString *)key { return _shown[key]; }

- (SCNXPlaying *)find:(NSString *)key {
    for (SCNXPlaying *playing in _playing) if (playing->player && [playing->key isEqualToString:key]) return playing;
    return nil;
}

- (void)addPlayer:(SCNAnimationPlayer *)player key:(NSString *)key plays:(BOOL)plays {
    if (key) [self removeKey:key fade:0];
    SCNXPlaying *playing = [SCNXPlaying new];
    playing->key = key.copy ?: NSUUID.UUID.UUIDString;
    playing->player = player;
    if (plays) [player play];
    playing->plays = player.scnx_plays;
    [_playing addObject:playing];
}

- (void)removeKey:(NSString *)key fade:(NSTimeInterval)fade {
    for (SCNXPlaying *playing in [_playing copy]) {
        if (!playing->player || (key && ![playing->key isEqualToString:key])) continue;
        if (fade > 0 && playing->started) {
            playing->fadeTotal = playing->fadeLeft = fade;
        } else {
            [_playing removeObject:playing];
            if (playing->started) [self finish:playing completely:NO];
        }
    }
}

- (NSArray<NSString *> *)keys {
    NSMutableArray *keys = [NSMutableArray array];
    for (SCNXPlaying *playing in _playing) if (playing->player) [keys addObject:playing->key];
    return keys;
}

- (SCNAnimationPlayer *)playerForKey:(NSString *)key { SCNXPlaying *playing = [self find:key]; return playing ? playing->player : nil; }

- (void)willChangeKey:(NSString *)key {
    SCNXTransaction *transaction = SCNXTransaction.current;
    if (!transaction) return;
    SCNXPlaying *playing = [SCNXPlaying new];
    playing->changed = key;
    playing->from = _shown[key] ?: [_owner valueForKey:key];
    playing->duration = transaction.duration;
    playing->timing = transaction.timing ?: [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionDefault];
    playing->transaction = transaction;
    transaction.pending++;
    for (SCNXPlaying *other in [_playing copy]) {
        if (![other->changed isEqualToString:key]) continue;
        [_playing removeObject:other];
        [other->transaction finishOne];
    }
    [_playing addObject:playing];
}

- (void)start:(SCNXPlaying *)playing {
    playing->started = YES;
    SCNAnimation *animation = playing->player.animation;
    if (animation.animationDidStart) animation.animationDidStart(animation, _owner);
    id<CAAnimationDelegate> delegate = animation.scnx_source.delegate;
    if ([delegate respondsToSelector:@selector(animationDidStart:)]) [delegate animationDidStart:animation.scnx_source];
}

- (void)finish:(SCNXPlaying *)playing completely:(BOOL)finished {
    SCNAnimation *animation = playing->player.animation;
    if (animation.animationDidStop) animation.animationDidStop(animation, _owner, finished);
    id<CAAnimationDelegate> delegate = animation.scnx_source.delegate;
    if ([delegate respondsToSelector:@selector(animationDidStop:finished:)]) [delegate animationDidStop:animation.scnx_source finished:finished];
}

/// Adds what an animation, or each of a group's, shows at a time in a pass.
- (void)show:(CAAnimation *)source keyPath:(NSString *)keyPath fraction:(double)fraction pass:(NSInteger)pass seconds:(double)seconds
      weight:(double)weight additive:(BOOL)additive cumulative:(BOOL)cumulative values:(NSMutableDictionary *)values {
    if ([source isKindOfClass:[CAAnimationGroup class]]) {
        for (CAAnimation *part in ((CAAnimationGroup *)source).animations) {
            double place = 0;
            NSInteger partPass = 0;
            NSInteger state = SCNXClock(seconds, part.duration > 0 ? part.duration : source.duration, part.repeatCount, part.autoreverses, part.beginTime,
                                        part.timeOffset, ![part.fillMode isEqualToString:kCAFillModeRemoved] || part.duration >= source.duration, NO, &place, &partPass);
            if (state != 1 && state != 2) continue;
            BOOL isProperty = [part isKindOfClass:[CAPropertyAnimation class]];
            [self show:part keyPath:isProperty ? ((CAPropertyAnimation *)part).keyPath : nil fraction:Curve(part.timingFunction, place) pass:partPass
               seconds:seconds weight:weight additive:isProperty && ((CAPropertyAnimation *)part).additive
            cumulative:isProperty && ((CAPropertyAnimation *)part).cumulative values:values];
        }
        return;
    }
    if (!keyPath || ![source isKindOfClass:[CAPropertyAnimation class]]) return;
    id model = values[keyPath] ?: SCNXGetValue(_owner, keyPath);
    id value = ShownValue((CAPropertyAnimation *)source, keyPath, fraction, model);
    if (cumulative) {
        id end = ShownValue((CAPropertyAnimation *)source, keyPath, 1, model);
        for (NSInteger i = 0; i < MIN(pass, 10000); i++) value = SCNXAdd(value, end, keyPath);
    }
    if (additive) value = SCNXAdd(model, value, keyPath);
    if (value) values[keyPath] = weight < 1 ? SCNXInterpolate(model, value, weight, keyPath) : value;
}

- (void)advanceBy:(NSTimeInterval)delta sceneTime:(NSTimeInterval)sceneTime into:(NSMutableArray<NSArray *> *)changes {
    NSMutableDictionary<NSString *, id> *values = [NSMutableDictionary dictionary];
    for (SCNXPlaying *playing in [_playing copy]) {
        // One that starts now shows its beginning.
        if (playing->changed) {
            if (playing->started) playing->elapsed += delta;
            playing->started = YES;
            double part = playing->duration > 0 ? playing->elapsed / playing->duration : 1;
            if (part >= 1) {
                [_playing removeObject:playing];
                [playing->transaction finishOne];
            } else {
                values[playing->changed] = SCNXInterpolate(playing->from, [_owner valueForKey:playing->changed], Curve(playing->timing, part), playing->changed);
            }
            continue;
        }
        SCNAnimationPlayer *player = playing->player;
        SCNAnimation *animation = player.animation;
        if (player.scnx_plays != playing->plays) {
            playing->plays = player.scnx_plays;
            playing->elapsed = 0;
            playing->started = playing->over = NO;
            playing->fadeTotal = 0;
        }
        if (player.scnx_stopping && !playing->over && playing->fadeTotal == 0) {
            if (player.scnx_fade > 0 && playing->started) {
                playing->fadeTotal = playing->fadeLeft = player.scnx_fade;
            } else {
                playing->over = YES;
                if (playing->started) [self finish:playing completely:NO];
            }
        }
        if (playing->over || (player.paused && !playing->started)) continue;
        double step = player.paused ? 0 : delta * player.speed;
        if (!playing->started) {
            step = 0;
            playing->sceneStart = 0;
        }
        playing->elapsed = animation.usesSceneTimeBase ? sceneTime : playing->elapsed + step;
        double fraction = 0;
        NSInteger pass = 0;
        NSInteger state = SCNXClock(playing->elapsed, animation.duration, animation.repeatCount, animation.autoreverses, animation.startDelay,
                                    animation.timeOffset, animation.fillsForward, animation.fillsBackward, &fraction, &pass);
        if (!playing->started && state != 0) [self start:playing];
        else if (!playing->started && playing->elapsed == 0 && delta >= 0) playing->elapsed = nextafter(0, 1);
        if (state != 0) {
            for (SCNAnimationEvent *event in animation.animationEvents) {
                double place = event.scnx_time;
                BOOL crossed = pass != playing->pass ? (place > playing->fraction || place <= fraction) : place > playing->fraction && place <= fraction;
                BOOL backward = animation.autoreverses && fraction < playing->fraction;
                if (backward) crossed = place < playing->fraction && place >= fraction;
                if (crossed || (place == 0 && playing->elapsed == 0)) event.scnx_block(animation, _owner, backward);
            }
        }
        playing->fraction = fraction;
        playing->pass = pass;
        double weight = player.blendFactor, length = animation.duration * MAX(animation.repeatCount, 1) * (animation.autoreverses ? 2 : 1);
        if (animation.blendInDuration > 0) weight *= MIN(playing->elapsed / animation.blendInDuration, 1);
        if (animation.blendOutDuration > 0 && isfinite(length)) weight *= MAX(MIN((length - playing->elapsed) / animation.blendOutDuration, 1), 0);
        if (playing->fadeTotal > 0) {
            playing->fadeLeft -= delta;
            weight *= MAX(playing->fadeLeft / playing->fadeTotal, 0);
        }
        if (state == 1 || state == 2) {
            double eased = animation.timingFunction ? [animation.timingFunction scnx_valueAt:fraction] : fraction;
            [self show:animation.scnx_source keyPath:animation.keyPath fraction:eased pass:pass seconds:fraction * animation.duration weight:weight
              additive:animation.additive cumulative:animation.cumulative values:values];
        }
        BOOL faded = playing->fadeTotal > 0 && playing->fadeLeft <= 0;
        BOOL ended = !animation.usesSceneTimeBase && playing->started && (state == 3 || playing->elapsed - animation.startDelay >= length);
        if (faded || ended) {
            if (ended && animation.appliedOnCompletion) {
                NSMutableDictionary *last = [NSMutableDictionary dictionary];
                double end = animation.autoreverses ? 0 : 1;
                [self show:animation.scnx_source keyPath:animation.keyPath fraction:end pass:pass seconds:animation.duration * end weight:1
                  additive:animation.additive cumulative:animation.cumulative values:last];
                SCNXSetShowing(YES);
                for (NSString *path in last) SCNXPutValue(_owner, path, last[path]);
                SCNXSetShowing(NO);
            }
            if (faded || animation.removedOnCompletion) [_playing removeObject:playing];
            if (faded || !playing->over) {
                BOOL keeps = !faded && !animation.removedOnCompletion;
                if (!keeps || playing->fadeLeft == 0) [self finish:playing completely:!faded];
                // One that stays shows its end from now on, and ends once.
                if (keeps) playing->fadeLeft = -1;
            }
        }
    }
    _shown = values;
    for (NSString *path in values) [changes addObject:@[_owner, path, values[path]]];
}
@end

// MARK: A tree's animations

void SCNXWalk(SCNNode *root, BOOL (NS_NOESCAPE ^visit)(SCNNode *node)) {
    if (!visit(root)) return;
    for (SCNNode *child in root.childNodes) SCNXWalk(child, visit);
}

NSArray<NSArray *> *SCNXAnimateTree(SCNNode *root, NSTimeInterval delta, NSTimeInterval sceneTime) {
    NSMutableArray *changes = [NSMutableArray array];
    NSMutableSet *seen = [NSMutableSet set];
    BOOL runs = !root.scnx_owningScene.paused;
    void (^animate)(id) = ^(id object) {
        if (!object || [seen containsObject:[NSValue valueWithNonretainedObject:object]]) return;
        [seen addObject:[NSValue valueWithNonretainedObject:object]];
        SCNXAnimator *animator = [object scnx_animator:NO];
        if (animator.isBusy) [animator advanceBy:delta sceneTime:sceneTime into:changes];
    };
    SCNXWalk(root, ^BOOL(SCNNode *node) {
        if (node.paused) return NO;
        if (runs) [node scnx_advanceActions:delta];
        animate(node);
        animate(node.light);
        animate(node.camera);
        animate(node.morpher);
        for (SCNConstraint *constraint in node.constraints) animate(constraint);
        for (SCNParticleSystem *system in node.particleSystems) animate(system);
        animate(node.geometry);
        for (SCNMaterial *material in node.geometry.materials) {
            animate(material);
            for (SCNMaterialProperty *property in @[material.diffuse, material.ambient, material.specular, material.emission, material.transparent,
                                                    material.reflective, material.multiply, material.normal, material.metalness, material.roughness]) animate(property);
        }
        return YES;
    });
    return changes;
}

void SCNXWithShownValues(NSArray<NSArray *> *changes, void (NS_NOESCAPE ^body)(void)) {
    SCNXSetShowing(YES);
    NSMutableArray *kept = [NSMutableArray array];
    for (NSArray *change in changes) {
        id value = SCNXGetValue(change[0], change[1]);
        // A turn is put back the way it was given, not only as an equal one.
        NSString *path = change[1];
        if ([change[0] isKindOfClass:[SCNNode class]]) for (NSString *turn in @[@"rotation", @"orientation", @"eulerAngles", @"transform"]) {
            if ([path hasPrefix:turn]) { path = @"scnx_state"; value = [change[0] valueForKey:path]; break; }
        }
        [kept addObject:@[change[0], path, value ?: NSNull.null]];
        SCNXPutValue(change[0], change[1], change[2]);
    }
    body();
    for (NSArray *change in kept.reverseObjectEnumerator) SCNXPutValue(change[0], change[1], change[2] == NSNull.null ? nil : change[2]);
    SCNXSetShowing(NO);
}
