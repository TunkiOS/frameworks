// Actions. The portable module holds what they do and how far they are.
#import "Internal.h"
#import <JavaScriptCore/JavaScriptCore.h>

@implementation SCNAction {
    NSTimeInterval _duration;
    SCNActionTimingMode _timingMode;
    CGFloat _speed;
    SCNActionTimingFunction _timingFunction;
    // What to archive: the kind, its numbers and its parts.
    NSInteger _kind;
    SCNVector4 _numbers;
    NSArray<SCNAction *> *_parts;
}
@synthesize duration = _duration, timingMode = _timingMode, speed = _speed, timingFunction = _timingFunction;

static SCNAction *Make(Class cls, NSInteger kind, SCNVector4 numbers, NSTimeInterval duration, NSArray<SCNAction *> *parts, id block) {
    SCNAction *action = [cls alloc];
    action = [action init];
    NSMutableArray *models = [NSMutableArray array];
    for (SCNAction *part in parts) [models addObject:SCNXActionCopy([part scnx_model])];
    action->_kind = kind;
    action->_numbers = numbers;
    action->_parts = [[NSArray alloc] initWithArray:parts ?: @[] copyItems:YES];
    action->_speed = 1;
    action->_scnx_model = SCNXActionMake(kind, numbers, duration, models, block);
    action->_duration = SCNXActionDuration(action->_scnx_model);
    return action;
}
- (instancetype)init {
    if ((self = [super init])) {
        _speed = 1;
        _kind = SCNXActionWait;
        _parts = @[];
        _scnx_model = SCNXActionMake(SCNXActionWait, SCNVector4Zero, 0, nil, nil);
    }
    return self;
}
- (void)scnx_push { SCNXActionConfigure(_scnx_model, _duration, _timingMode, _speed, _timingFunction); }
- (void)setDuration:(NSTimeInterval)duration { _duration = duration; [self scnx_push]; }
- (void)setTimingMode:(SCNActionTimingMode)mode { _timingMode = mode; [self scnx_push]; }
- (void)setTimingFunction:(SCNActionTimingFunction)function { _timingFunction = [function copy]; [self scnx_push]; }
- (void)setSpeed:(CGFloat)speed { _speed = speed; [self scnx_push]; }

- (SCNAction *)reversedAction {
    SCNAction *copy = [self copy];
    copy->_scnx_model = SCNXActionReversed(_scnx_model);
    copy->_kind = -1 - _kind;
    return copy;
}
- (id)copyWithZone:(NSZone *)zone {
    SCNAction *copy = [[self class] new];
    copy->_duration = _duration;
    copy->_timingMode = _timingMode;
    copy->_timingFunction = _timingFunction;
    copy->_speed = _speed;
    copy->_kind = _kind;
    copy->_numbers = _numbers;
    copy->_parts = _parts;
    copy->_scnx_model = SCNXActionCopy(_scnx_model);
    return copy;
}

#define ONE(x) ((SCNVector4){x, 0, 0, 0})
+ (SCNAction *)moveByX:(CGFloat)x y:(CGFloat)y z:(CGFloat)z duration:(NSTimeInterval)d { return Make(self, SCNXActionMoveBy, (SCNVector4){x, y, z, 0}, d, nil, nil); }
+ (SCNAction *)moveBy:(SCNVector3)v duration:(NSTimeInterval)d { return [self moveByX:v.x y:v.y z:v.z duration:d]; }
+ (SCNAction *)moveTo:(SCNVector3)v duration:(NSTimeInterval)d { return Make(self, SCNXActionMoveTo, (SCNVector4){v.x, v.y, v.z, 0}, d, nil, nil); }
+ (SCNAction *)rotateByX:(CGFloat)x y:(CGFloat)y z:(CGFloat)z duration:(NSTimeInterval)d { return Make(self, SCNXActionRotateBy, (SCNVector4){x, y, z, 0}, d, nil, nil); }
+ (SCNAction *)rotateToX:(CGFloat)x y:(CGFloat)y z:(CGFloat)z duration:(NSTimeInterval)d { return [self rotateToX:x y:y z:z duration:d shortestUnitArc:NO]; }
+ (SCNAction *)rotateToX:(CGFloat)x y:(CGFloat)y z:(CGFloat)z duration:(NSTimeInterval)d shortestUnitArc:(BOOL)shortest {
    return Make(self, shortest ? SCNXActionRotateToShortest : SCNXActionRotateTo, (SCNVector4){x, y, z, 0}, d, nil, nil);
}
+ (SCNAction *)rotateByAngle:(CGFloat)angle aroundAxis:(SCNVector3)axis duration:(NSTimeInterval)d {
    return Make(self, SCNXActionTurnBy, (SCNVector4){axis.x, axis.y, axis.z, angle}, d, nil, nil);
}
+ (SCNAction *)rotateToAxisAngle:(SCNVector4)turn duration:(NSTimeInterval)d { return Make(self, SCNXActionTurnTo, turn, d, nil, nil); }
+ (SCNAction *)scaleBy:(CGFloat)scale duration:(NSTimeInterval)d { return Make(self, SCNXActionScaleBy, ONE(scale), d, nil, nil); }
+ (SCNAction *)scaleTo:(CGFloat)scale duration:(NSTimeInterval)d { return Make(self, SCNXActionScaleTo, ONE(scale), d, nil, nil); }
+ (SCNAction *)sequence:(NSArray<SCNAction *> *)actions { return Make(self, SCNXActionSequence, SCNVector4Zero, 0, actions, nil); }
+ (SCNAction *)group:(NSArray<SCNAction *> *)actions { return Make(self, SCNXActionGroup, SCNVector4Zero, 0, actions, nil); }
+ (SCNAction *)repeatAction:(SCNAction *)action count:(NSUInteger)count { return Make(self, SCNXActionRepeat, ONE((CGFloat)count), 0, @[action], nil); }
+ (SCNAction *)repeatActionForever:(SCNAction *)action { return Make(self, SCNXActionRepeat, ONE(-1), 0, @[action], nil); }
+ (SCNAction *)fadeInWithDuration:(NSTimeInterval)d { return Make(self, SCNXActionFadeIn, SCNVector4Zero, d, nil, nil); }
+ (SCNAction *)fadeOutWithDuration:(NSTimeInterval)d { return Make(self, SCNXActionFadeOut, SCNVector4Zero, d, nil, nil); }
+ (SCNAction *)fadeOpacityBy:(CGFloat)by duration:(NSTimeInterval)d { return Make(self, SCNXActionFadeBy, ONE(by), d, nil, nil); }
+ (SCNAction *)fadeOpacityTo:(CGFloat)to duration:(NSTimeInterval)d { return Make(self, SCNXActionFadeTo, ONE(to), d, nil, nil); }
+ (SCNAction *)hide { return Make(self, SCNXActionHide, SCNVector4Zero, 0, nil, nil); }
+ (SCNAction *)unhide { return Make(self, SCNXActionUnhide, SCNVector4Zero, 0, nil, nil); }
+ (SCNAction *)waitForDuration:(NSTimeInterval)d { return Make(self, SCNXActionWait, SCNVector4Zero, d, nil, nil); }
+ (SCNAction *)waitForDuration:(NSTimeInterval)d withRange:(NSTimeInterval)range { return Make(self, SCNXActionWait, ONE(range), d, nil, nil); }
+ (SCNAction *)removeFromParentNode { return Make(self, SCNXActionRemove, SCNVector4Zero, 0, nil, nil); }
+ (SCNAction *)runBlock:(void (^)(SCNNode *))block { return Make(self, SCNXActionRun, SCNVector4Zero, 0, nil, block); }
+ (SCNAction *)runBlock:(void (^)(SCNNode *))block queue:(dispatch_queue_t)queue {
    return [self runBlock:^(SCNNode *node) { dispatch_async(queue, ^{ block(node); }); }];
}
+ (SCNAction *)customActionWithDuration:(NSTimeInterval)d actionBlock:(void (^)(SCNNode *, CGFloat))block { return Make(self, SCNXActionCustom, SCNVector4Zero, d, nil, block); }

/// The script sees the node and the time since the action began.
+ (SCNAction *)javaScriptActionWithScript:(NSString *)script duration:(NSTimeInterval)d {
    JSContext *__block context = nil;
    JSValue *__block function = nil;
    return [self customActionWithDuration:d actionBlock:^(SCNNode *node, CGFloat elapsed) {
        if (!context) {
            context = [JSContext new];
            SCNExportJavaScriptModule(context);
            function = [context evaluateScript:[NSString stringWithFormat:@"(function (node, elapsedTime) { %@\n})", script]];
        }
        [function callWithArguments:@[node, @(elapsed)]];
    }];
}
+ (SCNAction *)playAudioSource:(SCNAudioSource *)source waitForCompletion:(BOOL)wait {
    NSTimeInterval length = 0;
    if (wait) {
        AVAudioFile *file = [[AVAudioFile alloc] initForReading:(id _Nonnull)source.scnx_url error:NULL];
        if (file) length = file.length / file.processingFormat.sampleRate / MAX(source.rate, 0.01);
    }
    SCNAction *play = [self runBlock:^(SCNNode *node) {
        SCNAudioPlayer *player = [SCNAudioPlayer audioPlayerWithSource:source];
        __weak SCNNode *owner = node;
        __weak SCNAudioPlayer *own = player;
        player.didFinishPlayback = ^{ if (own) [owner removeAudioPlayer:(id _Nonnull)own]; };
        [node addAudioPlayer:player];
    }];
    return length > 0 ? [self sequence:@[play, [self waitForDuration:length]]] : play;
}

// Blocks aren't archived: an action with one comes back as a wait of its length.
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:_kind forKey:@"kind"];
    [coder encodeBytes:(const uint8_t *)&_numbers length:sizeof(_numbers) forKey:@"numbers"];
    [coder encodeObject:_parts forKey:@"parts"];
    [coder encodeDouble:_duration forKey:@"duration"];
    [coder encodeInteger:_timingMode forKey:@"timingMode"];
    [coder encodeDouble:_speed forKey:@"speed"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    NSInteger kind = [coder decodeIntegerForKey:@"kind"], plain = kind < 0 ? -1 - kind : kind;
    NSUInteger length = 0;
    const uint8_t *bytes = [coder decodeBytesForKey:@"numbers" returnedLength:&length];
    SCNVector4 numbers = SCNVector4Zero;
    if (bytes && length == sizeof(numbers)) memcpy(&numbers, bytes, length);
    NSArray *parts = [coder decodeArrayOfObjectsOfClass:[SCNAction class] forKey:@"parts"];
    NSTimeInterval duration = [coder decodeDoubleForKey:@"duration"];
    if (plain == SCNXActionRun || plain == SCNXActionCustom || plain > SCNXActionRepeat || (plain == SCNXActionRepeat && !parts.count)) {
        plain = SCNXActionWait;
        numbers = SCNVector4Zero;
    }
    SCNAction *made = Make([self class], plain, numbers, duration, parts, nil);
    if (kind < 0) made = [made reversedAction];
    made->_duration = duration;
    made->_timingMode = [coder decodeIntegerForKey:@"timingMode"];
    made->_speed = [coder decodeDoubleForKey:@"speed"];
    [made scnx_push];
    return made;
}
@end
