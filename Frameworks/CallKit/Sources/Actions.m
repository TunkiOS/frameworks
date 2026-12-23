#import "Bridge.h"

#if !TARGET_OS_OSX

// What apps ask of calls.

@implementation CXHandle

- (instancetype)initWithType:(CXHandleType)type value:(NSString *)value {
    if ((self = [super init])) {
        _type = type;
        _value = [value copy];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqualToHandle:(CXHandle *)handle { return _type == handle.type && (_value == handle.value || [_value isEqualToString:handle.value]); }
- (BOOL)isEqual:(id)object { return [object isKindOfClass:CXHandle.class] && [self isEqualToHandle:object]; }
- (NSUInteger)hash { return _value.hash ^ (NSUInteger)_type; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:_type forKey:@"type"];
    [coder encodeObject:_value forKey:@"value"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithType:[coder decodeIntegerForKey:@"type"] value:[coder decodeObjectOfClass:NSString.class forKey:@"value"]];
}
@end

@implementation CXAction {
    BOOL _complete;
    NSDate *_timeoutDate;
    /// What a provider that has the action waits for.
    void (^_finished)(CXAction *, BOOL);
}

- (instancetype)init {
    if ((self = [super init])) {
        _UUID = NSUUID.UUID;
        // QUIRK: an action that no provider has yet times out in 10 minutes. Observed on macOS 27.0; the test is "actions" in
        // Tests/main.swift.
        _timeoutDate = [NSDate dateWithTimeIntervalSinceNow:600];
    }
    return self;
}

- (CXRequest)request { return CXRequestOther; }
- (NSUUID *)otherCall { return nil; }
- (SEL)performer { return NULL; }

- (void)handOverWithTimeout:(NSTimeInterval)timeout finished:(void (^)(CXAction *, BOOL))finished {
    @synchronized(self) {
        _finished = [finished copy];
        _timeoutDate = [NSDate dateWithTimeIntervalSinceNow:timeout];
    }
}

/// QUIRK: an action that no provider has stays incomplete. Observed on macOS 27.0; the test is "actions" in Tests/main.swift.
- (void)finish:(BOOL)isFulfilled {
    void (^finished)(CXAction *, BOOL);
    @synchronized(self) {
        finished = _finished;
        _finished = nil;
        if (finished) _complete = YES;
    }
    if (finished) finished(self, isFulfilled);
}
- (void)fulfill { [self finish:YES]; }
- (void)fail { [self finish:NO]; }

- (BOOL)isComplete { @synchronized(self) { return _complete; } }
- (NSDate *)timeoutDate { @synchronized(self) { return _timeoutDate; } }

/// A copy asks for the same, with the same identifier, but no provider has it. It isn't equal to the action.
- (id)copyWithZone:(NSZone *)zone {
    // The headers of the subclasses hide init.
    CXAction *copy = [(id)[self.class alloc] init];
    [self copyValuesTo:copy];
    return copy;
}
- (void)copyValuesTo:(CXAction *)copy {
    copy->_UUID = _UUID;
    copy->_timeoutDate = self.timeoutDate;
}

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_UUID forKey:@"UUID"];
    [coder encodeObject:self.timeoutDate forKey:@"timeoutDate"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _UUID = [coder decodeObjectOfClass:NSUUID.class forKey:@"UUID"] ?: NSUUID.UUID;
        _timeoutDate = [coder decodeObjectOfClass:NSDate.class forKey:@"timeoutDate"] ?: NSDate.date;
    }
    return self;
}

- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p UUID=%@ complete=%d>", self.class, self, _UUID.UUIDString, self.complete]; }
@end

@implementation CXCallAction

- (CXRequest)request { return CXRequestOther; }

- (instancetype)initWithCallUUID:(NSUUID *)callUUID {
    if ((self = [super init])) _callUUID = [callUUID copy];
    return self;
}

- (void)copyValuesTo:(CXAction *)copy {
    [super copyValuesTo:copy];
    CXCallAction *other = (CXCallAction *)copy;
    other->_callUUID = _callUUID;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_callUUID forKey:@"callUUID"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _callUUID = [coder decodeObjectOfClass:NSUUID.class forKey:@"callUUID"];
    }
    return self;
}
@end

@implementation CXStartCallAction

- (CXRequest)request { return CXRequestStart; }
- (SEL)performer { return @selector(provider:performStartCallAction:); }

- (instancetype)initWithCallUUID:(NSUUID *)callUUID handle:(CXHandle *)handle {
    if ((self = [super initWithCallUUID:callUUID])) {
        _handle = [handle copy];
    }
    return self;
}

/// The date is the system's to show, and nothing here shows it.
- (void)fulfillWithDateStarted:(NSDate *)dateStarted { [self fulfill]; }

- (void)copyValuesTo:(CXAction *)copy {
    [super copyValuesTo:copy];
    CXStartCallAction *other = (CXStartCallAction *)copy;
    other->_handle = _handle;
    other->_contactIdentifier = _contactIdentifier;
    other->_video = _video;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_handle forKey:@"handle"];
    [coder encodeObject:_contactIdentifier forKey:@"contactIdentifier"];
    [coder encodeBool:_video forKey:@"video"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _handle = [coder decodeObjectOfClass:CXHandle.class forKey:@"handle"];
        _contactIdentifier = [coder decodeObjectOfClass:NSString.class forKey:@"contactIdentifier"];
        _video = [coder decodeBoolForKey:@"video"];
    }
    return self;
}
@end

@implementation CXAnswerCallAction

- (CXRequest)request { return CXRequestAnswer; }
- (SEL)performer { return @selector(provider:performAnswerCallAction:); }

/// The date is the system's to show, and nothing here shows it.
- (void)fulfillWithDateConnected:(NSDate *)dateConnected { [self fulfill]; }
@end

@implementation CXEndCallAction

- (CXRequest)request { return CXRequestEnd; }
- (SEL)performer { return @selector(provider:performEndCallAction:); }

/// The date is the system's to show, and nothing here shows it.
- (void)fulfillWithDateEnded:(NSDate *)dateEnded { [self fulfill]; }
@end

@implementation CXSetHeldCallAction

- (CXRequest)request { return _onHold ? CXRequestHold : CXRequestUnhold; }
- (SEL)performer { return @selector(provider:performSetHeldCallAction:); }

- (instancetype)initWithCallUUID:(NSUUID *)callUUID onHold:(BOOL)onHold {
    if ((self = [super initWithCallUUID:callUUID])) {
        _onHold = onHold;
    }
    return self;
}

- (void)copyValuesTo:(CXAction *)copy {
    [super copyValuesTo:copy];
    CXSetHeldCallAction *other = (CXSetHeldCallAction *)copy;
    other->_onHold = _onHold;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeBool:_onHold forKey:@"onHold"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _onHold = [coder decodeBoolForKey:@"onHold"];
    }
    return self;
}
@end

@implementation CXSetMutedCallAction

- (CXRequest)request { return CXRequestOther; }
- (SEL)performer { return @selector(provider:performSetMutedCallAction:); }

- (instancetype)initWithCallUUID:(NSUUID *)callUUID muted:(BOOL)muted {
    if ((self = [super initWithCallUUID:callUUID])) {
        _muted = muted;
    }
    return self;
}

- (void)copyValuesTo:(CXAction *)copy {
    [super copyValuesTo:copy];
    CXSetMutedCallAction *other = (CXSetMutedCallAction *)copy;
    other->_muted = _muted;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeBool:_muted forKey:@"muted"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _muted = [coder decodeBoolForKey:@"muted"];
    }
    return self;
}
@end

@implementation CXSetGroupCallAction

- (CXRequest)request { return CXRequestGroup; }
- (NSUUID *)otherCall { return _callUUIDToGroupWith; }
- (SEL)performer { return @selector(provider:performSetGroupCallAction:); }

- (instancetype)initWithCallUUID:(NSUUID *)callUUID callUUIDToGroupWith:(NSUUID *)callUUIDToGroupWith {
    if ((self = [super initWithCallUUID:callUUID])) {
        _callUUIDToGroupWith = [callUUIDToGroupWith copy];
    }
    return self;
}

- (void)copyValuesTo:(CXAction *)copy {
    [super copyValuesTo:copy];
    CXSetGroupCallAction *other = (CXSetGroupCallAction *)copy;
    other->_callUUIDToGroupWith = _callUUIDToGroupWith;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_callUUIDToGroupWith forKey:@"callUUIDToGroupWith"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _callUUIDToGroupWith = [coder decodeObjectOfClass:NSUUID.class forKey:@"callUUIDToGroupWith"];
    }
    return self;
}
@end

@implementation CXPlayDTMFCallAction

- (CXRequest)request { return CXRequestOther; }
- (SEL)performer { return @selector(provider:performPlayDTMFCallAction:); }

- (instancetype)initWithCallUUID:(NSUUID *)callUUID digits:(NSString *)digits type:(CXPlayDTMFCallActionType)type {
    if ((self = [super initWithCallUUID:callUUID])) {
        _digits = [digits copy];
        _type = type;
    }
    return self;
}

- (void)copyValuesTo:(CXAction *)copy {
    [super copyValuesTo:copy];
    CXPlayDTMFCallAction *other = (CXPlayDTMFCallAction *)copy;
    other->_digits = _digits;
    other->_type = _type;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_digits forKey:@"digits"];
    [coder encodeInteger:_type forKey:@"type"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _digits = [coder decodeObjectOfClass:NSString.class forKey:@"digits"];
        _type = [coder decodeIntegerForKey:@"type"];
    }
    return self;
}
@end

#if !TARGET_OS_MACCATALYST
@implementation CXSetTranslatingCallAction

- (CXRequest)request { return CXRequestOther; }

- (instancetype)initWithCallUUID:(NSUUID *)callUUID isTranslating:(BOOL)isTranslating localLanguage:(NSString *)localLanguage remoteLanguage:(NSString *)remoteLanguage {
    if ((self = [super initWithCallUUID:callUUID])) {
        _isTranslating = isTranslating;
        _localLanguage = [localLanguage copy];
        _remoteLanguage = [remoteLanguage copy];
    }
    return self;
}

- (void)fulfillUsingTranslationEngine:(CXTranslationEngine)translationEngine { [self fulfill]; }

- (void)copyValuesTo:(CXAction *)copy {
    [super copyValuesTo:copy];
    CXSetTranslatingCallAction *other = (CXSetTranslatingCallAction *)copy;
    other->_isTranslating = _isTranslating;
    other->_localLanguage = _localLanguage;
    other->_remoteLanguage = _remoteLanguage;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeBool:_isTranslating forKey:@"isTranslating"];
    [coder encodeObject:_localLanguage forKey:@"localLanguage"];
    [coder encodeObject:_remoteLanguage forKey:@"remoteLanguage"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _isTranslating = [coder decodeBoolForKey:@"isTranslating"];
        _localLanguage = [coder decodeObjectOfClass:NSString.class forKey:@"localLanguage"];
        _remoteLanguage = [coder decodeObjectOfClass:NSString.class forKey:@"remoteLanguage"];
    }
    return self;
}
@end
#endif

@implementation CXTransaction {
    NSArray<CXAction *> *_actions;
}

- (instancetype)initWithActions:(NSArray<CXAction *> *)actions {
    if ((self = [super init])) {
        _UUID = NSUUID.UUID;
        _actions = [actions copy] ?: @[];
    }
    return self;
}
- (instancetype)init { return [self initWithActions:@[]]; }
- (instancetype)initWithAction:(CXAction *)action { return [self initWithActions:@[action]]; }

- (NSArray *)actions { @synchronized(self) { return _actions; } }
- (void)addAction:(CXAction *)action { @synchronized(self) { _actions = [_actions arrayByAddingObject:action]; } }

- (BOOL)isComplete {
    for (CXAction *action in self.actions) {
        if (!action.complete) return NO;
    }
    return YES;
}

- (id)copyWithZone:(NSZone *)zone {
    CXTransaction *copy = [[CXTransaction alloc] initWithActions:[[NSArray alloc] initWithArray:self.actions copyItems:YES]];
    copy->_UUID = _UUID;
    return copy;
}

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_UUID forKey:@"UUID"];
    [coder encodeObject:self.actions forKey:@"actions"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [self initWithActions:[coder decodeObjectOfClasses:[NSSet setWithObjects:NSArray.class, CXAction.class, nil] forKey:@"actions"]];
    if (self) _UUID = [coder decodeObjectOfClass:NSUUID.class forKey:@"UUID"] ?: _UUID;
    return self;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p UUID=%@ isComplete=%d actions=%@>", self.class, self, _UUID.UUIDString, self.complete, self.actions];
}
@end
#endif
